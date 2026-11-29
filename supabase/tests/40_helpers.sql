begin;

insert into auth.users (id, phone) values ('00000000-0000-0000-0000-000000000041', '+63 917 000 0041');
insert into auth.users (id) values ('00000000-0000-0000-0000-000000000042');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu',
  'command_center',
  'Cabadbaran Command Center'
);

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000041',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Cabadbaran Command Center'),
  'command_dispatcher'
);

select tests.set_user('00000000-0000-0000-0000-000000000041');

select tests.assert_true(
  private.has_lgu_role(
    (select id from public.lgus where slug = 'cabadbaran'),
    array['command_dispatcher', 'lgu_admin']
  ),
  'membership role is recognised'
);

select tests.assert_true(
  private.is_command_staff((select id from public.lgus where slug = 'cabadbaran')),
  'command staff helper returns true'
);

select tests.assert_eq(
  (select count(*) from private.current_lgu_ids()),
  1::bigint,
  'current_lgu_ids returns the membership LGU'
);

select tests.assert_eq(
  (select count(*) from private.office_ids_for_current_user()),
  1::bigint,
  'office_ids_for_current_user returns the membership office'
);

select tests.set_user('00000000-0000-0000-0000-000000000042');

select tests.assert_true(
  not private.has_lgu_role(
    (select id from public.lgus where slug = 'cabadbaran'),
    array['command_dispatcher', 'lgu_admin']
  ),
  'unrelated user has no LGU role'
);

select tests.assert_eq(
  (select count(*) from private.current_lgu_ids()),
  0::bigint,
  'unrelated user has no LGUs'
);

select tests.set_user('00000000-0000-0000-0000-000000000041', true);
select tests.assert_true(private.is_anonymous(), 'anonymous claim recognised');

select tests.clear_user();
select tests.assert_true(not private.is_anonymous(), 'no claim is not anonymous');

select tests.assert_eq(
  private.freshness_state(now() - interval '5 minutes', now() + interval '40 minutes'),
  'fresh',
  'fresh window'
);
select tests.assert_eq(
  private.freshness_state(now() - interval '20 minutes', now() + interval '20 minutes'),
  'aging',
  'aging window'
);
select tests.assert_eq(
  private.freshness_state(now() - interval '2 hours', now() - interval '1 hour'),
  'stale',
  'stale window'
);
select tests.assert_eq(
  private.freshness_state(null, null),
  'unknown',
  'unknown window'
);

select tests.assert_true(
  private.geo_point_in_geojson(
    9.1224,
    125.5347,
    '{"type":"Polygon","coordinates":[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]]]}'::jsonb
  ),
  'point inside barangay polygon'
);

select tests.assert_true(
  not private.geo_point_in_geojson(
    9.20,
    125.60,
    '{"type":"Polygon","coordinates":[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]]]}'::jsonb
  ),
  'point outside barangay polygon'
);

select tests.assert_true(
  not private.geo_point_in_geojson(
    9.125,
    125.535,
    '{"type":"Polygon","coordinates":[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]],[[125.53,9.12],[125.54,9.12],[125.54,9.13],[125.53,9.13],[125.53,9.12]]]}'::jsonb
  ),
  'point inside a polygon hole is excluded'
);

select tests.assert_true(
  private.geo_point_in_geojson(
    9.1224,
    125.5347,
    '{"type":"MultiPolygon","coordinates":[[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]]]]}'::jsonb
  ),
  'point inside multipolygon'
);

select tests.assert_true(
  private.geo_distance_km(9.1224, 125.5347, 9.1224, 125.5447) > 1.0,
  'haversine distance is positive'
);

insert into public.citizen_verifications (
  user_id, lgu_id, id_type, status, reviewed_at, expires_at
) values (
  '00000000-0000-0000-0000-000000000041',
  (select id from public.lgus where slug = 'cabadbaran'),
  'philsys',
  'approved',
  now(),
  now() + interval '24 months'
);

select tests.set_user('00000000-0000-0000-0000-000000000041');
select tests.assert_true(private.is_verified_citizen(), 'approved verification is verified');

select tests.set_user('00000000-0000-0000-0000-000000000042');
select tests.assert_true(not private.is_verified_citizen(), 'unverified user is not verified');

rollback;
