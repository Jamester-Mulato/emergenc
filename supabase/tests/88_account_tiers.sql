begin;

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000161', '+63 917 000 0161'),
  ('00000000-0000-0000-0000-000000000162', '+63 917 000 0162'),
  ('00000000-0000-0000-0000-000000000163', '+63 917 000 0163');

update auth.users
set phone_confirmed_at = null
where id = '00000000-0000-0000-0000-000000000163';

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.barangays (lgu_id, code, name, boundary_geojson)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'POB-01', 'Poblacion 1',
  '{"type":"Polygon","coordinates":[[[125.515,9.105],[125.535,9.105],[125.535,9.130],[125.515,9.130],[125.515,9.105]]]}'::jsonb
);

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu', 'cho_ems', 'CHO'
);

insert into public.office_services (office_id, service_type)
values ((select id from public.offices where name = 'CHO'), 'medical_transport');

insert into public.citizen_verifications (
  user_id, lgu_id, id_type, status, reviewed_at, expires_at
) values (
  '00000000-0000-0000-0000-000000000162',
  (select id from public.lgus where slug = 'cabadbaran'),
  'philsys',
  'approved',
  now(),
  now() + interval '24 months'
);

insert into public.assistance_programmes (
  lgu_id, slug, name, summary, status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'medical-assistance',
  'Medical assistance',
  'Help with hospital and medicine costs.',
  'published',
  now()
);

select tests.assert_eq(
  (select account_tier from public.citizen_profiles
   where user_id = '00000000-0000-0000-0000-000000000161'),
  'guest',
  'new account starts as guest'
);
select tests.assert_eq(
  (select account_tier from public.citizen_profiles
   where user_id = '00000000-0000-0000-0000-000000000162'),
  'verified',
  'approved ID verification promotes the account'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000161');
select tests.assert_true(private.is_phone_verified(), 'guest has a verified phone');
select tests.assert_true(not private.is_verified_citizen(), 'guest is not ID-verified');
select tests.assert_eq(
  (select count(*) from public.assistance_programmes),
  1::bigint,
  'phone-verified guest sees assistance'
);
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'major',
  p_description => 'Guest coordination request',
  p_latitude => 9.1224,
  p_longitude => 125.5347
);
select tests.assert_eq(
  (select count(*) from public.public_case_thread),
  1::bigint,
  'guest can track their coordination case'
);
reset role;

select tests.assert_eq(
  (select reporter_phone from public.cases limit 1),
  '+63 917 000 0161',
  'case uses the verified mobile number'
);
select tests.assert_eq(
  (select count(*) from public.cases),
  1::bigint,
  'guest can create a coordination case'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000162');
select tests.assert_true(private.is_verified_citizen(), 'verified account');
select tests.assert_eq(
  (select count(*) from public.assistance_programmes),
  1::bigint,
  'verified account also sees assistance'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000163');
select tests.assert_true(
  not private.is_phone_verified(),
  'unconfirmed phone is not verified'
);
do $$
begin
  begin
    perform public.create_case(
      p_service_type => 'medical_transport',
      p_severity => 'major',
      p_latitude => 9.1224,
      p_longitude => 125.5347
    );
    raise exception 'ASSERT FAILED: unverified phone created a case';
  exception when raise_exception then null;
  end;
end $$;
reset role;

rollback;
