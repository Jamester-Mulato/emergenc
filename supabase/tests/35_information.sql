begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000031');
insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

do $$
begin
  begin
    insert into public.advisories (
      lgu_id, slug, title, body, starts_at, ends_at, status, published_at
    ) values (
      (select id from public.lgus where slug = 'cabadbaran'),
      'bad-window',
      'Bad advisory',
      'Ends before it starts.',
      now(),
      now() - interval '1 hour',
      'active',
      now()
    );
    raise exception 'ASSERT FAILED: advisory with reversed window accepted';
  exception when check_violation then null;
  end;
end $$;

do $$
begin
  begin
    insert into public.advisories (
      lgu_id, slug, title, body, status
    ) values (
      (select id from public.lgus where slug = 'cabadbaran'),
      'unpublished-active',
      'Unpublished advisory',
      'Missing published_at.',
      'active'
    );
    raise exception 'ASSERT FAILED: active advisory without published_at accepted';
  exception when check_violation then null;
  end;
end $$;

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
  (select count(*) from public.advisories),
  1::bigint,
  'one advisory inserted'
);

insert into public.guides (lgu_id, slug, title, category, status, published_at)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'cpr',
  'Hands-only CPR',
  'first_aid',
  'published',
  now()
);

insert into public.guide_steps (guide_id, position, title, body)
values (
  (select id from public.guides where slug = 'cpr'),
  0,
  'Check response',
  'Tap the shoulders and shout.'
);

do $$
begin
  begin
    insert into public.guide_steps (guide_id, position, title, body)
    values (
      (select id from public.guides where slug = 'cpr'),
      0,
      'Duplicate',
      'Same position.'
    );
    raise exception 'ASSERT FAILED: duplicate guide step position accepted';
  exception when unique_violation then null;
  end;
end $$;

insert into public.directory_entries (lgu_id, name, category, phone, status)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'City Health Office',
  'health',
  '+63 85 000 1000',
  'published'
);

do $$
begin
  begin
    insert into public.directory_entries (lgu_id, name, category, phone)
    values (
      (select id from public.lgus where slug = 'cabadbaran'),
      'Blank Phone',
      'health',
      '   '
    );
    raise exception 'ASSERT FAILED: blank directory phone accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.content_revisions (lgu_id, entity_type, entity_id, revision, snapshot, actor_id)
values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'advisory',
  (select id from public.advisories where slug = 'flood-watch'),
  1,
  '{"title":"Flood watch"}'::jsonb,
  '00000000-0000-0000-0000-000000000031'
);

insert into public.saved_guides (user_id, guide_id, pinned)
values (
  '00000000-0000-0000-0000-000000000031',
  (select id from public.guides where slug = 'cpr'),
  true
);

do $$
begin
  begin
    insert into public.saved_guides (user_id, guide_id)
    values (
      '00000000-0000-0000-0000-000000000031',
      (select id from public.guides where slug = 'cpr')
    );
    raise exception 'ASSERT FAILED: duplicate saved guide accepted';
  exception when unique_violation then null;
  end;
end $$;

select tests.assert_true(
  exists (
    select 1 from public.content_revisions
    where entity_type = 'advisory'
      and entity_id = (select id from public.advisories where slug = 'flood-watch')
  ),
  'publishing an advisory writes a content revision'
);

rollback;
