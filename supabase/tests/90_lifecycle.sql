-- Verification and publication lifecycle.
do $$
declare
  v_admin uuid := 'f0000001-0000-4000-8000-000000000001';
  v_operator uuid := 'f0000002-0000-4000-8000-000000000002';
  v_facility uuid := 'f0000003-0000-4000-8000-000000000003';
  v_facility2 uuid := 'f0000004-0000-4000-8000-000000000004';
  v_programme uuid := 'f0000005-0000-4000-8000-000000000005';
  v_expired uuid := 'f0000006-0000-4000-8000-000000000006';
  v_nosource uuid := 'f0000007-0000-4000-8000-000000000007';
  v_blank uuid := 'f0000008-0000-4000-8000-000000000008';
  v_blank_prog uuid := 'f0000009-0000-4000-8000-000000000009';
  v_count integer;
  v_status text;
  v_verification text;
  v_version integer;
  v_action text;
begin
  insert into auth.users (id, email) values
    (v_admin, 'lifecycle-admin@emergenc.local'),
    (v_operator, 'lifecycle-operator@emergenc.local');

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'Lifecycle Admin', 'lifecycle-admin@emergenc.local',
          'lgu_admin');

  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude)
  values
    (v_facility, 'Lifecycle Hospital', 'hospital', 'city_government',
     'Lifecycle Address', 9.12, 125.53),
    (v_facility2, 'Lifecycle Reject Hospital', 'hospital', 'private',
     'Reject Address', 9.13, 125.54);

  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id)
  values
    (v_operator, 'Lifecycle Operator', 'lifecycle-operator@emergenc.local',
     'facility_operator', v_facility);

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_facility, 'facility', 'Lifecycle Source', 'https://example.org/life',
     'government_agency_website'),
    (v_facility2, 'facility', 'Reject Source', 'https://example.org/reject',
     'government_agency_website');

  -- Operator cannot review or publish.
  perform tests.set_user(v_operator);
  set local role authenticated;
  perform tests.assert_sqlstate(
    format('select public.review_facility(%L, %L)', v_facility, 'submit'),
    '42501', 'operator cannot review facilities'
  );
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_facility),
    '42501', 'operator cannot publish facilities'
  );
  reset role;

  -- Discovered -> pending -> verified -> published.
  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_facility, 'submit');
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_facility),
    '23514', 'publishing before approval fails'
  );
  perform public.review_facility(v_facility, 'approve', 'Verified against DOH');
  perform public.publish_facility(v_facility);
  reset role;

  select verification_status, publication_status, published_version
  into v_verification, v_status, v_version
  from public.facilities where facility_id = v_facility;

  perform tests.assert_eq(v_verification, 'verified', 'facility is verified');
  perform tests.assert_eq(v_status, 'published', 'facility is published');
  perform tests.assert_eq(v_version, 1, 'publication version increments');

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility;
  perform tests.assert_eq(v_count, 1, 'published facility is public');

  -- Withdraw removes it from public view.
  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.withdraw_facility(v_facility, 'Temporarily closed');
  reset role;

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility;
  perform tests.assert_eq(v_count, 0, 'withdrawn facility is hidden');

  -- A withdrawn record cannot be republished until it is re-verified.
  perform tests.set_user(v_admin);
  set local role authenticated;
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_facility),
    '23514', 'withdrawn facility requires re-verification'
  );
  perform public.review_facility(v_facility, 'reverify', 'Rechecked');
  perform public.publish_facility(v_facility);
  reset role;

  select published_version into v_version
  from public.facilities where facility_id = v_facility;
  perform tests.assert_eq(v_version, 2, 'republishing increments the version');

  -- A published record that enters review or rejection is hidden.
  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_facility2, 'submit');
  perform public.review_facility(v_facility2, 'approve', 'Verified');
  perform public.publish_facility(v_facility2);
  reset role;

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility2;
  perform tests.assert_eq(v_count, 1, 'facility2 is published first');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_facility2, 'needs_review', 'Missing hours');
  reset role;

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility2;
  perform tests.assert_eq(v_count, 0, 'needs-review hides a published record');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_facility2, 'reverify', 'Hours added');
  perform public.publish_facility(v_facility2);
  perform public.review_facility(v_facility2, 'needs_review', 'Recheck');
  perform tests.assert_sqlstate(
    format('select public.review_facility(%L, %L)', v_facility2, 'reject'),
    '22023', 'rejection requires a reason'
  );
  perform public.review_facility(v_facility2, 'reject', 'Duplicate record');
  reset role;

  select verification_status into v_verification
  from public.facilities where facility_id = v_facility2;
  perform tests.assert_eq(v_verification, 'rejected', 'facility is rejected');

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility2;
  perform tests.assert_eq(v_count, 0, 'rejected facility is not public');

  -- Assistance lifecycle and expiry rule.
  insert into public.assistance
    (assistance_id, program_name, issuing_agency, assistance_category,
     description, eligible_beneficiaries, application_procedure,
     geographic_coverage, official_contact, application_deadline)
  values
    (v_programme, 'Lifecycle Assistance', 'DSWD', 'financial_assistance',
     'Lifecycle aid.', 'Residents.', 'Visit the office.', 'Cabadbaran City',
     'Not published', current_date + 30),
    (v_expired, 'Expired Assistance', 'DSWD', 'financial_assistance',
     'Expired aid.', 'Residents.', 'Visit the office.', 'Cabadbaran City',
     'Not published', current_date - 1);

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_programme, 'assistance', 'AICS Source', 'https://example.org/aics',
     'government_agency_website'),
    (v_expired, 'assistance', 'Expired Source', 'https://example.org/expired',
     'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_programme(v_programme, 'submit');
  perform public.review_programme(v_programme, 'approve', 'Verified');
  perform public.publish_programme(v_programme);

  perform public.review_programme(v_expired, 'submit');
  perform public.review_programme(v_expired, 'approve', 'Verified');
  perform tests.assert_sqlstate(
    format('select public.publish_programme(%L)', v_expired),
    '23514', 'a past deadline cannot be published'
  );
  reset role;

  select count(*) into v_count
  from public.public_assistance where assistance_id = v_programme;
  perform tests.assert_eq(v_count, 1, 'valid assistance is public');

  -- Publish requires a source and non-blank public fields.
  insert into public.facilities
    (facility_id, official_name, facility_type, ownership, address,
     latitude, longitude)
  values
    (v_nosource, 'No Source Hospital', 'hospital', 'city_government',
     'No Source Address', 9.14, 125.55),
    (v_blank, '   ', 'hospital', 'city_government', '   ', 9.15, 125.56);

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_blank, 'facility', 'Blank Source', 'https://example.org/blank',
     'government_agency_website');

  insert into public.assistance
    (assistance_id, program_name, issuing_agency, assistance_category,
     description, eligible_beneficiaries, application_procedure,
     geographic_coverage, official_contact)
  values
    (v_blank_prog, 'Blank Programme', 'DSWD', 'financial_assistance',
     '   ', '   ', '   ', '   ', '   ');

  insert into public.sources
    (related_record_id, record_type, source_title, source_url, source_type)
  values
    (v_blank_prog, 'assistance', 'Blank Source',
     'https://example.org/blank-programme', 'government_agency_website');

  perform tests.set_user(v_admin);
  set local role authenticated;
  perform public.review_facility(v_nosource, 'submit');
  perform public.review_facility(v_nosource, 'approve', 'Verified');
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_nosource),
    '23514', 'a facility without a source cannot publish'
  );

  perform public.review_facility(v_blank, 'submit');
  perform public.review_facility(v_blank, 'approve', 'Verified');
  perform tests.assert_sqlstate(
    format('select public.publish_facility(%L)', v_blank),
    '23514', 'blank facility fields cannot publish'
  );

  perform public.review_programme(v_blank_prog, 'submit');
  perform public.review_programme(v_blank_prog, 'approve', 'Verified');
  perform tests.assert_sqlstate(
    format('select public.publish_programme(%L)', v_blank_prog),
    '23514', 'blank programme fields cannot publish'
  );
  reset role;

  -- History records the explicit review actions.
  select action into v_action
  from public.verification_history
  where record_id = v_facility and record_type = 'facility'
    and action = 'approved'
  limit 1;
  perform tests.assert_eq(v_action, 'approved', 'approval is audited');

  select action into v_action
  from public.verification_history
  where record_id = v_facility and record_type = 'facility'
    and action = 'published'
  limit 1;
  perform tests.assert_eq(v_action, 'published', 'publication is audited');
end $$;
