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
      published_by is not null
      and published_at is not null
      and (
        published_snapshot is not null
        or (
          verification_status = 'verified'
          and program_name is not null
          and issuing_agency is not null
          and description is not null
          and eligible_beneficiaries is not null
          and application_procedure is not null
          and geographic_coverage is not null
          and official_contact is not null
        )
      )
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

alter table public.assistance enable row level security;
alter table public.assistance force row level security;
