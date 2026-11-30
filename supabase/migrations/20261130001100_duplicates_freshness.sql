-- Stage 3: duplicate detection, merge, source reliability support, freshness,
-- and assistance expiry.
alter table public.facilities
  add column if not exists source_conflicts jsonb not null default '[]'::jsonb
    check (jsonb_typeof(source_conflicts) = 'array'),
  add column if not exists discovery_missing_fields jsonb not null
    default '[]'::jsonb
    check (jsonb_typeof(discovery_missing_fields) = 'array');

alter table public.assistance
  add column if not exists source_conflicts jsonb not null default '[]'::jsonb
    check (jsonb_typeof(source_conflicts) = 'array'),
  add column if not exists discovery_missing_fields jsonb not null
    default '[]'::jsonb
    check (jsonb_typeof(discovery_missing_fields) = 'array');

alter table public.facilities
  add constraint facilities_published_public_fields check (
    publication_status <> 'published'
    or (
      nullif(btrim(official_name), '') is not null
      and nullif(btrim(address), '') is not null
      and latitude is not null
      and longitude is not null
    )
  );

alter table public.assistance
  add constraint assistance_published_public_fields check (
    publication_status <> 'published'
    or (
      nullif(btrim(program_name), '') is not null
      and nullif(btrim(issuing_agency), '') is not null
      and nullif(btrim(description), '') is not null
      and nullif(btrim(eligible_beneficiaries), '') is not null
      and nullif(btrim(application_procedure), '') is not null
      and nullif(btrim(geographic_coverage), '') is not null
      and nullif(btrim(official_contact), '') is not null
    )
  );

create or replace view public.lgu_facilities
with (security_barrier = true)
as
select f.* from public.facilities f where (select private.is_admin());

create or replace view public.lgu_assistance
with (security_barrier = true)
as
select a.* from public.assistance a where (select private.is_admin());

-- Direct material edits demote the working row and require re-verification.
-- The published snapshot stays public until the officer re-verifies and
-- republishes.
create or replace function private.demote_facility_on_edit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.official_name is distinct from old.official_name
     or new.common_name is distinct from old.common_name
     or new.facility_type is distinct from old.facility_type
     or new.ownership is distinct from old.ownership
     or new.address is distinct from old.address
     or new.latitude is distinct from old.latitude
     or new.longitude is distinct from old.longitude
     or new.entrance_latitude is distinct from old.entrance_latitude
     or new.entrance_longitude is distinct from old.entrance_longitude
     or new.entrance_access_note is distinct from old.entrance_access_note
     or new.hours_summary is distinct from old.hours_summary
     or new.main_contact_number is distinct from old.main_contact_number
     or new.facility_description is distinct from old.facility_description
     or new.facility_image is distinct from old.facility_image
     or new.available_services is distinct from old.available_services
     or new.emergency_availability is distinct from old.emergency_availability
  then
    if new.verification_status is not distinct from old.verification_status
       and new.verification_status in ('verified', 'pending_verification') then
      new.verification_status := 'pending_verification';
    end if;
    new.requires_reverification := true;
  end if;
  return new;
end;
$$;

create or replace function private.demote_assistance_on_edit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.program_name is distinct from old.program_name
     or new.issuing_agency is distinct from old.issuing_agency
     or new.assistance_category is distinct from old.assistance_category
     or new.description is distinct from old.description
     or new.eligible_beneficiaries is distinct from old.eligible_beneficiaries
     or new.eligibility_conditions is distinct from old.eligibility_conditions
     or new.required_documents is distinct from old.required_documents
     or new.application_procedure is distinct from old.application_procedure
     or new.benefit_coverage is distinct from old.benefit_coverage
     or new.benefit_amount is distinct from old.benefit_amount
     or new.geographic_coverage is distinct from old.geographic_coverage
     or new.application_deadline is distinct from old.application_deadline
     or new.official_contact is distinct from old.official_contact
  then
    if new.verification_status is not distinct from old.verification_status
       and new.verification_status in ('verified', 'pending_verification') then
      new.verification_status := 'pending_verification';
    end if;
    new.requires_reverification := true;
  end if;
  return new;
end;
$$;

create trigger facilities_demote_on_edit
  before update on public.facilities
  for each row execute function private.demote_facility_on_edit();

create trigger assistance_demote_on_edit
  before update on public.assistance
  for each row execute function private.demote_assistance_on_edit();

create or replace function private.block_republish_without_reverification()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.publication_status = 'published'
     and new.requires_reverification
     and (tg_op = 'INSERT' or old.publication_status is distinct from 'published')
  then
    raise exception 'Re-verify this record before publishing it again.'
      using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger facilities_block_republish
  before insert or update on public.facilities
  for each row execute function private.block_republish_without_reverification();

