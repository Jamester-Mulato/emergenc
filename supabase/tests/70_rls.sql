-- Public views and role policies.
do $$
declare
  v_admin uuid := 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  v_operator uuid := 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  v_assigned uuid := 'cccccccc-cccc-4ccc-8ccc-cccccccccccc';
  v_other uuid := 'dddddddd-dddd-4ddd-8ddd-dddddddddddd';
  v_program_visible uuid;
  v_program_expired uuid;
  v_program_draft uuid;
  v_count integer;
  v_status text;
begin
  insert into auth.users (id, email) values
    (v_admin, 'rls-admin@emergenc.local'),
    (v_operator, 'rls-operator@emergenc.local');

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'RLS Admin', 'rls-admin@emergenc.local', 'lgu_admin');

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude, verification_status, verified_by, verified_at,
     publication_status, published_by, published_at, published_version,
     published_snapshot)
  values
    (v_assigned, 'Published Test Hospital', 'hospital', 'city_government',
     'Published Address', 9.11, 125.51, 'verified', v_admin, now(), 'published',
     v_admin, now(), 1, jsonb_build_object(
       'official_name', 'Published Test Hospital',
       'facility_type', 'hospital',
       'ownership', 'city_government',
       'address', 'Published Address',
       'latitude', 9.11,
       'longitude', 125.51,
       'available_services', '[]'::jsonb
     ));

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address)
  values
    (v_other, 'Draft Test Hospital', 'hospital', 'private', 'Draft Address');

  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id)
  values
    (v_operator, 'RLS Operator', 'rls-operator@emergenc.local',
     'facility_operator', v_assigned);

  insert into public.assistance
    (program_name, issuing_agency, assistance_category, description,
     eligible_beneficiaries, application_procedure, geographic_coverage,
     official_contact, verification_status, verified_by, verified_at,
     publication_status, published_by, published_at, published_version,
     published_snapshot)
  values
    ('Visible Assistance', 'DSWD', 'financial_assistance', 'Visible.',
     'Residents.', 'Visit the office.', 'Cabadbaran City', 'Not published',
     'verified', v_admin, now(), 'published', v_admin, now(), 1,
     jsonb_build_object(
       'program_name', 'Visible Assistance',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Visible.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit the office.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'required_documents', '[]'::jsonb
     ))
  returning assistance_id into v_program_visible;

  insert into public.assistance
    (program_name, issuing_agency, assistance_category, description,
     eligible_beneficiaries, application_procedure, geographic_coverage,
     official_contact, application_deadline, verification_status,
     verified_by, verified_at, publication_status, published_by, published_at,
     published_version, published_snapshot)
  values
    ('Expired Assistance', 'DSWD', 'financial_assistance', 'Expired.',
     'Residents.', 'Visit the office.', 'Cabadbaran City', 'Not published',
     current_date - 1, 'verified', v_admin, now(), 'published', v_admin, now(),
     1, jsonb_build_object(
       'program_name', 'Expired Assistance',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Expired.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit the office.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'application_deadline', (current_date - 1)::text,
       'required_documents', '[]'::jsonb
     ))
  returning assistance_id into v_program_expired;

  insert into public.assistance
    (program_name, assistance_category)
  values ('Draft Assistance', 'medical_assistance')
  returning assistance_id into v_program_draft;

  select count(*) into v_count from public.public_facilities;
  perform tests.assert_eq(
    v_count, 1, 'public facilities view exposes only verified published rows'
  );

  select count(*) into v_count from public.public_assistance;
  perform tests.assert_eq(
    v_count, 1, 'public assistance view hides drafts and past deadlines'
  );

  perform tests.assert_true(
    not has_table_privilege('anon', 'public.facilities', 'SELECT'),
    'anon cannot read the facilities base table'
  );
  perform tests.assert_true(
    has_table_privilege('anon', 'public.public_facilities', 'SELECT'),
    'anon can read the public facilities view'
  );
  perform tests.assert_true(
    not has_table_privilege('anon', 'public.assistance', 'SELECT'),
    'anon cannot read the assistance base table'
  );
  perform tests.assert_true(
    not has_table_privilege('authenticated', 'public.facilities', 'DELETE'),
    'clients cannot delete facilities'
  );

  perform tests.set_user(v_operator);
  set local role authenticated;

  select count(facility_id) into v_count from public.facilities;
  perform tests.assert_eq(
    v_count, 1, 'operator sees only the assigned facility'
  );

  select count(assistance_id) into v_count from public.assistance;
  perform tests.assert_eq(v_count, 0, 'operator has no assistance access');

  reset role;

  perform tests.set_user(v_operator);
  set local role authenticated;
  perform public.operator_submit_facility_update(
    p_facility_id => v_assigned,
    p_hours_summary => 'Mon-Fri 8:00-17:00',
    p_main_contact_number => '085 000 0000'
  );
  reset role;

  select verification_status into v_status
  from public.facilities where facility_id = v_assigned;
  perform tests.assert_eq(
    v_status, 'pending_verification',
    'operator update returns the record to pending verification'
  );

  perform tests.set_user(v_operator);
  set local role authenticated;
  perform tests.assert_raises(
    format(
      'select public.operator_submit_facility_update(%L, %L)',
      v_other, 'Attempted edit'
    ),
    'operator cannot update another facility'
  );
  reset role;

  perform tests.set_user(v_admin);
  set local role authenticated;
  select count(*) into v_count
  from public.lgu_facilities
  where facility_id in (v_assigned, v_other);
  perform tests.assert_eq(v_count, 2, 'admin can read drafts');
  reset role;

  perform tests.clear_user();
  set local role anon;
  select count(*) into v_count from public.public_facilities;
  perform tests.assert_eq(v_count, 1, 'anon view returns published rows');
  select count(*) into v_count from public.public_assistance;
  perform tests.assert_eq(v_count, 1, 'anon assistance view returns published rows');
  reset role;
end $$;
