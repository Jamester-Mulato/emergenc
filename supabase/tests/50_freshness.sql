begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000061');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu',
  'cho_ems',
  'Cabadbaran CHO'
);

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000061',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Cabadbaran CHO'),
  'office_staff'
);

insert into public.service_catalog (code, label, category, citizen_visible, sort_order)
values
  ('er', 'Emergency room', 'care', true, 10),
  ('xray', 'X-ray', 'diagnostics', true, 20);

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, address_line, latitude, longitude,
  open_24, office_id, verification_status, last_verified_at, public_listing,
  provenance, status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'cabadbaran-district',
  'Cabadbaran District Hospital',
  'hospital',
  'public',
  'Poblacion 1, Cabadbaran City',
  9.1224,
  125.5347,
  true,
  (select id from public.offices where name = 'Cabadbaran CHO'),
  'lgu_verified_with_live_status',
  now() - interval '10 days',
  true,
  'field_survey',
  'published',
  now() - interval '10 days'
);

insert into public.facility_services (facility_id, service_code, state)
values
  ((select id from public.facilities where slug = 'cabadbaran-district'), 'er', 'available'),
  ((select id from public.facilities where slug = 'cabadbaran-district'), 'xray', 'limited');

insert into public.facility_status (
  facility_id, er_status, er_reported_at, er_expires_at, er_source
) values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'open',
  now() - interval '5 minutes',
  now() + interval '40 minutes',
  'facility_operator'
);

insert into public.facility_contacts (facility_id, kind, phone, is_emergency)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'er',
  '+63 85 000 1111',
  true
);

insert into public.facility_accreditations (facility_id, type, number, issuer, status)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'philhealth',
  'PH-123',
  'PhilHealth',
  'active'
);

insert into public.facility_public_info (facility_id, section, label, body)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'visit',
  'Visiting hours',
  '8:00 AM to 8:00 PM'
);

set local role anon;

select tests.assert_eq(
  (select er_status from public.public_facility_card where slug = 'cabadbaran-district'),
  'open',
  'fresh ER status is open'
);
select tests.assert_eq(
  (select er_freshness from public.public_facility_card where slug = 'cabadbaran-district'),
  'fresh',
  'fresh ER status is marked fresh'
);
select tests.assert_eq(
  (select er_label from public.public_facility_card where slug = 'cabadbaran-district'),
  'ER open',
  'fresh ER label'
);
select tests.assert_true(
  (select open_now from public.public_facility_card where slug = 'cabadbaran-district'),
  '24-hour facility is open'
);
select tests.assert_true(
  (select top_services -> 0 ->> 'code' = 'er'
   from public.public_facility_card where slug = 'cabadbaran-district'),
  'top services include ER'
);
select tests.assert_eq(
  (select jsonb_array_length(contacts) from public.public_facility_detail where slug = 'cabadbaran-district'),
  1,
  'detail exposes one contact'
);
select tests.assert_eq(
  (select jsonb_array_length(public_info) from public.public_facility_detail where slug = 'cabadbaran-district'),
  1,
  'detail exposes public info'
);

reset role;

insert into public.facility_hour_exceptions (facility_id, exception_date, closed, reason)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  (now() at time zone 'Asia/Manila')::date,
  true,
  'Holiday'
);

set local role anon;
select tests.assert_true(
  not (select open_now from public.public_facility_card where slug = 'cabadbaran-district'),
  'closed exception overrides 24-hour open flag'
);
reset role;

-- Fixture: bypass the integrity trigger to create a genuinely expired row.
set session_replication_role = replica;

update public.facility_status
set er_status = 'divert',
    er_reported_at = now() - interval '2 hours',
    er_expires_at = now() - interval '1 hour'
where facility_id = (select id from public.facilities where slug = 'cabadbaran-district');

set session_replication_role = origin;

set local role anon;
select tests.assert_eq(
  (select er_status from public.public_facility_card where slug = 'cabadbaran-district'),
  'unknown',
  'stale ER status is not shown as current'
);
select tests.assert_eq(
  (select er_freshness from public.public_facility_card where slug = 'cabadbaran-district'),
  'stale',
  'stale ER status is marked stale'
);
select tests.assert_true(
  (select er_label ilike '%call to confirm%'
   from public.public_facility_card where slug = 'cabadbaran-district'),
  'stale ER label tells the citizen to call'
);
reset role;

select tests.assert_true(
  not exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'facility_status'
      and column_name = 'override_status'
  ),
  'no command override path exists on facility status'
);

select tests.assert_true(
  exists (
    select 1 from information_schema.views
    where table_schema = 'public'
      and table_name = 'operator_facility_status'
  ),
  'operator projection exists'
);

select tests.assert_true(
  not exists (
    select 1 from information_schema.views
    where table_schema = 'public'
      and table_name = 'responder_facility_status'
  ),
  'responder projection is gone'
);

select tests.assert_true(
  not has_table_privilege('anon', 'public.lgu_facility_admin', 'select'),
  'anonymous has no LGU admin view privilege'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000061');
select tests.assert_eq(
  (select count(*) from public.lgu_facility_admin where slug = 'cabadbaran-district'),
  1::bigint,
  'LGU staff sees the facility in the admin view'
);
select tests.assert_eq(
  (select count(*) from public.operator_facility_status where id = (
    select id from public.facilities where slug = 'cabadbaran-district'
  )),
  1::bigint,
  'operator view exposes the operational facility'
);
reset role;

rollback;
