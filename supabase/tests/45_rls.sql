begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000051'),
  ('00000000-0000-0000-0000-000000000052'),
  ('00000000-0000-0000-0000-000000000053'),
  ('00000000-0000-0000-0000-000000000054'),
  ('00000000-0000-0000-0000-000000000055'),
  ('00000000-0000-0000-0000-000000000056');

insert into public.lgus (slug, name) values
  ('cabadbaran', 'Cabadbaran City'),
  ('butuan', 'Butuan City');

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'Cabadbaran CHO'),
  ((select id from public.lgus where slug = 'butuan'), 'lgu', 'cho_ems', 'Butuan CHO');

insert into public.staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000053',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran CHO'),
   'office_staff'),
  ('00000000-0000-0000-0000-000000000054',
   (select id from public.lgus where slug = 'butuan'),
   (select id from public.offices where name = 'Butuan CHO'),
   'office_staff'),
  ('00000000-0000-0000-0000-000000000055',
   (select id from public.lgus where slug = 'cabadbaran'),
   null,
   'verifier');

insert into public.citizen_profiles (user_id, home_lgu_id, display_name) values
  ('00000000-0000-0000-0000-000000000051',
   (select id from public.lgus where slug = 'cabadbaran'),
   'Citizen A'),
  ('00000000-0000-0000-0000-000000000052',
   (select id from public.lgus where slug = 'butuan'),
   'Citizen B')
on conflict (user_id) do update
set home_lgu_id = excluded.home_lgu_id,
    display_name = excluded.display_name;

insert into public.citizen_verifications (
  user_id, lgu_id, id_type, status, reviewed_at, expires_at
) values (
  '00000000-0000-0000-0000-000000000051',
  (select id from public.lgus where slug = 'cabadbaran'),
  'philsys',
  'approved',
  now(),
  now() + interval '24 months'
);

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, latitude, longitude,
  verification_status, last_verified_at, public_listing, provenance,
  status, published_at
) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'a-public',
   'A Public Hospital', 'hospital', 'public', 9.1224, 125.5347,
   'lgu_verified', now() - interval '5 days', true, 'field_survey',
   'published', now() - interval '5 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'a-draft',
   'A Draft Clinic', 'clinic', 'private', 9.1230, 125.5350,
   'unverified', null, true, null, 'draft', null),
  ((select id from public.lgus where slug = 'cabadbaran'), 'a-unverified',
   'A Unverified Clinic', 'clinic', 'private', 9.1240, 125.5360,
   'unverified', null, true, null, 'published', now() - interval '1 day'),
  ((select id from public.lgus where slug = 'butuan'), 'b-public',
   'B Public Hospital', 'hospital', 'public', 8.9475, 125.5406,
   'lgu_verified', now() - interval '5 days', true, 'field_survey',
   'published', now() - interval '5 days'),
  ((select id from public.lgus where slug = 'butuan'), 'b-draft',
   'B Draft Clinic', 'clinic', 'private', 8.9480, 125.5410,
   'unverified', null, true, null, 'draft', null);

insert into public.facility_status (facility_id, er_status, er_reported_at, er_expires_at)
select id, 'open', now() - interval '5 minutes', now() + interval '40 minutes'
from public.facilities
where slug in ('a-public', 'b-public', 'a-draft');

insert into public.facility_operators (facility_id, user_id, authorized_by)
values (
  (select id from public.facilities where slug = 'a-public'),
  '00000000-0000-0000-0000-000000000056',
  '00000000-0000-0000-0000-000000000055'
);

insert into public.saved_facilities (user_id, facility_id)
values (
  '00000000-0000-0000-0000-000000000051',
  (select id from public.facilities where slug = 'a-public')
);

-- Anonymous can read published, verified facilities from any LGU.
set local role anon;
select tests.assert_eq(
  (select count(*) from public.facilities),
  2::bigint,
  'anonymous sees only published verified facilities'
);
reset role;

select tests.assert_true(
  not has_table_privilege('anon', 'public.citizen_profiles', 'select'),
  'anonymous has no citizen profile privilege'
);

-- Citizen sees own profile and saved facility only.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000051');
select tests.assert_eq(
  (select count(*) from public.citizen_profiles),
  1::bigint,
  'citizen sees only own profile'
);
select tests.assert_eq(
  (select count(*) from public.saved_facilities),
  1::bigint,
  'citizen sees own saved facility'
);
select tests.assert_eq(
  (select count(*) from public.citizen_profiles
   where user_id = '00000000-0000-0000-0000-000000000052'),
  0::bigint,
  'citizen cannot see another citizen profile'
);

do $$
declare
  affected integer;
begin
  update public.facilities
  set name = 'Hacked'
  where slug = 'a-public';
  get diagnostics affected = row_count;
  if affected <> 0 then
    raise exception 'ASSERT FAILED: citizen updated a facility';
  end if;
end $$;

reset role;

-- LGU staff see their own tenant, including drafts, but not another tenant's draft.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000053');
select tests.assert_eq(
  (select count(*) from public.facilities where slug = 'a-draft'),
  1::bigint,
  'LGU A staff sees own draft'
);
select tests.assert_eq(
  (select count(*) from public.facilities where slug = 'b-draft'),
  0::bigint,
  'LGU A staff cannot see LGU B draft'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000054');
select tests.assert_eq(
  (select count(*) from public.facilities where slug = 'b-draft'),
  1::bigint,
  'LGU B staff sees own draft'
);
select tests.assert_eq(
  (select count(*) from public.facilities where slug = 'a-draft'),
  0::bigint,
  'LGU B staff cannot see LGU A draft'
);
reset role;

-- Facility operator can update its own status, not another facility's.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000056');
do $$
declare
  affected integer;
begin
  update public.facility_status
  set note = 'operator update'
  where facility_id = (select id from public.facilities where slug = 'a-public');
  get diagnostics affected = row_count;
  if affected <> 1 then
    raise exception 'ASSERT FAILED: operator could not update own status';
  end if;

  update public.facility_status
  set note = 'cross tenant update'
  where facility_id = (select id from public.facilities where slug = 'b-public');
  get diagnostics affected = row_count;
  if affected <> 0 then
    raise exception 'ASSERT FAILED: operator updated another facility';
  end if;
end $$;
reset role;

-- Verifier can write a verification for its LGU; a plain office staff cannot.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000055');
insert into public.facility_verifications (
  facility_id, lgu_id, status, scope, source, verified_by, verified_at,
  next_review_at
) values (
  (select id from public.facilities where slug = 'a-public'),
  (select id from public.lgus where slug = 'cabadbaran'),
  'approved',
  'structural',
  'phone_confirmation',
  '00000000-0000-0000-0000-000000000055',
  now(),
  now() + interval '180 days'
);
select tests.assert_eq(
  (select count(*) from public.facility_verifications),
  1::bigint,
  'verifier inserted a verification'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000054');
do $$
begin
  begin
    insert into public.facility_verifications (
      facility_id, lgu_id, status, scope, source, verified_by, verified_at
    ) values (
      (select id from public.facilities where slug = 'b-public'),
      (select id from public.lgus where slug = 'butuan'),
      'approved',
      'structural',
      'phone_confirmation',
      '00000000-0000-0000-0000-000000000054',
      now()
    );
    raise exception 'ASSERT FAILED: non-verifier inserted a verification';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

-- Facility operator can read only public status rows, not draft-facility rows.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000056');
select tests.assert_eq(
  (select count(*) from public.facility_status),
  2::bigint,
  'operator sees public status rows but not draft-facility rows'
);
reset role;

rollback;
