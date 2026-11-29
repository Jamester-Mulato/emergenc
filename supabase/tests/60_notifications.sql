begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000071'),
  ('00000000-0000-0000-0000-000000000072'),
  ('00000000-0000-0000-0000-000000000073');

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
  '00000000-0000-0000-0000-000000000073',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Cabadbaran CHO'),
  'office_staff'
);

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, latitude, longitude,
  verification_status, last_verified_at, public_listing, provenance,
  status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'cabadbaran-district',
  'Cabadbaran District Hospital',
  'hospital',
  'public',
  9.1224,
  125.5347,
  'lgu_verified_with_live_status',
  now() - interval '10 days',
  true,
  'field_survey',
  'published',
  now() - interval '10 days'
);

insert into public.facility_operators (facility_id, user_id, authorized_by)
values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  '00000000-0000-0000-0000-000000000072',
  '00000000-0000-0000-0000-000000000073'
);

insert into public.saved_facilities (user_id, facility_id)
values (
  '00000000-0000-0000-0000-000000000071',
  (select id from public.facilities where slug = 'cabadbaran-district')
);

insert into public.facility_status (
  facility_id, er_status, er_reported_at, er_expires_at, er_source
) values (
  (select id from public.facilities where slug = 'cabadbaran-district'),
  'open',
  now() - interval '5 minutes',
  now() + interval '40 minutes',
  'facility_operator'
);

select tests.assert_eq(
  (select count(*) from public.facility_status_events),
  1::bigint,
  'initial status wrote one event'
);

update public.facility_status
set er_status = 'divert'
where facility_id = (select id from public.facilities where slug = 'cabadbaran-district');

select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000071'),
  1::bigint,
  'saved user notified of ER status change'
);

select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000072'),
  0::bigint,
  'unsaved operator not notified of status change'
);

select tests.assert_eq(
  (select count(*) from public.notification_outbox where channel = 'push'),
  1::bigint,
  'push outbox row written'
);

select tests.assert_eq(
  (select count(*) from public.facility_status_events where event_type = 'report'),
  2::bigint,
  'status change wrote a second report event'
);

update public.facility_status
set er_reported_at = now() - interval '2 hours',
    er_expires_at = now() - interval '1 hour'
where facility_id = (select id from public.facilities where slug = 'cabadbaran-district');

select private.mark_stale_facility_status();

select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000072'
     and kind = 'facility_stale'),
  1::bigint,
  'operator notified when status goes stale'
);

select private.mark_stale_facility_status();

select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000072'
     and kind = 'facility_stale'),
  1::bigint,
  'stale sweep does not repeat notifications'
);

select tests.assert_true(
  exists (
    select 1 from public.facility_status
    where facility_id = (select id from public.facilities where slug = 'cabadbaran-district')
      and er_status = 'unknown'
      and er_source = 'stale'
  ),
  'stale sweep clears the current ER status'
);

insert into public.advisories (
  lgu_id, slug, title, body, level, status, starts_at, ends_at, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'flood-watch',
  'Flood watch',
  'Avoid the riverbank.',
  'watch',
  'active',
  now() - interval '1 hour',
  now() + interval '6 hours',
  now() - interval '1 hour'
);

select tests.assert_eq(
  (select count(*) from public.content_revisions where entity_type = 'advisory'),
  1::bigint,
  'publishing an advisory writes a content revision'
);

insert into public.citizen_verifications (
  user_id, lgu_id, id_type, status
) values (
  '00000000-0000-0000-0000-000000000071',
  (select id from public.lgus where slug = 'cabadbaran'),
  'philsys',
  'pending'
);

update public.citizen_verifications
set status = 'approved',
    reviewed_by = '00000000-0000-0000-0000-000000000073',
    reviewed_at = now(),
    expires_at = now() + interval '24 months'
where user_id = '00000000-0000-0000-0000-000000000071';

select tests.assert_eq(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000071'
     and kind = 'verification'),
  1::bigint,
  'verification decision notifies the citizen'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000071');
select tests.assert_eq(
  (select count(*) from public.notifications),
  2::bigint,
  'citizen sees only own notifications'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000072');
select tests.assert_eq(
  (select count(*) from public.notifications),
  1::bigint,
  'operator sees only own stale notification'
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000073');
select tests.assert_eq(
  (select count(*) from public.notifications),
  0::bigint,
  'staff without a notification sees none'
);
reset role;

rollback;
