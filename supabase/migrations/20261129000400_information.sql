-- Public information: advisories, guides, directory entries, revisions.
create table public.advisories (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  slug citext not null,
  title text not null,
  body text not null,
  level text not null default 'information'
    check (level in ('information', 'watch', 'warning', 'critical')),
  category text,
  area_geojson jsonb,
  barangay_ids bigint[] not null default '{}'::bigint[],
  source text,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  status text not null default 'draft'
    check (status in ('draft', 'scheduled', 'active', 'expired', 'archived')),
  version integer not null default 1,
  published_at timestamptz,
  published_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (lgu_id, slug),
  check (ends_at is null or ends_at > starts_at),
  check (status not in ('scheduled', 'active', 'expired') or published_at is not null)
);

create index advisories_lgu_status_idx on public.advisories (lgu_id, status, starts_at desc);
create index advisories_active_idx
  on public.advisories (lgu_id, ends_at)
  where status = 'active' and deleted_at is null;

create table public.guides (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  slug citext not null,
  title text not null,
  category text,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  version integer not null default 1,
  published_at timestamptz,
  published_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (lgu_id, slug),
  check (status <> 'published' or published_at is not null)
);

create index guides_lgu_status_idx on public.guides (lgu_id, status);

create table public.guide_steps (
  id bigint generated always as identity primary key,
  guide_id bigint not null references public.guides(id) on delete cascade,
  position integer not null check (position >= 0),
  title text not null,
  body text not null,
  unique (guide_id, position)
);

create index guide_steps_guide_idx on public.guide_steps (guide_id, position);

create table public.directory_entries (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  office_id bigint references public.offices(id) on delete set null,
  name text not null,
  category text not null,
  phone text not null,
  alt_phone text,
  hours text,
  is_emergency boolean not null default false,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (length(trim(name)) > 0),
  check (length(trim(phone)) > 0)
);

create index directory_entries_lgu_category_idx
  on public.directory_entries (lgu_id, category)
  where status = 'published' and deleted_at is null;
create index directory_entries_office_idx on public.directory_entries (office_id);
create unique index directory_entries_lgu_name_category_idx
  on public.directory_entries (lgu_id, name, category);

create table public.content_revisions (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  entity_type text not null
    check (entity_type in ('facility', 'advisory', 'guide', 'directory_entry',
                           'programme')),
  entity_id bigint not null,
  revision integer not null,
  snapshot jsonb not null,
  actor_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index content_revisions_entity_idx
  on public.content_revisions (lgu_id, entity_type, entity_id, revision desc);
create index content_revisions_actor_idx on public.content_revisions (actor_id);

create table public.saved_guides (
  user_id uuid not null references auth.users(id) on delete cascade,
  guide_id bigint not null references public.guides(id) on delete cascade,
  pinned boolean not null default false,
  saved_at timestamptz not null default now(),
  primary key (user_id, guide_id)
);

create index saved_guides_guide_idx on public.saved_guides (guide_id);

create trigger advisories_set_updated_at
  before update on public.advisories
  for each row execute function private.set_updated_at();

create trigger guides_set_updated_at
  before update on public.guides
  for each row execute function private.set_updated_at();

create trigger directory_entries_set_updated_at
  before update on public.directory_entries
  for each row execute function private.set_updated_at();

grant select on public.advisories, public.guides, public.guide_steps,
  public.directory_entries
  to anon, authenticated;
grant select, insert, update, delete on public.saved_guides to authenticated;
grant usage, select on all sequences in schema public to authenticated;
