-- Case creation, tenant resolution, SLA defaults, and guest-case claiming.
create or replace function private.default_lgu_id()
returns bigint
language sql stable security definer
set search_path = ''
as $$
  select coalesce(
    (select id from public.lgus where slug = 'cabadbaran' and status = 'active' limit 1),
    (select id from public.lgus where status = 'active' order by id limit 1)
  );
$$;

create or replace function private.resolve_case_tenant(
  p_barangay_id bigint,
  p_latitude double precision,
  p_longitude double precision
)
returns table (barangay_id bigint, lgu_id bigint, matched boolean)
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_barangay public.barangays%rowtype;
  v_home_lgu bigint;
  v_default bigint;
begin
  if p_barangay_id is not null then
    select * into v_barangay from public.barangays where id = p_barangay_id;
    if found then
      return query select v_barangay.id, v_barangay.lgu_id, true;
      return;
    end if;
  end if;

  if p_latitude is not null and p_longitude is not null then
    for v_barangay in
      select * from public.barangays where boundary_geojson is not null
    loop
      if private.geo_point_in_geojson(
        p_latitude, p_longitude, v_barangay.boundary_geojson
      ) then
        return query select v_barangay.id, v_barangay.lgu_id, true;
        return;
      end if;
    end loop;
  end if;

  select cp.home_lgu_id into v_home_lgu
  from public.citizen_profiles cp
  where cp.user_id = auth.uid();

  if v_home_lgu is not null then
    return query select null::bigint, v_home_lgu, false;
    return;
  end if;

  v_default := private.default_lgu_id();
  if v_default is null then
    raise exception 'no active LGU is configured';
  end if;

  return query select null::bigint, v_default, false;
end;
$$;

create or replace function private.pick_primary_office(
  p_lgu_id bigint,
  p_service_type text
)
returns bigint
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_office_id bigint;
begin
  select o.id into v_office_id
  from public.offices o
  join public.office_services os
    on os.office_id = o.id and os.service_type = p_service_type
  where o.lgu_id = p_lgu_id and o.status = 'active'
  order by case
    when p_service_type = 'medical_transport' and o.kind = 'cho_ems' then 0
    when p_service_type = 'fire_suppression' and o.kind = 'bfp' then 0
    when p_service_type = 'police' and o.kind = 'pnp' then 0
    when p_service_type = 'welfare' and o.kind = 'cswdo' then 0
    when o.kind = 'command_center' then 1
    else 2
  end, o.id
  limit 1;

  if v_office_id is null then
    select o.id into v_office_id
    from public.offices o
    where o.lgu_id = p_lgu_id and o.kind = 'command_center' and o.status = 'active'
    limit 1;
  end if;

  if v_office_id is null then
    raise exception 'no active office can handle service type %', p_service_type;
  end if;

  return v_office_id;
end;
$$;

create or replace function private.case_sla_seconds(
  p_lgu_id bigint,
  p_office_id bigint,
  p_service_type text,
  p_severity text
)
returns table (ack_seconds integer, dispatch_seconds integer, resolve_seconds integer)
language sql stable security definer
set search_path = ''
as $$
  select
    coalesce((
      select s.ack_seconds from public.sla_policies s
      where s.lgu_id = p_lgu_id and s.service_type = p_service_type
        and s.severity = p_severity
        and (s.office_id is null or s.office_id = p_office_id)
      order by s.office_id nulls last limit 1
    ), 120),
    coalesce((
      select s.dispatch_seconds from public.sla_policies s
      where s.lgu_id = p_lgu_id and s.service_type = p_service_type
        and s.severity = p_severity
        and (s.office_id is null or s.office_id = p_office_id)
      order by s.office_id nulls last limit 1
    ), 300),
    coalesce((
      select s.resolve_seconds from public.sla_policies s
      where s.lgu_id = p_lgu_id and s.service_type = p_service_type
        and s.severity = p_severity
        and (s.office_id is null or s.office_id = p_office_id)
      order by s.office_id nulls last limit 1
    ), 3600);
$$;

create or replace function public.create_case(
  p_service_type text,
  p_incident_type text default null,
  p_severity text default 'unknown',
  p_description text default null,
  p_landmark text default null,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_location_accuracy_m numeric default null,
  p_barangay_id bigint default null,
  p_anonymity boolean default false,
  p_reporter_name text default null,
  p_reporter_phone text default null,
  p_requested_helpers text[] default '{}'::text[],
  p_medical_consent boolean default false,
  p_origin text default null
)
returns table (id bigint, public_code text, lgu_id bigint, status text)
language plpgsql security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_anonymous boolean := private.is_anonymous();
  v_origin text;
  v_lgu_id bigint;
  v_barangay_id bigint;
  v_matched boolean;
  v_office_id bigint;
  v_ack integer;
  v_dispatch integer;
  v_resolve integer;
  v_case_id bigint;
  v_code text;
