begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000101'),
  ('00000000-0000-0000-0000-000000000102'),
  ('00000000-0000-0000-0000-000000000103'),
  ('00000000-0000-0000-0000-000000000104'),
  ('00000000-0000-0000-0000-000000000105'),
  ('00000000-0000-0000-0000-000000000106'),
  ('00000000-0000-0000-0000-000000000107');

insert into public.lgus (slug, name) values
  ('cabadbaran', 'Cabadbaran City'),
  ('butuan', 'Butuan City');

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center', 'A Command'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'A CHO'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cswdo', 'A CSWDO'),
  ((select id from public.lgus where slug = 'butuan'), 'lgu', 'command_center', 'B Command');

insert into public.staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000103',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'A Command'),
   'command_dispatcher'),
  ('00000000-0000-0000-0000-000000000104',
   (select id from public.lgus where slug = 'butuan'),
   (select id from public.offices where name = 'B Command'),
   'command_dispatcher'),
  ('00000000-0000-0000-0000-000000000105',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'A CHO'),
   'office_staff'),
  ('00000000-0000-0000-0000-000000000106',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'A CSWDO'),
   'office_staff');

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, status, latitude, longitude,
  primary_office_id, anonymity
) values
  ((select id from public.lgus where slug = 'cabadbaran'),
   '00000000-0000-0000-0000-000000000101',
   'citizen', 'medical_transport', 'assigned', 9.1224, 125.5347,
   (select id from public.offices where name = 'A CHO'), false),
  ((select id from public.lgus where slug = 'butuan'),
   '00000000-0000-0000-0000-000000000102',
   'citizen', 'medical_transport', 'assigned', 8.9475, 125.5406,
   (select id from public.offices where name = 'B Command'), false);

insert into public.units (lgu_id, office_id, call_sign, kind) values
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'A CHO'), 'A-AMB', 'ambulance'),
  ((select id from public.lgus where slug = 'butuan'),
   (select id from public.offices where name = 'B Command'), 'B-AMB', 'ambulance');

insert into public.case_assignments (case_id, office_id, unit_id, primary_assignment)
values (
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
  (select id from public.offices where name = 'A CHO'),
  (select id from public.units where call_sign = 'A-AMB'),
  true
);

insert into public.case_assignments (case_id, office_id, unit_id, primary_assignment)
values (
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000102'),
  (select id from public.offices where name = 'B Command'),
  (select id from public.units where call_sign = 'B-AMB'),
  true
);

insert into public.unit_crew (unit_id, user_id, role)
values (
  (select id from public.units where call_sign = 'A-AMB'),
  '00000000-0000-0000-0000-000000000107',
  'medic'
);

insert into public.case_updates (case_id, author_type, kind, body, visibility)
values
  ((select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
   'system', 'status', 'Ambulance assigned', 'citizen'),
  ((select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
   'staff', 'note', 'Internal dispatch note', 'staff');

insert into public.unit_positions (unit_id, case_id, latitude, longitude)
values (
  (select id from public.units where call_sign = 'A-AMB'),
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
  9.1224,
  125.5347
);

insert into public.unit_current_position (unit_id, case_id, latitude, longitude)
values (
  (select id from public.units where call_sign = 'A-AMB'),
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
  9.1224,
  125.5347
);

insert into public.unit_current_position (unit_id, case_id, latitude, longitude)
values (
  (select id from public.units where call_sign = 'B-AMB'),
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000102'),
  8.9475,
  125.5406
);

insert into public.case_medical_snapshots (
  case_id, citizen_id, blood_type, allergies, consented_at
) values (
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
  '00000000-0000-0000-0000-000000000101',
  'O+',
  array['Penicillin'],
  now()
);

insert into public.data_access_log (
  lgu_id, actor_id, subject_user_id, entity_type, entity_id, reason
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000103',
  '00000000-0000-0000-0000-000000000101',
  'case_medical_snapshot',
  (select id from public.case_medical_snapshots limit 1),
  'Command review'
);

select tests.assert_true(
  not has_table_privilege('authenticated', 'public.cases', 'update'),
  'clients cannot update cases directly'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000101');
select tests.assert_eq((select count(*) from public.cases), 1::bigint, 'citizen A sees own case');
select tests.assert_eq(
  (select count(*) from public.case_updates),
  1::bigint,
  'citizen sees only citizen-visible updates'
);
select tests.assert_eq(
  (select count(*) from public.unit_current_position),
  1::bigint,
  'citizen sees own active unit position'
);
select tests.assert_eq(
  (select count(*) from public.unit_positions),
  0::bigint,
  'citizen cannot see position history'
);
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'owner sees own medical snapshot'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000102');
select tests.assert_eq((select count(*) from public.cases), 1::bigint, 'citizen B sees own case only');
select tests.assert_eq(
  (select count(*) from public.cases
   where citizen_id = '00000000-0000-0000-0000-000000000101'),
  0::bigint,
  'citizen B cannot see citizen A case'
);
select tests.assert_eq(
  (select count(*) from public.unit_current_position),
  1::bigint,
  'citizen B sees own unit position only'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000103');
select tests.assert_eq((select count(*) from public.cases), 1::bigint, 'command A sees LGU A case');
select tests.assert_eq(
  (select count(*) from public.cases where lgu_id = (select id from public.lgus where slug = 'butuan')),
  0::bigint,
  'command A cannot see LGU B case'
);
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  0::bigint,
  'command cannot read snapshot without a grant'
);
select tests.assert_eq(
  (select count(*) from public.data_access_log),
  1::bigint,
  'command sees the access log for its LGU'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000104');
select tests.assert_eq(
  (select count(*) from public.cases
   where lgu_id = (select id from public.lgus where slug = 'cabadbaran')),
  0::bigint,
  'command B cannot see LGU A case'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000105');
select tests.assert_eq((select count(*) from public.cases), 1::bigint, 'primary office sees its case');
select tests.assert_eq(
  (select count(*) from public.unit_positions),
  1::bigint,
  'office staff sees position history'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000106');
select tests.assert_eq(
  (select count(*) from public.cases),
  0::bigint,
  'unrelated office sees no case'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000107');
select tests.assert_eq((select count(*) from public.cases), 1::bigint, 'crew responder sees assigned case');
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'assigned responder sees medical snapshot'
);
reset role;

insert into public.medical_access_grants (case_id, actor_id, reason)
values (
  (select id from public.cases where citizen_id = '00000000-0000-0000-0000-000000000101'),
  '00000000-0000-0000-0000-000000000103',
  'Command needs allergy list'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000103');
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'command sees snapshot with an active break-glass grant'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000101');
select tests.assert_eq(
  (select count(*) from public.sla_policies),
  0::bigint,
  'citizen has no SLA policy access'
);
reset role;

rollback;
