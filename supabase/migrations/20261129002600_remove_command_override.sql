-- Remove the command-override path from facility status.
--
-- The City Health Office verifies structural facts. Fast-changing operational
-- status is reported by the facility operator and attributed to them. An LGU
-- officer must never appear as the source of a live status they did not submit,
-- and there is no "command" role in this product.
--
-- This migration also renames the responder-facing facility projection to what
-- it actually is: an operator/facility status projection. Nothing here dispatches
-- or tracks a responder.

drop view if exists public.public_facility_detail;
drop view if exists public.public_facility_card;
drop view if exists public.lgu_facility_admin;
drop view if exists public.responder_facility_status;

-- Historical rows that recorded an override become ordinary reported events.
update public.facility_status_events
set event_type = 'report'
where event_type = 'override';

alter table public.facility_status_events
  drop constraint if exists facility_status_events_event_type_check;
alter table public.facility_status_events
  add constraint facility_status_events_event_type_check
  check (event_type in ('report', 'stale', 'clear'));

alter table public.facility_status
  drop column if exists override_status,
  drop column if exists override_reason,
  drop column if exists override_reported_by,
  drop column if exists override_reported_at,
  drop column if exists override_expires_at;

-- Defaults: ER 60 minutes, ambulance 120 minutes, optional beds 60 minutes.
create or replace function private.set_facility_status_defaults()
returns trigger
language plpgsql
as $$
begin
  if new.er_status = 'unknown' then
    new.er_reported_at = null;
    new.er_expires_at = null;
  else
    new.er_reported_at = coalesce(new.er_reported_at, now());
    new.er_expires_at = coalesce(
      new.er_expires_at,
      new.er_reported_at + interval '60 minutes'
    );
  end if;

  if new.ambulance_status = 'unknown' then
    new.ambulance_reported_at = null;
    new.ambulance_expires_at = null;
  else
    new.ambulance_reported_at = coalesce(new.ambulance_reported_at, now());
    new.ambulance_expires_at = coalesce(
      new.ambulance_expires_at,
      new.ambulance_reported_at + interval '120 minutes'
    );
  end if;

  if new.bed_available is null then
    new.bed_reported_at = null;
    new.bed_expires_at = null;
  else
    new.bed_reported_at = coalesce(new.bed_reported_at, now());
    new.bed_expires_at = coalesce(
      new.bed_expires_at,
      new.bed_reported_at + interval '60 minutes'
    );
  end if;

  return new;
end;
$$;

create or replace function private.on_facility_status_change()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_label text;
begin
  insert into public.facility_status_events (
    facility_id, event_type, er_status, ambulance_status, bed_available,
    note, source, reported_by, reported_at
  ) values (
    new.facility_id, 'report', new.er_status, new.ambulance_status,
    new.bed_available, new.note, new.er_source, new.updated_by, now()
  );

  if (tg_op = 'INSERT' and new.er_status in ('divert', 'limited', 'closed'))
     or (
       tg_op = 'UPDATE'
       and new.er_status is distinct from old.er_status
       and new.er_status in ('divert', 'limited', 'closed')
     ) then
    v_label := case new.er_status
      when 'divert' then 'ER on divert'
      when 'limited' then 'ER limited'
      when 'closed' then 'ER closed'
    end;

    insert into public.notifications (
      user_id, kind, title, body, entity_type, entity_id
    )
    select sf.user_id, 'facility_status', 'ER status changed', v_label,
           'facility', new.facility_id
    from public.saved_facilities sf
    where sf.facility_id = new.facility_id;

    insert into public.notification_outbox (
      channel, recipient, template, payload
    )
    select 'push', sf.user_id::text, 'facility_status',
           jsonb_build_object(
             'facility_id', new.facility_id,
             'status', new.er_status,
             'label', v_label
           )
    from public.saved_facilities sf
    where sf.facility_id = new.facility_id;
  end if;

  return new;
end;
$$;

-- Only a facility operator may write operational status.
drop policy if exists facility_status_write on public.facility_status;

create policy facility_status_write on public.facility_status
  for all to authenticated
  using (private.is_facility_operator(facility_id))
  with check (private.is_facility_operator(facility_id));

