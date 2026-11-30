-- Sources, append-only verification history, and DeepSearch sessions.
do $$
declare
  v_admin uuid := '11111111-1111-4111-8111-111111111111';
  v_facility uuid;
  v_source_count integer;
  v_history_count integer;
  v_action text;
  v_responsible uuid;
  v_search_a uuid;
  v_search_b uuid;
begin
  insert into auth.users (id, email)
  values (v_admin, 'admin@emergenc.local')
  on conflict (id) do nothing;

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'CHO Administrator', 'admin@emergenc.local', 'lgu_admin')
  on conflict (user_id) do nothing;

  insert into public.facilities
    (official_name, facility_type, ownership, address)
  values ('Provenance Test Facility', 'hospital', 'city_government', 'Test')
  returning facility_id into v_facility;

  insert into public.sources
    (related_record_id, record_type, source_title, source_url,
     issuing_organization, source_type, retrieval_date)
  values
    (v_facility, 'facility', 'DOH Registry', 'https://doh.gov.ph/registry',
     'Department of Health', 'government_agency_website', current_date),
    (v_facility, 'facility', 'City Profile', 'https://cabadbaran.gov.ph/health',
     'Cabadbaran City LGU', 'official_government_publication', current_date);

  select count(*) into v_source_count
  from public.sources
  where related_record_id = v_facility and record_type = 'facility';

  perform tests.assert_eq(
    v_source_count, 2,
    'multiple sources are retained for one facility'
  );

  perform tests.set_user(v_admin);
  update public.facilities
  set official_name = 'Provenance Test Hospital'
  where facility_id = v_facility;

  select count(*) into v_history_count
  from public.verification_history
  where record_id = v_facility and record_type = 'facility';

  perform tests.assert_true(
    v_history_count >= 2,
    'insert and update are both written to history'
  );

  select action, responsible_user into v_action, v_responsible
  from public.verification_history
  where record_id = v_facility and record_type = 'facility'
  order by history_id desc
  limit 1;

  perform tests.assert_eq(v_action, 'modified', 'latest action is modified');
  perform tests.assert_eq(
    v_responsible, v_admin, 'history records the responsible user'
  );

  perform tests.assert_true(
    not has_table_privilege('authenticated', 'public.verification_history', 'UPDATE'),
    'clients cannot update history'
  );
  perform tests.assert_true(
    not has_table_privilege('authenticated', 'public.verification_history', 'DELETE'),
    'clients cannot delete history'
  );

  insert into public.deepsearch_searches
    (search_type, search_query, search_location, search_status,
     number_of_results, created_by)
  values
    ('facility', 'hospital', 'Cabadbaran City', 'completed', 3, v_admin)
  returning search_id into v_search_a;

  insert into public.deepsearch_searches
    (search_type, search_query, search_location, search_status,
     number_of_results, created_by)
  values
    ('assistance', 'medical assistance', 'Cabadbaran City', 'partial', 2,
     v_admin)
  returning search_id into v_search_b;

  perform tests.assert_true(
    v_search_a <> v_search_b,
    'each search session has its own identifier'
  );
end $$;
