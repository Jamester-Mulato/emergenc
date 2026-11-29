-- Case thread, LGU queue, responder case, and case map views.
create or replace view public.public_case_thread
with (security_invoker = true)
as
select
  c.id,
  c.public_code,
  c.status,
  c.service_type,
  c.incident_type,
  c.severity,
  c.anonymity,
  case
    when c.anonymity then 'Anonymous'
    else coalesce(c.reporter_name, 'You')
  end as reporter_display,
  c.submitted_at,
  c.acknowledged_at,
  c.dispatched_at,
  c.arrived_at,
  c.resolved_at,
  c.closed_at,
  c.cancel_reason,
  c.close_reason,
  po.name as primary_office,
  ao.name as assigned_office,
  u.call_sign as unit_call_sign,
  (
    select cu.body from public.case_updates cu
    where cu.case_id = c.id and cu.visibility in ('citizen', 'public')
    order by cu.created_at desc limit 1
  ) as last_update,
  (
    select max(cu.created_at) from public.case_updates cu
    where cu.case_id = c.id and cu.visibility in ('citizen', 'public')
  ) as last_update_at,
  (
    select count(*) from public.case_updates cu
    where cu.case_id = c.id and cu.visibility in ('citizen', 'public')
  ) as update_count,
  exists (
    select 1 from public.case_medical_snapshots ms
    where ms.case_id = c.id and ms.revoked_at is null
  ) as medical_shared
from public.cases c
left join public.offices po on po.id = c.primary_office_id
left join public.case_assignments a on a.id = c.current_assignment_id
left join public.offices ao on ao.id = a.office_id
left join public.units u on u.id = a.unit_id
where private.is_case_participant(c.id);

create or replace view public.lgu_case_queue
with (security_invoker = true)
as
select
  c.*,
  po.name as primary_office_name,
  ao.name as assigned_office_name,
  u.call_sign as unit_call_sign,
  round(extract(epoch from now() - c.submitted_at) / 60.0)::integer as age_minutes,
  (c.acknowledged_at is null and c.ack_due_at is not null and c.ack_due_at < now())
    as ack_overdue,
  (c.dispatched_at is null and c.dispatch_due_at is not null and c.dispatch_due_at < now())
    as dispatch_overdue,
  (c.resolved_at is null and c.resolve_due_at is not null and c.resolve_due_at < now())
    as resolve_overdue,
  (
    select max(e.created_at) from public.case_events e where e.case_id = c.id
  ) as last_event_at,
  (
    select count(*) from public.case_events e where e.case_id = c.id
  ) as event_count
from public.cases c
left join public.offices po on po.id = c.primary_office_id
left join public.case_assignments a on a.id = c.current_assignment_id
left join public.offices ao on ao.id = a.office_id
left join public.units u on u.id = a.unit_id
where private.is_command_staff(c.lgu_id)
   or private.is_case_office_member(c.id)
   or private.is_case_responder(c.id);

create or replace view public.responder_case
with (security_invoker = true)
as
select
  c.id,
  c.public_code,
  c.status,
  c.service_type,
  c.incident_type,
  c.severity,
  c.latitude,
  c.longitude,
  c.landmark,
  c.description,
  c.reporter_name,
  c.reporter_phone,
  po.name as primary_office,
  ao.name as assigned_office,
  u.call_sign as unit_call_sign,
  u.id as unit_id
from public.cases c
left join public.offices po on po.id = c.primary_office_id
left join public.case_assignments a on a.id = c.current_assignment_id
left join public.offices ao on ao.id = a.office_id
left join public.units u on u.id = a.unit_id
where c.status not in ('closed', 'cancelled')
  and (
    private.is_command_staff(c.lgu_id)
    or private.is_case_office_member(c.id)
    or private.is_case_responder(c.id)
  );

create or replace view public.case_map
with (security_invoker = true)
as
select
  c.id,
  c.public_code,
  c.status,
  c.service_type,
  c.severity,
  c.latitude,
  c.longitude,
  c.submitted_at,
  c.escalation_level,
  po.name as primary_office
from public.cases c
left join public.offices po on po.id = c.primary_office_id
where c.latitude is not null
  and c.longitude is not null
  and c.status in ('submitted', 'triaged', 'dispatching', 'assigned',
                   'en_route', 'on_scene', 'transporting', 'handed_over')
  and (
    private.is_command_staff(c.lgu_id)
    or private.is_case_office_member(c.id)
    or private.is_case_responder(c.id)
  );

grant select on public.public_case_thread, public.lgu_case_queue,
  public.responder_case, public.case_map
  to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = 'cases'
    ) then
      alter publication supabase_realtime add table public.cases;
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = 'case_offers'
    ) then
      alter publication supabase_realtime add table public.case_offers;
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = 'case_assignments'
    ) then
      alter publication supabase_realtime add table public.case_assignments;
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = 'case_updates'
    ) then
      alter publication supabase_realtime add table public.case_updates;
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public'
        and tablename = 'unit_current_position'
    ) then
      alter publication supabase_realtime add table public.unit_current_position;
    end if;
  end if;
end $$;
