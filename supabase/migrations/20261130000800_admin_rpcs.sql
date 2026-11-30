-- Administrator-only account provisioning. Role and facility assignment are
-- never writable through the ordinary self-update path.
create or replace function public.admin_provision_operator(
  p_user_id uuid,
  p_full_name text,
  p_email text,
  p_facility_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may provision accounts.'
      using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.facilities where facility_id = p_facility_id
  ) then
    raise exception 'Facility not found.' using errcode = 'P0002';
  end if;

  insert into public.profiles
    (user_id, full_name, email, account_role, assigned_facility_id,
     account_status)
  values
    (p_user_id, p_full_name, p_email, 'facility_operator', p_facility_id,
     'active')
  on conflict (user_id) do update
  set full_name = excluded.full_name,
      email = excluded.email,
      account_role = 'facility_operator',
      assigned_facility_id = excluded.assigned_facility_id,
      account_status = 'active',
      updated_at = now();
end;
$$;

create or replace function public.admin_provision_admin(
  p_user_id uuid,
  p_full_name text,
  p_email text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may provision accounts.'
      using errcode = '42501';
  end if;

  insert into public.profiles
    (user_id, full_name, email, account_role, account_status)
  values
    (p_user_id, p_full_name, p_email, 'lgu_admin', 'active')
  on conflict (user_id) do update
  set full_name = excluded.full_name,
      email = excluded.email,
      account_role = 'lgu_admin',
      assigned_facility_id = null,
      account_status = 'active',
      updated_at = now();
end;
$$;

create or replace function public.admin_set_account_status(
  p_user_id uuid,
  p_status text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_admin() then
    raise exception 'Only an active LGU administrator may change account status.'
      using errcode = '42501';
  end if;
  if p_status not in ('active', 'suspended', 'disabled') then
    raise exception 'Unsupported account status: %', p_status
      using errcode = '22023';
  end if;
  if p_user_id = auth.uid() and p_status <> 'active' then
    raise exception 'An administrator cannot suspend or disable their own account.'
      using errcode = '42501';
  end if;

  update public.profiles
  set account_status = p_status,
      updated_at = now()
  where user_id = p_user_id;

  if not found then
    raise exception 'Account not found.' using errcode = 'P0002';
  end if;
end;
$$;

revoke execute on function public.admin_provision_operator(uuid, text, text, uuid)
  from public;
revoke execute on function public.admin_provision_admin(uuid, text, text)
  from public;
revoke execute on function public.admin_set_account_status(uuid, text)
  from public;

grant execute on function public.admin_provision_operator(uuid, text, text, uuid)
  to authenticated;
grant execute on function public.admin_provision_admin(uuid, text, text)
  to authenticated;
grant execute on function public.admin_set_account_status(uuid, text)
  to authenticated;
