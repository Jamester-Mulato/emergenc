begin;

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000111', '+63 917 000 0111'),
  ('00000000-0000-0000-0000-000000000112', '+63 917 000 0112'),
  ('00000000-0000-0000-0000-000000000113', null),
  ('00000000-0000-0000-0000-000000000114', '+63 917 000 0112');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.barangays (lgu_id, code, name, boundary_geojson)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'POB-01',
  'Poblacion 1',
  '{"type":"Polygon","coordinates":[[[125.515,9.105],[125.535,9.105],[125.535,9.130],[125.515,9.130],[125.515,9.105]]]}'::jsonb
);

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center', 'Cabadbaran Command'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'Cabadbaran CHO');

insert into public.office_services (office_id, service_type) values
  ((select id from public.offices where name = 'Cabadbaran Command'), 'medical_transport'),
  ((select id from public.offices where name = 'Cabadbaran CHO'), 'medical_transport');

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000113',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Cabadbaran Command'),
  'command_dispatcher'
);

insert into public.citizen_profiles (user_id, home_lgu_id, display_name)
values (
  '00000000-0000-0000-0000-000000000111',
  (select id from public.lgus where slug = 'cabadbaran'),
  'Citizen 111'
)
on conflict (user_id) do update
set home_lgu_id = excluded.home_lgu_id, display_name = excluded.display_name;

insert into public.medical_profiles (user_id, blood_type, allergies, conditions)
values (
  '00000000-0000-0000-0000-000000000111',
  'O+',
  array['Penicillin'],
  array['Asthma']
);

insert into public.sla_policies (
  lgu_id, office_id, service_type, severity, ack_seconds, dispatch_seconds, resolve_seconds
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  null, 'medical_transport', 'major', 60, 180, 1800
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000111');
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'major',
  p_description => 'Chest pain',
  p_landmark => 'Near the plaza',
  p_latitude => 9.1224,
  p_longitude => 125.5347,
  p_medical_consent => true
);
reset role;

select tests.assert_eq(
  (select count(*) from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  1::bigint,
  'citizen case created'
);
select tests.assert_true(
  (select public_code like 'EMC-%'
   from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  'case code generated'
);
select tests.assert_eq(
  (select lgu_id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  (select id from public.lgus where slug = 'cabadbaran'),
  'case resolved to the containing LGU'
);
select tests.assert_eq(
  (select barangay_id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  (select id from public.barangays where code = 'POB-01'),
  'case resolved to the containing barangay'
);
select tests.assert_true(
  not (select service_area_mismatch
       from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  'inside-boundary case is not a mismatch'
);
select tests.assert_true(
  (select ack_due_at is not null and dispatch_due_at is not null
   from public.cases where citizen_id = '00000000-0000-0000-0000-000000000111'),
  'SLA deadlines set'
);
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'consented medical snapshot created'
);
select tests.assert_eq(
  (select count(*) from public.case_updates),
  1::bigint,
  'initial citizen update created'
);
select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000113'),
  1::bigint,
  'command dispatcher notified'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000112', true);
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'major',
  p_latitude => 9.1224,
  p_longitude => 125.5347,
  p_reporter_phone => '+63 917 000 0112'
);
select tests.assert_eq(
  (select count(*) from public.cases),
  1::bigint,
  'guest sees own created case'
);
select tests.assert_eq(
  (select origin from public.cases),
  'guest',
  'anonymous case origin is guest'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000111');
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'minor',
  p_latitude => 10.0,
  p_longitude => 10.0
);
reset role;

select tests.assert_true(
  (select service_area_mismatch
   from public.cases
   where citizen_id = '00000000-0000-0000-0000-000000000111'
     and severity = 'minor'),
  'outside-boundary case is flagged'
);
select tests.assert_eq(
  (select lgu_id
   from public.cases
   where citizen_id = '00000000-0000-0000-0000-000000000111'
     and severity = 'minor'),
  (select id from public.lgus where slug = 'cabadbaran'),
  'outside-boundary case falls back to home LGU'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000113');
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'major',
  p_origin => 'operator',
  p_latitude => 9.1224,
  p_longitude => 125.5347
);
reset role;

select tests.assert_true(
  (select citizen_id is null
   from public.cases
   where origin = 'operator'),
  'operator case has no citizen owner'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000114');
select public.claim_guest_cases();
reset role;

select tests.assert_eq(
  (select count(*) from public.cases
   where citizen_id = '00000000-0000-0000-0000-000000000114'),
  1::bigint,
  'guest case claimed by matching verified phone'
);

select tests.assert_true(
  exists (
    select 1 from public.case_events
    where event_type = 'guest_claimed'
  ),
  'guest claim wrote an event'
);

rollback;
