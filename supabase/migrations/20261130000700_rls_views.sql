-- Public projections, role-scoped projections, row-level security, and the
-- operator update RPC.
grant usage on schema public to anon, authenticated;

revoke all on public.facilities, public.assistance from anon, authenticated;

create or replace view public.public_facilities
with (security_barrier = true)
as
select
  f.facility_id,
  case when f.published_snapshot is null then f.official_name
       else f.published_snapshot ->> 'official_name' end as official_name,
  case when f.published_snapshot is null then f.common_name
       else f.published_snapshot ->> 'common_name' end as common_name,
  case when f.published_snapshot is null then f.facility_type
       else f.published_snapshot ->> 'facility_type' end as facility_type,
  case when f.published_snapshot is null then f.ownership
       else f.published_snapshot ->> 'ownership' end as ownership,
  case when f.published_snapshot is null then f.address
       else f.published_snapshot ->> 'address' end as address,
  case when f.published_snapshot is null then f.latitude
       else private.safe_numeric(f.published_snapshot ->> 'latitude') end
    as latitude,
  case when f.published_snapshot is null then f.longitude
       else private.safe_numeric(f.published_snapshot ->> 'longitude') end
    as longitude,
  case when f.published_snapshot is null then f.entrance_latitude
       else private.safe_numeric(
         f.published_snapshot ->> 'entrance_latitude'
       ) end as entrance_latitude,
  case when f.published_snapshot is null then f.entrance_longitude
       else private.safe_numeric(
         f.published_snapshot ->> 'entrance_longitude'
       ) end as entrance_longitude,
  case when f.published_snapshot is null then f.entrance_access_note
       else f.published_snapshot ->> 'entrance_access_note' end
    as entrance_access_note,
  case when f.published_snapshot is null then f.hours_summary
       else f.published_snapshot ->> 'hours_summary' end as hours_summary,
  case when f.published_snapshot is null then f.main_contact_number
       else f.published_snapshot ->> 'main_contact_number' end
    as main_contact_number,
  case when f.published_snapshot is null then f.facility_description
       else f.published_snapshot ->> 'facility_description' end
    as facility_description,
  case when f.published_snapshot is null then f.facility_image
       else f.published_snapshot ->> 'facility_image' end as facility_image,
  case when f.published_snapshot is null then f.available_services
       else coalesce(f.published_snapshot -> 'available_services', '[]'::jsonb)
       end as available_services,
  case when f.published_snapshot is null then f.emergency_availability
       else f.published_snapshot ->> 'emergency_availability' end
    as emergency_availability,
  f.verified_at,
  f.last_updated_at,
  f.last_source_retrieved_at,
  f.next_review_at,
  f.published_at,
  src.items as sources
from public.facilities f
left join lateral (
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'title', s.source_title,
        'url', s.source_url,
        'organization', s.issuing_organization,
        'source_type', s.source_type,
        'publication_date', s.publication_date,
        'retrieval_date', s.retrieval_date
      )
      order by s.publication_date desc nulls last, s.retrieval_date desc
    ),
    '[]'::jsonb
  ) as items
  from public.sources s
  where s.related_record_id = f.facility_id
    and s.record_type = 'facility'
) src on true
where f.publication_status = 'published'
  and f.duplicate_of is null
  and f.published_snapshot is not null
  and f.verified_by is not null
  and f.verified_at is not null
  and f.verification_status in ('verified', 'pending_verification');

create or replace view public.public_assistance
with (security_barrier = true)
as
select
  a.assistance_id,
  case when a.published_snapshot is null then a.program_name
       else a.published_snapshot ->> 'program_name' end as program_name,
  case when a.published_snapshot is null then a.issuing_agency
       else a.published_snapshot ->> 'issuing_agency' end as issuing_agency,
  case when a.published_snapshot is null then a.assistance_category
       else a.published_snapshot ->> 'assistance_category' end
    as assistance_category,
  case when a.published_snapshot is null then a.description
       else a.published_snapshot ->> 'description' end as description,
  case when a.published_snapshot is null then a.eligible_beneficiaries
       else a.published_snapshot ->> 'eligible_beneficiaries' end
    as eligible_beneficiaries,
  case when a.published_snapshot is null then a.eligibility_conditions
       else a.published_snapshot ->> 'eligibility_conditions' end
    as eligibility_conditions,
  case when a.published_snapshot is null then a.required_documents
       else coalesce(a.published_snapshot -> 'required_documents', '[]'::jsonb)
       end as required_documents,
  case when a.published_snapshot is null then a.application_procedure
       else a.published_snapshot ->> 'application_procedure' end
    as application_procedure,
  case when a.published_snapshot is null then a.benefit_coverage
       else a.published_snapshot ->> 'benefit_coverage' end
    as benefit_coverage,
  case when a.published_snapshot is null then a.benefit_amount
       else a.published_snapshot ->> 'benefit_amount' end as benefit_amount,
  case when a.published_snapshot is null then a.geographic_coverage
       else a.published_snapshot ->> 'geographic_coverage' end
    as geographic_coverage,
  private.effective_deadline(
    a.published_snapshot, a.application_deadline
  ) as application_deadline,
  case when a.published_snapshot is null then a.official_contact
       else a.published_snapshot ->> 'official_contact' end as official_contact,
  case when a.published_snapshot is null then a.retrieval_date
       else private.safe_date(a.published_snapshot ->> 'retrieval_date') end
    as retrieval_date,
  case when a.published_snapshot is null then a.publication_date
       else private.safe_date(a.published_snapshot ->> 'publication_date') end
    as publication_date,
  a.verified_at,
  a.last_updated_at,
  a.last_source_retrieved_at,
  a.next_review_at,
  a.published_at,
  src.items as sources
