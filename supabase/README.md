# EmergenC backend

Phase 0 (tenancy, identity), Phase 1 (information, facility verification,
freshness, notifications), and Phase 2 (coordination: cases, dispatch, units,
live positions, medical access) for the citizen and LGU surfaces. Assistance is a
later plan.

## What is here

- `supabase/migrations/` — ordered SQL migrations. Apply in filename order.
- `supabase/seed.sql` — idempotent Cabadbaran demo data, including four units and
  SLA defaults.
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

## Coordination (Phase 2)

**911 owns emergency dispatch.** EmergenC is the verified-information and
LGU-coordination layer, not a second PSAP. Cases carry `dispatch_owner` (`911`,
`lgu`, `partner`), `handoff_channel`, and `external_ref`; `set_case_dispatch`
records a 911 referral or reassigns coordination ownership. The LGU command center
coordinates its own units and support, and its SLAs measure LGU acknowledgement
and coordination, not 911 dispatch.

A **Case** is created with `public.create_case(...)`. It resolves the LGU and
barangay from the point, picks the primary office, applies SLA deadlines, writes
the initial citizen update and event, and attaches a consented medical snapshot.
Guests (`is_anonymous` auth users) can create cases; `public.claim_guest_cases()`
re-claims them within 30 days when the same phone is verified.

Dispatch RPCs (all atomic, security definer):

| RPC | Purpose |
|---|---|
| `triage_case` | assign the primary office and severity |
| `offer_case` | create a time-boxed offer to an office/unit |
| `accept_offer` | create the assignment, cancel sibling offers, assign the unit |
| `decline_offer` | decline; return the case to triage when no offers remain |
| `assign_case` | command override, cancels offers and existing assignments |
| `transition_case` | `assigned → en_route → on_scene → transporting/handed_over → resolved → closed` |
| `cancel_case` | owner or command cancellation; frees units and assignments |
| `escalate_case` | raise the escalation level and notify command |
| `expire_offers` | expire pending offers and return the case to triage |
| `check_sla_breaches` | write one breach event per due milestone |
| `update_unit_position` | append history, upsert the current position |
| `add_case_update` | owner/responder/staff update |
| `grant_medical_access` | 15-minute break-glass grant plus access log |
| `revoke_medical_consent` | stop snapshot reads |

Roles: command dispatchers see all cases in their LGU; office staff see cases
where their office is primary, offered, or assigned; responders see cases
assigned to a unit they crew; citizens see their own case. Medical snapshots are
owner/assigned-responder/active-grant only.

Read models: `public_case_thread` (citizen-safe), `lgu_case_queue` (SLAs and
overdue flags), `responder_case` (no medical data), `case_map` (active cases).
Realtime is enabled for cases, offers, assignments, updates, and
`unit_current_position`; `unit_positions` history is not published.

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
- Every citizen account is phone-verified first. Guest = phone-verified, no ID;
  verified = phone + approved government ID. Guests read Information and
  Coordination, never Assistance. `citizen_profiles.phone_verified_at` and
  `account_tier` carry the state; a case insert trigger rejects unverified
  phones.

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
| `80_coordination_schema.sql` | cases, offers, assignments, units, positions |
| `81_medical_sla.sql` | medical snapshots, break-glass grants, SLA policies |
| `82_coordination_rls.sql` | case visibility, responder access, medical grants |
| `83_case_create.sql` | tenant resolution, guest cases, medical consent, claim |
| `84_dispatch.sql` | offer/accept/decline/expiry/override/transition/cancel/SLA |
| `85_positions_updates.sql` | position writes, updates, break-glass, revocation |
| `86_coordination_views.sql` | citizen thread, queue, responder view, case map |
| `87_911_first.sql` | 911 dispatch ownership, referral reference, owner/command RPC |
| `88_account_tiers.sql` | phone gate, guest vs verified tiers, assistance visibility |
