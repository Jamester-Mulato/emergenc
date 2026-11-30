-- Assistance programmes.
do $$
declare
  v_id uuid;
  v_deadline date;
  v_status text;
begin
  insert into public.assistance
    (program_name, issuing_agency, assistance_category, description,
     eligible_beneficiaries, application_procedure, geographic_coverage,
     official_contact, required_documents)
  values
    ('Test Medical Assistance', 'DSWD', 'medical_assistance',
     'A test programme.', 'Indigent residents.', 'Visit the office.',
     'Cabadbaran City', 'Not published', '["Valid ID"]'::jsonb)
  returning assistance_id into v_id;

  perform tests.assert_true(v_id is not null, 'assistance inserted');

  perform tests.assert_raises(
    $sql$
      insert into public.assistance
        (program_name, assistance_category, verification_status,
         publication_status, published_by, published_at)
      values ('Published Unverified', 'medical_assistance', 'discovered',
              'published', '11111111-1111-4111-8111-111111111111', now())
    $sql$,
    'published assistance requires verified status'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.assistance
        (program_name, assistance_category, verification_status,
         verified_by, verified_at, publication_status, published_by,
         published_at)
      values ('Published Incomplete', 'medical_assistance', 'verified',
              '11111111-1111-4111-8111-111111111111', now(), 'published',
              '11111111-1111-4111-8111-111111111111', now())
    $sql$,
    'published assistance requires the public fields'
  );

  perform tests.assert_raises(
    $sql$
      insert into public.assistance
        (program_name, assistance_category, required_documents)
      values ('Bad Documents', 'medical_assistance', '{"Valid ID"}'::jsonb)
    $sql$,
    'required_documents must be a json array'
  );

  insert into public.assistance
    (program_name, assistance_category, application_deadline)
  values ('Past Deadline Draft', 'medical_assistance', current_date - 1)
  returning assistance_id into v_id;

  select application_deadline into v_deadline
  from public.assistance where assistance_id = v_id;

  perform tests.assert_true(
    v_deadline = current_date - 1,
    'a past deadline is preserved rather than fabricated'
  );

  select publication_status into v_status
  from public.assistance where assistance_id = v_id;

  perform tests.assert_true(
    v_status = 'unpublished',
    'draft remains unpublished; expiry is enforced in the lifecycle stage'
  );
end $$;