from public.assistance a
left join lateral (
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'title', s.source_title,
        'url', s.source_url,
        'organization', s.issuing_organization,
        'source_type', s.source_type,
        'publication_date', s.publication_date,
        'retrieval_date', s.retrieval_date
      )
      order by s.publication_date desc nulls last, s.retrieval_date desc
    ),
    '[]'::jsonb
  ) as items
  from public.sources s
  where s.related_record_id = a.assistance_id
    and s.record_type = 'assistance'
) src on true
where a.publication_status = 'published'
  and a.duplicate_of is null
  and a.published_snapshot is not null
  and a.verified_by is not null
  and a.verified_at is not null
  and a.verification_status in ('verified', 'pending_verification')
  and (
    private.effective_deadline(
      a.published_snapshot, a.application_deadline
    ) is null
    or private.effective_deadline(
      a.published_snapshot, a.application_deadline
    ) >= (now() at time zone 'Asia/Manila')::date
  );

create or replace view public.public_media_resources
with (security_barrier = true)
as
select
  media_id,
  title,
  emergency_category,
  description,
  media_type,
  original_source,
  file_location,
  duration,
  duration_seconds,
  language,
  reviewed_at,
  content_version,
  last_checked_at,
  source_url,
  sha256,
  offline_allowed
from public.media_resources
where review_status = 'approved';

-- LGU projections. Administrators read everything through this view; operators
-- read a whitelisted projection of their assigned facility only.
create or replace view public.lgu_facilities
with (security_barrier = true)
as
select f.*
from public.facilities f
where (select private.is_admin());

create or replace view public.lgu_assistance
with (security_barrier = true)
as
select a.*
from public.assistance a
where (select private.is_admin());

create or replace view public.operator_facility
with (security_barrier = true)
as
select
  facility_id,
  official_name,
  common_name,
  facility_type,
  ownership,
  address,
  latitude,
  longitude,
  entrance_latitude,
  entrance_longitude,
  entrance_access_note,
  hours_summary,
  main_contact_number,
  facility_description,
  facility_image,
  available_services,
  emergency_availability,
  verification_status,
  publication_status,
  verified_at,
  last_updated_at,
  last_source_retrieved_at,
  next_review_at
from public.facilities
where (select private.is_operator())
  and facility_id = (select private.operator_facility_id());

grant select on public.public_facilities to anon;
grant select on public.public_assistance to anon;
grant select on public.public_media_resources to anon;

grant select on public.lgu_facilities to authenticated;
grant select on public.lgu_assistance to authenticated;
grant select on public.operator_facility to authenticated;

-- Base-table reads are limited to the identifier needed for scoped updates.
-- Full reads go through the role projections above.
grant select (facility_id) on public.facilities to authenticated;
grant select (assistance_id) on public.assistance to authenticated;
grant insert, update on public.facilities to authenticated;
grant insert, update on public.assistance to authenticated;

create policy facilities_admin_read on public.facilities
  for select to authenticated
  using ((select private.is_admin()));

create policy facilities_admin_insert on public.facilities
  for insert to authenticated
  with check ((select private.is_admin()));

create policy facilities_admin_update on public.facilities
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create policy facilities_operator_read on public.facilities
  for select to authenticated
  using (
    (select private.is_operator())
    and facility_id = (select private.operator_facility_id())
  );

create policy assistance_admin_read on public.assistance
  for select to authenticated
  using ((select private.is_admin()));

create policy assistance_admin_insert on public.assistance
  for insert to authenticated
  with check ((select private.is_admin()));

create policy assistance_admin_update on public.assistance
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create or replace function public.operator_submit_facility_update(
  p_facility_id uuid,
  p_hours_summary text default null,
  p_main_contact_number text default null,
  p_emergency_availability text default null,
  p_available_services jsonb default null,
  p_entrance_access_note text default null,
  p_facility_description text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_operator() then
    raise exception 'Only an active facility operator may submit an update.'
      using errcode = '42501';
  end if;

  if p_facility_id is distinct from private.operator_facility_id() then
    raise exception 'This facility is not assigned to the signed-in operator.'
      using errcode = '42501';
  end if;

  update public.facilities
  set hours_summary = coalesce(p_hours_summary, hours_summary),
      main_contact_number = coalesce(p_main_contact_number, main_contact_number),
      emergency_availability = coalesce(
        p_emergency_availability, emergency_availability
      ),
      available_services = coalesce(p_available_services, available_services),
      entrance_access_note = coalesce(
        p_entrance_access_note, entrance_access_note
      ),
      facility_description = coalesce(
        p_facility_description, facility_description
      ),
      verification_status = 'pending_verification',
      updated_by = auth.uid()
  where facility_id = p_facility_id;

  if not found then
    raise exception 'Facility not found.' using errcode = 'P0002';
  end if;
end;
$$;

revoke execute on function public.operator_submit_facility_update(
  uuid, text, text, text, jsonb, text, text
) from public;
grant execute on function public.operator_submit_facility_update(
  uuid, text, text, text, jsonb, text, text
) to authenticated;
