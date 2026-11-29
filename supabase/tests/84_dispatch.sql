begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000121'),
  ('00000000-0000-0000-0000-000000000122'),
  ('00000000-0000-0000-0000-000000000123'),
  ('00000000-0000-0000-0000-000000000124');

update auth.users set phone = '+63 917 000 0121'
where id = '00000000-0000-0000-0000-000000000121';

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.barangays (lgu_id, code, name, boundary_geojson)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'POB-01', 'Poblacion 1',
  '{"type":"Polygon","coordinates":[[[125.515,9.105],[125.535,9.105],[125.535,9.130],[125.515,9.130],[125.515,9.105]]]}'::jsonb
);

insert into public.offices (lgu_id, org_type, kind, name) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center', 'Command'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems', 'CHO');

insert into public.office_services (office_id, service_type) values
  ((select id from public.offices where name = 'Command'), 'medical_transport'),
  ((select id from public.offices where name = 'CHO'), 'medical_transport');

insert into public.staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000122',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Command'),
   'command_dispatcher'),
  ('00000000-0000-0000-0000-000000000123',
   (select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'CHO'),
   'office_staff');

insert into public.units (lgu_id, office_id, call_sign, kind)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'CHO'),
  'AMB-01', 'ambulance'
);

insert into public.unit_crew (unit_id, user_id, role)
values (
  (select id from public.units where call_sign = 'AMB-01'),
  '00000000-0000-0000-0000-000000000124',
  'medic'
);

insert into public.sla_policies (lgu_id, service_type, severity)
values ((select id from public.lgus where slug = 'cabadbaran'), 'medical_transport', 'major');

-- Happy path: two offers, accept one, move to resolution.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport',
  p_severity => 'major',
  p_description => 'dispatch flow',
  p_latitude => 9.1224,
  p_longitude => 125.5347
);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000122');
select public.offer_case(
  (select id from public.cases where description = 'dispatch flow'),
  (select id from public.offices where name = 'CHO'),
  (select id from public.units where call_sign = 'AMB-01'),
  60
);
select public.offer_case(
  (select id from public.cases where description = 'dispatch flow'),
  (select id from public.offices where name = 'Command'),
  null,
  60
);
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'dispatch flow'),
  'dispatching',
  'case is dispatching with pending offers'
);
select tests.assert_eq(
  (select count(*) from public.case_offers
   where case_id = (select id from public.cases where description = 'dispatch flow')
     and status = 'pending'),
  2::bigint,
  'two offers pending'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000123');
select public.accept_offer((
  select o.id
  from public.case_offers o
  join public.offices f on f.id = o.office_id
  where o.case_id = (select id from public.cases where description = 'dispatch flow')
    and f.name = 'CHO'
));
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'dispatch flow'),
  'assigned',
  'accepting an offer assigns the case'
);
select tests.assert_eq(
  (select status from public.units where call_sign = 'AMB-01'),
  'assigned',
  'unit becomes assigned'
);
select tests.assert_eq(
  (select count(*) from public.case_offers
   where case_id = (select id from public.cases where description = 'dispatch flow')
     and status = 'cancelled'),
  1::bigint,
  'sibling offer cancelled'
);
select tests.assert_true(
  (select count(*) from public.notifications
   where user_id = '00000000-0000-0000-0000-000000000121') >= 1,
  'citizen notified of assignment'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000123');
select public.transition_case(
  (select id from public.cases where description = 'dispatch flow'), 'en_route');
select public.transition_case(
  (select id from public.cases where description = 'dispatch flow'), 'on_scene');
select public.transition_case(
  (select id from public.cases where description = 'dispatch flow'), 'handed_over');
select public.transition_case(
  (select id from public.cases where description = 'dispatch flow'), 'resolved');
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'dispatch flow'),
  'resolved',
  'case resolved'
);
select tests.assert_true(
  (select arrived_at is not null and resolved_at is not null
   from public.cases where description = 'dispatch flow'),
  'arrival and resolution timestamps set'
);
select tests.assert_eq(
  (select status from public.units where call_sign = 'AMB-01'),
  'available',
  'unit freed on resolution'
);
select tests.assert_eq(
  (select count(*) from public.case_assignments
   where case_id = (select id from public.cases where description = 'dispatch flow')
     and ended_at is null),
  0::bigint,
  'assignment ended on resolution'
);