create trigger assistance_block_republish
  before insert or update on public.assistance
  for each row execute function private.block_republish_without_reverification();

create or replace function private.distance_km(
  p_lat1 double precision,
  p_lng1 double precision,
  p_lat2 double precision,
  p_lng2 double precision
)
returns double precision
language sql
immutable
set search_path = ''
as $$
  select 6371.0 * 2.0 * asin(
    least(1.0, sqrt(
      power(sin(radians((p_lat2 - p_lat1) / 2.0)), 2) +
      cos(radians(p_lat1)) * cos(radians(p_lat2)) *
      power(sin(radians((p_lng2 - p_lng1) / 2.0)), 2)
    ))
  );
$$;

create or replace function private.freshness_state(
  p_next_review timestamptz,
  p_interval_days integer
)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when p_next_review is null then 'unknown'
    when p_next_review < now() then 'overdue'
    when p_next_review < now() + make_interval(days => 30) then 'due_soon'
    else 'fresh'
  end;
$$;

create or replace function public.find_facility_duplicates(
  p_name text,
  p_address text,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_exclude uuid default null
)
returns table (
  facility_id uuid,
  official_name text,
  address text,
  verification_status text,
  publication_status text,
  score double precision
)
language sql
stable
security definer
set search_path = ''
as $$
  with scored as (
    select
      f.facility_id,
      f.official_name,
      f.address,
      f.verification_status,
      f.publication_status,
      greatest(
        public.similarity(
          private.normalize_name(f.official_name),
          private.normalize_name(p_name)
        ),
        case
          when p_latitude is not null and p_longitude is not null
               and f.latitude is not null and f.longitude is not null
               and private.distance_km(
                 p_latitude, p_longitude, f.latitude, f.longitude
               ) <= 0.15
          then 0.90 else 0
        end,
        case
          when coalesce(private.normalize_name(f.address), '') <> ''
               and private.normalize_name(f.address) =
                   private.normalize_name(p_address)
          then 0.85 else 0
        end
      )::double precision as score
    from public.facilities f
    where private.is_admin()
      and (p_exclude is null or f.facility_id <> p_exclude)
      and f.duplicate_of is null
  )
  select s.facility_id, s.official_name, s.address, s.verification_status,
         s.publication_status, s.score
  from scored s
  where s.score >= 0.55
  order by s.score desc, s.official_name
  limit 10;
$$;

create or replace function public.find_programme_duplicates(
  p_name text,
  p_agency text,
  p_exclude uuid default null
)
returns table (
  assistance_id uuid,
  program_name text,
  issuing_agency text,
  verification_status text,
  publication_status text,
  score double precision
)
language sql
stable
security definer
set search_path = ''
as $$
  with scored as (
    select
      a.assistance_id,
      a.program_name,
      a.issuing_agency,
      a.verification_status,
      a.publication_status,
      greatest(
        public.similarity(
          private.normalize_name(a.program_name),
          private.normalize_name(p_name)
        ),
        case
          when coalesce(private.normalize_name(a.issuing_agency), '') <> ''
               and private.normalize_name(a.issuing_agency) =
                   private.normalize_name(p_agency)
          then 0.85 else 0
        end
      )::double precision as score
    from public.assistance a
    where private.is_admin()
      and (p_exclude is null or a.assistance_id <> p_exclude)
      and a.duplicate_of is null
  )
  select s.assistance_id, s.program_name, s.issuing_agency,
         s.verification_status, s.publication_status, s.score
  from scored s
  where s.score >= 0.55
  order by s.score desc, s.program_name
  limit 10;
$$;

create unique index if not exists facilities_published_identity_idx
  on public.facilities (
    private.normalize_name(official_name),
    private.normalize_name(address)
  )
  where publication_status = 'published' and duplicate_of is null;

create unique index if not exists assistance_published_identity_idx
  on public.assistance (
    private.normalize_name(program_name),
    private.normalize_name(issuing_agency)
  )
  where publication_status = 'published' and duplicate_of is null;

