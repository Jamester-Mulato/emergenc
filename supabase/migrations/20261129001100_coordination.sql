-- Coordination: cases, dispatch, units, positions, updates, and audit events.
create sequence public.case_code_seq start 1;

create or replace function private.next_case_code()
returns text
language sql volatile
as $$
  select 'EMC-' || to_char(now(), 'YYYY') || '-' ||
         lpad(nextval('public.case_code_seq')::text, 6, '0');
$$;

create table public.cases (
  id bigint generated always as identity primary key,
  public_code text not null unique default private.next_case_code(),
  lgu_id bigint not null references public.lgus(id) on delete restrict,
  citizen_id uuid references auth.users(id) on delete set null,
  origin text not null
    check (origin in ('citizen', 'guest', 'operator', 'partner', 'system')),
  service_type text not null
    check (service_type in ('medical_transport', 'fire_suppression', 'rescue',
                            'police', 'welfare', 'other')),
  incident_type text,
  severity text not null default 'unknown'
    check (severity in ('critical', 'major', 'minor', 'unknown')),
  status text not null default 'submitted'
    check (status in ('submitted', 'triaged', 'dispatching', 'assigned',
                      'en_route', 'on_scene', 'transporting', 'handed_over',
                      'resolved', 'closed', 'cancelled', 'failed')),
  anonymity boolean not null default false,
  reporter_name text,
  reporter_phone text,
  barangay_id bigint references public.barangays(id) on delete set null,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  location_accuracy_m numeric,
  service_area_mismatch boolean not null default false,
  landmark text,
  description text,
  requested_helpers text[] not null default '{}'::text[],
  primary_office_id bigint references public.offices(id) on delete set null,
  current_offer_id bigint,
  current_assignment_id bigint,
  escalation_level smallint not null default 0 check (escalation_level >= 0),
  ack_due_at timestamptz,
  dispatch_due_at timestamptz,
  resolve_due_at timestamptz,
  submitted_at timestamptz not null default now(),
  acknowledged_at timestamptz,
  dispatched_at timestamptz,
  arrived_at timestamptz,
  resolved_at timestamptz,
  closed_at timestamptz,
  cancelled_at timestamptz,
  close_reason text,
  cancel_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((latitude is null) = (longitude is null)),
  check (origin not in ('citizen', 'guest') or citizen_id is not null),
  check (status <> 'resolved' or resolved_at is not null),
  check (status <> 'closed' or closed_at is not null),
  check (status <> 'cancelled' or cancelled_at is not null)
);

create index cases_lgu_status_idx on public.cases (lgu_id, status, created_at desc);
create index cases_citizen_idx on public.cases (citizen_id, created_at desc);
create index cases_primary_office_idx on public.cases (primary_office_id, status);
create index cases_barangay_idx on public.cases (barangay_id);
create index cases_location_idx on public.cases (latitude, longitude);
create index cases_active_idx
  on public.cases (lgu_id, created_at desc)
  where status in ('submitted', 'triaged', 'dispatching', 'assigned',
                   'en_route', 'on_scene', 'transporting', 'handed_over');

create table public.units (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  office_id bigint not null references public.offices(id) on delete cascade,
  call_sign text not null,
  kind text not null
    check (kind in ('ambulance', 'fire_truck', 'rescue', 'patrol', 'boat', 'other')),
  plate text,
  status text not null default 'available'
    check (status in ('available', 'assigned', 'en_route', 'on_scene',
                      'transporting', 'out_of_service')),
  current_case_id bigint references public.cases(id) on delete set null,
  last_position_at timestamptz,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, call_sign)
);

create index units_lgu_status_idx on public.units (lgu_id, status);
create index units_office_status_idx on public.units (office_id, status);
create index units_current_case_idx on public.units (current_case_id);

create table public.case_offers (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  office_id bigint not null references public.offices(id) on delete cascade,
  unit_id bigint references public.units(id) on delete set null,
  offered_by uuid references auth.users(id) on delete set null,
  offered_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '90 seconds'),
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'declined', 'expired', 'cancelled')),
  responded_at timestamptz,
  responded_by uuid references auth.users(id) on delete set null,
  decline_reason text,
  check (expires_at > offered_at),
  check (status not in ('accepted', 'declined') or responded_at is not null)
);

create index case_offers_case_idx on public.case_offers (case_id, status);
create index case_offers_office_pending_idx
  on public.case_offers (office_id, expires_at)
  where status = 'pending';
create unique index case_offers_one_pending_per_office_idx
  on public.case_offers (case_id, office_id)
  where status = 'pending';

