-- LGU accounts. There are no citizen accounts: the citizen app is anonymous
-- and keeps profile/saved data on the device.
create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  account_role text not null
    check (account_role in ('lgu_admin', 'facility_operator')),
  assigned_facility_id uuid,
  account_status text not null default 'active'
    check (account_status in ('active', 'suspended', 'disabled')),
  avatar_url text,
  notification_preferences jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_role_facility check (
    (account_role = 'facility_operator' and assigned_facility_id is not null)
    or (account_role = 'lgu_admin' and assigned_facility_id is null)
  )
);

create unique index profiles_email_key on public.profiles (lower(email));
create index profiles_assigned_facility_idx
  on public.profiles (assigned_facility_id)
  where assigned_facility_id is not null;
create index profiles_role_status_idx on public.profiles (account_role, account_status);

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = auth.uid()
      and p.account_role = 'lgu_admin'
      and p.account_status = 'active'
  );
$$;

create or replace function private.is_operator()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = auth.uid()
      and p.account_role = 'facility_operator'
      and p.account_status = 'active'
  );
$$;

create or replace function private.operator_facility_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select p.assigned_facility_id
  from public.profiles p
  where p.user_id = auth.uid()
    and p.account_role = 'facility_operator'
    and p.account_status = 'active';
$$;

alter table public.profiles enable row level security;
alter table public.profiles force row level security;

create policy profiles_select_self on public.profiles
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy profiles_update_self on public.profiles
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy profiles_admin_read on public.profiles
  for select to authenticated
  using ((select private.is_admin()));

create policy profiles_admin_write on public.profiles
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

grant select on public.profiles to authenticated;
grant update (full_name, avatar_url, notification_preferences)
  on public.profiles to authenticated;
