begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000091');
insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');
insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu', 'cho_ems', 'Cabadbaran CHO'
);

insert into public.cases (
  lgu_id, citizen_id, origin, service_type, latitude, longitude
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '00000000-0000-0000-0000-000000000091',
  'citizen', 'medical_transport', 9.1224, 125.5347
);

do $$
begin
  begin
    insert into public.case_medical_snapshots (
      case_id, consented_at, expires_at
    ) values (
      (select id from public.cases limit 1),
      now(),
      now() - interval '1 day'
    );
    raise exception 'ASSERT FAILED: expired-before-consent snapshot accepted';
  exception when check_violation then null;
  end;
end $$;

do $$
begin
  begin
    insert into public.case_medical_snapshots (
      case_id, consented_at, revoked_at
    ) values (
      (select id from public.cases limit 1),
      now(),
      now() - interval '1 day'
    );
    raise exception 'ASSERT FAILED: revoked-before-consent snapshot accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.case_medical_snapshots (
  case_id, citizen_id, blood_type, allergies, consented_at
) values (
  (select id from public.cases limit 1),
  '00000000-0000-0000-0000-000000000091',
  'O+', array['Penicillin'], now()
);

do $$
begin
  begin
    insert into public.medical_access_grants (case_id, actor_id, reason)
    values (
      (select id from public.cases limit 1),
      '00000000-0000-0000-0000-000000000091',
      '   '
    );
    raise exception 'ASSERT FAILED: blank break-glass reason accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.medical_access_grants (case_id, actor_id, reason)
values (
  (select id from public.cases limit 1),
  '00000000-0000-0000-0000-000000000091',
  'Responder requested allergy list'
);

insert into public.data_access_log (
  actor_id, subject_user_id, entity_type, entity_id, reason
) values (
  '00000000-0000-0000-0000-000000000091',
  '00000000-0000-0000-0000-000000000091',
  'case_medical_snapshot',
  (select id from public.case_medical_snapshots limit 1),
  'Break-glass review'
);

insert into public.sla_policies (lgu_id, office_id, service_type, severity)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  null, 'medical_transport', 'major'
);

do $$
begin
  begin
    insert into public.sla_policies (lgu_id, office_id, service_type, severity)
    values (
      (select id from public.lgus where slug = 'cabadbaran'),
      null, 'medical_transport', 'major'
    );
    raise exception 'ASSERT FAILED: duplicate default SLA accepted';
  exception when unique_violation then null;
  end;
end $$;

select tests.assert_eq(
  (select count(*) from public.case_medical_snapshots),
  1::bigint,
  'one snapshot'
);
select tests.assert_eq(
  (select count(*) from public.medical_access_grants),
  1::bigint,
  'one grant'
);
select tests.assert_eq(
  (select count(*) from public.data_access_log),
  1::bigint,
  'one access log'
);

rollback;
