-- Sources, append-only verification history, and DeepSearch sessions.
create table public.sources (
  source_id uuid primary key default gen_random_uuid(),
  related_record_id uuid not null,
  record_type text not null
    check (record_type in ('facility', 'assistance', 'media')),
  source_title text not null,
  source_url text not null
    check (source_url ~ '^https?://'),
  issuing_organization text,
  source_type text not null default 'other'
    check (source_type in (
      'official_government_publication', 'government_agency_website',
      'facility_publication', 'healthcare_organization',
      'credible_third_party', 'other'
    )),
  publication_date date,
  retrieval_date date not null default current_date,
  source_reliability_notes text,
  created_by uuid references public.profiles(user_id) on delete set null,
  created_at timestamptz not null default now()
);

create index sources_record_idx
  on public.sources (record_type, related_record_id);
create index sources_retrieval_idx on public.sources (retrieval_date);

create table public.verification_history (
  history_id bigint generated always as identity primary key,
  record_id uuid not null,
  record_type text not null
    check (record_type in ('facility', 'assistance', 'media', 'source')),
  action text not null
    check (action in (
      'created', 'modified', 'submitted', 'approved', 'rejected',
      'needs_review', 'published', 'withdrawn', 'expired', 'reverified'
    )),
  previous_values jsonb,
  updated_values jsonb,
  responsible_user uuid references public.profiles(user_id)
    on delete restrict,
  remarks text,
  created_at timestamptz not null default now()
);

create index verification_history_record_idx
  on public.verification_history (record_type, record_id, created_at desc);
create index verification_history_user_idx
  on public.verification_history (responsible_user);

create table public.deepsearch_searches (
  search_id uuid primary key default gen_random_uuid(),
  search_type text not null
    check (search_type in ('facility', 'assistance')),
  search_query text not null,
  search_location text,
  search_date timestamptz not null default now(),
  search_status text not null default 'running'
    check (search_status in ('running', 'completed', 'partial', 'failed')),
  number_of_results integer not null default 0
    check (number_of_results >= 0),
  search_errors jsonb not null default '[]'::jsonb
    check (jsonb_typeof(search_errors) = 'array'),
  provider text,
  created_by uuid references public.profiles(user_id) on delete set null
);

create index deepsearch_searches_date_idx
  on public.deepsearch_searches (search_date desc);
create index deepsearch_searches_creator_idx
  on public.deepsearch_searches (created_by);

create table public.deepsearch_results (
  result_id uuid primary key default gen_random_uuid(),
  search_id uuid not null
    references public.deepsearch_searches(search_id) on delete cascade,
  record_id uuid not null,
  record_type text not null
    check (record_type in ('facility', 'assistance')),
  retrieval_date date not null default current_date,
  created_at timestamptz not null default now(),
  unique (search_id, record_type, record_id)
);

create index deepsearch_results_search_idx
  on public.deepsearch_results (search_id);
create index deepsearch_results_record_idx
  on public.deepsearch_results (record_type, record_id);

create or replace function private.guard_deepsearch_result()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.record_type = 'facility' then
    if not exists (
      select 1 from public.facilities where facility_id = new.record_id
    ) then
      raise exception 'DeepSearch result points at a missing facility'
        using errcode = '23503';
    end if;
  elsif new.record_type = 'assistance' then
    if not exists (
      select 1 from public.assistance where assistance_id = new.record_id
    ) then
      raise exception 'DeepSearch result points at a missing programme'
        using errcode = '23503';
    end if;
  end if;
  return new;
end;
$$;

create trigger deepsearch_results_guard
  before insert or update on public.deepsearch_results
  for each row execute function private.guard_deepsearch_result();

