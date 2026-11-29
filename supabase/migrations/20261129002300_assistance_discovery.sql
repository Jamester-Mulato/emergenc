-- Assistance discovery: source registry, provenance, review state and the
-- structure the citizen catalogue needs. Discovery only proposes; an officer
-- verifies and publishes.
--
-- A discovered record is never labelled LGU-verified. Trust state, source and
-- last-checked time travel with every programme row.

create table public.assistance_sources (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  name text not null,
  url text not null,
  source_type text not null default 'agency_website'
    check (source_type in (
      'agency_website', 'lgu_website', 'document', 'feed', 'manual'
    )),
  retrieval_method text not null default 'public_page'
    check (retrieval_method in (
      'public_page', 'public_api', 'document', 'manual'
    )),
  cadence text not null default 'weekly'
    check (cadence in ('daily', 'weekly', 'monthly', 'quarterly', 'manual')),
  reliability text not null default 'medium'
    check (reliability in ('high', 'medium', 'low')),
  last_run_at timestamptz,
  last_success_at timestamptz,
  health text not null default 'ok'
    check (health in ('ok', 'delayed', 'failing', 'disabled')),
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, url)
);

create index assistance_sources_lgu_health_idx
  on public.assistance_sources (lgu_id, health);

create trigger assistance_sources_set_updated_at
  before update on public.assistance_sources
  for each row execute function private.set_updated_at();

alter table public.assistance_sources enable row level security;
alter table public.assistance_sources force row level security;

create policy assistance_sources_lgu_read on public.assistance_sources
  for select to authenticated
  using (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager', 'office_staff']
  ));

create policy assistance_sources_lgu_write on public.assistance_sources
  for all to authenticated
  using (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager']
  ))
  with check (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager']
  ));

-- Provenance and the fields a citizen needs to judge and use a programme.
alter table public.assistance_programmes
  add column if not exists responsible_agency text,
  add column if not exists category text,
  add column if not exists description text,
  add column if not exists benefit text,
  add column if not exists coverage text,
  add column if not exists application_location text,
  add column if not exists contact text,
  add column if not exists source_id bigint
    references public.assistance_sources(id) on delete set null,
  add column if not exists source_url text,
  add column if not exists source_excerpt text,
  add column if not exists trust_state text not null default 'discovered'
    check (trust_state in (
      'lgu_verified', 'source_verified', 'discovered', 'stale', 'archived'
    )),
  add column if not exists confidence numeric(4, 3)
    check (confidence is null or (confidence >= 0 and confidence <= 1)),
  add column if not exists conflict_note text,
  add column if not exists last_checked_at timestamptz,
  add column if not exists discovered_at timestamptz,
  add column if not exists verified_by uuid references auth.users(id)
    on delete set null,
  add column if not exists verified_at timestamptz;

-- A discovered row may not claim LGU verification.
alter table public.assistance_programmes
  drop constraint if exists assistance_programmes_verified_needs_evidence;
alter table public.assistance_programmes
  add constraint assistance_programmes_verified_needs_evidence
  check (
    trust_state <> 'lgu_verified'
    or (verified_by is not null and verified_at is not null)
  );

create index assistance_programmes_trust_idx
  on public.assistance_programmes (lgu_id, trust_state, status);
create index assistance_programmes_checked_idx
  on public.assistance_programmes (last_checked_at);

create table public.assistance_requirements (
  id bigint generated always as identity primary key,
  programme_id bigint not null
    references public.assistance_programmes(id) on delete cascade,
  label text not null,
  detail text,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  unique (programme_id, label)
);

create index assistance_requirements_programme_idx
  on public.assistance_requirements (programme_id, position);

alter table public.assistance_requirements enable row level security;
alter table public.assistance_requirements force row level security;

create policy assistance_requirements_public_read
  on public.assistance_requirements
  for select to authenticated
  using (
    private.is_phone_verified()
    and exists (
      select 1
      from public.assistance_programmes p
      where p.id = programme_id
        and p.status = 'published'
        and p.trust_state in ('lgu_verified', 'source_verified')
    )
  );

create policy assistance_requirements_lgu_write
  on public.assistance_requirements
  for all to authenticated
  using (exists (
    select 1
    from public.assistance_programmes p
    where p.id = programme_id
      and private.has_lgu_role(
        p.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ))
  with check (exists (
    select 1
    from public.assistance_programmes p
    where p.id = programme_id
      and private.has_lgu_role(
        p.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ));

-- Each discovery pass is observable: what ran, what it found, what broke.
create table public.assistance_discovery_runs (
  id bigint generated always as identity primary key,
  source_id bigint not null
    references public.assistance_sources(id) on delete cascade,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running'
    check (status in ('running', 'succeeded', 'partial', 'failed')),
  items_found integer not null default 0,
  items_new integer not null default 0,
  items_changed integer not null default 0,
  error text
);

create index assistance_discovery_runs_source_idx
  on public.assistance_discovery_runs (source_id, started_at desc);

alter table public.assistance_discovery_runs enable row level security;
alter table public.assistance_discovery_runs force row level security;

create policy assistance_discovery_runs_lgu_read
  on public.assistance_discovery_runs
  for select to authenticated
  using (exists (
    select 1
    from public.assistance_sources s
    where s.id = source_id
      and private.has_lgu_role(
        s.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager', 'office_staff']
      )
  ));

-- Citizens read only published items whose provenance is strong enough.
drop policy if exists assistance_programmes_phone_read
  on public.assistance_programmes;

create policy assistance_programmes_phone_read on public.assistance_programmes
  for select to authenticated
  using (
    status = 'published'
    and trust_state in ('lgu_verified', 'source_verified')
    and private.is_phone_verified()
  );

-- The catalogue view filters stale items at read time instead of pretending
-- an old record is current.
create or replace view public.public_assistance_programme
with (security_invoker = true) as
select
  p.id,
  p.lgu_id,
  p.slug,
  p.name,
  p.responsible_agency as agency,
  p.category,
  p.description,
  p.summary,
  p.benefit,
  p.eligibility,
  p.coverage,
  p.application_location,
  p.contact,
  p.source_url,
  p.trust_state,
  p.last_checked_at,
  p.verified_at,
  p.version,
  case
    when p.last_checked_at is null then 'stale'
    when p.last_checked_at < now() - interval '180 days' then 'stale'
    else p.trust_state
  end as effective_trust_state,
  p.updated_at
from public.assistance_programmes p
where p.status = 'published'
  and p.trust_state in ('lgu_verified', 'source_verified');

comment on view public.public_assistance_programme is
  'Citizen-facing assistance catalogue. effective_trust_state downgrades an '
  'old record to stale instead of presenting it as current.';

grant select on public.public_assistance_programme to authenticated;

grant select on public.assistance_sources,
  public.assistance_requirements,
  public.assistance_discovery_runs
  to authenticated;

grant select, insert, update, delete
  on public.assistance_sources, public.assistance_requirements,
     public.assistance_programmes
  to authenticated;

grant usage, select on all sequences in schema public to authenticated;
