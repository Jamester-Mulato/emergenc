-- Citizen-app composition. The LGU publishes a typed, versioned manifest; the
-- Flutter app renders registered native components. The backend never sends
-- executable UI code.
--
-- Three planes:
--   content      facilities, contacts, programmes (verified records)
--   composition  screens, sections, slots, ordering, bindings (this file)
--   rendering    registered Flutter components (app side)

create table public.app_components (
  key text primary key,
  label text not null,
  description text,
  native boolean not null default true,
  props_schema jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.app_components enable row level security;
alter table public.app_components force row level security;

create policy app_components_read on public.app_components
  for select to authenticated
  using (true);

-- The registry is seeded with the app release: a new component type is a native
-- change, not something an officer can create. No authenticated write policy.

create table public.app_manifests (
  id bigint generated always as identity primary key,
  lgu_id bigint not null references public.lgus(id) on delete cascade,
  version text not null,
  schema_version integer not null default 1 check (schema_version >= 1),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'superseded')),
  document jsonb not null,
  notes text,
  published_at timestamptz,
  published_by uuid references auth.users(id) on delete set null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (lgu_id, version),
  check (jsonb_typeof(document) = 'object'),
  check (status <> 'published' or published_at is not null)
);

-- Exactly one live manifest per LGU.
create unique index app_manifests_one_published_idx
  on public.app_manifests (lgu_id)
  where status = 'published';

create index app_manifests_lgu_created_idx
  on public.app_manifests (lgu_id, created_at desc);

create trigger app_manifests_set_updated_at
  before update on public.app_manifests
  for each row execute function private.set_updated_at();

alter table public.app_manifests enable row level security;
alter table public.app_manifests force row level security;

create policy app_manifests_lgu_read on public.app_manifests
  for select to authenticated
  using (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager', 'office_staff']
  ));

create policy app_manifests_lgu_write on public.app_manifests
  for all to authenticated
  using (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager']
  ))
  with check (private.has_lgu_role(
    lgu_id,
    array['verifier', 'lgu_admin', 'office_manager']
  ));

-- The citizen app reads the published manifest without an account. The view is
-- the only surface exposed to anon; drafts never leave the LGU side.
create or replace view public.public_app_manifest as
select
  m.lgu_id,
  m.version,
  m.schema_version,
  m.document,
  m.published_at
from public.app_manifests m
where m.status = 'published';

comment on view public.public_app_manifest is
  'The single published citizen-app manifest for an LGU. Read-only, no account '
  'required, no executable UI.';

grant select on public.public_app_manifest to anon, authenticated;

-- Component registry seed. Keys match registered native Flutter components.
insert into public.app_components (key, label, description, props_schema)
values
  ('hero', 'Hero', 'Title, subtitle and optional image', '{"title":"string","subtitle":"string","image":"string?"}'),
  ('section_header', 'Section header', 'Eyebrow, title, subtitle', '{"eyebrow":"string?","title":"string","subtitle":"string?"}'),
  ('facility_search', 'Facility search', 'Name, barangay and service search', '{"placeholder":"string?"}'),
  ('service_filters', 'Service filters', 'Structured service and facility-type filters', '{"services":"string[]"}'),
  ('facility_list', 'Facility list', 'Verified facility cards bound to published records', '{"limit":"number?","sort":"string?"}'),
  ('facility_map', 'Facility map', 'Published markers and entrance pins', '{"height":"number?","zoom":"number?"}'),
  ('route_panel', 'Route panel', 'Road route, distance, ETA and instructions', '{"showSteps":"boolean?"}'),
  ('assistance_search', 'Assistance search', 'Programme search and category filters', '{"categories":"string[]?"}'),
  ('assistance_list', 'Assistance list', 'Published programmes with trust and freshness labels', '{"limit":"number?"}'),
  ('contact_directory', 'Contact directory', 'Verified contacts with purpose and coverage', '{"topics":"string[]?"}'),
  ('call_911', 'Call 911', 'Direct call shortcut. Not a form and not a case', '{}'),
  ('saved_list', 'Saved list', 'Saved facilities and programmes', '{"emptyMessage":"string?"}'),
  ('profile_card', 'Profile card', 'Basic citizen profile and preferences', '{}'),
  ('notice', 'Notice', 'Short informational notice', '{"tone":"info|warning|danger","body":"string"}'),
  ('facility_detail_header', 'Facility detail header', 'Identity, publication and freshness state', '{"showFreshness":"boolean?"}')
on conflict (key) do nothing;

grant select on public.app_components to authenticated;
grant select, insert, update, delete on public.app_manifests to authenticated;
grant usage, select on all sequences in schema public to authenticated;
