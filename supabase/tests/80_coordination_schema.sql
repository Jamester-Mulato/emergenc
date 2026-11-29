begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000081');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu',
  'command_center',
  'Cabadbaran Command Center'
);

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, severity, latitude, longitude
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000081',
  'citizen',
  'medical_transport',
  'major',
  9.1224,
  125.5347
);

select tests.assert_true(
  (select public_code from public.cases limit 1) ~ '^EMC-[0-9]{4}-[0-9]{6}$',
  'case code has the expected shape'
);

insert into public.units (lgu_id, office_id, call_sign, kind)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'Cabadbaran Command Center'),
  'AMB-01',
  'ambulance'
);

do $$
begin
  begin
    insert into public.case_offers (
      case_id, office_id, offered_at, expires_at
    ) values (
      (select id from public.cases limit 1),
      (select id from public.offices where name = 'Cabadbaran Command Center'),
      now(),
      now() - interval '1 second'
    );
    raise exception 'ASSERT FAILED: reversed offer window accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.case_assignments (case_id, office_id, primary_assignment)
values (
  (select id from public.cases limit 1),
  (select id from public.offices where name = 'Cabadbaran Command Center'),
  true
);

do $$
begin
  begin
    insert into public.case_assignments (case_id, office_id, primary_assignment)
    values (
      (select id from public.cases limit 1),
      (select id from public.offices where name = 'Cabadbaran Command Center'),
      true
    );
    raise exception 'ASSERT FAILED: second primary assignment accepted';
  exception when unique_violation then null;
  end;
end $$;

insert into public.unit_positions (unit_id, latitude, longitude)
values (
  (select id from public.units where call_sign = 'AMB-01'),
  9.1224,
  125.5347
);

select tests.assert_eq(
  (select count(*) from public.unit_positions),
  1::bigint,
  'position history inserted into the default partition'
);

insert into public.case_updates (case_id, author_type, author_id, kind, body)
values (
  (select id from public.cases limit 1),
  'system',
  null,
  'status',
  'Case created'
);

insert into public.case_events (case_id, event_type)
values ((select id from public.cases limit 1), 'created');

select tests.assert_eq(
  (select count(*) from public.case_updates),
  1::bigint,
  'case update inserted'
);
select tests.assert_eq(
  (select count(*) from public.case_events),
  1::bigint,
  'case event inserted'
);

do $$
begin
  begin
    insert into public.case_links (case_id, linked_case_id)
    values (
      (select id from public.cases limit 1),
      (select id from public.cases limit 1)
    );
    raise exception 'ASSERT FAILED: self-linked case accepted';
  exception when check_violation then null;
  end;
end $$;

rollback;
