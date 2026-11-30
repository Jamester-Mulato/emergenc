-- Regression tests for the Stage 1 review findings.
do $$
declare
  v_admin uuid := 'a0000001-0000-4000-8000-000000000001';
  v_operator uuid := 'a0000002-0000-4000-8000-000000000002';
  v_operator2 uuid := 'a0000003-0000-4000-8000-000000000003';
  v_facility uuid := 'b0000001-0000-4000-8000-000000000001';
  v_other uuid := 'b0000002-0000-4000-8000-000000000002';
  v_search_a uuid := 'c0000001-0000-4000-8000-000000000001';
  v_search_b uuid := 'c0000002-0000-4000-8000-000000000002';
  v_source uuid := 'd0000001-0000-4000-8000-000000000001';
  v_media uuid := 'e0000001-0000-4000-8000-000000000001';
  v_program uuid;
  v_program2 uuid;
  v_count integer;
  v_role text;
  v_status text;
begin
  insert into auth.users (id, email) values
    (v_admin, 'regression-admin@emergenc.local'),
    (v_operator, 'regression-operator@emergenc.local'),
    (v_operator2, 'regression-operator2@emergenc.local');

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'Regression Admin', 'regression-admin@emergenc.local',
          'lgu_admin');

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude, verification_status, verified_by, verified_at,
     publication_status, published_by, published_at, published_version,
     published_snapshot)
  values
    (v_facility, 'Regression Published Hospital', 'hospital', 'city_government',
     'Regression Address', 9.121, 125.521, 'verified', v_admin, now(),
     'published', v_admin, now(), 1, jsonb_build_object(
       'official_name', 'Regression Published Hospital',
       'facility_type', 'hospital',
       'ownership', 'city_government',
       'address', 'Regression Address',
       'latitude', 9.121,
       'longitude', 125.521,
       'available_services', '[]'::jsonb
     ));

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude, verification_status, verified_by, verified_at,
     publication_status, published_by, published_at, published_version,
     published_snapshot)
  values
    (v_other, 'Regression Other Hospital', 'hospital', 'private',
     'Other Address', 9.131, 125.531, 'verified', v_admin, now(), 'published',
     v_admin, now(), 1, jsonb_build_object(
       'official_name', 'Regression Other Hospital',
       'facility_type', 'hospital',
       'ownership', 'private',
       'address', 'Other Address',
       'latitude', 9.131,
       'longitude', 125.531,
       'available_services', '[]'::jsonb
     ));

  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id)
  values
    (v_operator, 'Regression Operator', 'regression-operator@emergenc.local',
     'facility_operator', v_facility);

  -- Critical 1: a never-verified record cannot be published with a snapshot.
  perform tests.assert_sqlstate(
    format($sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address,
         verification_status, verified_by, verified_at, publication_status,
         published_by, published_at, published_version, published_snapshot)
      values ('Leak Hospital', 'hospital', 'private', 'Leak',
              'discovered', %L, now(), 'published', %L, now(), 1, '{}'::jsonb)
    $sql$, v_admin, v_admin),
    '23514',
    'a discovered record cannot publish a snapshot'
  );

  perform tests.assert_sqlstate(
    format($sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address,
         verification_status, verified_by, verified_at, publication_status,
         published_by, published_at, published_version, published_snapshot)
      values ('Rejected Hospital', 'hospital', 'private', 'Rejected',
              'rejected', %L, now(), 'published', %L, now(), 1, '{}'::jsonb)
    $sql$, v_admin, v_admin),
    '23514',
    'a rejected record cannot publish a snapshot'
  );

  perform tests.assert_sqlstate(
    format($sql$
      update public.facilities
      set verification_status = 'rejected'
      where facility_id = %L
    $sql$, v_facility),
    '23514',
    'a published record cannot be marked rejected without withdrawal'
  );

  perform tests.assert_sqlstate(
    format($sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address,
         verification_status, verified_by, verified_at, publication_status,
         published_by, published_at)
      values ('Published Without Snapshot', 'hospital', 'private', 'Snapshot',
              'verified', %L, now(), 'published', %L, now())
    $sql$, v_admin, v_admin),
    '23514',
    'published records carry the snapshot citizens see'
  );

  -- Critical 2: a past snapshot deadline must hide the programme.
  insert into public.assistance
    (program_name, issuing_agency, assistance_category, description,
     eligible_beneficiaries, application_procedure, geographic_coverage,
     official_contact, verification_status, verified_by, verified_at,
     publication_status, published_by, published_at, published_version,
     published_snapshot)
  values
    ('Snapshot Past Deadline', 'DSWD', 'financial_assistance', 'Past.',
     'Residents.', 'Visit.', 'Cabadbaran City', 'Not published', 'verified',
     v_admin, now(), 'published', v_admin, now(), 1, jsonb_build_object(
       'program_name', 'Snapshot Past Deadline',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Past.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'application_deadline', '2020-01-01',
       'required_documents', '[]'::jsonb
     ))
  returning assistance_id into v_program;

  select count(*) into v_count
  from public.public_assistance where assistance_id = v_program;
  perform tests.assert_eq(
    v_count, 0, 'a past snapshot deadline is not publicly active'
  );

  -- The snapshot is authoritative: an unapproved working deadline cannot make a
  -- published programme disappear or change its public deadline.
  insert into public.assistance
    (program_name, issuing_agency, assistance_category, description,
     eligible_beneficiaries, application_procedure, geographic_coverage,
     official_contact, application_deadline, verification_status, verified_by,
     verified_at, publication_status, published_by, published_at,
     published_version, published_snapshot)
  values
    ('Snapshot No Deadline', 'DSWD', 'financial_assistance', 'No deadline.',
     'Residents.', 'Visit.', 'Cabadbaran City', 'Not published',
     current_date - 1, 'verified', v_admin, now(), 'published', v_admin, now(),
     1, jsonb_build_object(
       'program_name', 'Snapshot No Deadline',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'No deadline.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'required_documents', '[]'::jsonb
     ))
  returning assistance_id into v_program2;

  select count(*) into v_count
  from public.public_assistance where assistance_id = v_program2;
  perform tests.assert_eq(
    v_count, 1,
    'the published snapshot deadline, not the working deadline, is public'
  );

  -- Important 1: operators cannot use the public views or read admin columns.
  perform tests.assert_true(
    not has_table_privilege('authenticated', 'public.public_facilities', 'SELECT'),
    'authenticated cannot read the public facility view'
  );
  perform tests.assert_true(
    not has_column_privilege(
      'authenticated', 'public.facilities', 'published_snapshot', 'SELECT'
    ),
    'operators cannot read publication snapshots'
  );
  perform tests.assert_true(
    not has_column_privilege(
      'authenticated', 'public.facilities', 'verified_by', 'SELECT'
    ),
    'operators cannot read verifier identity'
  );
  perform tests.assert_true(
    has_table_privilege('authenticated', 'public.operator_facility', 'SELECT'),
    'operators read the whitelisted facility projection'
  );
  perform tests.assert_true(
    has_table_privilege('authenticated', 'public.lgu_facilities', 'SELECT'),
    'administrators read the full facility projection'
  );

  -- Important 2: admin provisioning RPC and operator refusal.
  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.admin_provision_operator(
    v_operator2, 'Provisioned Operator', 'regression-operator2@emergenc.local',
    v_other
  );
  reset role;

  select account_role into v_role
  from public.profiles where user_id = v_operator2;
  perform tests.assert_eq(
    v_role, 'facility_operator', 'admin can provision an operator'
  );

  perform tests.set_user(v_operator);
  set local role authenticated;
  perform tests.assert_sqlstate(
    format(
      'select public.admin_provision_operator(%L, %L, %L, %L)',
      v_operator2, 'Hijacked', 'hijacked@emergenc.local', v_facility
    ),
    '42501',
    'operator cannot provision accounts'
  );
  reset role;

  perform tests.assert_true(
    not has_column_privilege(
      'authenticated', 'public.profiles', 'account_role', 'UPDATE'
    ),
    'clients cannot grant themselves a role'
  );

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.admin_set_account_status(v_operator, 'disabled');
  reset role;

  perform tests.set_user(v_operator);
  set local role authenticated;
  perform tests.assert_sqlstate(
    format('select public.operator_submit_facility_update(%L)', v_facility),
    '42501',
    'a disabled operator cannot submit updates'
  );
  reset role;

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.admin_set_account_status(v_operator, 'active');
  reset role;

  -- Important 3: source URLs are immutable, audited, and survive updates.
  insert into public.sources
    (source_id, related_record_id, record_type, source_title, source_url,
     issuing_organization, source_type, retrieval_date)
  values
    (v_source, v_facility, 'facility', 'Regression Source',
     'https://example.org/source', 'Example', 'credible_third_party',
     current_date);

  perform tests.assert_raises(
    format($sql$
      update public.sources
      set source_url = 'https://example.org/rewritten'
      where source_id = %L
    $sql$, v_source),
    'a source URL cannot be silently rewritten'
  );

  perform tests.assert_raises(
    format($sql$
      insert into public.sources
        (related_record_id, record_type, source_title, source_url, source_type)
      values (%L, 'facility', 'Orphan', 'https://example.org/orphan', 'other')
    $sql$, gen_random_uuid()),
    'sources must point at an existing record'
  );

  update public.facilities
  set official_name = 'Regression Published Hospital Updated'
  where facility_id = v_facility;

  select count(*) into v_count
  from public.sources
  where related_record_id = v_facility and record_type = 'facility';
  perform tests.assert_eq(v_count, 1, 'sources survive a facility update');

  select count(*) into v_count
  from public.verification_history
  where record_id = v_source and record_type = 'source';
  perform tests.assert_true(v_count >= 1, 'source inserts are audited');

  -- Important 4: DeepSearch results are linked to their session.
  insert into public.deepsearch_searches
    (search_id, search_type, search_query, search_location, search_status,
     number_of_results, created_by)
  values
    (v_search_a, 'facility', 'hospital', 'Cabadbaran City', 'completed', 1,
     v_admin),
    (v_search_b, 'facility', 'clinic', 'Cabadbaran City', 'completed', 1,
     v_admin);

  insert into public.deepsearch_results
    (search_id, record_id, record_type)
  values
    (v_search_a, v_facility, 'facility'),
    (v_search_b, v_other, 'facility');

  select count(*) into v_count
  from public.deepsearch_results where search_id = v_search_a;
  perform tests.assert_eq(v_count, 1, 'search session results are linked');

  -- Important 6: anon cannot touch base tables.
  perform tests.clear_user();
  set local role anon;
  perform tests.assert_raises(
    'select count(*) from public.facilities', 'anon cannot read facilities'
  );
  perform tests.assert_raises(
    'select count(*) from public.assistance', 'anon cannot read assistance'
  );
  perform tests.assert_raises(
    'select count(*) from public.profiles', 'anon cannot read profiles'
  );
  perform tests.assert_raises(
    'select count(*) from public.verification_history',
    'anon cannot read history'
  );
  perform tests.assert_raises(
    'select count(*) from public.media_resources',
    'anon cannot read media base table'
  );
  perform tests.assert_raises(
    'update public.facilities set official_name = ''x''',
    'anon cannot modify facilities'
  );
  perform tests.assert_raises(
    'insert into public.sources (related_record_id, record_type, source_title, source_url) values (gen_random_uuid(), ''facility'', ''x'', ''https://example.org'')',
    'anon cannot insert sources'
  );
  reset role;

  -- Media: withdrawn material is hidden publicly but readable by admin.
  insert into public.media_resources
    (media_id, title, emergency_category, media_type, review_status,
     reviewer, reviewed_at, source_url, licensing_permission, file_location,
     sha256, offline_allowed)
  values
    (v_media, 'Regression CPR', 'cpr', 'video', 'approved', v_admin, now(),
     'https://example.org/cpr', 'CC BY 4.0', 'media/cpr.mp4',
     repeat('b', 64), true);

  select count(*) into v_count
  from public.public_media_resources where media_id = v_media;
  perform tests.assert_eq(v_count, 1, 'approved media is public');

  perform tests.set_user(v_admin);
  set local role authenticated;
  update public.media_resources
  set review_status = 'withdrawn'
  where media_id = v_media;
  reset role;

  select count(*) into v_count
  from public.public_media_resources where media_id = v_media;
  perform tests.assert_eq(v_count, 0, 'withdrawn media is hidden publicly');

  perform tests.set_user(v_admin);
  set local role authenticated;
  select review_status into v_status
  from public.media_resources where media_id = v_media;
  reset role;
  perform tests.assert_eq(
    v_status, 'withdrawn', 'admin can still read withdrawn media'
  );
end $$;
