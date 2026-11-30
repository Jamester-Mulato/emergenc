-- Duplicate detection, merge, freshness, and expiry.
do $$
declare
  v_admin uuid := '90000001-0000-4000-8000-000000000001';
  v_a uuid := '90000002-0000-4000-8000-000000000002';
  v_b uuid := '90000003-0000-4000-8000-000000000003';
  v_c uuid := '90000004-0000-4000-8000-000000000004';
  v_same1 uuid := '90000005-0000-4000-8000-000000000005';
  v_same2 uuid := '90000006-0000-4000-8000-000000000006';
  v_prog_a uuid := '90000007-0000-4000-8000-000000000007';
  v_prog_b uuid := '90000008-0000-4000-8000-000000000008';
  v_expiring uuid := '90000009-0000-4000-8000-000000000009';
  v_same3 uuid := '9000000a-0000-4000-8000-00000000000a';
  v_public_future uuid := '9000000b-0000-4000-8000-00000000000b';
  v_public_past uuid := '9000000c-0000-4000-8000-00000000000c';
  v_operator uuid := '9000000d-0000-4000-8000-00000000000d';
  v_merge_target uuid := '9000000e-0000-4000-8000-00000000000e';
  v_merge_source uuid := '9000000f-0000-4000-8000-00000000000f';
  v_count integer;
  v_score double precision;
  v_status text;
  v_duplicate uuid;
  v_state text;
  v_requires boolean;
  v_source_date date;
