-- Verification and publication lifecycle. Only an active LGU administrator may
-- review or publish. Every action writes an explicit history row.
create or replace function public.review_facility(
  p_facility_id uuid,
  p_action text,
  p_remarks text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.facilities%rowtype;
  v_after public.facilities%rowtype;
  v_action text;
  v_was_published boolean;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may review facilities.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.facilities
  where facility_id = p_facility_id
  for update;

  if not found then
    raise exception 'Facility not found.' using errcode = 'P0002';
  end if;

  v_was_published := v_before.publication_status = 'published';

  if p_action = 'submit' then
    if v_before.verification_status not in ('discovered', 'needs_review') then
      raise exception 'Only a discovered or needs-review facility can be submitted.'
        using errcode = '23514';
    end if;
    update public.facilities
    set verification_status = 'pending_verification',
        rejection_reason = null
    where facility_id = p_facility_id
    returning * into v_after;
    v_action := 'submitted';

  elsif p_action = 'approve' then
    if v_before.verification_status not in ('pending_verification', 'needs_review') then
      raise exception 'Only a pending or needs-review facility can be approved.'
        using errcode = '23514';
    end if;
    update public.facilities
    set verification_status = 'verified',
        verified_by = auth.uid(),
        verified_at = now(),
        next_review_at = now() + interval '180 days',
        rejection_reason = null,
        requires_reverification = false
    where facility_id = p_facility_id
    returning * into v_after;
    v_action := 'approved';

  elsif p_action = 'needs_review' then
    if v_before.verification_status not in ('pending_verification', 'verified') then
      raise exception 'Only a pending or verified facility can be marked for review.'
        using errcode = '23514';
    end if;
    update public.facilities
    set verification_status = 'needs_review',
        requires_reverification = true,
        publication_status = case
          when publication_status = 'published' then 'withdrawn'
          else publication_status
        end,
        withdrawn_at = case
          when publication_status = 'published' then now()
          else withdrawn_at
        end
    where facility_id = p_facility_id
    returning * into v_after;
    v_action := 'needs_review';

  elsif p_action = 'reject' then
    if p_remarks is null or btrim(p_remarks) = '' then
      raise exception 'A rejection reason is required.' using errcode = '22023';
    end if;
    if v_before.verification_status not in ('pending_verification', 'needs_review') then
      raise exception 'Only a pending or needs-review facility can be rejected.'
        using errcode = '23514';
    end if;
    update public.facilities
    set verification_status = 'rejected',
        rejection_reason = p_remarks,
        requires_reverification = true,
        publication_status = case
          when publication_status = 'published' then 'withdrawn'
          else publication_status
        end,
        withdrawn_at = case
          when publication_status = 'published' then now()
          else withdrawn_at
        end
    where facility_id = p_facility_id
    returning * into v_after;
    v_action := 'rejected';

  elsif p_action = 'reverify' then
    if v_before.verification_status not in (
      'verified', 'pending_verification', 'needs_review', 'rejected'
    ) then
      raise exception 'This facility cannot be re-verified yet.'
        using errcode = '23514';
    end if;
    update public.facilities
    set verification_status = 'verified',
        verified_by = auth.uid(),
        verified_at = now(),
        next_review_at = now() + interval '180 days',
        rejection_reason = null,
        requires_reverification = false
    where facility_id = p_facility_id
    returning * into v_after;
    v_action := 'reverified';

  else
    raise exception 'Unsupported review action: %', p_action
      using errcode = '22023';
  end if;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_facility_id, 'facility', v_action, to_jsonb(v_before), to_jsonb(v_after),
     auth.uid(), p_remarks);

  if v_was_published and p_action in ('needs_review', 'reject') then
    insert into public.verification_history
      (record_id, record_type, action, previous_values, updated_values,
       responsible_user, remarks)
    values
      (p_facility_id, 'facility', 'withdrawn', to_jsonb(v_before),
       to_jsonb(v_after), auth.uid(), p_remarks);
  end if;
