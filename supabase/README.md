# EmergenC backend

Phase 0 (tenancy, identity) and Phase 1 (information, facility verification,
freshness, notifications) for the citizen and LGU surfaces. Cases, dispatch, and
assistance are later plans.

## What is here

- `supabase/migrations/` — ordered SQL migrations. Apply in filename order.
- `supabase/seed.sql` — idempotent Cabadbaran demo data.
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
  freshness.
- `private.mark_stale_facility_status()` is scheduled every five minutes when
  `pg_cron` exists. It clears stale ER status and notifies the facility operators.
- `content_revisions` is written by triggers on publish/update of facilities,
  advisories, guides, and directory entries.
- The local `supabase/tests/00_bootstrap.sql` creates `auth` and role stubs. It is
  deliberately not a migration.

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