begin
  insert into auth.users (id, email)
  values (v_admin, 'dedupe-admin@emergenc.local');
  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'Dedupe Admin', 'dedupe-admin@emergenc.local', 'lgu_admin');

  perform tests.set_user(v_admin);

  perform tests.assert_true(
    private.normalize_address('Center Street') <>
      private.normalize_address('Street'),
    'address normalization keeps domain words'
  );

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude)
  values
    (v_a, 'Cabadbaran Health Center', 'city_health_office', 'city_government',
     'Dedupe Street, Cabadbaran City', 9.1200, 125.5300),
    (v_b, 'Cabadbaran Health Centre', 'city_health_office', 'city_government',
     'Dedupe Street, Cabadbaran City', 9.1201, 125.5301),
    (v_c, 'Unrelated Dental Clinic', 'other', 'private',
     'Barangay 2, Cabadbaran City', 9.2000, 125.6000);

  insert into auth.users (id, email)
  values (v_operator, 'dedupe-operator@emergenc.local');
  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id)
  values
    (v_operator, 'Dedupe Operator', 'dedupe-operator@emergenc.local',
     'facility_operator', v_a);

  perform tests.set_user(v_operator);
  set local role authenticated;
  select count(*) into v_count
  from public.find_facility_duplicates(
    'Cabadbaran Health Centre', 'Dedupe Street, Cabadbaran City',
    9.1201, 125.5301, null, 'city_health_office'
  );
  reset role;
  perform tests.assert_eq(v_count, 0, 'operator cannot list duplicate candidates');
  perform tests.assert_true(
    not has_function_privilege(
      'anon',
      'public.find_facility_duplicates(text,text,double precision,double precision,uuid,text)',
      'EXECUTE'
    ),
    'anon cannot execute the duplicate finder'
  );
  perform tests.set_user(v_admin);

  select count(*) into v_count
  from public.find_facility_duplicates(
    'Cabadbaran Health Centre',
    'Dedupe Street, Cabadbaran City',
    9.1201, 125.5301, v_b, 'city_health_office'
  );
  perform tests.assert_true(v_count >= 1, 'duplicate finder returns a match');

  select score into v_score
  from public.find_facility_duplicates(
    'Cabadbaran Health Centre',
    'Dedupe Street, Cabadbaran City',
    9.1201, 125.5301, v_b, 'city_health_office'
  )
  where facility_id = v_a;
  perform tests.assert_true(v_score >= 0.55, 'duplicate score is meaningful');

  select count(*) into v_count
  from public.find_facility_duplicates(
    'Cabadbaran Health Centre',
    'Dedupe Street, Cabadbaran City',
    9.1201, 125.5301, v_a, 'city_health_office'
  );
  perform tests.assert_true(
    v_count >= 1,
    'editing excludes only the record itself'
  );
  perform tests.assert_true(
    not exists (
      select 1 from public.find_facility_duplicates(
        'Cabadbaran Health Centre', 'Dedupe Street, Cabadbaran City',
        9.1201, 125.5301, v_a
      ) where facility_id = v_a
    ),
    'editing a record excludes itself'
  );

  select count(*) into v_count
  from public.find_facility_duplicates(
    'Unrelated Dental Clinic', 'Unrelated Street, Cabadbaran City',
    9.2000, 125.6000, null
  )
  where facility_id in (v_a, v_b);
  perform tests.assert_eq(v_count, 0, 'unrelated records do not match');

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_a, 'facility', 'Target Source', 'https://example.org/target',
     'government_agency_website'),
    (v_b, 'facility', 'Source To Merge', 'https://example.org/merge',
     'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.merge_facility(v_b, v_a);
  reset role;

  select duplicate_of, publication_status, verification_status
  into v_duplicate, v_status, v_state
  from public.facilities where facility_id = v_b;
  perform tests.assert_eq(v_duplicate, v_a, 'merged record points at target');
  perform tests.assert_eq(v_status, 'withdrawn', 'merged record is withdrawn');
  perform tests.assert_eq(v_state, 'rejected', 'merged record is rejected');

  select count(*) into v_count
  from public.sources
  where related_record_id = v_a and record_type = 'facility';
  perform tests.assert_eq(v_count, 2, 'merge copies sources to the target');

  select count(*) into v_count
  from public.verification_history
  where record_id = v_a and record_type = 'facility'
    and remarks = 'Merged duplicate facility.';
  perform tests.assert_eq(v_count, 1, 'merge writes target history');

  -- last_source_retrieved_at follows the newest source.
  insert into public.sources
    (related_record_id, record_type, source_title, source_url,
     source_type, retrieval_date)
  values
    (v_c, 'facility', 'Old source', 'https://example.org/old',
     'government_agency_website', date '2020-01-01'),
    (v_c, 'facility', 'New source', 'https://example.org/new',
     'government_agency_website', date '2024-01-01');

  select last_source_retrieved_at::date into v_source_date
  from public.facilities where facility_id = v_c;
  perform tests.assert_eq(v_source_date, date '2024-01-01',
    'newest source drives last retrieval');

  delete from public.sources
  where related_record_id = v_c and source_title = 'New source';

  select last_source_retrieved_at::date into v_source_date
  from public.facilities where facility_id = v_c;
  perform tests.assert_eq(v_source_date, date '2020-01-01',
    'deleting the newest source recomputes last retrieval');

  -- Exact published identity is blocked by a unique index.
  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude)
  values
    (v_same1, 'Same Hospital', 'hospital', 'city_government',
     'Same Address', 9.3000, 125.7000),
    (v_same2, 'Same Hospital', 'hospital', 'city_government',
     'Same Address', 9.3001, 125.7001);

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_same1, 'facility', 'Same 1', 'https://example.org/same1',
     'government_agency_website'),
    (v_same2, 'facility', 'Same 2', 'https://example.org/same2',
     'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_same1, 'submit');
  perform public.review_facility(v_same1, 'approve');
  perform public.publish_facility(v_same1);
  perform public.review_facility(v_same2, 'submit');
  perform public.review_facility(v_same2, 'approve');
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_same2),
    '23505', 'a duplicate published identity is blocked'
  );
  reset role;

  -- Direct material edits demote the working row but keep the snapshot public.
  update public.facilities
  set official_name = 'Same Hospital Updated'
  where facility_id = v_same1;

  select verification_status, requires_reverification
  into v_state, v_requires
  from public.facilities where facility_id = v_same1;
  perform tests.assert_eq(v_state, 'pending_verification',
    'direct material edit demotes verification');
  perform tests.assert_eq(v_requires, true,
    'direct material edit requires re-verification');
  perform tests.assert_eq(
    (select count(*) from public.public_facilities where facility_id = v_same1),
    1::bigint, 'the last approved snapshot stays public'
  );

  -- The public identity is the snapshot identity. A second record cannot
  -- publish the identity that is still visible through A's snapshot.
  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude)
  values
    (v_same3, 'Same Hospital', 'hospital', 'city_government',
     'Same Address', 9.3002, 125.7002);
  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_same3, 'facility', 'Same 3', 'https://example.org/same3',
     'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_same3, 'submit');
  perform public.review_facility(v_same3, 'approve');
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_same3),
    '23505', 'the snapshot public identity blocks a second publication'
  );
  reset role;

  update public.facilities
  set publication_status = 'withdrawn'
  where facility_id = v_same1;

  perform tests.assert_sqlstate(
    format(
      'update public.facilities set publication_status = ''published'' where facility_id = %L',
      v_same1
    ),
    '23514', 'direct republish without re-verification is blocked'
  );

  -- Assistance duplicate finder and merge.
  insert into public.assistance
    (assistance_id, program_name, issuing_agency, assistance_category,
     description)
  values
    (v_prog_a, 'Medical Help Program', 'DSWD', 'medical_assistance', 'Aid.'),
    (v_prog_b, 'Medical Help Programme', 'DSWD', 'medical_assistance',
     'Aid duplicate.');

  select count(*) into v_count
  from public.find_programme_duplicates('Medical Help Programme', 'DSWD', v_prog_b);
  perform tests.assert_true(v_count >= 1, 'programme duplicate finder works');

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_prog_a, 'assistance', 'Target Programme', 'https://example.org/ptarget',
     'government_agency_website'),
    (v_prog_b, 'assistance', 'Source Programme', 'https://example.org/pmerge',
     'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.merge_programme(v_prog_b, v_prog_a);
  reset role;

  select count(*) into v_count
  from public.sources
  where related_record_id = v_prog_a and record_type = 'assistance';
  perform tests.assert_eq(v_count, 2, 'programme merge copies sources');

  perform tests.set_user(v_operator);
  set local role authenticated;
  select count(*) into v_count
  from public.find_programme_duplicates('Medical Help Programme', 'DSWD', null);
  reset role;
  perform tests.assert_eq(
    v_count, 0, 'operator cannot list programme duplicate candidates'
  );
  perform tests.set_user(v_admin);

  -- Merging a material field into a published target demotes the target.
  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude, facility_description)
  values
    (v_merge_target, 'Merge Target Hospital', 'hospital', 'city_government',
     'Merge Target Address', 9.6, 126.0, ''),
    (v_merge_source, 'Merge Source Hospital', 'hospital', 'city_government',
     'Merge Source Address', 9.6001, 126.0001, 'Merged description.');

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_merge_target, 'facility', 'Merge target source',
     'https://example.org/merge-target', 'government_agency_website'),
    (v_merge_source, 'facility', 'Merge source source',
     'https://example.org/merge-source', 'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_merge_target, 'submit');
  perform public.review_facility(v_merge_target, 'approve');
  perform public.publish_facility(v_merge_target);
  perform public.merge_facility(v_merge_source, v_merge_target);
  reset role;

  select facility_description, verification_status, requires_reverification
  into v_state, v_status, v_requires
  from public.facilities where facility_id = v_merge_target;
  perform tests.assert_eq(v_state, 'Merged description.',
    'merge copies the empty target field');
  perform tests.assert_eq(v_status, 'pending_verification',
    'merge demotes a published target');
  perform tests.assert_eq(v_requires, true,
    'merge requires target re-verification');

  -- Freshness buckets.
  perform tests.assert_eq(
    private.freshness_state(now() - interval '1 day', 180),
    'overdue', 'past review date is overdue'
  );
  perform tests.assert_eq(
    private.freshness_state(now() + interval '10 days', 180),
    'due_soon', 'near review date is due soon'
  );
  perform tests.assert_eq(
    private.freshness_state(now() + interval '100 days', 180),
    'fresh', 'future review date is fresh'
  );
  perform tests.assert_eq(
    private.freshness_state(null, 180),
    'unknown', 'missing review date is unknown'
  );

  -- Expiry transitions a published past-deadline programme to expired.
  insert into public.assistance
    (assistance_id, program_name, issuing_agency, assistance_category,
     description, eligible_beneficiaries, application_procedure,
     geographic_coverage, official_contact, application_deadline,
     verification_status, verified_by, verified_at, publication_status,
     published_by, published_at, published_version, published_snapshot)
  values
    (v_expiring, 'Expiring Programme', 'DSWD', 'financial_assistance',
     'Expiring aid.', 'Residents.', 'Visit.', 'Cabadbaran City',
     'Not published', current_date - 1, 'verified', v_admin, now(),
     'published', v_admin, now(), 1, jsonb_build_object(
       'program_name', 'Expiring Programme',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Expiring aid.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'application_deadline', (current_date - 1)::text,
       'required_documents', '[]'::jsonb
     ));

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.expire_due_assistance();
  reset role;

  select publication_status, requires_reverification
  into v_status, v_state
  from public.assistance where assistance_id = v_expiring;
  perform tests.assert_eq(v_status, 'expired', 'past-deadline record expires');
  perform tests.assert_true(
    (select count(*) from public.public_assistance
     where assistance_id = v_expiring) = 0,
    'expired assistance is hidden'
  );
  perform tests.assert_true(
    exists (
      select 1 from public.verification_history
      where record_id = v_expiring and action = 'expired'
    ),
    'expiry is audited'
  );

  -- Expiry uses the effective public deadline, not the working draft deadline.
  insert into public.assistance
    (assistance_id, program_name, issuing_agency, assistance_category,
     description, eligible_beneficiaries, application_procedure,
     geographic_coverage, official_contact, application_deadline,
     verification_status, verified_by, verified_at, publication_status,
     published_by, published_at, published_version, published_snapshot)
  values
    (v_public_future, 'Public Future Programme', 'DSWD',
     'financial_assistance', 'Future.', 'Residents.', 'Visit.',
     'Cabadbaran City', 'Not published', current_date - 1, 'verified',
     v_admin, now(), 'published', v_admin, now(), 1, jsonb_build_object(
       'program_name', 'Public Future Programme',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Future.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'application_deadline', (current_date + 30)::text,
       'required_documents', '[]'::jsonb
     )),
    (v_public_past, 'Public Past Programme', 'DSWD',
     'financial_assistance', 'Past.', 'Residents.', 'Visit.',
     'Cabadbaran City', 'Not published', current_date + 30, 'verified',
     v_admin, now(), 'published', v_admin, now(), 1, jsonb_build_object(
       'program_name', 'Public Past Programme',
       'issuing_agency', 'DSWD',
       'assistance_category', 'financial_assistance',
       'description', 'Past.',
       'eligible_beneficiaries', 'Residents.',
       'application_procedure', 'Visit.',
       'geographic_coverage', 'Cabadbaran City',
       'official_contact', 'Not published',
       'application_deadline', (current_date - 1)::text,
       'required_documents', '[]'::jsonb
     ));

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.expire_due_assistance();
  reset role;

  select publication_status into v_status
  from public.assistance where assistance_id = v_public_future;
  perform tests.assert_eq(v_status, 'published',
    'a future public deadline is not expired by a past working deadline');

  select publication_status into v_status
  from public.assistance where assistance_id = v_public_past;
  perform tests.assert_eq(v_status, 'expired',
    'a past public deadline expires even when the working deadline is future');
end $$;
