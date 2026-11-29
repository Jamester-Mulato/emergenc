begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000141'),
  ('00000000-0000-0000-0000-000000000142'),
  ('00000000-0000-0000-0000-000000000143'),
  ('00000000-0000-0000-0000-000000000144');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center', 'Command'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'CHO');

insert into public.staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000142',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Command'),
   'command_dispatcher'),
  ('00000000-0000-0000-0000-000000000143',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'CHO'),
   'office_staff');

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, status, severity,
  latitude, longitude, primary_office_id, anonymity, reporter_name,
  ack_due_at, dispatched_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000141',
  'citizen', 'medical_transport', 'assigned', 'major',
  9.1224, 125.5347,
  (select id from public.offices where name = 'CHO'),
  true, 'Secret Reporter',
  now() - interval '2 minutes', now() - interval '1 minute'
);

insert into public.units (lgu_id, office_id, call_sign, kind)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'CHO'),
  'AMB-01', 'ambulance'
);

insert into public.case_assignments (case_id, office_id, unit_id, primary_assignment)
values (
  (select id from public.cases limit 1),
  (select id from public.offices where name = 'CHO'),
  (select id from public.units where call_sign = 'AMB-01'),
  true
);

update public.cases
set current_assignment_id = (select id from public.case_assignments limit 1)
where id = (select id from public.cases limit 1);

insert into public.unit_crew (unit_id, user_id, role)
values (
  (select id from public.units where call_sign = 'AMB-01'),
  '00000000-0000-0000-0000-000000000144',
  'medic'
);

insert into public.case_updates (case_id, author_type, kind, body, visibility)
values
  ((select id from public.cases limit 1), 'system', 'status', 'Request received', 'citizen'),
  ((select id from public.cases limit 1), 'system', 'status', 'Ambulance assigned', 'citizen'),
  ((select id from public.cases limit 1), 'staff', 'note', 'Internal note', 'staff');

insert into public.case_medical_snapshots (
  case_id, citizen_id, blood_type, consented_at
) values (
  (select id from public.cases limit 1),
  '00000000-0000-0000-0000-000000000141',
  'O+', now()
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000141');
select tests.assert_eq(
  (select count(*) from public.public_case_thread),
  1::bigint,
  'citizen sees own case thread'
);
select tests.assert_eq(
  (select reporter_display from public.public_case_thread),
  'Anonymous',
  'anonymous reporter is masked'
);
select tests.assert_eq(
  (select update_count from public.public_case_thread),
  2::bigint,
  'staff-only update excluded from thread'
);
select tests.assert_true(
  (select medical_shared from public.public_case_thread),
  'thread shows that medical data is shared'
);
select tests.assert_eq(
  (select count(*) from public.lgu_case_queue),
  0::bigint,
  'citizen cannot see the LGU queue'
);
select tests.assert_eq(
  (select count(*) from public.responder_case),
  0::bigint,
  'citizen cannot see the responder case view'
);
select tests.assert_eq(
  (select count(*) from public.case_map),
  0::bigint,
  'citizen cannot see the staff case map'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000142');
select tests.assert_eq(
  (select count(*) from public.lgu_case_queue),
  1::bigint,
  'command sees the LGU queue'
);
select tests.assert_true(
  (select ack_overdue from public.lgu_case_queue),
  'queue flags a missed acknowledgement'
);
select tests.assert_eq(
  (select count(*) from public.case_map),
  1::bigint,
  'command sees the case map'
);
select tests.assert_eq(
  (select count(*) from public.responder_case),
  1::bigint,
  'command can inspect the responder view'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000143');
select tests.assert_eq(
  (select count(*) from public.lgu_case_queue),
  1::bigint,
  'primary office sees the queue'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000144');
select tests.assert_eq(
  (select count(*) from public.responder_case),
  1::bigint,
  'crew responder sees the responder case'
);
select tests.assert_eq(
  (select count(*) from public.public_case_thread),
  1::bigint,
  'crew responder sees the case thread'
);
reset role;

select tests.assert_true(
  not has_table_privilege('anon', 'public.lgu_case_queue', 'select'),
  'anonymous has no queue privilege'
);

rollback;