-- Source rows are append-friendly and auditable. The original URL, target, and
-- record type never change; correct a bad source by adding another source row.
create or replace function private.guard_source()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and (
    new.source_url is distinct from old.source_url
    or new.related_record_id is distinct from old.related_record_id
    or new.record_type is distinct from old.record_type
  ) then
    raise exception 'Source URL and target are immutable'
      using errcode = '23514';
  end if;

  if new.record_type = 'facility' then
    if not exists (
      select 1 from public.facilities where facility_id = new.related_record_id
    ) then
      raise exception 'Source points at a missing facility'
        using errcode = '23503';
    end if;
  elsif new.record_type = 'assistance' then
    if not exists (
      select 1 from public.assistance
      where assistance_id = new.related_record_id
    ) then
      raise exception 'Source points at a missing programme'
        using errcode = '23503';
    end if;
  elsif new.record_type = 'media' then
    if not exists (
      select 1 from public.media_resources where media_id = new.related_record_id
    ) then
      raise exception 'Source points at missing media'
        using errcode = '23503';
    end if;
  end if;

  return new;
end;
$$;

create trigger sources_guard
  before insert or update on public.sources
  for each row execute function private.guard_source();

-- Generic append-only audit trigger. Arguments: record type, id column.
create or replace function private.audit_record()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_type text := tg_argv[0];
  v_id_column text := tg_argv[1];
  v_id uuid;
  v_previous jsonb;
  v_updated jsonb;
  v_action text;
begin
  if tg_op = 'INSERT' then
    v_id := (to_jsonb(new) ->> v_id_column)::uuid;
    v_updated := to_jsonb(new);
    v_action := 'created';
  elsif tg_op = 'UPDATE' then
    v_id := (to_jsonb(new) ->> v_id_column)::uuid;
    v_previous := to_jsonb(old);
    v_updated := to_jsonb(new);
    v_action := 'modified';
  else
    return coalesce(new, old);
  end if;

  insert into public.verification_history
    (record_id, record_type, action, previous_values, updated_values,
     responsible_user)
  values
    (v_id, v_type, v_action, v_previous, v_updated, auth.uid());

  return coalesce(new, old);
end;
$$;

create trigger facilities_audit_insert
  after insert on public.facilities
  for each row execute function private.audit_record('facility', 'facility_id');

create trigger facilities_audit_update
  after update on public.facilities
  for each row execute function private.audit_record('facility', 'facility_id');

create trigger assistance_audit_insert
  after insert on public.assistance
  for each row execute function private.audit_record('assistance', 'assistance_id');

create trigger assistance_audit_update
  after update on public.assistance
  for each row execute function private.audit_record('assistance', 'assistance_id');

create trigger sources_audit_insert
  after insert on public.sources
  for each row execute function private.audit_record('source', 'source_id');

create trigger sources_audit_update
  after update on public.sources
  for each row execute function private.audit_record('source', 'source_id');

alter table public.sources enable row level security;
alter table public.sources force row level security;
alter table public.verification_history enable row level security;
alter table public.verification_history force row level security;
alter table public.deepsearch_searches enable row level security;
alter table public.deepsearch_searches force row level security;
alter table public.deepsearch_results enable row level security;
alter table public.deepsearch_results force row level security;

create policy sources_admin_read on public.sources
  for select to authenticated
  using ((select private.is_admin()));

create policy sources_admin_insert on public.sources
  for insert to authenticated
  with check ((select private.is_admin()));

create policy sources_admin_update on public.sources
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create policy verification_history_admin_read on public.verification_history
  for select to authenticated
  using ((select private.is_admin()));

create policy deepsearch_admin_read on public.deepsearch_searches
  for select to authenticated
  using ((select private.is_admin()));

create policy deepsearch_admin_insert on public.deepsearch_searches
  for insert to authenticated
  with check ((select private.is_admin()));

create policy deepsearch_admin_update on public.deepsearch_searches
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create policy deepsearch_results_admin_read on public.deepsearch_results
  for select to authenticated
  using ((select private.is_admin()));

create policy deepsearch_results_admin_insert on public.deepsearch_results
  for insert to authenticated
  with check ((select private.is_admin()));

grant select, insert, update on public.sources to authenticated;
grant select on public.verification_history to authenticated;
grant select, insert, update on public.deepsearch_searches to authenticated;
grant select, insert on public.deepsearch_results to authenticated;