end;
$$;

create or replace function public.publish_facility(p_facility_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.facilities%rowtype;
  v_after public.facilities%rowtype;
  v_snapshot jsonb;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may publish facilities.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.facilities
  where facility_id = p_facility_id
  for update;

  if not found then
    raise exception 'Facility not found.' using errcode = 'P0002';
  end if;

  if v_before.verification_status <> 'verified'
     or v_before.verified_by is null
     or v_before.verified_at is null then
    raise exception 'A facility must be verified before publication.'
      using errcode = '23514';
  end if;

  if v_before.requires_reverification then
    raise exception 'Re-verify this facility before publishing it again.'
      using errcode = '23514';
  end if;

  if nullif(btrim(v_before.official_name), '') is null
     or v_before.facility_type is null
     or v_before.ownership is null
     or nullif(btrim(v_before.address), '') is null
     or v_before.latitude is null
     or v_before.longitude is null then
    raise exception 'A facility needs its name, type, ownership, address and building coordinates before publication.'
      using errcode = '23514';
  end if;

  if not exists (
    select 1 from public.sources
    where related_record_id = p_facility_id and record_type = 'facility'
  ) then
    raise exception 'A facility needs at least one supporting source before publication.'
      using errcode = '23514';
  end if;

  v_snapshot := jsonb_build_object(
    'official_name', v_before.official_name,
    'common_name', v_before.common_name,
    'facility_type', v_before.facility_type,
    'ownership', v_before.ownership,
    'address', v_before.address,
    'latitude', v_before.latitude,
    'longitude', v_before.longitude,
    'entrance_latitude', v_before.entrance_latitude,
    'entrance_longitude', v_before.entrance_longitude,
    'entrance_access_note', v_before.entrance_access_note,
    'hours_summary', v_before.hours_summary,
    'main_contact_number', v_before.main_contact_number,
    'facility_description', v_before.facility_description,
    'facility_image', v_before.facility_image,
    'available_services', v_before.available_services,
    'emergency_availability', v_before.emergency_availability
  );

  update public.facilities
  set published_snapshot = v_snapshot,
      published_version = published_version + 1,
      publication_status = 'published',
      published_by = auth.uid(),
      published_at = now(),
      withdrawn_at = null
  where facility_id = p_facility_id
  returning * into v_after;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user)
  values
    (p_facility_id, 'facility', 'published', to_jsonb(v_before),
     to_jsonb(v_after), auth.uid());
end;
$$;

create or replace function public.withdraw_facility(
  p_facility_id uuid,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.facilities%rowtype;
  v_after public.facilities%rowtype;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may withdraw facilities.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.facilities
  where facility_id = p_facility_id
  for update;

  if not found then
    raise exception 'Facility not found.' using errcode = 'P0002';
  end if;
  if v_before.publication_status <> 'published' then
    raise exception 'Only a published facility can be withdrawn.'
      using errcode = '23514';
  end if;

  update public.facilities
  set publication_status = 'withdrawn',
      withdrawn_at = now(),
      requires_reverification = true
  where facility_id = p_facility_id
  returning * into v_after;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_facility_id, 'facility', 'withdrawn', to_jsonb(v_before),
     to_jsonb(v_after), auth.uid(), p_reason);
end;
$$;

