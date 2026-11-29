begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000021');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.barangays (lgu_id, code, name)
values ((select id from public.lgus where slug = 'cabadbaran'), 'POB-01', 'Poblacion 1');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu',
  'cho_ems',
  'City Health Office'
);

insert into public.service_catalog (code, label, category, citizen_visible, sort_order)
values ('er', 'Emergency room', 'care', true, 10);

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, operator_name, facility_level,
  barangay_id, latitude, longitude, entrance_latitude, entrance_longitude,
  phone, emergency_phone, open_24, office_id, verification_status,
  last_verified_at, next_review_at, verified_by, public_listing, provenance,
  status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'cabadbaran-district',
  'Cabadbaran District Hospital',
  'hospital',
  'public',
  'Cabadbaran City',
  'level_2',
  (select id from public.barangays where code = 'POB-01'),
  9.1224,
  125.5347,
  9.1226,
  125.5350,
  '+63 85 000 1000',
  '+63 85 000 1111',
  true,
  (select id from public.offices where name = 'City Health Office'),
  'lgu_verified_with_live_status',
  now() - interval '10 days',
  now() + interval '170 days',
  '00000000-0000-0000-0000-000000000021',
  true,
  'field_survey',
  'published',
  now() - interval '10 days'
);

select tests.assert_eq(
  (select count(*) from public.facilities),
  1::bigint,
  'one facility inserted'
);

do $$
begin
  begin
    insert into public.facilities (
      lgu_id, slug, name, kind, ownership, latitude, longitude
    ) values (
      (select id from public.lgus where slug = 'cabadbaran'),
      'bad-ownership',
      'Bad Ownership Clinic',
      'clinic',
      'charity',
      9.12,
      125.53
    );
    raise exception 'ASSERT FAILED: invalid ownership accepted';
  exception when check_violation then null;
  end;
end $$;

do $$
begin
  begin
    insert into public.facility_hours (
      facility_id, day_of_week, opens_at, closes_at
    ) values (
      (select id from public.facilities where slug = 'cabadbaran-district'),
      1,
      '17:00',
      '09:00'
    );
    raise exception 'ASSERT FAILED: reversed hours accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.facility_status (
  facility_id, er_status, ambulance_status, er_source
) values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'open',
  'available',
  'facility_operator'
);

select tests.assert_true(
  (select er_reported_at is not null and er_expires_at > now()
   from public.facility_status),
  'status defaults fill ER timestamps'
);

select tests.assert_true(
  (select ambulance_reported_at is not null and ambulance_expires_at > now()
   from public.facility_status),
  'status defaults fill ambulance timestamps'
);

-- Backdated timestamps are a fixture, not an API path: the status trigger is
-- bypassed here so stale presentation can be tested. The public API cannot
-- create this row (see tests/90_status_integrity.sql).
set session_replication_role = replica;

update public.facility_status
set er_status = 'divert',
    er_reported_at = now() - interval '2 hours',
    er_expires_at = now() - interval '1 hour'
where facility_id = (select id from public.facilities where slug = 'cabadbaran-district');

set session_replication_role = origin;

select tests.assert_true(
  (select er_expires_at < now() from public.facility_status),
  'stale ER status is storable and visible as stale'
);

insert into public.facility_operators (facility_id, user_id, authorized_by)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  '00000000-0000-0000-0000-000000000021',
  '00000000-0000-0000-0000-000000000021'
);

do $$
begin
  begin
    insert into public.facility_operators (facility_id, user_id)
    values (
      (select id from public.facilities where slug = 'cabadbaran-district'),
      '00000000-0000-0000-0000-000000000021'
    );
    raise exception 'ASSERT FAILED: duplicate facility operator accepted';
  exception when unique_violation then null;
  end;
end $$;

insert into public.saved_facilities (user_id, facility_id)
values (
  '00000000-0000-0000-0000-000000000021',
  (select id from public.facilities where slug = 'cabadbaran-district')
);

do $$
begin
  begin
    insert into public.saved_facilities (user_id, facility_id)
    values (
      '00000000-0000-0000-0000-000000000021',
      (select id from public.facilities where slug = 'cabadbaran-district')
    );
    raise exception 'ASSERT FAILED: duplicate saved facility accepted';
  exception when unique_violation then null;
  end;
end $$;

select tests.assert_eq(
  (select count(*) from public.saved_facilities),
  1::bigint,
  'one saved facility'
);

rollback;
