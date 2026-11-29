-- Facilities, verified structure, live status, and saved facilities.
create table public.service_catalog (
  code text primary key,
  label text not null,
  category text not null,
  citizen_visible boolean not null default true,
  sort_order integer not null default 0
);

create table public.facilities (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  slug citext not null,
  name text not null,
  kind text not null
    check (kind in ('hospital', 'infirmary', 'birthing_home', 'clinic',
                    'pharmacy', 'laboratory', 'dialysis', 'diagnostic')),
  ownership text not null
    check (ownership in ('public', 'private', 'mixed')),
  operator_name text,
  facility_level text
    check (facility_level in ('level_1', 'level_2', 'level_3')),
  barangay_id bigint references public.barangays(id) on delete set null,
  address_line text,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  entrance_latitude double precision check (entrance_latitude between -90 and 90),
  entrance_longitude double precision check (entrance_longitude between -180 and 180),
  phone text,
  emergency_phone text,
  open_24 boolean not null default false,
  office_id bigint references public.offices(id) on delete set null,
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified', 'lgu_verified',
                                   'lgu_verified_with_live_status', 'suspended')),
  last_verified_at timestamptz,
  next_review_at timestamptz,
  verified_by uuid references auth.users(id) on delete set null,
  public_listing boolean not null default false,
  provenance text,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  version integer not null default 1,
  published_at timestamptz,
  published_by uuid references auth.users(id) on delete set null,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, slug),
  check (status <> 'published' or published_at is not null),
  check (verification_status = 'unverified' or last_verified_at is not null),
  check ((entrance_latitude is null) = (entrance_longitude is null))
);

create index facilities_lgu_id_idx on public.facilities (lgu_id);
create index facilities_lgu_status_idx on public.facilities (lgu_id, status);
create index facilities_barangay_id_idx on public.facilities (barangay_id);
create index facilities_office_id_idx on public.facilities (office_id);
create index facilities_location_idx on public.facilities (latitude, longitude);
create index facilities_verification_idx on public.facilities (verification_status);
create index facilities_public_listing_idx
  on public.facilities (lgu_id, updated_at desc)
  where status = 'published' and public_listing and deleted_at is null;

create table public.facility_services (
  facility_id bigint not null references public.facilities(id) on delete cascade,
  service_code text not null references public.service_catalog(code) on delete restrict,
  state text not null default 'unknown'
    check (state in ('available', 'limited', 'unavailable', 'unknown')),
  state_reported_at timestamptz,
  state_expires_at timestamptz,
  state_source text,
  note text,
  primary key (facility_id, service_code)
);

create index facility_services_service_code_idx on public.facility_services (service_code);
create index facility_services_facility_state_idx on public.facility_services (facility_id, state);

create table public.facility_status (
  facility_id bigint primary key references public.facilities(id) on delete cascade,
  er_status text not null default 'unknown'
    check (er_status in ('open', 'divert', 'limited', 'closed', 'unknown')),
  er_reported_at timestamptz,
  er_expires_at timestamptz,
  er_source text,
  ambulance_status text not null default 'unknown'
    check (ambulance_status in ('available', 'unavailable', 'unknown')),
  ambulance_reported_at timestamptz,
  ambulance_expires_at timestamptz,
  bed_available integer check (bed_available >= 0),
  bed_reported_at timestamptz,
  bed_expires_at timestamptz,
  bed_visibility text not null default 'hidden'
    check (bed_visibility in ('hidden', 'published')),
  override_status text
    check (override_status in ('divert', 'limited', 'closed')),
  override_reason text,
  override_reported_by uuid references auth.users(id) on delete set null,
  override_reported_at timestamptz,
  override_expires_at timestamptz,
  note text,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  check (er_status = 'unknown' or (er_reported_at is not null and er_expires_at is not null)),
  check (ambulance_status = 'unknown' or
         (ambulance_reported_at is not null and ambulance_expires_at is not null)),
  check (bed_available is null or
         (bed_reported_at is not null and bed_expires_at is not null)),
  check (override_status is null or
         (override_reported_at is not null and override_expires_at is not null))
);

create table public.facility_status_events (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  event_type text not null default 'report'
    check (event_type in ('report', 'override', 'stale', 'clear')),
  er_status text,
  ambulance_status text,
  bed_available integer,
  note text,
  source text,
  reported_by uuid references auth.users(id) on delete set null,
  reported_at timestamptz not null default now()
);

create index facility_status_events_facility_idx
  on public.facility_status_events (facility_id, reported_at desc);
create index facility_status_events_reported_by_idx
  on public.facility_status_events (reported_by);

create table public.facility_verifications (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  status text not null
    check (status in ('pending', 'approved', 'rejected', 'expired')),
  scope text not null default 'structural',
  source text,
  evidence_path text,
  verified_by uuid references auth.users(id) on delete set null,
  verified_at timestamptz,
  next_review_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'approved' or (verified_by is not null and verified_at is not null))
);

