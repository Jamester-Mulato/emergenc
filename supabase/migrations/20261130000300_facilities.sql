-- Healthcare facilities. Building and entrance coordinates are deliberately
-- separate; entrance coordinates win for navigation when present.
create table public.facilities (
  facility_id uuid primary key default gen_random_uuid(),
  official_name text not null,
  common_name text,
  facility_type text not null
    check (facility_type in (
      'hospital', 'district_hospital', 'provincial_hospital',
      'city_health_office', 'rural_health_unit', 'birthing_home',
      'diagnostic_laboratory', 'pharmacy', 'dialysis_center', 'other'
    )),
  ownership text not null
    check (ownership in (
      'national_government', 'provincial_government', 'city_government',
      'municipal_government', 'private', 'non_profit', 'unknown'
    )),
  address text not null,
  latitude double precision
    check (latitude is null or (latitude between -90 and 90)),
  longitude double precision
    check (longitude is null or (longitude between -180 and 180)),
  entrance_latitude double precision
    check (entrance_latitude is null or (entrance_latitude between -90 and 90)),
  entrance_longitude double precision
    check (entrance_longitude is null or (entrance_longitude between -180 and 180)),
  entrance_access_note text,
  hours_summary text,
  main_contact_number text
    check (
      main_contact_number is null
      or main_contact_number ~ '^[0-9+() .-]{7,24}$'
    ),
  facility_description text,
  facility_image text,
  available_services jsonb not null default '[]'::jsonb
    check (jsonb_typeof(available_services) = 'array'),
  emergency_availability text,

  verification_status text not null default 'discovered'
    check (verification_status in (
      'discovered', 'pending_verification', 'verified', 'needs_review',
      'rejected'
    )),
  verified_by uuid references public.profiles(user_id) on delete set null,
  verified_at timestamptz,
  last_updated_at timestamptz not null default now(),

  publication_status text not null default 'unpublished'
    check (publication_status in (
      'unpublished', 'published', 'expired', 'withdrawn'
    )),
  requires_reverification boolean not null default false,
  published_by uuid references public.profiles(user_id) on delete set null,
  published_at timestamptz,
  published_snapshot jsonb,
  published_version integer not null default 0
    check (published_version >= 0),
  withdrawn_at timestamptz,
  rejection_reason text,

  duplicate_of uuid references public.facilities(facility_id)
    on delete set null,
  created_by uuid references public.profiles(user_id) on delete set null,
  created_at timestamptz not null default now(),
  updated_by uuid references public.profiles(user_id) on delete set null,
  updated_at timestamptz not null default now(),
  last_source_retrieved_at timestamptz,
  next_review_at timestamptz,

  constraint facilities_coordinate_pair check (
    (latitude is null) = (longitude is null)
  ),
  constraint facilities_entrance_pair check (
    (entrance_latitude is null) = (entrance_longitude is null)
  ),
  constraint facilities_verified_evidence check (
    verification_status <> 'verified'
    or (verified_by is not null and verified_at is not null)
  ),
  constraint facilities_published_verified check (
    publication_status <> 'published'
    or (
      verified_by is not null
      and verified_at is not null
      and published_by is not null
      and published_at is not null
      and published_snapshot is not null
      and jsonb_typeof(published_snapshot) = 'object'
      and published_version >= 1
    )
  ),
  constraint facilities_not_own_duplicate check (
    duplicate_of is null or duplicate_of <> facility_id
  )
);

create index facilities_name_trgm_idx
  on public.facilities using gin (official_name gin_trgm_ops);
create index facilities_common_name_trgm_idx
  on public.facilities using gin (common_name gin_trgm_ops);
create index facilities_publication_idx
  on public.facilities (publication_status, verification_status);
create index facilities_type_idx on public.facilities (facility_type);
create index facilities_ownership_idx on public.facilities (ownership);
create index facilities_duplicate_of_idx
  on public.facilities (duplicate_of)
  where duplicate_of is not null;

alter table public.profiles
  add constraint profiles_assigned_facility_fkey
  foreign key (assigned_facility_id) references public.facilities(facility_id)
  on delete restrict;

create or replace function private.touch_facility()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  new.last_updated_at = now();
  return new;
end;
$$;

create trigger facilities_touch
  before update on public.facilities
  for each row execute function private.touch_facility();

-- A citizen-visible snapshot may only be created from a verified record, and a
-- published record may not be moved to a state that must be hidden without also
-- withdrawing it.
create or replace function private.guard_facility_publication()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.published_snapshot is not null then
    if jsonb_typeof(new.published_snapshot) <> 'object' then
      raise exception 'published_snapshot must be a JSON object'
        using errcode = '23514';
    end if;

    if tg_op = 'INSERT'
       or old.published_snapshot is distinct from new.published_snapshot then
      if new.verification_status <> 'verified'
         or new.verified_by is null
         or new.verified_at is null then
        raise exception 'A publication snapshot requires a verified record'
          using errcode = '23514';
      end if;
      if new.published_version < 1 then
        raise exception 'A publication snapshot requires a published version'
          using errcode = '23514';
      end if;
    end if;
  end if;

  if new.publication_status = 'published' then
    if new.published_snapshot is null
       or new.verified_by is null
       or new.verified_at is null
       or new.published_by is null
       or new.published_at is null then
      raise exception 'Published records require verification and a snapshot'
        using errcode = '23514';
    end if;
    if new.verification_status in ('discovered', 'needs_review', 'rejected') then
      raise exception 'Published records cannot be in verification state %',
        new.verification_status using errcode = '23514';
    end if;
  end if;

  return new;
end;
$$;

create trigger facilities_guard_publication
  before insert or update on public.facilities
  for each row execute function private.guard_facility_publication();

alter table public.facilities enable row level security;
alter table public.facilities force row level security;
