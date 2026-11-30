-- Seed: two LGU accounts and one honestly incomplete facility. No invented
-- contact number, coordinate, amount, or deadline is seeded.
do $$
declare
  v_admin uuid := '99999999-9999-4999-8999-999999999999';
  v_operator uuid := '88888888-8888-4888-8888-888888888888';
  v_facility uuid := '77777777-7777-4777-8777-777777777777';
  v_count integer;
  v_role text;
  v_assigned uuid;
  v_publication text;
  v_verification text;
  v_contact text;
  v_lat double precision;
  v_lng double precision;
begin
  select count(*) into v_count
  from public.profiles
  where email in ('seed-cho@emergenc.local', 'seed-operator@emergenc.local');

  perform tests.assert_eq(v_count, 2, 'seed creates exactly two LGU accounts');

  select account_role into v_role
  from public.profiles where email = 'seed-cho@emergenc.local';
  perform tests.assert_eq(v_role, 'lgu_admin', 'seed admin has lgu_admin role');

  select account_role, assigned_facility_id into v_role, v_assigned
  from public.profiles where email = 'seed-operator@emergenc.local';
  perform tests.assert_eq(
    v_role, 'facility_operator', 'seed operator has facility_operator role'
  );
  perform tests.assert_eq(
    v_assigned, v_facility, 'seed operator is assigned to the seed facility'
  );

  select publication_status, verification_status, main_contact_number,
         latitude, longitude
  into v_publication, v_verification, v_contact, v_lat, v_lng
  from public.facilities where facility_id = v_facility;

  perform tests.assert_eq(
    v_publication, 'unpublished', 'seed facility is not published'
  );
  perform tests.assert_eq(
    v_verification, 'discovered', 'seed facility is discovered only'
  );
  perform tests.assert_true(
    v_contact is null, 'seed facility contact is unknown, not invented'
  );
  perform tests.assert_true(
    v_lat is null and v_lng is null,
    'seed facility coordinates are unknown, not invented'
  );

  select count(*) into v_count
  from public.public_facilities where facility_id = v_facility;
  perform tests.assert_eq(v_count, 0, 'seed facility is not publicly visible');
end $$;
