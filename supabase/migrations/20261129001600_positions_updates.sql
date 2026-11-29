-- Live unit positions, case updates, and medical access controls.
create or replace function public.update_unit_position(
  p_unit_id bigint,
  p_case_id bigint,
  p_latitude double precision,
  p_longitude double precision,
  p_heading double precision default null,
  p_speed_kph double precision default null,
  p_accuracy_m numeric default null
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_unit public.units%rowtype;
begin
  select * into v_unit from public.units where id = p_unit_id for update;
  if not found then raise exception 'unit not found'; end if;
  if not v_unit.active then raise exception 'unit is inactive'; end if;

  if not private.is_unit_crew(p_unit_id)
     and not private.is_case_command_staff(p_case_id)
     and not private.is_office_member(v_unit.office_id) then
    raise exception 'unit or case participation required';
  end if;

  if p_case_id is not null and not exists (
    select 1 from public.case_assignments a
    where a.unit_id = p_unit_id and a.case_id = p_case_id and a.ended_at is null
  ) and not private.is_case_command_staff(p_case_id) then
    raise exception 'unit is not assigned to the case';
  end if;

  insert into public.unit_positions (
    unit_id, case_id, latitude, longitude, heading, speed_kph, accuracy_m
  ) values (
    p_unit_id, p_case_id, p_latitude, p_longitude, p_heading, p_speed_kph, p_accuracy_m
  );

  insert into public.unit_current_position (
    unit_id, case_id, latitude, longitude, heading, speed_kph, accuracy_m, recorded_at
  ) values (
    p_unit_id, p_case_id, p_latitude, p_longitude, p_heading, p_speed_kph,
    p_accuracy_m, now()
  )
  on conflict (unit_id) do update
  set case_id = excluded.case_id,
      latitude = excluded.latitude,
      longitude = excluded.longitude,
      heading = excluded.heading,
      speed_kph = excluded.speed_kph,
      accuracy_m = excluded.accuracy_m,
      recorded_at = excluded.recorded_at,
      updated_at = now();

  update public.units
  set last_position_at = now(), updated_at = now()
  where id = p_unit_id;
end;
$$;

create or replace function public.add_case_update(
  p_case_id bigint,
  p_body text,
  p_kind text default 'note',
  p_visibility text default null
)
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_author_type text;
  v_visibility text;
  v_update_id bigint;
begin
  if not private.is_case_participant(p_case_id) then
    raise exception 'case participation required';
  end if;
  if p_body is null or length(trim(p_body)) = 0 then
    raise exception 'update body is required';
  end if;
  if p_kind not in ('status', 'note', 'eta', 'location', 'handoff') then
    raise exception 'invalid update kind';
  end if;

  if private.is_case_owner(p_case_id) then
    v_author_type := 'citizen';
    v_visibility := coalesce(p_visibility, 'citizen');
  elsif private.is_case_responder(p_case_id) then
    v_author_type := 'responder';
    v_visibility := coalesce(p_visibility, 'citizen');
  else
    v_author_type := 'staff';
    v_visibility := coalesce(p_visibility, 'staff');
  end if;

  insert into public.case_updates (
    case_id, author_type, author_id, kind, body, visibility
  ) values (
    p_case_id, v_author_type, auth.uid(), p_kind, trim(p_body), v_visibility
  ) returning id into v_update_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'update_added', auth.uid(),
          jsonb_build_object('update_id', v_update_id, 'kind', p_kind));

  return v_update_id;
end;
$$;

create or replace function public.grant_medical_access(
  p_case_id bigint,
  p_reason text
)
returns timestamptz
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
  v_expires_at timestamptz := now() + interval '15 minutes';
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then raise exception 'case not found'; end if;
  if not private.is_case_command_staff(p_case_id) then
    raise exception 'command staff required';
  end if;
  if p_reason is null or length(trim(p_reason)) = 0 then
    raise exception 'reason is required';
  end if;

  insert into public.medical_access_grants (case_id, actor_id, reason, expires_at)
  values (p_case_id, auth.uid(), trim(p_reason), v_expires_at);

  insert into public.data_access_log (
    lgu_id, actor_id, subject_user_id, entity_type, entity_id, reason
  ) values (
    v_case.lgu_id, auth.uid(), v_case.citizen_id,
    'case_medical_snapshot', p_case_id, trim(p_reason)
  );

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'medical_access_granted', auth.uid(),
          jsonb_build_object('reason', trim(p_reason), 'expires_at', v_expires_at));

  return v_expires_at;
end;
$$;

create or replace function public.revoke_medical_consent(p_case_id bigint)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  if not private.is_case_owner(p_case_id)
     and not private.is_case_command_staff(p_case_id) then
    raise exception 'owner or command staff required';
  end if;

  update public.case_medical_snapshots
  set revoked_at = coalesce(revoked_at, now())
  where case_id = p_case_id and revoked_at is null;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (p_case_id, 'medical_consent_revoked', auth.uid(), '{}'::jsonb);
end;
$$;

revoke execute on function public.update_unit_position(
  bigint, bigint, double precision, double precision, double precision,
  double precision, numeric
) from public;
revoke execute on function public.add_case_update(bigint, text, text, text) from public;
revoke execute on function public.grant_medical_access(bigint, text) from public;
revoke execute on function public.revoke_medical_consent(bigint) from public;

grant execute on function public.update_unit_position(
  bigint, bigint, double precision, double precision, double precision,
  double precision, numeric
) to authenticated, service_role;
grant execute on function public.add_case_update(bigint, text, text, text) to authenticated, service_role;
grant execute on function public.grant_medical_access(bigint, text) to authenticated, service_role;
grant execute on function public.revoke_medical_consent(bigint) to authenticated, service_role;