create table public.case_assignments (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  office_id bigint not null references public.offices(id) on delete cascade,
  unit_id bigint references public.units(id) on delete set null,
  primary_assignment boolean not null default true,
  assigned_by uuid references auth.users(id) on delete set null,
  assigned_at timestamptz not null default now(),
  accepted_at timestamptz,
  ended_at timestamptz,
  end_reason text
);

create index case_assignments_case_idx on public.case_assignments (case_id, ended_at);
create index case_assignments_office_idx on public.case_assignments (office_id, ended_at);
create unique index case_assignments_one_primary_idx
  on public.case_assignments (case_id)
  where primary_assignment and ended_at is null;

alter table public.cases
  add constraint cases_current_offer_fk
  foreign key (current_offer_id) references public.case_offers(id)
  deferrable initially deferred;

alter table public.cases
  add constraint cases_current_assignment_fk
  foreign key (current_assignment_id) references public.case_assignments(id)
  deferrable initially deferred;

create table public.unit_crew (
  id bigint generated always as identity primary key,
  unit_id bigint not null references public.units(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'crew'
    check (role in ('driver', 'medic', 'crew', 'lead')),
  started_at timestamptz not null default now(),
  ended_at timestamptz
);

create index unit_crew_unit_idx on public.unit_crew (unit_id, ended_at);
create index unit_crew_user_idx on public.unit_crew (user_id, ended_at);
create unique index unit_crew_one_active_idx
  on public.unit_crew (unit_id, user_id)
  where ended_at is null;

create table public.unit_current_position (
  unit_id bigint primary key references public.units(id) on delete cascade,
  case_id bigint references public.cases(id) on delete set null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  heading double precision,
  speed_kph double precision,
  accuracy_m numeric,
  recorded_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index unit_current_position_case_idx
  on public.unit_current_position (case_id);

create table public.unit_positions (
  id bigint generated always as identity,
  unit_id bigint not null references public.units(id) on delete cascade,
  case_id bigint references public.cases(id) on delete set null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  heading double precision,
  speed_kph double precision,
  accuracy_m numeric,
  recorded_at timestamptz not null default now(),
  primary key (id, recorded_at)
) partition by range (recorded_at);

create table public.unit_positions_default
  partition of public.unit_positions default;

create index unit_positions_case_idx
  on public.unit_positions (case_id, recorded_at desc);
create index unit_positions_unit_idx
  on public.unit_positions (unit_id, recorded_at desc);

create table public.case_updates (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  author_type text not null
    check (author_type in ('citizen', 'staff', 'responder', 'system')),
  author_id uuid references auth.users(id) on delete set null,
  kind text not null default 'note'
    check (kind in ('status', 'note', 'eta', 'location', 'handoff')),
  body text not null,
  visibility text not null default 'citizen'
    check (visibility in ('citizen', 'staff', 'public')),
  created_at timestamptz not null default now(),
  check (length(trim(body)) > 0)
);

create index case_updates_case_idx on public.case_updates (case_id, created_at);
create index case_updates_author_idx on public.case_updates (author_id);

create table public.case_events (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  event_type text not null,
  actor_id uuid references auth.users(id) on delete set null,
  actor_role text,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index case_events_case_idx on public.case_events (case_id, created_at);
create index case_events_type_idx on public.case_events (event_type);

create table public.case_links (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  linked_case_id bigint not null references public.cases(id) on delete cascade,
  kind text not null default 'related'
    check (kind in ('duplicate', 'related')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (case_id, linked_case_id, kind),
  check (case_id <> linked_case_id)
);

create table public.case_attachments (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  uploader_id uuid references auth.users(id) on delete set null,
  kind text not null default 'photo'
    check (kind in ('photo', 'document', 'audio')),
  storage_path text not null,
  content_type text,
  size_bytes bigint check (size_bytes is null or size_bytes >= 0),
  created_at timestamptz not null default now()
);

create index case_attachments_case_idx on public.case_attachments (case_id);

create trigger cases_set_updated_at
  before update on public.cases
  for each row execute function private.set_updated_at();

create trigger units_set_updated_at
  before update on public.units
  for each row execute function private.set_updated_at();

create trigger unit_current_position_set_updated_at
  before update on public.unit_current_position
  for each row execute function private.set_updated_at();

grant select on public.cases, public.case_offers, public.case_assignments,
  public.units, public.unit_crew, public.unit_current_position,
  public.unit_positions, public.case_updates, public.case_attachments
  to authenticated;

grant select on public.case_events, public.case_links to authenticated;

revoke insert, update, delete on public.cases, public.case_offers,
  public.case_assignments, public.units, public.unit_crew,
  public.unit_current_position, public.unit_positions, public.case_events,
  public.case_links, public.case_attachments
  from anon, authenticated;

grant insert on public.case_updates, public.case_attachments to authenticated;
grant usage, select on all sequences in schema public to authenticated;
