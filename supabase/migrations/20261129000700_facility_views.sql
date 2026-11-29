-- Freshness-aware, citizen-safe facility read models.

create or replace function private.facility_open_now(p_facility_id bigint)
returns boolean
language sql stable
as $$
  with f as (
    select id, lgu_id, open_24
    from public.facilities
    where id = p_facility_id
  ),
  tz as (
    select coalesce(l.timezone, 'Asia/Manila') as timezone
    from public.lgus l
    join f on f.lgu_id = l.id
  ),
  local_now as (
    select
      (now() at time zone tz.timezone) as ts,
      extract(dow from (now() at time zone tz.timezone))::integer as dow
    from tz
  )
  select case
    when exists (
      select 1
      from public.facility_hour_exceptions e, local_now n
      where e.facility_id = p_facility_id
        and e.exception_date = n.ts::date
    ) then (
      select case
        when e.closed then false
        else n.ts::time >= e.opens_at and n.ts::time < e.closes_at
      end
      from public.facility_hour_exceptions e, local_now n
      where e.facility_id = p_facility_id
        and e.exception_date = n.ts::date
      limit 1
    )
    when (select open_24 from f) then true
    else (
      select bool_or(n.ts::time >= h.opens_at and n.ts::time < h.closes_at)
      from public.facility_hours h, local_now n
      where h.facility_id = p_facility_id
        and h.day_of_week = n.dow
        and (h.valid_from is null or h.valid_from <= n.ts::date)
        and (h.valid_to is null or h.valid_to >= n.ts::date)
    )
  end;
$$;

grant execute on function private.facility_open_now(bigint)
  to anon, authenticated, service_role;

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
    when fs.override_status is not null and fs.override_expires_at > now()
      then fs.override_status
    when fs.er_status <> 'unknown' and fs.er_expires_at > now()
      then fs.er_status
    else 'unknown'
  end as er_status,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then 'fresh'
    else private.freshness_state(fs.er_reported_at, fs.er_expires_at, 900)
  end as er_freshness,
  round(
    extract(epoch from now() - coalesce(
      case
        when fs.override_status is not null and fs.override_expires_at > now()
          then fs.override_reported_at
      end,
      fs.er_reported_at
    )) / 60.0
  )::integer as er_age_minutes,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then 'command_override'
    else fs.er_source
  end as er_source,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then 'ER ' || fs.override_status || ' — command override'
    when fs.er_status = 'unknown'
      then 'ER status not reported — call to confirm'
    when fs.er_expires_at is null or fs.er_expires_at <= now()
      then 'ER status not confirmed — call to confirm'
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
  ) as public_info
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
  private.freshness_state(fs.er_reported_at, fs.er_expires_at, 900)
    as er_freshness,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then true
    else false
  end as override_active,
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

create or replace view public.responder_facility_status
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
    when fs.override_status is not null and fs.override_expires_at > now()
      then fs.override_status
    when fs.er_status <> 'unknown' and fs.er_expires_at > now()
      then fs.er_status
    else 'unknown'
  end as er_status,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then 'fresh'
    else private.freshness_state(fs.er_reported_at, fs.er_expires_at, 900)
  end as er_freshness,
  case
    when fs.override_status is not null and fs.override_expires_at > now()
      then fs.override_reason
    else fs.note
  end as operational_note
from public.facilities f
left join public.facility_status fs on fs.facility_id = f.id
where f.status = 'published'
  and f.deleted_at is null;

grant select on public.public_facility_card, public.public_facility_detail
  to anon, authenticated;
grant select on public.lgu_facility_admin, public.responder_facility_status
  to authenticated;