begin
  if v_uid is null then
    raise exception 'authentication required';
  end if;

  if p_service_type not in ('medical_transport', 'fire_suppression', 'rescue',
                            'police', 'welfare', 'other') then
    raise exception 'invalid service type';
  end if;

  if p_severity not in ('critical', 'major', 'minor', 'unknown') then
    raise exception 'invalid severity';
  end if;

  if v_anonymous then
    v_origin := 'guest';
  elsif p_origin = 'operator' and exists (
    select 1 from public.staff_memberships sm
    where sm.user_id = v_uid and sm.status = 'active'
  ) then
    v_origin := 'operator';
  else
    v_origin := 'citizen';
  end if;

  select r.lgu_id, r.barangay_id, r.matched
    into v_lgu_id, v_barangay_id, v_matched
  from private.resolve_case_tenant(p_barangay_id, p_latitude, p_longitude) r;

  v_office_id := private.pick_primary_office(v_lgu_id, p_service_type);

  select s.ack_seconds, s.dispatch_seconds, s.resolve_seconds
    into v_ack, v_dispatch, v_resolve
  from private.case_sla_seconds(v_lgu_id, v_office_id, p_service_type, p_severity) s;

  insert into public.cases (
    lgu_id, citizen_id, origin, service_type, incident_type, severity,
    anonymity, reporter_name, reporter_phone, barangay_id,
    latitude, longitude, location_accuracy_m, service_area_mismatch,
    landmark, description, requested_helpers, primary_office_id,
    ack_due_at, dispatch_due_at, resolve_due_at
  ) values (
    v_lgu_id,
    case when v_origin in ('citizen', 'guest') then v_uid else null end,
    v_origin, p_service_type, p_incident_type, p_severity,
    p_anonymity, p_reporter_name, p_reporter_phone, v_barangay_id,
    p_latitude, p_longitude, p_location_accuracy_m, not v_matched,
    p_landmark, p_description, coalesce(p_requested_helpers, '{}'::text[]),
    v_office_id,
    now() + make_interval(secs => v_ack),
    now() + make_interval(secs => v_dispatch),
    now() + make_interval(secs => v_resolve)
  )
  returning cases.id, cases.public_code into v_case_id, v_code;

  insert into public.case_events (case_id, event_type, actor_id, actor_role, payload)
  values (
    v_case_id, 'created', v_uid, v_origin,
    jsonb_build_object(
      'service_type', p_service_type,
      'severity', p_severity,
      'matched_barangay', v_matched
    )
  );

  insert into public.case_updates (case_id, author_type, kind, body, visibility)
  values (v_case_id, 'system', 'status', 'Request received', 'citizen');

  if p_medical_consent and v_origin in ('citizen', 'guest') then
    insert into public.case_medical_snapshots (
      case_id, citizen_id, blood_type, allergies, conditions, medications,
      emergency_contact_name, emergency_contact_phone, consented_at, expires_at
    )
    select
      v_case_id, v_uid, mp.blood_type, mp.allergies, mp.conditions, mp.medications,
      coalesce(mp.emergency_contact_name, ec.name),
      coalesce(mp.emergency_contact_phone, ec.phone),
      now(), now() + interval '30 days'
    from public.medical_profiles mp
    left join public.emergency_contacts ec
      on ec.user_id = mp.user_id and ec.is_primary
    where mp.user_id = v_uid
    on conflict (case_id) do nothing;
  end if;

  insert into public.notifications (
    user_id, kind, title, body, entity_type, entity_id
  )
  select distinct sm.user_id, 'case', 'New case',
         coalesce(p_landmark, 'A new request needs dispatch'),
         'case', v_case_id
  from public.staff_memberships sm
  where sm.lgu_id = v_lgu_id
    and sm.status = 'active'
    and (sm.role in ('command_dispatcher', 'lgu_admin') or sm.office_id = v_office_id);

  insert into public.notification_outbox (
    channel, recipient, template, payload
  )
  select distinct 'push', sm.user_id::text, 'case_created',
         jsonb_build_object('case_id', v_case_id, 'service_type', p_service_type)
  from public.staff_memberships sm
  where sm.lgu_id = v_lgu_id
    and sm.status = 'active'
    and (sm.role in ('command_dispatcher', 'lgu_admin') or sm.office_id = v_office_id);

  return query select v_case_id, v_code, v_lgu_id, 'submitted'::text;
end;
$$;

create or replace function public.claim_guest_cases()
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_phone text;
  v_count integer := 0;
begin
  if v_uid is null or private.is_anonymous() then
    raise exception 'a verified account is required';
  end if;

  select u.phone into v_phone from auth.users u where u.id = v_uid;
  if v_phone is null or length(trim(v_phone)) = 0 then
    return 0;
  end if;

  with moved as (
    update public.cases
    set citizen_id = v_uid,
        updated_at = now()
    where origin = 'guest'
      and reporter_phone = v_phone
      and submitted_at > now() - interval '30 days'
      and citizen_id is distinct from v_uid
    returning id
  )
  insert into public.case_events (case_id, event_type, actor_id, payload)
  select id, 'guest_claimed', v_uid, jsonb_build_object('phone', v_phone)
  from moved;

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke execute on function public.create_case(
  text, text, text, text, text, double precision, double precision, numeric,
  bigint, boolean, text, text, text[], boolean, text
) from public;
grant execute on function public.create_case(
  text, text, text, text, text, double precision, double precision, numeric,
  bigint, boolean, text, text, text[], boolean, text
) to anon, authenticated, service_role;

revoke execute on function public.claim_guest_cases() from public;
grant execute on function public.claim_guest_cases() to authenticated, service_role;
