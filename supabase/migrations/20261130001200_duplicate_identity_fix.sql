-- Stage 3 corrections found in review.
--
-- 1. Published identity must be unique on the effective public identity (the
--    published snapshot), not only on working columns.
-- 2. Addresses need a normalizer that does not strip "hospital", "center", etc.
-- 3. Duplicate scoring follows the design candidate rules.
-- 4. Expiry uses the effective public deadline.
-- 5. Last source retrieval is derived from the newest source.
-- 6. The private expiry function is not executable by PUBLIC.

create or replace function private.normalize_address(p_text text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v text;
begin
  v := lower(coalesce(p_text, ''));
  v := regexp_replace(v, '[^a-z0-9]+', ' ', 'g');
  v := regexp_replace(v, '\s+', ' ', 'g');
  return nullif(btrim(v), '');
end;
$$;

drop function if exists public.find_facility_duplicates(
  text, text, double precision, double precision, uuid
);

create or replace function public.find_facility_duplicates(
  p_name text,
  p_address text,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_exclude uuid default null,
  p_facility_type text default null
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
  with base as (
    select
      f.facility_id,
      f.verification_status,
      f.publication_status,
      coalesce(
        case
          when f.publication_status = 'published'
               and f.published_snapshot is not null
          then f.published_snapshot ->> 'facility_type'
          else null
        end,
        f.facility_type
      ) as effective_type,
      coalesce(
        case
          when f.publication_status = 'published'
               and f.published_snapshot is not null
          then private.safe_numeric(f.published_snapshot ->> 'latitude')
          else null
        end,
        f.latitude
      ) as effective_latitude,
      coalesce(
        case
          when f.publication_status = 'published'
               and f.published_snapshot is not null
          then private.safe_numeric(f.published_snapshot ->> 'longitude')
          else null
        end,
        f.longitude
      ) as effective_longitude,
      coalesce(
        case
          when f.publication_status = 'published'
               and f.published_snapshot is not null
          then f.published_snapshot ->> 'official_name'
          else null
        end,
        f.official_name
      ) as effective_name,
      coalesce(
        case
          when f.publication_status = 'published'
               and f.published_snapshot is not null
          then f.published_snapshot ->> 'address'
          else null
        end,
        f.address
      ) as effective_address
    from public.facilities f
    where private.is_admin()
      and (p_exclude is null or f.facility_id <> p_exclude)
      and f.duplicate_of is null
  ),
  scored as (
    select
      b.*,
      public.similarity(
        private.normalize_name(b.effective_name),
        private.normalize_name(p_name)
      ) as name_score,
      (
        private.normalize_address(b.effective_address) =
          private.normalize_address(p_address)
      ) as address_match,
      (
        p_facility_type is not null
        and b.effective_type = p_facility_type
      ) as type_match,
      case
        when p_latitude is not null and p_longitude is not null
             and b.effective_latitude is not null
             and b.effective_longitude is not null
        then private.distance_km(
          p_latitude, p_longitude,
          b.effective_latitude, b.effective_longitude
        )
        else null
      end as distance_km
    from base b
  )
  select
    s.facility_id,
    s.effective_name as official_name,
    s.effective_address as address,
    s.verification_status,
    s.publication_status,
    greatest(
      s.name_score,
      case when s.address_match and s.type_match then 0.85 else 0 end,
      case when s.distance_km is not null and s.distance_km <= 0.15
        then 0.90 else 0 end
    )::double precision as score
  from scored s
  where s.name_score >= 0.55
     or (s.address_match and s.type_match)
     or (s.distance_km is not null and s.distance_km <= 0.15)
  order by score desc, s.effective_name
  limit 10;
$$;

drop function if exists public.find_programme_duplicates(text, text, uuid);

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
  with base as (
    select
      a.assistance_id,
      a.verification_status,
      a.publication_status,
      coalesce(
        case
          when a.publication_status = 'published'
               and a.published_snapshot is not null
          then a.published_snapshot ->> 'program_name'
          else null
        end,
        a.program_name
      ) as effective_name,
      coalesce(
        case
          when a.publication_status = 'published'
               and a.published_snapshot is not null
          then a.published_snapshot ->> 'issuing_agency'
          else null
        end,
        a.issuing_agency
      ) as effective_agency
    from public.assistance a
    where private.is_admin()
      and (p_exclude is null or a.assistance_id <> p_exclude)
      and a.duplicate_of is null
  ),
  scored as (
    select
      b.*,
      public.similarity(
        private.normalize_name(b.effective_name),
        private.normalize_name(p_name)
      ) as name_score,
      (
        coalesce(private.normalize_name(b.effective_agency), '') <> ''
        and private.normalize_name(b.effective_agency) =
            private.normalize_name(p_agency)
      ) as agency_match
    from base b
  )
  select
    s.assistance_id,
    s.effective_name as program_name,
    s.effective_agency as issuing_agency,
    s.verification_status,
    s.publication_status,
    s.name_score::double precision as score
  from scored s
  where s.name_score >= 0.60
     or (s.agency_match and s.name_score >= 0.40)
  order by score desc, s.effective_name
  limit 10;
$$;

drop index if exists public.facilities_published_identity_idx;
drop index if exists public.assistance_published_identity_idx;

create unique index facilities_published_identity_idx
  on public.facilities (
    private.normalize_name(
      coalesce(published_snapshot ->> 'official_name', official_name)
    ),
    private.normalize_address(
      coalesce(published_snapshot ->> 'address', address)
    )
  )
  where publication_status = 'published' and duplicate_of is null;

create unique index assistance_published_identity_idx
  on public.assistance (
    private.normalize_name(
      coalesce(published_snapshot ->> 'program_name', program_name)
    ),
    private.normalize_name(
      coalesce(published_snapshot ->> 'issuing_agency', issuing_agency)
    )
  )
  where publication_status = 'published' and duplicate_of is null;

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
      and private.effective_deadline(
        published_snapshot, application_deadline
      ) is not null
      and private.effective_deadline(
        published_snapshot, application_deadline
      ) < (now() at time zone 'Asia/Manila')::date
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

revoke execute on function private.expire_due_assistance()
  from public, anon, authenticated;

create or replace function private.refresh_source_retrieval()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_type text;
begin
  if tg_op = 'DELETE' then
    v_id := old.related_record_id;
    v_type := old.record_type;
  else
    v_id := new.related_record_id;
    v_type := new.record_type;
  end if;

  if v_type = 'facility' then
    update public.facilities
    set last_source_retrieved_at = (
      select max(s.retrieval_date)::timestamptz
      from public.sources s
      where s.related_record_id = v_id and s.record_type = 'facility'
    )
    where facility_id = v_id;
  elsif v_type = 'assistance' then
    update public.assistance
    set last_source_retrieved_at = (
      select max(s.retrieval_date)::timestamptz
      from public.sources s
      where s.related_record_id = v_id and s.record_type = 'assistance'
    )
    where assistance_id = v_id;
  end if;

  return coalesce(new, old);
end;
$$;

drop trigger if exists sources_refresh_retrieval on public.sources;
create trigger sources_refresh_retrieval
  after insert or update or delete on public.sources
  for each row execute function private.refresh_source_retrieval();

revoke execute on function public.find_facility_duplicates(
  text, text, double precision, double precision, uuid, text
) from public;
revoke execute on function public.find_programme_duplicates(text, text, uuid)
  from public;

grant execute on function public.find_facility_duplicates(
  text, text, double precision, double precision, uuid, text
) to authenticated;
grant execute on function public.find_programme_duplicates(text, text, uuid)
  to authenticated;