-- Citizen card, now without override presentation.
create or replace view public.public_facility_card
with (security_invoker = true)
as
select
  f.id,
  f.slug,
  f.name,
  f.kind,
  f.ownership,
  f.facility_level,
  f.barangay_id,
  f.latitude,
  f.longitude,
  f.verification_status,
  case
    when f.verification_status in ('lgu_verified', 'lgu_verified_with_live_status')
      then 'LGU verified'
    else 'Unverified'
  end as verification_label,
  f.last_verified_at,
  private.facility_open_now(f.id) as open_now,
  case
    when fs.er_status <> 'unknown' and fs.er_expires_at > now()
      then fs.er_status
    else 'unknown'
  end as er_status,
  private.freshness_state(fs.er_reported_at, fs.er_expires_at, 3600)
    as er_freshness,
  round(
    extract(epoch from now() - fs.er_reported_at) / 60.0
  )::integer as er_age_minutes,
  fs.er_source,
  case
    when fs.er_status = 'unknown' then 'ER status not reported - call to confirm'
    when fs.er_expires_at is null or fs.er_expires_at <= now()
      then 'ER status not confirmed - call to confirm'
    when fs.er_status = 'open' then 'ER open'
    when fs.er_status = 'divert' then 'ER on divert'
    when fs.er_status = 'limited' then 'ER limited'
    when fs.er_status = 'closed' then 'ER closed'
    else 'ER status unknown'
  end as er_label,
  (
    select jsonb_agg(
      jsonb_build_object('code', sc.code, 'label', sc.label, 'state', svc.state)
      order by sc.sort_order
    )
    from (
      select fs2.service_code, fs2.state
      from public.facility_services fs2
      where fs2.facility_id = f.id
      limit 3
    ) svc
    join public.service_catalog sc
      on sc.code = svc.service_code and sc.citizen_visible
  ) as top_services
from public.facilities f
left join public.facility_status fs on fs.facility_id = f.id
where f.status = 'published'
  and f.public_listing
  and f.deleted_at is null
  and f.verification_status in ('lgu_verified', 'lgu_verified_with_live_status');

create or replace view public.public_facility_detail
with (security_invoker = true)
as
select
  c.*,
  f.address_line,
  f.phone,
  f.emergency_phone,
  f.provenance,
  (
    select jsonb_agg(jsonb_build_object(
      'kind', fc.kind,
      'label', fc.label,
      'phone', fc.phone,
      'hours', fc.hours,
      'is_emergency', fc.is_emergency
    ) order by fc.is_emergency desc, fc.kind)
    from public.facility_contacts fc
    where fc.facility_id = f.id
  ) as contacts,
  (
    select jsonb_agg(jsonb_build_object(
      'day_of_week', fh.day_of_week,
      'opens_at', fh.opens_at,
      'closes_at', fh.closes_at,
      'is_24h', fh.is_24h,
      'service_code', fh.service_code
    ) order by fh.day_of_week, fh.opens_at)
    from public.facility_hours fh
    where fh.facility_id = f.id
  ) as hours,
  (
    select jsonb_agg(jsonb_build_object(
      'code', sc.code,
      'label', sc.label,
      'state', fsv.state,
      'note', fsv.note
    ) order by sc.sort_order)
    from public.facility_services fsv
    join public.service_catalog sc on sc.code = fsv.service_code
    where fsv.facility_id = f.id and sc.citizen_visible
  ) as services,
  (
    select jsonb_agg(jsonb_build_object(
      'type', fa.type,
      'number', fa.number,
      'issuer', fa.issuer,
      'valid_to', fa.valid_to
    ) order by fa.type)
    from public.facility_accreditations fa
    where fa.facility_id = f.id and fa.status = 'active'
  ) as accreditations,
  (
    select jsonb_agg(jsonb_build_object(
      'section', fpi.section,
      'label', fpi.label,
      'body', fpi.body
    ) order by fpi.section, fpi.position)
    from public.facility_public_info fpi
    where fpi.facility_id = f.id and fpi.status = 'published'
  ) as public_info,
  f.entrance_latitude,
  f.entrance_longitude
from public.public_facility_card c
join public.facilities f on f.id = c.id;

create or replace view public.lgu_facility_admin
with (security_invoker = true)
as
select
  f.*,
  private.facility_open_now(f.id) as open_now,
  case
    when fs.er_status <> 'unknown' and fs.er_expires_at > now()
      then fs.er_status
    else 'unknown'
  end as er_effective_status,
  private.freshness_state(fs.er_reported_at, fs.er_expires_at, 3600)
    as er_freshness,
  (
    select count(*) from public.facility_operators fo
    where fo.facility_id = f.id and fo.status = 'active'
  ) as operator_count,
  (
    select count(*) from public.facility_issues fi
    where fi.facility_id = f.id and fi.status = 'open'
  ) as open_issue_count
from public.facilities f
left join public.facility_status fs on fs.facility_id = f.id;

-- Formerly responder_facility_status. Same data, honest name.
create or replace view public.operator_facility_status
with (security_invoker = true)
as
select
  f.id,
  f.name,
  f.kind,
  f.latitude,
  f.longitude,
  f.entrance_latitude,
  f.entrance_longitude,
  f.phone,
  f.emergency_phone,
  case
    when fs.er_status <> 'unknown' and fs.er_expires_at > now()
      then fs.er_status
    else 'unknown'
  end as er_status,
  private.freshness_state(fs.er_reported_at, fs.er_expires_at, 3600)
    as er_freshness,
  fs.note as operational_note,
  fs.er_reported_at as status_reported_at,
  fs.er_source as status_source
from public.facilities f
left join public.facility_status fs on fs.facility_id = f.id
where f.status = 'published'
  and f.deleted_at is null;

grant select on public.public_facility_card, public.public_facility_detail
  to anon, authenticated;
grant select on public.lgu_facility_admin, public.operator_facility_status
  to authenticated;