create index facility_verifications_facility_idx
  on public.facility_verifications (facility_id, verified_at desc);
create index facility_verifications_lgu_idx on public.facility_verifications (lgu_id);
create index facility_verifications_next_review_idx
  on public.facility_verifications (next_review_at)
  where status = 'approved';

create table public.facility_operators (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'status_reporter'
    check (role in ('status_reporter', 'manager')),
  authorized_by uuid references auth.users(id) on delete set null,
  authorized_at timestamptz not null default now(),
  status text not null default 'active'
    check (status in ('active', 'revoked')),
  unique (facility_id, user_id)
);

create index facility_operators_user_idx on public.facility_operators (user_id, status);
create index facility_operators_facility_idx on public.facility_operators (facility_id);

create table public.facility_hours (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  day_of_week smallint not null check (day_of_week between 0 and 6),
  opens_at time,
  closes_at time,
  is_24h boolean not null default false,
  service_code text references public.service_catalog(code) on delete set null,
  valid_from date,
  valid_to date,
  check (is_24h or (opens_at is not null and closes_at is not null and closes_at > opens_at)),
  check (valid_to is null or valid_from is null or valid_to >= valid_from)
);

create index facility_hours_facility_idx on public.facility_hours (facility_id, day_of_week);

create table public.facility_hour_exceptions (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  exception_date date not null,
  closed boolean not null default false,
  opens_at time,
  closes_at time,
  reason text,
  unique (facility_id, exception_date),
  check (closed or (opens_at is not null and closes_at is not null and closes_at > opens_at))
);

create index facility_hour_exceptions_facility_idx
  on public.facility_hour_exceptions (facility_id, exception_date);

create table public.facility_contacts (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  kind text not null default 'main'
    check (kind in ('main', 'er', 'admin', 'ambulance', 'other')),
  label text,
  phone text not null,
  hours text,
  is_emergency boolean not null default false,
  check (length(trim(phone)) > 0)
);

create index facility_contacts_facility_idx on public.facility_contacts (facility_id);
create unique index facility_contacts_facility_kind_phone_idx
  on public.facility_contacts (facility_id, kind, phone);

create table public.facility_accreditations (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  type text not null
    check (type in ('doh_license', 'philhealth', 'hmo', 'specialty', 'other')),
  number text,
  issuer text,
  valid_from date,
  valid_to date,
  status text not null default 'active'
    check (status in ('active', 'expired', 'revoked')),
  unique (facility_id, type, number),
  check (valid_to is null or valid_from is null or valid_to >= valid_from)
);

create index facility_accreditations_facility_idx on public.facility_accreditations (facility_id);
create index facility_accreditations_valid_to_idx on public.facility_accreditations (valid_to);

create table public.facility_public_info (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  section text not null,
  label text not null,
  body text not null,
  position integer not null default 0,
  status text not null default 'published'
    check (status in ('draft', 'published', 'archived'))
);

create index facility_public_info_facility_idx
  on public.facility_public_info (facility_id, section, position);
create unique index facility_public_info_facility_section_label_idx
  on public.facility_public_info (facility_id, section, label);

create table public.facility_issues (
  id bigint generated always as identity primary key,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  reporter_id uuid references auth.users(id) on delete set null,
  reason text not null,
  note text,
  status text not null default 'open'
    check (status in ('open', 'resolved', 'dismissed')),
  resolved_by uuid references auth.users(id) on delete set null,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (length(trim(reason)) > 0)
);

create index facility_issues_status_idx
  on public.facility_issues (status, created_at)
  where status = 'open';
create index facility_issues_facility_idx on public.facility_issues (facility_id);

create table public.saved_facilities (
  user_id uuid not null references auth.users(id) on delete cascade,
  facility_id bigint not null references public.facilities(id) on delete cascade,
  alias text,
  is_primary boolean not null default false,
  saved_at timestamptz not null default now(),
  primary key (user_id, facility_id)
);

create index saved_facilities_facility_idx on public.saved_facilities (facility_id);
create unique index saved_facilities_one_primary_idx
  on public.saved_facilities (user_id)
  where is_primary;

create trigger facilities_set_updated_at
  before update on public.facilities
  for each row execute function private.set_updated_at();

create trigger facility_status_set_updated_at
  before update on public.facility_status
  for each row execute function private.set_updated_at();

create trigger facility_verifications_set_updated_at
  before update on public.facility_verifications
  for each row execute function private.set_updated_at();

create trigger facility_issues_set_updated_at
  before update on public.facility_issues
  for each row execute function private.set_updated_at();

grant select on public.service_catalog, public.facilities, public.facility_services,
  public.facility_status, public.facility_hours, public.facility_hour_exceptions,
  public.facility_contacts, public.facility_accreditations,
  public.facility_public_info
  to anon, authenticated;
grant select, insert, update, delete on public.saved_facilities,
  public.facility_issues
  to authenticated;
grant usage, select on all sequences in schema public to authenticated;
