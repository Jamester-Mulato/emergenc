select tests.assert_eq((select count(*) from public.lgus), 1::bigint, 'one LGU');
select tests.assert_eq((select count(*) from public.barangays), 3::bigint, 'three barangays');
select tests.assert_eq((select count(*) from public.offices), 5::bigint, 'five offices');
select tests.assert_eq((select count(*) from public.service_catalog), 13::bigint, 'thirteen services');
select tests.assert_eq((select count(*) from public.facilities), 8::bigint, 'eight facilities');
select tests.assert_eq((select count(*) from public.advisories), 1::bigint, 'one advisory');
select tests.assert_eq((select count(*) from public.guides), 3::bigint, 'three guides');
select tests.assert_eq((select count(*) from public.guide_steps), 9::bigint, 'nine guide steps');
select tests.assert_eq((select count(*) from public.directory_entries), 6::bigint, 'six directory entries');
select tests.assert_eq(
  (select count(*) from public.public_facility_card),
  8::bigint,
  'all eight facilities are publicly visible'
);

select tests.assert_eq(
  (select er_status from public.public_facility_card where slug = 'cabadbaran-district'),
  'open',
  'district hospital is open'
);
select tests.assert_eq(
  (select er_status from public.public_facility_card where slug = 'duay-hospital'),
  'divert',
  'duay hospital is on divert'
);
select tests.assert_eq(
  (select er_status from public.public_facility_card where slug = 'city-health-office'),
  'unknown',
  'stale city health status is shown as unknown'
);
select tests.assert_true(
  (select open_now from public.public_facility_card where slug = 'cabadbaran-district'),
  'district hospital is open 24 hours'
);

\ir ../seed.sql

select tests.assert_eq((select count(*) from public.lgus), 1::bigint, 'seed is idempotent for LGU');
select tests.assert_eq((select count(*) from public.barangays), 3::bigint, 'seed is idempotent for barangays');
select tests.assert_eq((select count(*) from public.offices), 5::bigint, 'seed is idempotent for offices');
select tests.assert_eq((select count(*) from public.service_catalog), 13::bigint, 'seed is idempotent for services');
select tests.assert_eq((select count(*) from public.facilities), 8::bigint, 'seed is idempotent for facilities');
select tests.assert_eq((select count(*) from public.advisories), 1::bigint, 'seed is idempotent for advisories');
select tests.assert_eq((select count(*) from public.guides), 3::bigint, 'seed is idempotent for guides');
select tests.assert_eq((select count(*) from public.directory_entries), 6::bigint, 'seed is idempotent for directory');
select tests.assert_eq((select count(*) from public.units), 4::bigint, 'four response units seeded');
select tests.assert_true((select count(*) from public.sla_policies) >= 4, 'SLA defaults seeded');
select tests.assert_eq((select count(*) from public.cases), 0::bigint, 'no cases seeded');
