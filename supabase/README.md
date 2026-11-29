# EmergenC backend

Supabase/Postgres backend for EmergenC: a verified healthcare facility
information, navigation, and assistance-discovery platform. The backend is shared
infrastructure for two product ends — the LGU verifier (City Health Office and
facility operators) and the citizen navigator. It is not a third product end, a
command centre, or a dispatch system.

## What is here

- `supabase/migrations/` — ordered SQL migrations. Apply in filename order.
- `supabase/seed.sql` — idempotent Cabadbaran demo data: LGU, barangays, offices,
  services, facilities, status, contacts, accreditation, hours, advisories,
  guides, and directory entries.
- `supabase/tests/` — SQL assertion suites. `00_bootstrap.sql` creates the local
  auth stubs and roles; it is not a production migration.
- `tools/pg/local.ps1` — local PostgreSQL 18 cluster on port 55432.
- `tools/pg/run-tests.ps1` — recreate `emergenc_test`, apply bootstrap +
  migrations, run the non-seed tests, apply the seed, run the seed tests.

## Requirements

- PostgreSQL 18 at `C:\Program Files\PostgreSQL\18\bin`.
- PowerShell.
- Optional: Supabase CLI via `npx supabase` for linking a hosted project.
- No Docker is required for the local test path.

## Local commands

```powershell
powershell -File tools/pg/local.ps1 -Action init
powershell -File tools/pg/local.ps1 -Action start
powershell -File tools/pg/local.ps1 -Action status
powershell -File tools/pg/run-tests.ps1
powershell -File tools/pg/local.ps1 -Action stop
```

`run-tests.ps1` starts the cluster if it is not already running. The local
cluster uses trust auth on `127.0.0.1:55432` and stores data in `.tmp/pgdata`.
Do not use it for anything but development.

## Applying to Supabase

```powershell
npx supabase link --project-ref <project-ref>
npx supabase db push
```

`supabase db reset` applies migrations and `seed.sql` to the linked local stack.
The production project must provide `auth.users`, `auth.uid()`, `auth.jwt()`,
`supabase_realtime`, and `pg_cron`; the migrations use them when present.

## Domain model

- **Identity and roles.** Citizens authenticate by phone OTP and may optionally
  add government-ID verification as trust data. LGU staff use
  `staff_memberships` with one of `lgu_admin`, `office_manager`, `office_staff`,
  or `verifier`. Facility operators are a restricted account type
  (`facility_operators`) scoped to a single facility, not a third product end or
  an LGU role.
- **Facilities.** `facilities` holds official identity, ownership, type/level,
  address, barangay, building and entrance coordinates, and publication and
  verification state. Related tables cover `facility_services`,
  `facility_hours`, `facility_contacts`, `facility_accreditations`,
  `facility_public_info`, and `facility_verifications`.
- **Verification and publication.** Facilities move through draft, verified,
  published, unpublished, and archived states. `facility_verifications` records
  evidence, verifier, dates, and review cadence; `content_revisions` keeps
  snapshots of published content.
- **Facility operator status and freshness.** `facility_status` carries
  facility-reported ER status, ambulance availability, optional bed information,
  overrides, and timestamps. TTL defaults and
  `private.mark_stale_facility_status()` keep stale information from being shown
  as current. `facility_status_events` is the append-only status history.
- **Assistance programmes.** `assistance_programmes` stores programme details,
  eligibility, office ownership, publication state, and versioning. Assistance is
  discovery and guidance only; EmergenC does not process applications.
- **Notifications.** `notifications` and `notification_outbox` carry
  facility-status, facility-stale, verification, advisory, and system notices
  that support information maintenance.
- **RLS and freshness.** RLS is enabled and forced on every table. Helpers live
  in the `private` schema and are security definer; policies call them through
  `(select private.fn())`. Freshness is computed by
  `private.freshness_state()` and the facility display views, so clients never
  reconstruct stale/fresh state themselves.

## History

The former coordination subsystem — cases, offers, assignments, dispatch, units,
crews, unit positions, case timelines, medical case snapshots, SLA dispatch
policies, responder availability, emergency request queues, and response-progress
notifications — is out of scope. Migration
`20261129002200_remove_coordination.sql` removes it; migrations
`20261129001100`–`20261129001900` remain in the tree only as immutable history and
must not be built on.

## Design notes

- Coordinates are `latitude`/`longitude` plus GeoJSON barangay boundaries in this
  phase. `private.geo_point_in_geojson` is the containment primitive. PostGIS
  generated columns and GiST indexes can be added later without changing the
  client contract.
- RLS is enabled and forced on every table. Helpers live in the `private` schema
  and are security definer. Policies use `(select private.fn())`.
- Facility live status is event-driven with TTLs. The views
  `public_facility_card`, `public_facility_detail`, `lgu_facility_admin`, and
  `responder_facility_status` own the display rules; clients do not reconstruct
  freshness. `responder_facility_status` is a facility-status projection for
  operational consumers, not a responder-availability or dispatch surface.
- `private.mark_stale_facility_status()` is scheduled every five minutes when
  `pg_cron` exists. It clears stale ER status and notifies the facility operators.
- `content_revisions` is written by triggers on publish/update of facilities,
  advisories, guides, and directory entries.
- The local `supabase/tests/00_bootstrap.sql` creates `auth` and role stubs. It is
  deliberately not a migration.
- Every citizen account is phone-verified first. Assistance is available to every
  phone-verified account; no PhilHealth or government ID gate. `citizen_profiles`
  carries `phone_verified_at`, and assistance RLS checks it.

## Test suites

| File | Covers |
|---|---|
| `10_foundation.sql` | tenants, barangays, offices, staff memberships |
| `20_identity.sql` | profiles, verification, medical profile, ICE, household |
| `30_facilities.sql` | facilities, hours, status defaults, operators, saves |
| `35_information.sql` | advisories, guides, directory, revisions |
| `40_helpers.sql` | RLS helpers, freshness, geo containment |
| `45_rls.sql` | tenant isolation, guest read, operator write scope, verifier scope |
| `50_freshness.sql` | fresh/aging/stale/unknown, override precedence, open-now |
| `60_notifications.sql` | saved-facility notifications, stale sweep, revisions |
| `70_seed.sql` | Cabadbaran seed counts and idempotency |
| `88_account_tiers.sql` | phone gate and assistance visibility for every phone-verified account |