create or replace function public.review_programme(
  p_assistance_id uuid,
  p_action text,
  p_remarks text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.assistance%rowtype;
  v_after public.assistance%rowtype;
  v_action text;
  v_was_published boolean;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may review assistance.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.assistance
  where assistance_id = p_assistance_id
  for update;

  if not found then
    raise exception 'Programme not found.' using errcode = 'P0002';
  end if;

  v_was_published := v_before.publication_status = 'published';

  if p_action = 'submit' then
    if v_before.verification_status not in ('discovered', 'needs_review') then
      raise exception 'Only a discovered or needs-review programme can be submitted.'
        using errcode = '23514';
    end if;
    update public.assistance
    set verification_status = 'pending_verification', rejection_reason = null
    where assistance_id = p_assistance_id
    returning * into v_after;
    v_action := 'submitted';

  elsif p_action = 'approve' then
    if v_before.verification_status not in ('pending_verification', 'needs_review') then
      raise exception 'Only a pending or needs-review programme can be approved.'
        using errcode = '23514';
    end if;
    update public.assistance
    set verification_status = 'verified',
        verified_by = auth.uid(),
        verified_at = now(),
        next_review_at = now() + interval '90 days',
        rejection_reason = null,
        requires_reverification = false
    where assistance_id = p_assistance_id
    returning * into v_after;
    v_action := 'approved';

  elsif p_action = 'needs_review' then
    if v_before.verification_status not in ('pending_verification', 'verified') then
      raise exception 'Only a pending or verified programme can be marked for review.'
        using errcode = '23514';
    end if;
    update public.assistance
    set verification_status = 'needs_review',
        requires_reverification = true,
        publication_status = case
          when publication_status = 'published' then 'withdrawn'
          else publication_status
        end,
        withdrawn_at = case
          when publication_status = 'published' then now()
          else withdrawn_at
        end
    where assistance_id = p_assistance_id
    returning * into v_after;
    v_action := 'needs_review';

  elsif p_action = 'reject' then
    if p_remarks is null or btrim(p_remarks) = '' then
      raise exception 'A rejection reason is required.' using errcode = '22023';
    end if;
    if v_before.verification_status not in ('pending_verification', 'needs_review') then
      raise exception 'Only a pending or needs-review programme can be rejected.'
        using errcode = '23514';
    end if;
    update public.assistance
    set verification_status = 'rejected',
        rejection_reason = p_remarks,
        requires_reverification = true,
        publication_status = case
          when publication_status = 'published' then 'withdrawn'
          else publication_status
        end,
        withdrawn_at = case
          when publication_status = 'published' then now()
          else withdrawn_at
        end
    where assistance_id = p_assistance_id
    returning * into v_after;
    v_action := 'rejected';

  elsif p_action = 'reverify' then
    if v_before.verification_status not in (
      'verified', 'pending_verification', 'needs_review', 'rejected'
    ) then
      raise exception 'This programme cannot be re-verified yet.'
        using errcode = '23514';
    end if;
    update public.assistance
    set verification_status = 'verified',
        verified_by = auth.uid(),
        verified_at = now(),
        next_review_at = now() + interval '90 days',
        rejection_reason = null,
        requires_reverification = false
    where assistance_id = p_assistance_id
    returning * into v_after;
    v_action := 'reverified';

  else
    raise exception 'Unsupported review action: %', p_action
      using errcode = '22023';
  end if;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_assistance_id, 'assistance', v_action, to_jsonb(v_before),
     to_jsonb(v_after), auth.uid(), p_remarks);

  if v_was_published and p_action in ('needs_review', 'reject') then
    insert into public.verification_history
      (record_id, record_type, action, previous_values, updated_values,
       responsible_user, remarks)
    values
      (p_assistance_id, 'assistance', 'withdrawn', to_jsonb(v_before),
       to_jsonb(v_after), auth.uid(), p_remarks);
  end if;
end;
$$;

