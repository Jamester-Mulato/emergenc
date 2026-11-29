-- Foundation: tenants, geography, offices, and staff.
create extension if not exists pgcrypto;
create extension if not exists citext;

create schema if not exists private;
revoke all on schema private from public;

create or replace function private.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = clock_timestamp();
  return new;
end;
$$;

create table public.lgus (
  id bigint generated always as identity primary key,
  slug citext not null unique,
  name text not null,
  region text,
  province text,
  timezone text not null default 'Asia/Manila',
  status text not null default 'active'
    check (status in ('active', 'suspended', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.barangays (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  code text not null,
  name text not null,
  boundary_geojson jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, code)
);

create index barangays_lgu_id_idx on public.barangays (lgu_id);

create table public.offices (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  org_type text not null default 'lgu'
    check (org_type in ('lgu', 'national_agency', 'hospital', 'ngo', 'private_provider')),
  external_agency text,
  kind text not null
    check (kind in ('command_center', 'bfp', 'cho_ems', 'cswdo', 'pnp',
                    'barangay', 'hospital', 'partner', 'other')),
  name text not null,
  parent_office_id bigint references public.offices(id) on delete set null,
  service_area_geojson jsonb,
  contact jsonb not null default '{}'::jsonb,
  status text not null default 'active'
    check (status in ('active', 'suspended', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, lgu_id)
);

create index offices_lgu_id_idx on public.offices (lgu_id);
create index offices_lgu_kind_idx on public.offices (lgu_id, kind);
create index offices_parent_office_id_idx on public.offices (parent_office_id);
create unique index offices_lgu_kind_name_idx on public.offices (lgu_id, kind, name);

create table public.office_services (
  office_id bigint not null references public.offices(id) on delete cascade,
  service_type text not null
    check (service_type in ('medical_transport', 'fire_suppression', 'rescue',
                            'police', 'welfare', 'other')),
  primary key (office_id, service_type)
);

create table public.staff_memberships (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  office_id bigint,
  role text not null
    check (role in ('lgu_admin', 'command_dispatcher', 'office_manager',
                    'office_staff', 'responder', 'verifier')),
  status text not null default 'active'
    check (status in ('active', 'suspended', 'revoked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (office_id, lgu_id)
    references public.offices(id, lgu_id) on delete cascade
);

create index staff_memberships_user_id_idx on public.staff_memberships (user_id);
create index staff_memberships_lgu_id_idx on public.staff_memberships (lgu_id);
create index staff_memberships_office_id_idx on public.staff_memberships (office_id);
create index staff_memberships_user_status_idx on public.staff_memberships (user_id, status);

create unique index staff_memberships_office_role_idx
  on public.staff_memberships (user_id, office_id, role)
  where office_id is not null;

create unique index staff_memberships_lgu_role_idx
  on public.staff_memberships (user_id, lgu_id, role)
  where office_id is null;

create trigger lgus_set_updated_at
  before update on public.lgus
  for each row execute function private.set_updated_at();

create trigger barangays_set_updated_at
  before update on public.barangays
  for each row execute function private.set_updated_at();

create trigger offices_set_updated_at
  before update on public.offices
  for each row execute function private.set_updated_at();

create trigger staff_memberships_set_updated_at
  before update on public.staff_memberships
  for each row execute function private.set_updated_at();

grant usage on schema public to anon, authenticated, service_role;
grant select on public.lgus, public.barangays, public.offices, public.office_services
  to anon, authenticated;
