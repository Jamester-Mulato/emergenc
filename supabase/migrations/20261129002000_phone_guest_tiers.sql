-- Phone-first accounts, guest vs verified tiers, and assistance gating.
alter table public.citizen_profiles
  add column phone_verified_at timestamptz,
  add column account_tier text not null default 'guest'
    check (account_tier in ('guest', 'verified'));

create index citizen_profiles_phone_verified_idx
  on public.citizen_profiles (phone_verified_at)
  where phone_verified_at is not null;

create or replace function private.is_phone_verified(p_user_id uuid default auth.uid())
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.citizen_profiles cp
    where cp.user_id = coalesce(p_user_id, auth.uid())
      and cp.phone is not null
      and cp.phone_verified_at is not null
  );
$$;

create or replace function private.is_verified_citizen()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.citizen_profiles cp
    where cp.user_id = auth.uid()
      and cp.account_tier = 'verified'
      and cp.phone_verified_at is not null
  );
$$;

-- Keep the profile in sync when Supabase confirms a phone after signup.
create or replace function private.on_auth_user_created()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.citizen_profiles (user_id, phone, phone_verified_at)
  values (new.id, new.phone, new.phone_confirmed_at)
  on conflict (user_id) do update
  set phone = coalesce(excluded.phone, citizen_profiles.phone),
      phone_verified_at = coalesce(excluded.phone_verified_at, citizen_profiles.phone_verified_at);
  return new;
end;
$$;

create or replace function private.on_auth_user_updated()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  update public.citizen_profiles
  set phone = new.phone,
      phone_verified_at = new.phone_confirmed_at
  where user_id = new.id;
  return new;
end;
$$;

drop trigger if exists on_auth_user_updated on auth.users;
create trigger on_auth_user_updated
  after update of phone, phone_confirmed_at on auth.users
  for each row execute function private.on_auth_user_updated();

create or replace function private.sync_citizen_tier()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  update public.citizen_profiles cp
  set account_tier = case
    when exists (
      select 1 from public.citizen_verifications cv
      where cv.user_id = cp.user_id
        and cv.status = 'approved'
        and cv.expires_at > now()
    ) then 'verified'
    else 'guest'
  end
  where cp.user_id = new.user_id;
  return new;
end;
$$;

drop trigger if exists citizen_verifications_sync_tier on public.citizen_verifications;
create trigger citizen_verifications_sync_tier
  after insert or update on public.citizen_verifications
  for each row execute function private.sync_citizen_tier();

-- Backfill existing profiles.
update public.citizen_profiles cp
set account_tier = case
  when exists (
    select 1 from public.citizen_verifications cv
    where cv.user_id = cp.user_id
      and cv.status = 'approved'
      and cv.expires_at > now()
  ) then 'verified'
  else 'guest'
end;

-- A phone-verified mobile number is required to create a citizen or guest case.
create or replace function private.enforce_case_phone()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  -- Service-role and seed inserts have no auth context; the client path is
  -- create_case(), which always carries auth.uid().
  if auth.uid() is null then
    return new;
  end if;

  if new.origin in ('citizen', 'guest') then
    if not private.is_phone_verified(new.citizen_id) then
      raise exception 'a verified mobile number is required';
    end if;

    if new.reporter_phone is null then
      select cp.phone into new.reporter_phone
      from public.citizen_profiles cp
      where cp.user_id = new.citizen_id;
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists cases_enforce_phone on public.cases;
create trigger cases_enforce_phone
  before insert on public.cases
  for each row execute function private.enforce_case_phone();

-- Assistance is a verified-only surface. Guests get zero rows.
create table public.assistance_programmes (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  slug citext not null,
  name text not null,
  summary text,
  eligibility text,
  office_id bigint references public.offices(id) on delete set null,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  version integer not null default 1,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, slug),
  check (status <> 'published' or published_at is not null)
);

create index assistance_programmes_lgu_status_idx
  on public.assistance_programmes (lgu_id, status);

create trigger assistance_programmes_set_updated_at
  before update on public.assistance_programmes
  for each row execute function private.set_updated_at();

alter table public.assistance_programmes enable row level security;
alter table public.assistance_programmes force row level security;

create policy assistance_programmes_verified_read on public.assistance_programmes
  for select to authenticated
  using (status = 'published' and private.is_verified_citizen());

create policy assistance_programmes_lgu_read on public.assistance_programmes
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy assistance_programmes_lgu_write on public.assistance_programmes
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']));

grant select on public.assistance_programmes to authenticated;

grant execute on function private.is_phone_verified(uuid)
  to authenticated, service_role;
