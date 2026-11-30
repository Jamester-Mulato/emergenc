-- Hosted Storage buckets and policies. The local PostgreSQL test cluster has no
-- storage schema, so this migration is a safe no-op there. Supabase projects
-- apply it normally.
do $$
begin
  if not exists (
    select 1 from information_schema.schemata where schema_name = 'storage'
  ) then
    return;
  end if;

  insert into storage.buckets
    (id, name, public, file_size_limit, allowed_mime_types)
  values
    ('facility-images', 'facility-images', true, 5242880,
     array['image/jpeg', 'image/png', 'image/webp']),
    ('media', 'media', true, 209715200,
     array['video/mp4', 'video/webm']),
    ('avatars', 'avatars', true, 2097152,
     array['image/jpeg', 'image/png', 'image/webp'])
  on conflict (id) do nothing;

  execute 'drop policy if exists emergenc_facility_images_public_read on storage.objects';
  execute $policy$
    create policy emergenc_facility_images_public_read on storage.objects
      for select to anon, authenticated
      using (bucket_id = 'facility-images')
  $policy$;

  execute 'drop policy if exists emergenc_facility_images_admin_write on storage.objects';
  execute $policy$
    create policy emergenc_facility_images_admin_write on storage.objects
      for all to authenticated
      using (bucket_id = 'facility-images' and (select private.is_admin()))
      with check (bucket_id = 'facility-images' and (select private.is_admin()))
  $policy$;

  execute 'drop policy if exists emergenc_media_public_read on storage.objects';
  execute $policy$
    create policy emergenc_media_public_read on storage.objects
      for select to anon, authenticated
      using (bucket_id = 'media')
  $policy$;

  execute 'drop policy if exists emergenc_media_admin_write on storage.objects';
  execute $policy$
    create policy emergenc_media_admin_write on storage.objects
      for all to authenticated
      using (bucket_id = 'media' and (select private.is_admin()))
      with check (bucket_id = 'media' and (select private.is_admin()))
  $policy$;

  execute 'drop policy if exists emergenc_avatars_public_read on storage.objects';
  execute $policy$
    create policy emergenc_avatars_public_read on storage.objects
      for select to anon, authenticated
      using (bucket_id = 'avatars')
  $policy$;

  execute 'drop policy if exists emergenc_avatars_owner_write on storage.objects';
  execute $policy$
    create policy emergenc_avatars_owner_write on storage.objects
      for all to authenticated
      using (
        bucket_id = 'avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
      )
      with check (
        bucket_id = 'avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
      )
  $policy$;
end $$;
