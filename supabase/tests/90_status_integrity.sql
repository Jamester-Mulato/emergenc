begin;

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000181', '+63 917 000 0181'),
  ('00000000-0000-0000-0000-000000000182', '+63 917 000 0182');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, operator_name, facility_level,
  latitude, longitude, entrance_latitude, entrance_longitude, open_24,
  verification_status, last_verified_at, public_listing, provenance,
  status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'integrity-hospital',
  'Integrity Hospital',
  'hospital',
  'public',
  'City Health Office',
  'level_2',
  9.1224,
  125.5347,
  9.1226,
  125.5350,
  true,
  'lgu_verified',
  now() - interval '5 days',
  true,
  'test fixture',
  'published',
  now()
);

insert into public.facility_operators (facility_id, user_id, role, status)
values (
  (select id from public.facilities where slug = 'integrity-hospital'),
  '00000000-0000-0000-0000-000000000181',
  'status_reporter',
  'active'
);

-- The operator cannot forge a report time, an expiry or an attribution.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000181');

insert into public.facility_status (
  facility_id, er_status, er_reported_at, er_expires_at, er_source,
  ambulance_status, ambulance_reported_at, ambulance_expires_at,
  updated_by, note
) values (
  (select id from public.facilities where slug = 'integrity-hospital'),
  'open',
  now() + interval '2 days',
  now() + interval '30 days',
  'forged source',
  'available',
  now() + interval '2 days',
  now() + interval '30 days',
  '00000000-0000-0000-0000-000000000182',
  'Operator note'
);

select tests.assert_true(
  (
    select er_reported_at between now() - interval '5 seconds' and now()
    from public.facility_status
    where facility_id = (
      select id from public.facilities where slug = 'integrity-hospital'
    )
  ),
  'ER report time is set by the server, not the client'
);
select tests.assert_true(
  (
    select er_expires_at between now() and now() + interval '61 minutes'
    from public.facility_status
    where facility_id = (
      select id from public.facilities where slug = 'integrity-hospital'
    )
  ),
  'ER expiry follows the server TTL'
);
select tests.assert_true(
  (
    select ambulance_expires_at between now() and now() + interval '121 minutes'
    from public.facility_status
    where facility_id = (
      select id from public.facilities where slug = 'integrity-hospital'
    )
  ),
  'ambulance expiry follows the server TTL'
);
select tests.assert_eq(
  (
    select updated_by
    from public.facility_status
    where facility_id = (
      select id from public.facilities where slug = 'integrity-hospital'
    )
  ),
  '00000000-0000-0000-0000-000000000181'::uuid,
  'attribution is the authenticated operator'
);
select tests.assert_eq(
  (
    select er_source
    from public.facility_status
    where facility_id = (
      select id from public.facilities where slug = 'integrity-hospital'
    )
  ),
  'forged source',
  'source is not silently rewritten, but the timestamp is'
);
reset role;

-- The old citizen-report table is gone.
select tests.assert_true(
  not exists (
    select 1 from information_schema.tables
    where table_schema = 'public' and table_name = 'facility_issues'
  ),
  'facility_issues report table is removed'
);
select tests.assert_true(
  not exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'lgu_facility_admin'
      and column_name = 'open_issue_count'
  ),
  'LGU view no longer counts citizen reports'
);

rollback;
