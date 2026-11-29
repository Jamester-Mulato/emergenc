-- Atomic dispatch: triage, offers, accept/decline, assignment, transitions.
create or replace function private.notify_user(
  p_user_id uuid,
  p_kind text,
  p_title text,
  p_body text,
  p_entity_type text,
  p_entity_id bigint
)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  if p_user_id is null then
    return;
  end if;
  insert into public.notifications (user_id, kind, title, body, entity_type, entity_id)
  values (p_user_id, p_kind, p_title, p_body, p_entity_type, p_entity_id);

  insert into public.notification_outbox (channel, recipient, template, payload)
  values (
    'push',
    p_user_id::text,
    p_kind,
    jsonb_build_object('entity_type', p_entity_type, 'entity_id', p_entity_id)
  );
end;
$$;

create or replace function private.notify_case_owner(
  p_case_id bigint,
  p_title text,
  p_body text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_citizen uuid;
begin
  select c.citizen_id into v_citizen from public.cases c where c.id = p_case_id;
  perform private.notify_user(v_citizen, 'case', p_title, p_body, 'case', p_case_id);
end;
$$;

create or replace function private.notify_office(
  p_office_id bigint,
  p_title text,
  p_body text,
  p_case_id bigint
)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.notifications (user_id, kind, title, body, entity_type, entity_id)
  select distinct sm.user_id, 'case', p_title, p_body, 'case', p_case_id
  from public.staff_memberships sm
  where sm.office_id = p_office_id and sm.status = 'active';

  insert into public.notification_outbox (channel, recipient, template, payload)
  select distinct 'push', sm.user_id::text, 'case',
         jsonb_build_object('case_id', p_case_id)
  from public.staff_memberships sm
  where sm.office_id = p_office_id and sm.status = 'active';
end;
$$;

create or replace function private.notify_command(
  p_lgu_id bigint,
  p_title text,
  p_body text,
  p_case_id bigint
)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.notifications (user_id, kind, title, body, entity_type, entity_id)
  select distinct sm.user_id, 'case', p_title, p_body, 'case', p_case_id
  from public.staff_memberships sm
  where sm.lgu_id = p_lgu_id
    and sm.status = 'active'
    and sm.role in ('command_dispatcher', 'lgu_admin');

  insert into public.notification_outbox (channel, recipient, template, payload)
  select distinct 'push', sm.user_id::text, 'case',
         jsonb_build_object('case_id', p_case_id)
  from public.staff_memberships sm
  where sm.lgu_id = p_lgu_id
    and sm.status = 'active'
    and sm.role in ('command_dispatcher', 'lgu_admin');
end;
$$;

create or replace function private.end_case_assignments(
  p_case_id bigint,
  p_reason text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  update public.case_assignments
  set ended_at = now(), end_reason = p_reason
  where case_id = p_case_id and ended_at is null;

  update public.units
  set current_case_id = null, status = 'available', updated_at = now()
  where current_case_id = p_case_id;
end;
$$;

create or replace function private.set_case_unit_status(
  p_case_id bigint,
  p_status text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  update public.units u
  set status = p_status, updated_at = now()
  where u.id in (
    select a.unit_id from public.case_assignments a
    where a.case_id = p_case_id and a.ended_at is null and a.unit_id is not null
  );
end;
$$;

create or replace function private.case_transition_allowed(
  p_from text,
  p_to text
)
returns boolean
language sql immutable
as $$
  select case
    when p_from = 'assigned' and p_to = 'en_route' then true
    when p_from = 'en_route' and p_to = 'on_scene' then true
    when p_from = 'on_scene' and p_to = 'transporting' then true
    when p_from = 'on_scene' and p_to = 'handed_over' then true
    when p_from = 'transporting' and p_to = 'handed_over' then true
    when p_from = 'handed_over' and p_to = 'resolved' then true
    when p_from = 'resolved' and p_to = 'closed' then true
    else false
  end;
$$;

create or replace function public.triage_case(
  p_case_id bigint,
  p_office_id bigint default null,
  p_severity text default null
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
  v_office bigint;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_command_staff(p_case_id) then
    raise exception 'command staff required';
  end if;
  if v_case.status not in ('submitted', 'triaged') then
    raise exception 'case is not awaiting triage';
  end if;

  v_office := coalesce(p_office_id, v_case.primary_office_id);
  if v_office is null or not exists (
    select 1 from public.offices o
    where o.id = v_office and o.lgu_id = v_case.lgu_id and o.status = 'active'
  ) then
    raise exception 'invalid office';
  end if;

  update public.cases
  set status = 'triaged',
      primary_office_id = v_office,
      severity = coalesce(p_severity, severity),
      acknowledged_at = coalesce(acknowledged_at, now()),
      updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'triaged', auth.uid(),
          jsonb_build_object('office_id', v_office, 'severity', p_severity));

  perform private.notify_office(v_office, 'Case triaged', 'A case is ready for dispatch', p_case_id);
end;
$$;

create or replace function public.offer_case(
  p_case_id bigint,
  p_office_id bigint,
  p_unit_id bigint default null,
  p_expires_seconds integer default 90
)
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
  v_offer_id bigint;
  v_seconds integer := greatest(15, least(coalesce(p_expires_seconds, 90), 3600));
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_command_staff(p_case_id) then
    raise exception 'command staff required';
  end if;
  if v_case.status not in ('submitted', 'triaged', 'dispatching') then
    raise exception 'case cannot be offered in status %', v_case.status;
  end if;
  if not exists (
    select 1 from public.offices o
    where o.id = p_office_id and o.lgu_id = v_case.lgu_id and o.status = 'active'
  ) then
    raise exception 'office does not belong to the case LGU';
  end if;
  if p_unit_id is not null and not exists (
    select 1 from public.units u
    where u.id = p_unit_id and u.lgu_id = v_case.lgu_id
      and u.office_id = p_office_id and u.active
  ) then
    raise exception 'unit does not belong to the office';
  end if;

  insert into public.case_offers (
    case_id, office_id, unit_id, offered_by, expires_at
  ) values (
    p_case_id, p_office_id, p_unit_id, auth.uid(),
    now() + make_interval(secs => v_seconds)
  ) returning id into v_offer_id;

  update public.cases
  set status = 'dispatching',
      current_offer_id = v_offer_id,
      acknowledged_at = coalesce(acknowledged_at, now()),
      updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'offer_created', auth.uid(),
          jsonb_build_object('offer_id', v_offer_id, 'office_id', p_office_id,
                             'unit_id', p_unit_id, 'expires_in', v_seconds));

  perform private.notify_office(p_office_id, 'New dispatch offer',
                                'A case is waiting for your response', p_case_id);

  return v_offer_id;
end;
$$;

create or replace function public.accept_offer(p_offer_id bigint)
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_offer public.case_offers%rowtype;
  v_case public.cases%rowtype;
  v_assignment_id bigint;
  v_primary boolean;
begin
  select * into v_offer from public.case_offers where id = p_offer_id for update;
  if not found then raise exception 'offer not found'; end if;
  if v_offer.status <> 'pending' then raise exception 'offer is not pending'; end if;
  if v_offer.expires_at <= now() then raise exception 'offer has expired'; end if;
  if not private.is_office_member(v_offer.office_id)
     and not private.is_case_command_staff(v_offer.case_id) then
    raise exception 'office membership required';
  end if;

  select * into v_case from public.cases where id = v_offer.case_id for update;

  update public.case_offers
  set status = 'cancelled', responded_at = now(), responded_by = auth.uid()
  where case_id = v_case.id and id <> v_offer.id and status = 'pending';

  update public.case_offers
  set status = 'accepted', responded_at = now(), responded_by = auth.uid()
  where id = v_offer.id;

  v_primary := not exists (
    select 1 from public.case_assignments
    where case_id = v_case.id and primary_assignment and ended_at is null
  );

  insert into public.case_assignments (
    case_id, office_id, unit_id, primary_assignment, assigned_by, accepted_at
  ) values (
    v_case.id, v_offer.office_id, v_offer.unit_id, v_primary, auth.uid(), now()
  ) returning id into v_assignment_id;

  if v_offer.unit_id is not null then
    update public.units
    set current_case_id = v_case.id, status = 'assigned', updated_at = now()
    where id = v_offer.unit_id;
  end if;

  update public.cases
  set status = 'assigned',
      current_offer_id = null,
      current_assignment_id = v_assignment_id,
      acknowledged_at = coalesce(acknowledged_at, now()),
      dispatched_at = coalesce(dispatched_at, now()),
      updated_at = now()
  where id = v_case.id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (v_case.id, 'offer_accepted', auth.uid(),
          jsonb_build_object('offer_id', v_offer.id, 'assignment_id', v_assignment_id,
                             'unit_id', v_offer.unit_id));

  insert into public.case_updates (case_id, author_type, kind, body, visibility)
  values (v_case.id, 'system', 'status', 'A response unit has been assigned', 'citizen');

  perform private.notify_case_owner(v_case.id, 'Help is on the way',
                                    'A response unit has been assigned to your case');

  return v_assignment_id;
end;
$$;

create or replace function public.decline_offer(
  p_offer_id bigint,
  p_reason text default null
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_offer public.case_offers%rowtype;
  v_case public.cases%rowtype;
  v_pending integer;
begin
  select * into v_offer from public.case_offers where id = p_offer_id for update;
  if not found then raise exception 'offer not found'; end if;
  if v_offer.status <> 'pending' then raise exception 'offer is not pending'; end if;
  if not private.is_office_member(v_offer.office_id) then
    raise exception 'office membership required';
  end if;

  update public.case_offers
  set status = 'declined', responded_at = now(), responded_by = auth.uid(),
      decline_reason = p_reason
  where id = p_offer_id;

  select * into v_case from public.cases where id = v_offer.case_id for update;
  select count(*) into v_pending
  from public.case_offers
  where case_id = v_case.id and status = 'pending';

  if v_pending = 0 and not exists (
    select 1 from public.case_assignments
    where case_id = v_case.id and ended_at is null
  ) then
    update public.cases
    set status = 'triaged',
        escalation_level = escalation_level + 1,
        current_offer_id = null,
        updated_at = now()
    where id = v_case.id;

    insert into public.case_events (case_id, event_type, actor_id, payload)
    values (v_case.id, 'no_unit_available', auth.uid(),
            jsonb_build_object('declined_offer_id', p_offer_id, 'reason', p_reason));

    perform private.notify_command(v_case.lgu_id, 'No unit available',
                                   'A case has no pending offers', v_case.id);
  else
    insert into public.case_events (case_id, event_type, actor_id, payload)
    values (v_case.id, 'offer_declined', auth.uid(),
            jsonb_build_object('offer_id', p_offer_id, 'reason', p_reason));
  end if;
end;
$$;

create or replace function public.assign_case(
  p_case_id bigint,
  p_office_id bigint,
  p_unit_id bigint default null,
  p_reason text default null
)
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
  v_assignment_id bigint;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_command_staff(p_case_id) then
    raise exception 'command staff required';
  end if;
  if v_case.status in ('resolved', 'closed', 'cancelled', 'failed') then
    raise exception 'case is not active';
  end if;
  if not exists (
    select 1 from public.offices o
    where o.id = p_office_id and o.lgu_id = v_case.lgu_id and o.status = 'active'
  ) then
    raise exception 'office does not belong to the case LGU';
  end if;
  if p_unit_id is not null and not exists (
    select 1 from public.units u
    where u.id = p_unit_id and u.lgu_id = v_case.lgu_id
      and u.office_id = p_office_id and u.active
  ) then
    raise exception 'unit does not belong to the office';
  end if;

  perform private.end_case_assignments(p_case_id, 'command override');

  update public.case_offers
  set status = 'cancelled', responded_at = now(), responded_by = auth.uid()
  where case_id = p_case_id and status = 'pending';

  insert into public.case_assignments (
    case_id, office_id, unit_id, primary_assignment, assigned_by, accepted_at
  ) values (
    p_case_id, p_office_id, p_unit_id, true, auth.uid(), now()
  ) returning id into v_assignment_id;

  if p_unit_id is not null then
    update public.units
    set current_case_id = p_case_id, status = 'assigned', updated_at = now()
    where id = p_unit_id;
  end if;

  update public.cases
  set status = 'assigned',
      current_offer_id = null,
      current_assignment_id = v_assignment_id,
      acknowledged_at = coalesce(acknowledged_at, now()),
      dispatched_at = coalesce(dispatched_at, now()),
      updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'assigned_override', auth.uid(),
          jsonb_build_object('office_id', p_office_id, 'unit_id', p_unit_id,
                             'reason', p_reason));

  insert into public.case_updates (case_id, author_type, kind, body, visibility)
  values (p_case_id, 'system', 'status', 'A response unit has been assigned', 'citizen');

  perform private.notify_case_owner(p_case_id, 'Help is on the way',
                                    'A response unit has been assigned to your case');

  return v_assignment_id;
end;
$$;

create or replace function public.transition_case(
  p_case_id bigint,
  p_status text,
  p_note text default null
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
  v_label text;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_office_member(p_case_id)
     and not private.is_case_responder(p_case_id)
     and not private.is_case_command_staff(p_case_id) then
    raise exception 'case participation required';
  end if;
  if not private.case_transition_allowed(v_case.status, p_status) then
    raise exception 'invalid transition % -> %', v_case.status, p_status;
  end if;

  update public.cases
  set status = p_status,
      arrived_at = case when p_status = 'on_scene'
                        then coalesce(arrived_at, now()) else arrived_at end,
      resolved_at = case when p_status = 'resolved'
                         then coalesce(resolved_at, now()) else resolved_at end,
      closed_at = case when p_status = 'closed'
                       then coalesce(closed_at, now()) else closed_at end,
      updated_at = now()
  where id = p_case_id;

  if p_status = 'en_route' then
    perform private.set_case_unit_status(p_case_id, 'en_route');
  elsif p_status = 'on_scene' then
    perform private.set_case_unit_status(p_case_id, 'on_scene');
  elsif p_status = 'transporting' then
    perform private.set_case_unit_status(p_case_id, 'transporting');
  elsif p_status in ('resolved', 'closed') then
    perform private.end_case_assignments(p_case_id, p_status);
    perform private.set_case_unit_status(p_case_id, 'available');
  end if;

  v_label := coalesce(p_note, case p_status
    when 'en_route' then 'Response unit is en route'
    when 'on_scene' then 'Response team is on scene'
    when 'transporting' then 'Transporting to the facility'
    when 'handed_over' then 'Handed over to the facility'
    when 'resolved' then 'Case resolved'
    when 'closed' then 'Case closed'
    else 'Case updated'
  end);

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'status_changed', auth.uid(),
          jsonb_build_object('from', v_case.status, 'to', p_status, 'note', p_note));

  insert into public.case_updates (case_id, author_type, kind, body, visibility)
  values (p_case_id, 'system', 'status', v_label, 'citizen');

  perform private.notify_case_owner(p_case_id, 'Case update', v_label);
end;
$$;

create or replace function public.cancel_case(
  p_case_id bigint,
  p_reason text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_owner(p_case_id)
     and not private.is_case_command_staff(p_case_id) then
    raise exception 'owner or command staff required';
  end if;
  if v_case.status in ('resolved', 'closed', 'cancelled') then
    raise exception 'case is already closed';
  end if;

  update public.case_offers
  set status = 'cancelled', responded_at = now(), responded_by = auth.uid()
  where case_id = p_case_id and status = 'pending';

  perform private.end_case_assignments(p_case_id, 'case cancelled');

  update public.cases
  set status = 'cancelled',
      cancelled_at = now(),
      cancel_reason = p_reason,
      close_reason = p_reason,
      updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'cancelled', auth.uid(), jsonb_build_object('reason', p_reason));

  insert into public.case_updates (case_id, author_type, kind, body, visibility)
  values (p_case_id, 'system', 'status', 'Case cancelled', 'citizen');

  perform private.notify_case_owner(p_case_id, 'Case cancelled', coalesce(p_reason, 'Case cancelled'));
  perform private.notify_office(v_case.primary_office_id, 'Case cancelled',
                                coalesce(p_reason, 'Case cancelled'), p_case_id);
end;
$$;

create or replace function public.escalate_case(
  p_case_id bigint,
  p_reason text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_participant(p_case_id) then
    raise exception 'case participation required';
  end if;
  if v_case.status in ('resolved', 'closed', 'cancelled') then
    raise exception 'case is already closed';
  end if;

  update public.cases
  set escalation_level = escalation_level + 1, updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'escalated', auth.uid(),
          jsonb_build_object('reason', p_reason, 'level', v_case.escalation_level + 1));

  perform private.notify_command(v_case.lgu_id, 'Case escalated',
                                 coalesce(p_reason, 'A case was escalated'), p_case_id);
end;
$$;

create or replace function public.expire_offers()
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case_ids bigint[];
  v_case_id bigint;
  v_count integer;
begin
  with expired as (
    update public.case_offers
    set status = 'expired', responded_at = now()
    where status = 'pending' and expires_at <= now()
    returning case_id
  )
  select array_agg(distinct case_id) into v_case_ids from expired;

  v_count := coalesce(array_length(v_case_ids, 1), 0);
  if v_count = 0 then
    return 0;
  end if;

  foreach v_case_id in array v_case_ids loop
    if not exists (
      select 1 from public.case_offers
      where case_id = v_case_id and status = 'pending'
    ) and not exists (
      select 1 from public.case_assignments
      where case_id = v_case_id and ended_at is null
    ) and exists (
      select 1 from public.cases
      where id = v_case_id and status = 'dispatching'
    ) then
      update public.cases
      set status = 'triaged',
          escalation_level = escalation_level + 1,
          current_offer_id = null,
          updated_at = now()
      where id = v_case_id;

      insert into public.case_events (case_id, event_type, actor_id, payload)
      values (v_case_id, 'offers_expired', auth.uid(),
              jsonb_build_object('reason', 'offer_ttl'));

      perform private.notify_command(
        (select lgu_id from public.cases where id = v_case_id),
        'Offers expired',
        'A case has no pending offers',
        v_case_id
      );
    end if;
  end loop;

  return v_count;
end;
$$;

create or replace function public.check_sla_breaches()
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  with breaches as (
    select c.id as case_id, 'sla_ack_breach'::text as event_type
    from public.cases c
    where c.acknowledged_at is null
      and c.ack_due_at is not null and c.ack_due_at <= now()
      and c.status not in ('resolved', 'closed', 'cancelled', 'failed')
      and not exists (
        select 1 from public.case_events e
        where e.case_id = c.id and e.event_type = 'sla_ack_breach'
      )
    union all
    select c.id, 'sla_dispatch_breach'
    from public.cases c
    where c.dispatched_at is null
      and c.dispatch_due_at is not null and c.dispatch_due_at <= now()
      and c.status not in ('resolved', 'closed', 'cancelled', 'failed')
      and not exists (
        select 1 from public.case_events e
        where e.case_id = c.id and e.event_type = 'sla_dispatch_breach'
      )
    union all
    select c.id, 'sla_resolve_breach'
    from public.cases c
    where c.resolved_at is null
      and c.resolve_due_at is not null and c.resolve_due_at <= now()
      and c.status not in ('resolved', 'closed', 'cancelled', 'failed')
      and not exists (
        select 1 from public.case_events e
        where e.case_id = c.id and e.event_type = 'sla_resolve_breach'
      )
  )
  insert into public.case_events (case_id, event_type, payload)
  select case_id, event_type, '{}'::jsonb from breaches;

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke execute on function public.triage_case(bigint, bigint, text) from public;
revoke execute on function public.offer_case(bigint, bigint, bigint, integer) from public;
revoke execute on function public.accept_offer(bigint) from public;
revoke execute on function public.decline_offer(bigint, text) from public;
revoke execute on function public.assign_case(bigint, bigint, bigint, text) from public;
revoke execute on function public.transition_case(bigint, text, text) from public;
revoke execute on function public.cancel_case(bigint, text) from public;
revoke execute on function public.escalate_case(bigint, text) from public;
revoke execute on function public.expire_offers() from public;
revoke execute on function public.check_sla_breaches() from public;

grant execute on function public.triage_case(bigint, bigint, text) to authenticated, service_role;
grant execute on function public.offer_case(bigint, bigint, bigint, integer) to authenticated, service_role;
grant execute on function public.accept_offer(bigint) to authenticated, service_role;
grant execute on function public.decline_offer(bigint, text) to authenticated, service_role;
grant execute on function public.assign_case(bigint, bigint, bigint, text) to authenticated, service_role;
grant execute on function public.transition_case(bigint, text, text) to authenticated, service_role;
grant execute on function public.cancel_case(bigint, text) to authenticated, service_role;
grant execute on function public.escalate_case(bigint, text) to authenticated, service_role;
grant execute on function public.expire_offers() to authenticated, service_role;
grant execute on function public.check_sla_breaches() to authenticated, service_role;