create or replace function public.merge_facility(
  p_source_id uuid,
  p_target_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.facilities%rowtype;
  v_target public.facilities%rowtype;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may merge facilities.'
      using errcode = '42501';
  end if;
  if p_source_id = p_target_id then
    raise exception 'A record cannot be merged into itself.'
      using errcode = '22023';
  end if;

  select * into v_before from public.facilities
  where facility_id = p_source_id for update;
  if not found then
    raise exception 'Source facility not found.' using errcode = 'P0002';
  end if;
  select * into v_target from public.facilities
  where facility_id = p_target_id for update;
  if not found then
    raise exception 'Target facility not found.' using errcode = 'P0002';
  end if;

  update public.facilities t
  set common_name = coalesce(nullif(t.common_name, ''), s.common_name),
      facility_type = case when t.facility_type = 'other'
        then s.facility_type else t.facility_type end,
      ownership = case when t.ownership = 'unknown'
        then s.ownership else t.ownership end,
      address = coalesce(nullif(t.address, ''), s.address),
      latitude = coalesce(t.latitude, s.latitude),
      longitude = coalesce(t.longitude, s.longitude),
      entrance_latitude = coalesce(t.entrance_latitude, s.entrance_latitude),
      entrance_longitude = coalesce(t.entrance_longitude, s.entrance_longitude),
      entrance_access_note = coalesce(
        nullif(t.entrance_access_note, ''), s.entrance_access_note
      ),
      hours_summary = coalesce(nullif(t.hours_summary, ''), s.hours_summary),
      main_contact_number = coalesce(
        nullif(t.main_contact_number, ''), s.main_contact_number
      ),
      facility_description = coalesce(
        nullif(t.facility_description, ''), s.facility_description
      ),
      facility_image = coalesce(nullif(t.facility_image, ''), s.facility_image),
      available_services = case when t.available_services = '[]'::jsonb
        then s.available_services else t.available_services end,
      emergency_availability = coalesce(
        nullif(t.emergency_availability, ''), s.emergency_availability
      ),
      source_conflicts = t.source_conflicts || s.source_conflicts,
      discovery_missing_fields =
        t.discovery_missing_fields || s.discovery_missing_fields,
      updated_by = auth.uid()
  from public.facilities s
  where t.facility_id = p_target_id and s.facility_id = p_source_id;

  insert into public.sources
    (related_record_id, record_type, source_title, source_url,
     issuing_organization, source_type, publication_date, retrieval_date,
     source_reliability_notes, created_by)
  select p_target_id, 'facility', s.source_title, s.source_url,
         s.issuing_organization, s.source_type, s.publication_date,
         s.retrieval_date, s.source_reliability_notes, auth.uid()
  from public.sources s
  where s.related_record_id = p_source_id
    and s.record_type = 'facility'
    and not exists (
      select 1 from public.sources x
      where x.related_record_id = p_target_id
        and x.record_type = 'facility'
        and x.source_url = s.source_url
        and x.source_title = s.source_title
    );

  update public.facilities
  set duplicate_of = p_target_id,
      publication_status = 'withdrawn',
      withdrawn_at = now(),
      verification_status = 'rejected',
      rejection_reason = 'Merged into another facility.',
      requires_reverification = true
  where facility_id = p_source_id;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_target_id, 'facility', 'modified', to_jsonb(v_target),
     (select to_jsonb(f) from public.facilities f
      where f.facility_id = p_target_id),
     auth.uid(), 'Merged duplicate facility.'),
    (p_source_id, 'facility', 'rejected', to_jsonb(v_before),
     (select to_jsonb(f) from public.facilities f
      where f.facility_id = p_source_id),
     auth.uid(), 'Merged into another facility.');
end;
$$;

