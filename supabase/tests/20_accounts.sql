-- Accounts, roles, and helper functions.
do $$
declare
  v_admin uuid := '11111111-1111-4111-8111-111111111111';
  v_operator uuid := '22222222-2222-4222-8222-222222222222';
  v_facility uuid := '33333333-3333-4333-8333-333333333333';
begin
  insert into auth.users (id, email) values
    (v_admin, 'admin@emergenc.local'),
    (v_operator, 'operator@emergenc.local'),
    ('44444444-4444-4444-8444-444444444444', 'unassigned@emergenc.local'),
    ('55555555-5555-4555-8555-555555555555', 'admin2@emergenc.local');

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address)
  values
    (v_facility, 'Account Test Facility', 'hospital', 'city_government',
     'Test Address');

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'CHO Administrator', 'admin@emergenc.local', 'lgu_admin');

  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id)
  values
    (v_operator, 'Facility Operator', 'operator@emergenc.local',
     'facility_operator', v_facility);

  perform tests.assert_raises(
    $sql$
      insert into public.profiles (user_id, full_name, email, account_role)
      values ('44444444-4444-4444-8444-444444444444',
              'Unassigned', 'unassigned@emergenc.local', 'facility_operator')
    $sql$,
    'operator requires an assigned facility'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.profiles
        (user_id, full_name, email, account_role, assigned_facility_id)
      values ('55555555-5555-4555-8555-555555555555',
              'Admin With Facility', 'admin2@emergenc.local', 'lgu_admin',
              '33333333-3333-4333-8333-333333333333')
    $sql$,
    'admin must not be assigned to a facility'
  );

  perform tests.set_user(v_admin);
  perform tests.assert_true(private.is_admin(), 'active admin is detected');
  perform tests.assert_true(not private.is_operator(), 'admin is not an operator');

  perform tests.set_user(v_operator);
  perform tests.assert_true(private.is_operator(), 'active operator is detected');
  perform tests.assert_true(not private.is_admin(), 'operator is not an admin');
  perform tests.assert_eq(
    private.operator_facility_id(), v_facility,
    'operator facility id is returned'
  );

  update public.profiles
  set account_status = 'disabled'
  where user_id = v_admin;
  perform tests.set_user(v_admin);
  perform tests.assert_true(
    not private.is_admin(),
    'disabled admin is not treated as an admin'
  );
end $$;
