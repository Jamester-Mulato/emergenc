begin;

insert into auth.users (id) values
  ('00000000-0000-0000-0000-000000000151'),
  ('00000000-0000-0000-0000-000000000152'),
  ('00000000-0000-0000-0000-000000000153');

update auth.users set phone = '+63 917 000 0151'
where id = '00000000-0000-0000-0000-000000000151';

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu', 'command_center', 'Command'
);

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000152',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Command'),
  'command_dispatcher'
);

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, severity, latitude, longitude
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000151',
  'citizen', 'medical_transport', 'critical', 9.1224, 125.5347
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000151');
select public.set_case_dispatch(
  (select id from public.cases limit 1),
  '911',
  'call',
  '911-REF-2026-000142'
);
reset role;

select tests.assert_eq(
  (select dispatch_owner from public.cases limit 1),
  '911',
  'citizen can mark the case as a 911 referral'
);
select tests.assert_eq(
  (select external_ref from public.cases limit 1),
  '911-REF-2026-000142',
  '911 reference stored'
);
select tests.assert_true(
  exists (
    select 1 from public.case_updates
    where body like '911 is the dispatch owner%'
  ),
  'citizen sees the 911-first update'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000153');
do $$
begin
  begin
    perform public.set_case_dispatch(
      (select id from public.cases limit 1),
      'lgu'
    );
    raise exception 'ASSERT FAILED: outsider changed dispatch owner';
  exception when raise_exception then null;
  end;
end $$;
reset role;

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000152');
select public.set_case_dispatch(
  (select id from public.cases limit 1),
  'lgu',
  'app',
  null
);
reset role;

select tests.assert_eq(
  (select dispatch_owner from public.cases limit 1),
  'lgu',
  'command can reassign coordination ownership'
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000152');
do $$
begin
  begin
    perform public.set_case_dispatch(
      (select id from public.cases limit 1),
      'psap'
    );
    raise exception 'ASSERT FAILED: invalid dispatch owner accepted';
  exception when raise_exception then null;
  end;
end $$;
reset role;

rollback;
