-- Integrity fixes after the product reset review.
--
-- 1. An operator cannot forge a report time, expiry or attribution.
-- 2. The last citizen-report table (facility_issues) is removed.
-- 3. The service catalogue is LGU-owned again; an operator reports disruption,
--    not catalogue changes.
-- 4. Route cache rows are server-only: they contain precise origins.

-- ── 1. Server-authored status timestamps ───────────────────────────────────
create or replace function private.set_facility_status_defaults()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' or new.er_status is distinct from old.er_status then
    if new.er_status = 'unknown' then
      new.er_reported_at = null;
      new.er_expires_at = null;
    else
      new.er_reported_at = now();
      new.er_expires_at = now() + interval '60 minutes';
    end if;
  end if;

  if tg_op = 'INSERT'
     or new.ambulance_status is distinct from old.ambulance_status then
    if new.ambulance_status = 'unknown' then
      new.ambulance_reported_at = null;
      new.ambulance_expires_at = null;
    else
      new.ambulance_reported_at = now();
      new.ambulance_expires_at = now() + interval '120 minutes';
    end if;
  end if;

  if tg_op = 'INSERT'
     or new.bed_available is distinct from old.bed_available then
    if new.bed_available is null then
      new.bed_reported_at = null;
      new.bed_expires_at = null;
    else
      new.bed_reported_at = now();
      new.bed_expires_at = now() + interval '60 minutes';
    end if;
  end if;

  -- Attribution is the authenticated operator, never a client-supplied UUID.
  new.updated_by = coalesce(auth.uid(), new.updated_by);
  new.er_source = coalesce(new.er_source, 'Facility operator');
  return new;
end;
$$;

-- ── 2. Remove the last citizen-report table ────────────────────────────────
drop view if exists public.lgu_facility_admin;
drop table if exists public.facility_issues cascade;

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
  ) as operator_count
from public.facilities f
left join public.facility_status fs on fs.facility_id = f.id;

grant select on public.lgu_facility_admin to authenticated;

-- ── 3. Service catalogue is LGU-owned ──────────────────────────────────────
drop policy if exists facility_services_write on public.facility_services;

create policy facility_services_write on public.facility_services
  for all to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(
        f.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(
        f.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ));

-- ── 4. Route cache is server-only ──────────────────────────────────────────
drop policy if exists route_cache_valid_read on public.route_cache;
revoke select on public.route_cache from authenticated;

comment on table public.route_cache is
  'Provider-derived road routes. Contains precise origins, so it is readable by '
  'the service role only; apps receive a route through the routing function.';
