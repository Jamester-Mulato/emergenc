-- Facilities schema.
do $$
declare
  v_id uuid;
  v_lat double precision;
  v_entrance_lat double precision;
begin
  insert into public.facilities
    (official_name, common_name, facility_type, ownership, address,
     latitude, longitude, entrance_latitude, entrance_longitude)
  values
    ('Cabadbaran Test Hospital', 'CTH', 'hospital', 'city_government',
     'Barangay 9, Cabadbaran City', 9.1228, 125.5345, 9.1231, 125.5340)
  returning facility_id into v_id;

  perform tests.assert_true(v_id is not null, 'facility inserted with an id');

  select latitude, entrance_latitude
  into v_lat, v_entrance_lat
  from public.facilities
  where facility_id = v_id;

  perform tests.assert_true(v_lat = 9.1228, 'building latitude stored');
  perform tests.assert_true(
    v_entrance_lat = 9.1231,
    'entrance latitude stored separately from the building'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address, latitude)
      values ('No Longitude', 'hospital', 'private', 'Test', 9.1)
    $sql$,
    'latitude without longitude is rejected'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address,
         main_contact_number)
      values ('Bad Phone', 'hospital', 'private', 'Test', 'call us')
    $sql$,
    'non-numeric phone is rejected'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address, latitude, longitude)
      values ('Out Of Range', 'hospital', 'private', 'Test', 91, 125)
    $sql$,
    'out-of-range latitude is rejected'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address, verification_status)
      values ('Verified Without Evidence', 'hospital', 'private', 'Test',
              'verified')
    $sql$,
    'verified requires verifier and timestamp'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address,
         verification_status, publication_status, published_by, published_at,
         published_version, published_snapshot)
      values ('Published Without Verification', 'hospital', 'private', 'Test',
              'discovered', 'published',
              '11111111-1111-4111-8111-111111111111', now(), 1, '{}'::jsonb)
    $sql$,
    'published requires verified'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.facilities
        (official_name, facility_type, ownership, address, available_services)
      values ('Bad Services', 'hospital', 'private', 'Test', '{"name":"ER"}')
    $sql$,
    'available_services must be a json array'
  );
end $$;
