-- Coordination helpers and row-level security.
create or replace function private.is_case_owner(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.cases c
    where c.id = p_case_id and c.citizen_id = auth.uid()
  );
$$;

create or replace function private.is_case_command_staff(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.cases c
    where c.id = p_case_id and private.is_command_staff(c.lgu_id)
  );
$$;

create or replace function private.is_case_office_member(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.cases c
    where c.id = p_case_id
      and (
        c.primary_office_id in (select private.office_ids_for_current_user())
        or exists (
          select 1 from public.case_offers o
          where o.case_id = c.id
            and o.office_id in (select private.office_ids_for_current_user())
            and o.status in ('pending', 'accepted')
        )
        or exists (
          select 1 from public.case_assignments a
          where a.case_id = c.id
            and a.office_id in (select private.office_ids_for_current_user())
            and a.ended_at is null
        )
      )
  );
$$;

create or replace function private.is_case_responder(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.case_assignments a
    join public.unit_crew uc
      on uc.unit_id = a.unit_id
     and uc.user_id = auth.uid()
     and uc.ended_at is null
    where a.case_id = p_case_id
      and a.ended_at is null
  );
$$;

create or replace function private.is_case_participant(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select private.is_case_owner(p_case_id)
      or private.is_case_command_staff(p_case_id)
      or private.is_case_office_member(p_case_id)
      or private.is_case_responder(p_case_id);
$$;

create or replace function private.has_active_medical_grant(p_case_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.medical_access_grants g
    where g.case_id = p_case_id
      and g.actor_id = auth.uid()
      and g.expires_at > now()
  );
$$;

create or replace function private.is_unit_crew(p_unit_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.unit_crew uc
    where uc.unit_id = p_unit_id
      and uc.user_id = auth.uid()
      and uc.ended_at is null
  );
$$;

create or replace function private.is_unit_participant(p_unit_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.units u
    where u.id = p_unit_id
      and u.lgu_id in (select private.current_lgu_ids())
  )
  or private.is_unit_crew(p_unit_id)
  or exists (
    select 1
    from public.case_assignments a
    join public.cases c on c.id = a.case_id
    where a.unit_id = p_unit_id
      and a.ended_at is null
      and c.citizen_id = auth.uid()
  );
$$;

grant execute on all functions in schema private to anon, authenticated, service_role;

alter table public.cases enable row level security;
alter table public.cases force row level security;
alter table public.case_offers enable row level security;
alter table public.case_offers force row level security;
alter table public.case_assignments enable row level security;
alter table public.case_assignments force row level security;
alter table public.units enable row level security;
alter table public.units force row level security;
alter table public.unit_crew enable row level security;
alter table public.unit_crew force row level security;
alter table public.unit_current_position enable row level security;
alter table public.unit_current_position force row level security;
alter table public.unit_positions enable row level security;
alter table public.unit_positions force row level security;
alter table public.case_updates enable row level security;
alter table public.case_updates force row level security;
alter table public.case_events enable row level security;
alter table public.case_events force row level security;
alter table public.case_links enable row level security;
alter table public.case_links force row level security;
alter table public.case_attachments enable row level security;
alter table public.case_attachments force row level security;
alter table public.case_medical_snapshots enable row level security;
alter table public.case_medical_snapshots force row level security;
alter table public.medical_access_grants enable row level security;
alter table public.medical_access_grants force row level security;
alter table public.data_access_log enable row level security;
alter table public.data_access_log force row level security;
alter table public.sla_policies enable row level security;
alter table public.sla_policies force row level security;

revoke insert on public.case_updates, public.case_attachments from authenticated;

create policy cases_participant_read on public.cases
  for select to authenticated
  using (
    citizen_id = (select auth.uid())
    or private.is_command_staff(lgu_id)
    or private.is_case_office_member(id)
    or private.is_case_responder(id)
  );

create policy case_offers_participant_read on public.case_offers
  for select to authenticated
  using (private.is_case_participant(case_id));

create policy case_assignments_participant_read on public.case_assignments
  for select to authenticated
  using (private.is_case_participant(case_id));

create policy units_participant_read on public.units
  for select to authenticated
  using (
    lgu_id in (select private.current_lgu_ids())
    or private.is_unit_participant(id)
  );

create policy unit_crew_read on public.unit_crew
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.units u
      where u.id = unit_id
        and u.lgu_id in (select private.current_lgu_ids())
    )
  );

create policy unit_current_position_read on public.unit_current_position
  for select to authenticated
  using (
    (case_id is not null and private.is_case_participant(case_id))
    or exists (
      select 1 from public.units u
      where u.id = unit_id
        and u.lgu_id in (select private.current_lgu_ids())
    )
  );

create policy unit_positions_staff_read on public.unit_positions
  for select to authenticated
  using (
    exists (
      select 1 from public.units u
      where u.id = unit_id
        and u.lgu_id in (select private.current_lgu_ids())
    )
  );

create policy case_updates_read on public.case_updates
  for select to authenticated
  using (
    (visibility in ('citizen', 'public') and private.is_case_owner(case_id))
    or private.is_case_command_staff(case_id)
    or private.is_case_office_member(case_id)
    or private.is_case_responder(case_id)
  );

create policy case_events_staff_read on public.case_events
  for select to authenticated
  using (
    private.is_case_command_staff(case_id)
    or private.is_case_office_member(case_id)
    or private.is_case_responder(case_id)
  );

create policy case_links_staff_read on public.case_links
  for select to authenticated
  using (
    private.is_case_command_staff(case_id)
    or private.is_case_office_member(case_id)
    or private.is_case_responder(case_id)
  );

create policy case_attachments_participant_read on public.case_attachments
  for select to authenticated
  using (private.is_case_participant(case_id));

create policy case_medical_snapshots_read on public.case_medical_snapshots
  for select to authenticated
  using (
    citizen_id = (select auth.uid())
    or (
      revoked_at is null
      and private.is_case_responder(case_id)
    )
    or (
      revoked_at is null
      and private.is_case_command_staff(case_id)
      and private.has_active_medical_grant(case_id)
    )
  );

create policy medical_access_grants_read on public.medical_access_grants
  for select to authenticated
  using (
    actor_id = (select auth.uid())
    or private.is_case_command_staff(case_id)
  );

create policy data_access_log_command_read on public.data_access_log
  for select to authenticated
  using (
    lgu_id is not null
    and private.has_lgu_role(lgu_id, array['lgu_admin', 'command_dispatcher'])
  );

create policy sla_policies_lgu_read on public.sla_policies
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));
