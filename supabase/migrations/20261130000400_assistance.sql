-- Assistance programmes. Missing facts stay null; nothing is defaulted to a
-- plausible benefit, deadline, or eligibility condition.
create table public.assistance (
  assistance_id uuid primary key default gen_random_uuid(),
  program_name text not null,
  issuing_agency text,
  assistance_category text not null
    check (assistance_category in (
      'medical_assistance', 'financial_assistance', 'hospitalization',
      'medicines', 'laboratory', 'diagnostic', 'philhealth', 'dswd', 'doh',
      'provincial_government', 'local_government', 'other'
    )),
  description text,
  eligible_beneficiaries text,
  eligibility_conditions text,
  required_documents jsonb not null default '[]'::jsonb
    check (jsonb_typeof(required_documents) = 'array'),
  application_procedure text,
  benefit_coverage text,
  benefit_amount text,
  geographic_coverage text,
  application_deadline date,
  official_contact text,
  retrieval_date date,
  publication_date date,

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

  duplicate_of uuid references public.assistance(assistance_id)
    on delete set null,
  created_by uuid references public.profiles(user_id) on delete set null,
  created_at timestamptz not null default now(),
  updated_by uuid references public.profiles(user_id) on delete set null,
  updated_at timestamptz not null default now(),
  last_source_retrieved_at timestamptz,
  next_review_at timestamptz,

  constraint assistance_verified_evidence check (
    verification_status <> 'verified'
    or (verified_by is not null and verified_at is not null)
  ),
  constraint assistance_published_verified check (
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
  constraint assistance_not_own_duplicate check (
    duplicate_of is null or duplicate_of <> assistance_id
  )
);

create index assistance_name_trgm_idx
  on public.assistance using gin (program_name gin_trgm_ops);
create index assistance_category_idx on public.assistance (assistance_category);
create index assistance_publication_idx
  on public.assistance (publication_status, verification_status);
create index assistance_deadline_idx
  on public.assistance (application_deadline)
  where application_deadline is not null;
create index assistance_duplicate_of_idx
  on public.assistance (duplicate_of)
  where duplicate_of is not null;

create or replace function private.touch_assistance()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  new.last_updated_at = now();
  return new;
end;
$$;

create trigger assistance_touch
  before update on public.assistance
  for each row execute function private.touch_assistance();

create or replace function private.guard_assistance_publication()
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

create trigger assistance_guard_publication
  before insert or update on public.assistance
  for each row execute function private.guard_assistance_publication();

alter table public.assistance enable row level security;
alter table public.assistance force row level security;
