begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000001');

insert into public.lgus (slug, name, region, province)
values ('cabadbaran', 'Cabadbaran City', 'Caraga', 'Agusan del Norte');

insert into public.barangays (lgu_id, code, name, boundary_geojson)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'POB-01',
  'Poblacion 1',
  '{"type":"Polygon","coordinates":[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]]]}'::jsonb
);

insert into public.offices (lgu_id, org_type, kind, name, contact)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu',
  'command_center',
  'Cabadbaran Command Center',
  '{"phone":"+63 85 000 0000"}'::jsonb
);

insert into public.office_services (office_id, service_type)
values (
  (select id from public.offices where name = 'Cabadbaran Command Center'),
  'medical_transport'
);

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000001',
  (select id from public.lgus where slug = 'cabadbaran'),
  null,
  'lgu_admin'
);

select tests.assert_eq((select count(*) from public.lgus), 1::bigint, 'one LGU inserted');
select tests.assert_eq((select count(*) from public.barangays), 1::bigint, 'one barangay inserted');
select tests.assert_eq((select count(*) from public.offices), 1::bigint, 'one office inserted');
select tests.assert_eq((select count(*) from public.office_services), 1::bigint, 'one office service inserted');
select tests.assert_eq((select count(*) from public.staff_memberships), 1::bigint, 'one membership inserted');

do $$
begin
  begin
    insert into public.staff_memberships (user_id, lgu_id, office_id, role)
    values (
      '00000000-0000-0000-0000-000000000001',
      (select id from public.lgus where slug = 'cabadbaran'),
      null,
      'lgu_admin'
    );
    raise exception 'ASSERT FAILED: duplicate lgu-level membership accepted';
  exception when unique_violation then null;
  end;
end $$;

insert into public.lgus (slug, name)
values ('butuan', 'Butuan City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'butuan'),
  'lgu',
  'command_center',
  'Butuan Command Center'
);

do $$
begin
  begin
    insert into public.staff_memberships (user_id, lgu_id, office_id, role)
    values (
      '00000000-0000-0000-0000-000000000001',
      (select id from public.lgus where slug = 'cabadbaran'),
      (select id from public.offices where name = 'Butuan Command Center'),
      'office_staff'
    );
    raise exception 'ASSERT FAILED: cross-tenant office membership accepted';
  exception when foreign_key_violation then null;
  end;
end $$;

update public.lgus
set name = 'Cabadbaran City Updated'
where slug = 'cabadbaran';

select tests.assert_true(
  (select updated_at > created_at from public.lgus where slug = 'cabadbaran'),
  'updated_at advanced on update'
);

rollback;
