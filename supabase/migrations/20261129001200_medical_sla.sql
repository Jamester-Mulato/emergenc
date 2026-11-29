-- Medical snapshots, break-glass grants, access log, and SLA policies.
create table public.case_medical_snapshots (
  id bigint generated always as identity primary key,
  case_id bigint not null unique references public.cases(id) on delete cascade,
  citizen_id uuid references auth.users(id) on delete set null,
  blood_type text,
  allergies text[] not null default '{}'::text[],
  conditions text[] not null default '{}'::text[],
  medications text,
  emergency_contact_name text,
  emergency_contact_phone text,
  consented_at timestamptz not null default now(),
  revoked_at timestamptz,
  expires_at timestamptz not null default (now() + interval '30 days'),
  created_at timestamptz not null default now(),
  check (expires_at > consented_at),
  check (revoked_at is null or revoked_at >= consented_at)
);

create index case_medical_snapshots_citizen_idx
  on public.case_medical_snapshots (citizen_id);
create index case_medical_snapshots_expiry_idx
  on public.case_medical_snapshots (expires_at);

create table public.medical_access_grants (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.cases(id) on delete cascade,
  actor_id uuid not null references auth.users(id) on delete cascade,
  reason text not null,
  granted_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '15 minutes'),
  check (length(trim(reason)) > 0),
  check (expires_at > granted_at)
);

create index medical_access_grants_lookup_idx
  on public.medical_access_grants (case_id, actor_id, expires_at);
create index medical_access_grants_actor_idx
  on public.medical_access_grants (actor_id, expires_at);

create table public.data_access_log (
  id bigint generated always as identity primary key,
  lgu_id bigint references public.lgus(id) on delete set null,
  actor_id uuid references auth.users(id) on delete set null,
  subject_user_id uuid references auth.users(id) on delete set null,
  entity_type text not null,
  entity_id bigint,
  reason text,
  created_at timestamptz not null default now()
);

create index data_access_log_lgu_idx on public.data_access_log (lgu_id, created_at desc);
create index data_access_log_actor_idx on public.data_access_log (actor_id, created_at desc);
create index data_access_log_subject_idx on public.data_access_log (subject_user_id, created_at desc);

create table public.sla_policies (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  office_id bigint references public.offices(id) on delete cascade,
  service_type text not null
    check (service_type in ('medical_transport', 'fire_suppression', 'rescue',
                            'police', 'welfare', 'other')),
  severity text not null default 'unknown'
    check (severity in ('critical', 'major', 'minor', 'unknown')),
  ack_seconds integer not null default 120 check (ack_seconds > 0),
  dispatch_seconds integer not null default 300 check (dispatch_seconds > 0),
  resolve_seconds integer not null default 3600 check (resolve_seconds > 0),
  created_at timestamptz not null default now()
);

create unique index sla_policies_scope_idx
  on public.sla_policies (lgu_id, coalesce(office_id, 0), service_type, severity);
create index sla_policies_lgu_idx on public.sla_policies (lgu_id, service_type);

grant select on public.case_medical_snapshots, public.medical_access_grants,
  public.sla_policies, public.data_access_log
  to authenticated;

revoke insert, update, delete on public.case_medical_snapshots,
  public.medical_access_grants, public.data_access_log
  from anon, authenticated;
