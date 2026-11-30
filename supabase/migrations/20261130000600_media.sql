-- Approved emergency instructional media.
create table public.media_resources (
  media_id uuid primary key default gen_random_uuid(),
  title text not null,
  emergency_category text not null
    check (emergency_category in (
      'difficulty_breathing', 'unconscious', 'not_breathing',
      'severe_bleeding', 'choking', 'seizures', 'chest_pain', 'stroke',
      'severe_burns', 'poisoning', 'cpr', 'aed', 'recovery_position', 'other'
    )),
  description text,
  media_type text not null
    check (media_type in ('video', 'illustration', 'diagram', 'animation')),
  original_source text,
  licensing_permission text,
  file_location text,
  duration text,
  duration_seconds integer
    check (duration_seconds is null or duration_seconds >= 0),
  language text not null default 'en',
  review_status text not null default 'pending'
    check (review_status in ('pending', 'approved', 'rejected', 'withdrawn')),
  reviewer uuid references public.profiles(user_id) on delete set null,
  reviewed_at timestamptz,
  content_version text not null default '1',
  last_checked_at timestamptz not null default now(),
  source_url text check (source_url is null or source_url ~ '^https?://'),
  sha256 text check (sha256 is null or sha256 ~ '^[0-9a-f]{64}$'),
  offline_allowed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint media_approved_evidence check (
    review_status <> 'approved'
    or (reviewer is not null and reviewed_at is not null)
  ),
  constraint media_offline_permission check (
    offline_allowed is false
    or (
      licensing_permission is not null
      and btrim(licensing_permission) <> ''
      and file_location is not null
      and sha256 is not null
    )
  )
);

create index media_category_idx on public.media_resources (emergency_category);
create index media_review_status_idx on public.media_resources (review_status);
create index media_offline_idx on public.media_resources (offline_allowed)
  where offline_allowed is true;

create trigger media_set_updated_at
  before update on public.media_resources
  for each row execute function private.set_updated_at();

create trigger media_audit_insert
  after insert on public.media_resources
  for each row execute function private.audit_record('media', 'media_id');

create trigger media_audit_update
  after update on public.media_resources
  for each row execute function private.audit_record('media', 'media_id');

alter table public.media_resources enable row level security;
alter table public.media_resources force row level security;

create policy media_admin_read on public.media_resources
  for select to authenticated
  using ((select private.is_admin()));

create policy media_admin_insert on public.media_resources
  for insert to authenticated
  with check ((select private.is_admin()));

create policy media_admin_update on public.media_resources
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

grant select, insert, update on public.media_resources to authenticated;
