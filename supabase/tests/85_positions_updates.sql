begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000131'),
  ('00000000-0000-0000-0000-000000000132'),
  ('00000000-0000-0000-0000-000000000133'),
  ('00000000-0000-0000-0000-000000000134'),
  ('00000000-0000-0000-0000-000000000135');

update auth.users set phone = '+63 917 000 0131'
where id = '00000000-0000-0000-0000-000000000131';

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center', 'Command'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'CHO');

insert into public.staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000132',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Command'),
   'command_dispatcher'),
  ('00000000-0000-0000-0000-000000000133',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'CHO'),
   'office_staff');

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, status, latitude, longitude,
  primary_office_id
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000131',
  'citizen', 'medical_transport', 'assigned', 9.1224, 125.5347,
  (select id from public.offices where name = 'CHO')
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

update public.units
set current_case_id = (select id from public.cases limit 1), status = 'assigned'
where call_sign = 'AMB-01';

insert into public.unit_crew (unit_id, user_id, role)
values (
  (select id from public.units where call_sign = 'AMB-01'),
  '00000000-0000-0000-0000-000000000134',
  'medic'
);

insert into public.case_medical_snapshots (
  case_id, citizen_id, blood_type, allergies, consented_at
) values (
  (select id from public.cases limit 1),
  '00000000-0000-0000-0000-000000000131',
  'O+', array['Penicillin'], now()
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000134');
select public.update_unit_position(
  (select id from public.units where call_sign = 'AMB-01'),
  (select id from public.cases limit 1),
  9.1230,
  125.5350,
  90,
  32,
  8
);
reset role;

select tests.assert_eq(
  (select count(*) from public.unit_positions),
  1::bigint,
  'position history written'
);
select tests.assert_eq(
  (select count(*) from public.unit_current_position),
  1::bigint,
  'current position upserted'
);
select tests.assert_true(
  (select last_position_at is not null from public.units where call_sign = 'AMB-01'),
  'unit last position timestamp set'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000135');
do $$
begin
  begin
    perform public.update_unit_position(
      (select id from public.units where call_sign = 'AMB-01'),
      (select id from public.cases limit 1),
      9.1231,
      125.5351,
      null,
      null,
      null
    );
    raise exception 'ASSERT FAILED: outsider wrote a unit position';
  exception when raise_exception then null;
  end;
end $$;
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000131');
select public.add_case_update(
  (select id from public.cases limit 1),
  'I am at the barangay hall.'
);
reset role;

select tests.assert_true(
  (select author_type = 'citizen' and visibility = 'citizen'
   from public.case_updates order by id desc limit 1),
  'citizen update is visible to the citizen'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000132');
select public.grant_medical_access(
  (select id from public.cases limit 1),
  'Command review of allergies'
);
reset role;

select tests.assert_eq(
  (select count(*) from public.medical_access_grants),
  1::bigint,
  'break-glass grant written'
);
select tests.assert_eq(
  (select count(*) from public.data_access_log),
  1::bigint,
  'break-glass access logged'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000132');
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'command reads snapshot with grant'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000131');
select public.revoke_medical_consent((select id from public.cases limit 1));
reset role;

select tests.assert_true(
  (select revoked_at is not null from public.case_medical_snapshots limit 1),
  'consent revoked'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000134');
select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  0::bigint,
  'revoked snapshot is hidden from responder'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000131');
do $$
begin
  begin
    perform public.add_case_update(
      (select id from public.cases limit 1),
      '   '
    );
    raise exception 'ASSERT FAILED: blank update accepted';
  exception when raise_exception then null;
  end;
end $$;
reset role;

rollback;