create or replace function public.merge_programme(
  p_source_id uuid,
  p_target_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.assistance%rowtype;
  v_target public.assistance%rowtype;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may merge assistance.'
      using errcode = '42501';
  end if;
  if p_source_id = p_target_id then
    raise exception 'A record cannot be merged into itself.'
      using errcode = '22023';
  end if;

  select * into v_before from public.assistance
  where assistance_id = p_source_id for update;
  if not found then
    raise exception 'Source programme not found.' using errcode = 'P0002';
  end if;
  select * into v_target from public.assistance
  where assistance_id = p_target_id for update;
  if not found then
    raise exception 'Target programme not found.' using errcode = 'P0002';
  end if;

  update public.assistance t
  set issuing_agency = coalesce(nullif(t.issuing_agency, ''), s.issuing_agency),
      description = coalesce(nullif(t.description, ''), s.description),
      eligible_beneficiaries = coalesce(
        nullif(t.eligible_beneficiaries, ''), s.eligible_beneficiaries
      ),
      eligibility_conditions = coalesce(
        nullif(t.eligibility_conditions, ''), s.eligibility_conditions
      ),
      required_documents = case when t.required_documents = '[]'::jsonb
        then s.required_documents else t.required_documents end,
      application_procedure = coalesce(
        nullif(t.application_procedure, ''), s.application_procedure
      ),
      benefit_coverage = coalesce(
        nullif(t.benefit_coverage, ''), s.benefit_coverage
      ),
      benefit_amount = coalesce(t.benefit_amount, s.benefit_amount),
      geographic_coverage = coalesce(
        nullif(t.geographic_coverage, ''), s.geographic_coverage
      ),
      application_deadline = coalesce(
        t.application_deadline, s.application_deadline
      ),
      official_contact = coalesce(
        nullif(t.official_contact, ''), s.official_contact
      ),
      retrieval_date = coalesce(t.retrieval_date, s.retrieval_date),
      publication_date = coalesce(t.publication_date, s.publication_date),
      source_conflicts = t.source_conflicts || s.source_conflicts,
      discovery_missing_fields =
        t.discovery_missing_fields || s.discovery_missing_fields,
      updated_by = auth.uid()
  from public.assistance s
  where t.assistance_id = p_target_id and s.assistance_id = p_source_id;

  insert into public.sources
    (related_record_id, record_type, source_title, source_url,
     issuing_organization, source_type, publication_date, retrieval_date,
     source_reliability_notes, created_by)
  select p_target_id, 'assistance', s.source_title, s.source_url,
         s.issuing_organization, s.source_type, s.publication_date,
         s.retrieval_date, s.source_reliability_notes, auth.uid()
  from public.sources s
  where s.related_record_id = p_source_id
    and s.record_type = 'assistance'
    and not exists (
      select 1 from public.sources x
      where x.related_record_id = p_target_id
        and x.record_type = 'assistance'
        and x.source_url = s.source_url
        and x.source_title = s.source_title
    );

  update public.assistance
  set duplicate_of = p_target_id,
      publication_status = 'withdrawn',
      withdrawn_at = now(),
      verification_status = 'rejected',
      rejection_reason = 'Merged into another programme.',
      requires_reverification = true
  where assistance_id = p_source_id;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_target_id, 'assistance', 'modified', to_jsonb(v_target),
     (select to_jsonb(a) from public.assistance a
      where a.assistance_id = p_target_id),
     auth.uid(), 'Merged duplicate programme.'),
    (p_source_id, 'assistance', 'rejected', to_jsonb(v_before),
     (select to_jsonb(a) from public.assistance a
      where a.assistance_id = p_source_id),
     auth.uid(), 'Merged into another programme.');
end;
$$;

create or replace function private.expire_due_assistance()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.assistance%rowtype;
  v_count integer := 0;
begin
  for v_row in
    select * from public.assistance
    where publication_status = 'published'
      and application_deadline is not null
      and application_deadline < (now() at time zone 'Asia/Manila')::date
  loop
    update public.assistance
    set publication_status = 'expired',
        requires_reverification = true,
        last_updated_at = now()
    where assistance_id = v_row.assistance_id;

    insert into public.verification_history
      (record_id, record_type, action, previous_values, updated_values,
       responsible_user, remarks)
    values
      (v_row.assistance_id, 'assistance', 'expired', to_jsonb(v_row),
       (select to_jsonb(a) from public.assistance a
        where a.assistance_id = v_row.assistance_id),
       null, 'Application deadline passed.');

    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create or replace function public.expire_due_assistance()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may run expiry.'
      using errcode = '42501';
  end if;
  return private.expire_due_assistance();
end;
$$;

revoke execute on function public.find_facility_duplicates(
  text, text, double precision, double precision, uuid
) from public;
revoke execute on function public.find_programme_duplicates(text, text, uuid)
  from public;
revoke execute on function public.merge_facility(uuid, uuid) from public;
revoke execute on function public.merge_programme(uuid, uuid) from public;
revoke execute on function public.expire_due_assistance() from public;

grant execute on function public.find_facility_duplicates(
  text, text, double precision, double precision, uuid
) to authenticated;
grant execute on function public.find_programme_duplicates(text, text, uuid)
  to authenticated;
grant execute on function public.merge_facility(uuid, uuid) to authenticated;
grant execute on function public.merge_programme(uuid, uuid) to authenticated;
grant execute on function public.expire_due_assistance() to authenticated;

-- Schedule expiry when pg_cron is available (hosted Supabase). The LGU engine
-- also runs expiry on load, and the public view filters past deadlines.
do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    if not exists (
      select 1 from cron.job where jobname = 'emergenc-expire-assistance'
    ) then
      perform cron.schedule(
        'emergenc-expire-assistance',
        '15 0 * * *',
        'select private.expire_due_assistance()'
      );
    end if;
  end if;
end $$;
