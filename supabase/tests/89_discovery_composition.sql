begin;

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000171', '+63 917 000 0171'),
  ('00000000-0000-0000-0000-000000000172', '+63 917 000 0172');

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.offices (lgu_id, org_type, kind, name)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'lgu', 'cho_ems', 'CHO'
);

insert into public.staff_memberships (user_id, lgu_id, office_id, role)
values (
  '00000000-0000-0000-0000-000000000171',
  (select id from public.lgus where slug = 'cabadbaran'),
  (select id from public.offices where name = 'CHO'),
  'verifier'
);

insert into public.assistance_sources (lgu_id, name, url, source_type)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'DSWD Field Office XIII',
  'https://www.dswd.gov.ph/',
  'agency_website'
);

-- A discovered, published programme is not citizen-visible until an officer
-- verifies it.
insert into public.assistance_programmes (
  lgu_id, slug, name, summary, status, published_at, trust_state,
  source_id, source_url, last_checked_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'aics',
  'AICS',
  'Crisis assistance.',
  'published',
  now(),
  'discovered',
  (select id from public.assistance_sources where name = 'DSWD Field Office XIII'),
  'https://www.dswd.gov.ph/aics/',
  now()
);

-- LGU-verified requires evidence.
do $$
begin
  begin
    insert into public.assistance_programmes (
      lgu_id, slug, name, status, published_at, trust_state
    ) values (
      (select id from public.lgus where slug = 'cabadbaran'),
      'no-evidence',
      'No evidence',
      'published',
      now(),
      'lgu_verified'
    );
    raise exception 'expected a check violation for lgu_verified without evidence';
  exception
    when check_violation then null;
  end;
end $$;

select tests.assert_eq(
  (
    select count(*) from public.assistance_programmes
    where trust_state = 'discovered'
  ),
  1::bigint,
  'discovered programme can be stored for review'
);

-- Citizens do not see discovered items.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000172');
select tests.assert_eq(
  (select count(*) from public.public_assistance_programme),
  0::bigint,
  'discovered programme is hidden from citizens'
);
reset role;

-- The officer sees the candidate.
set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000171');
select tests.assert_eq(
  (
    select count(*) from public.assistance_programmes
    where trust_state = 'discovered'
  ),
  1::bigint,
  'officer sees the discovered candidate'
);
reset role;

-- Verify and publish it, then the citizen sees it with provenance.
update public.assistance_programmes
set trust_state = 'lgu_verified',
    verified_by = '00000000-0000-0000-0000-000000000171',
    verified_at = now()
where slug = 'aics';

insert into public.assistance_requirements (programme_id, label, position)
values (
  (select id from public.assistance_programmes where slug = 'aics'),
  'Barangay certification',
  0
);

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000172');
select tests.assert_eq(
  (select count(*) from public.public_assistance_programme),
  1::bigint,
  'verified published programme is visible'
);
select tests.assert_eq(
  (select effective_trust_state from public.public_assistance_programme limit 1),
  'lgu_verified',
  'fresh verified programme keeps its trust state'
);
select tests.assert_eq(
  (select count(*) from public.assistance_requirements),
  1::bigint,
  'citizen can read requirements of a published programme'
);
reset role;

-- A stale check downgrades presentation without rewriting the record.
update public.assistance_programmes
set last_checked_at = now() - interval '400 days'
where slug = 'aics';

select tests.assert_eq(
  (select effective_trust_state from public.public_assistance_programme limit 1),
  'stale',
  'old programme is presented as stale'
);

-- Manifest: one published per LGU, drafts never public.
insert into public.app_manifests (lgu_id, version, status, document, published_at)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '2026.11.29-1',
  'published',
  '{"schemaVersion":1,"screens":[{"key":"care","sections":[{"type":"facility_search"}]}]}'::jsonb,
  now()
);

do $$
begin
  begin
    insert into public.app_manifests (lgu_id, version, status, document, published_at)
    values (
      (select id from public.lgus where slug = 'cabadbaran'),
      '2026.11.29-2',
      'published',
      '{}'::jsonb,
      now()
    );
    raise exception 'expected a unique violation for a second published manifest';
  exception
    when unique_violation then null;
  end;
end $$;

insert into public.app_manifests (lgu_id, version, status, document)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  '2026.11.29-3',
  'draft',
  '{}'::jsonb
);

set local role anon;
select tests.assert_eq(
  (select count(*) from public.public_app_manifest),
  1::bigint,
  'anonymous app reads exactly the published manifest'
);
select tests.assert_eq(
  (select version from public.public_app_manifest limit 1),
  '2026.11.29-1',
  'anonymous app cannot read the draft manifest'
);
reset role;

select tests.assert_eq(
  (select count(*) from public.app_components where key = 'facility_map'),
  1::bigint,
  'component registry is seeded'
);

-- Routing cache: valid rows read, expired rows ignored.
insert into public.route_cache (
  origin_lat, origin_lng, destination_lat, destination_lng,
  geometry, distance_m, duration_s, fetched_at, expires_at
) values
  (
    9.1200, 125.5300, 9.1231, 125.5340,
    '{"type":"LineString","coordinates":[[125.53,9.12],[125.534,9.1231]]}'::jsonb,
    850, 240, now(), now() + interval '1 hour'
  ),
  (
    9.1000, 125.5000, 9.1231, 125.5340,
    '{"type":"LineString","coordinates":[[125.5,9.1],[125.534,9.1231]]}'::jsonb,
    4200, 900, now() - interval '2 hours', now() - interval '1 hour'
  );

set local role authenticated;
select tests.set_user('00000000-0000-0000-0000-000000000172');
do $$
begin
  begin
    perform count(*) from public.route_cache;
    raise exception 'expected route_cache select to be denied';
  exception
    when insufficient_privilege then null;
  end;
end $$;
reset role;

rollback;
