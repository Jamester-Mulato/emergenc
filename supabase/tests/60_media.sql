-- Media resources for approved emergency instructional material.
do $$
declare
  v_admin uuid := '11111111-1111-4111-8111-111111111111';
  v_media uuid;
  v_history integer;
begin
  insert into auth.users (id, email)
  values (v_admin, 'admin@emergenc.local')
  on conflict (id) do nothing;

  insert into public.profiles (user_id, full_name, email, account_role)
  values (v_admin, 'CHO Administrator', 'admin@emergenc.local', 'lgu_admin')
  on conflict (user_id) do nothing;

  insert into public.media_resources
    (title, emergency_category, media_type, review_status)
  values ('Draft CPR video', 'cpr', 'video', 'pending')
  returning media_id into v_media;

  perform tests.assert_true(v_media is not null, 'pending media inserts');

  perform tests.assert_raises(
    $sql$
      insert into public.media_resources
        (title, emergency_category, media_type, review_status)
      values ('Approved Without Reviewer', 'cpr', 'video', 'approved')
    $sql$,
    'approved media requires reviewer and review date'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.media_resources
        (title, emergency_category, media_type, review_status, offline_allowed)
      values ('Offline Without Licence', 'cpr', 'video', 'pending', true)
    $sql$,
    'offline media requires licensing permission'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.media_resources
        (title, emergency_category, media_type, review_status,
         licensing_permission, offline_allowed)
      values ('Offline Without File', 'cpr', 'video', 'pending',
              'CC BY 4.0', true)
    $sql$,
    'offline media requires a file location and checksum'
  );

  perform tests.set_user(v_admin);
  update public.media_resources
  set review_status = 'approved',
      reviewer = v_admin,
      reviewed_at = now(),
      source_url = 'https://example.org/cpr',
      licensing_permission = 'CC BY 4.0',
      file_location = 'media/cpr.mp4',
      sha256 = repeat('a', 64),
      offline_allowed = true
  where media_id = v_media;

  select count(*) into v_history
  from public.verification_history
  where record_id = v_media and record_type = 'media';

  perform tests.assert_true(
    v_history >= 2,
    'media insert and review change are audited'
  );

  perform tests.assert_true(
    not has_table_privilege('authenticated', 'public.media_resources', 'DELETE'),
    'clients cannot delete media records'
  );
end $$;
