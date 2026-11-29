-- Citizen identity, verification, readiness, and household.
create table public.citizen_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  home_lgu_id bigint references public.lgus(id) on delete set null,
  display_name text,
  phone text,
  locale text not null default 'en' check (locale in ('en', 'fil', 'bis')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index citizen_profiles_home_lgu_id_idx on public.citizen_profiles (home_lgu_id);

create table public.citizen_verifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  id_type text not null
    check (id_type in ('philsys', 'passport', 'drivers_license', 'umid',
                       'philhealth', 'voters_id', 'senior_id', 'pwd_id',
                       'barangay_certificate', 'other')),
  id_last4 text,
  document_path text,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected', 'expired')),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references auth.users(id) on delete set null,
  rejection_reason text,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'approved' or (reviewed_at is not null and expires_at is not null))
);

create index citizen_verifications_user_id_idx on public.citizen_verifications (user_id);
create index citizen_verifications_lgu_id_idx on public.citizen_verifications (lgu_id);
create index citizen_verifications_status_idx on public.citizen_verifications (status);
create index citizen_verifications_expires_at_idx
  on public.citizen_verifications (expires_at)
  where status = 'approved';

create unique index citizen_verifications_one_active_idx
  on public.citizen_verifications (user_id)
  where status in ('pending', 'approved');

create table public.medical_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  blood_type text,
  allergies text[] not null default '{}'::text[],
  conditions text[] not null default '{}'::text[],
  medications text,
  organ_donor boolean not null default false,
  emergency_contact_name text,
  emergency_contact_phone text,
  updated_at timestamptz not null default now()
);

create table public.emergency_contacts (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  phone text not null,
  relationship text,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (length(trim(name)) > 0),
  check (length(trim(phone)) > 0)
);

create index emergency_contacts_user_id_idx on public.emergency_contacts (user_id);
create unique index emergency_contacts_one_primary_idx
  on public.emergency_contacts (user_id)
  where is_primary;

create table public.household_members (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  relationship text,
  birth_date date,
  is_dependent boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (length(trim(name)) > 0)
);

create index household_members_user_id_idx on public.household_members (user_id);

create trigger citizen_profiles_set_updated_at
  before update on public.citizen_profiles
  for each row execute function private.set_updated_at();

create trigger citizen_verifications_set_updated_at
  before update on public.citizen_verifications
  for each row execute function private.set_updated_at();

create trigger medical_profiles_set_updated_at
  before update on public.medical_profiles
  for each row execute function private.set_updated_at();

create trigger emergency_contacts_set_updated_at
  before update on public.emergency_contacts
  for each row execute function private.set_updated_at();

create trigger household_members_set_updated_at
  before update on public.household_members
  for each row execute function private.set_updated_at();

grant select, insert, update, delete on public.citizen_profiles,
  public.citizen_verifications, public.medical_profiles,
  public.emergency_contacts, public.household_members
  to authenticated;
grant usage, select on all sequences in schema public to authenticated;