-- Decline path.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'major',
  p_description => 'decline flow', p_latitude => 9.1224, p_longitude => 125.5347);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000122');
select public.offer_case(
  (select id from public.cases where description = 'decline flow'),
  (select id from public.offices where name = 'CHO'), null, 60);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000123');
select public.decline_offer((
  select id from public.case_offers
  where case_id = (select id from public.cases where description = 'decline flow')
), 'No unit available');
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'decline flow'),
  'triaged',
  'declined last offer returns case to triage'
);
select tests.assert_eq(
  (select escalation_level from public.cases where description = 'decline flow'),
  1::smallint,
  'decline escalates the case'
);

-- Expiry path.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'major',
  p_description => 'expiry flow', p_latitude => 9.1224, p_longitude => 125.5347);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000122');
select public.offer_case(
  (select id from public.cases where description = 'expiry flow'),
  (select id from public.offices where name = 'CHO'), null, 15);
reset role;

update public.case_offers
set offered_at = now() - interval '2 minutes',
    expires_at = now() - interval '1 minute'
where case_id = (select id from public.cases where description = 'expiry flow');

select public.expire_offers();

select tests.assert_eq(
  (select status from public.case_offers
   where case_id = (select id from public.cases where description = 'expiry flow')),
  'expired',
  'offer expired'
);
select tests.assert_eq(
  (select status from public.cases where description = 'expiry flow'),
  'triaged',
  'expired offer returns case to triage'
);
select tests.assert_eq(
  (select escalation_level from public.cases where description = 'expiry flow'),
  1::smallint,
  'expired offer escalates'
);

-- Command override.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'major',
  p_description => 'override flow', p_latitude => 9.1224, p_longitude => 125.5347);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000122');
select public.assign_case(
  (select id from public.cases where description = 'override flow'),
  (select id from public.offices where name = 'CHO'),
  (select id from public.units where call_sign = 'AMB-01'),
  'Command override');
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'override flow'),
  'assigned',
  'command override assigns directly'
);
select tests.assert_eq(
  (select status from public.units where call_sign = 'AMB-01'),
  'assigned',
  'unit assigned by override'
);

-- Cancel path.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'minor',
  p_description => 'cancel flow', p_latitude => 9.1224, p_longitude => 125.5347);
select public.cancel_case(
  (select id from public.cases where description = 'cancel flow'),
  'No longer needed');
reset role;

select tests.assert_eq(
  (select status from public.cases where description = 'cancel flow'),
  'cancelled',
  'citizen can cancel own case'
);

-- Expired offer cannot be accepted.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'minor',
  p_description => 'expired accept', p_latitude => 9.1224, p_longitude => 125.5347);
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000122');
select public.offer_case(
  (select id from public.cases where description = 'expired accept'),
  (select id from public.offices where name = 'CHO'), null, 15);
reset role;

update public.case_offers
set offered_at = now() - interval '2 minutes',
    expires_at = now() - interval '1 minute'
where case_id = (select id from public.cases where description = 'expired accept');

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000123');
do $$
begin
  begin
    perform public.accept_offer((
      select id from public.case_offers
      where case_id = (select id from public.cases where description = 'expired accept')
    ));
    raise exception 'ASSERT FAILED: expired offer accepted';
  exception when raise_exception then null;
  end;
end $$;
reset role;

-- SLA breach is written once.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000121');
select * from public.create_case(
  p_service_type => 'medical_transport', p_severity => 'major',
  p_description => 'sla flow', p_latitude => 9.1224, p_longitude => 125.5347);
reset role;

update public.cases
set ack_due_at = now() - interval '1 minute'
where description = 'sla flow';

select tests.assert_eq(public.check_sla_breaches(), 1, 'first SLA sweep writes one breach');
select tests.assert_eq(public.check_sla_breaches(), 0, 'second SLA sweep is idempotent');

rollback;