create or replace function public.publish_programme(p_assistance_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.assistance%rowtype;
  v_after public.assistance%rowtype;
  v_snapshot jsonb;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may publish assistance.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.assistance
  where assistance_id = p_assistance_id
  for update;

  if not found then
    raise exception 'Programme not found.' using errcode = 'P0002';
  end if;

  if v_before.verification_status <> 'verified'
     or v_before.verified_by is null
     or v_before.verified_at is null then
    raise exception 'A programme must be verified before publication.'
      using errcode = '23514';
  end if;

  if v_before.requires_reverification then
    raise exception 'Re-verify this programme before publishing it again.'
      using errcode = '23514';
  end if;

  if nullif(btrim(v_before.program_name), '') is null
     or nullif(btrim(v_before.issuing_agency), '') is null
     or v_before.assistance_category is null
     or nullif(btrim(v_before.description), '') is null
     or nullif(btrim(v_before.eligible_beneficiaries), '') is null
     or nullif(btrim(v_before.application_procedure), '') is null
     or nullif(btrim(v_before.geographic_coverage), '') is null
     or nullif(btrim(v_before.official_contact), '') is null then
    raise exception 'A programme needs its public fields before publication.'
      using errcode = '23514';
  end if;

  if v_before.application_deadline is not null
     and v_before.application_deadline < (now() at time zone 'Asia/Manila')::date then
    raise exception 'A programme with a past deadline cannot be published.'
      using errcode = '23514';
  end if;

  if not exists (
    select 1 from public.sources
    where related_record_id = p_assistance_id and record_type = 'assistance'
  ) then
    raise exception 'A programme needs at least one supporting source before publication.'
      using errcode = '23514';
  end if;

  v_snapshot := jsonb_build_object(
    'program_name', v_before.program_name,
    'issuing_agency', v_before.issuing_agency,
    'assistance_category', v_before.assistance_category,
    'description', v_before.description,
    'eligible_beneficiaries', v_before.eligible_beneficiaries,
    'eligibility_conditions', v_before.eligibility_conditions,
    'required_documents', v_before.required_documents,
    'application_procedure', v_before.application_procedure,
    'benefit_coverage', v_before.benefit_coverage,
    'benefit_amount', v_before.benefit_amount,
    'geographic_coverage', v_before.geographic_coverage,
    'application_deadline', v_before.application_deadline,
    'official_contact', v_before.official_contact,
    'retrieval_date', v_before.retrieval_date,
    'publication_date', v_before.publication_date
  );

  update public.assistance
  set published_snapshot = v_snapshot,
      published_version = published_version + 1,
      publication_status = 'published',
      published_by = auth.uid(),
      published_at = now(),
      withdrawn_at = null
  where assistance_id = p_assistance_id
  returning * into v_after;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user)
  values
    (p_assistance_id, 'assistance', 'published', to_jsonb(v_before),
     to_jsonb(v_after), auth.uid());
end;
$$;

create or replace function public.withdraw_programme(
  p_assistance_id uuid,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.assistance%rowtype;
  v_after public.assistance%rowtype;
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may withdraw assistance.'
      using errcode = '42501';
  end if;

  select * into v_before
  from public.assistance
  where assistance_id = p_assistance_id
  for update;

  if not found then
    raise exception 'Programme not found.' using errcode = 'P0002';
  end if;
  if v_before.publication_status <> 'published' then
    raise exception 'Only a published programme can be withdrawn.'
      using errcode = '23514';
  end if;

  update public.assistance
  set publication_status = 'withdrawn',
      withdrawn_at = now(),
      requires_reverification = true
  where assistance_id = p_assistance_id
  returning * into v_after;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user, remarks)
  values
    (p_assistance_id, 'assistance', 'withdrawn', to_jsonb(v_before),
     to_jsonb(v_after), auth.uid(), p_reason);
end;
$$;

revoke execute on function public.review_facility(uuid, text, text) from public;
revoke execute on function public.publish_facility(uuid) from public;
revoke execute on function public.withdraw_facility(uuid, text) from public;
revoke execute on function public.review_programme(uuid, text, text) from public;
revoke execute on function public.publish_programme(uuid) from public;
revoke execute on function public.withdraw_programme(uuid, text) from public;

grant execute on function public.review_facility(uuid, text, text)
  to authenticated;
grant execute on function public.publish_facility(uuid) to authenticated;
grant execute on function public.withdraw_facility(uuid, text) to authenticated;
grant execute on function public.review_programme(uuid, text, text)
  to authenticated;
grant execute on function public.publish_programme(uuid) to authenticated;
grant execute on function public.withdraw_programme(uuid, text) to authenticated;
