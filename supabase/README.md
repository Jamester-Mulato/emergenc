# EmergenC backend

Supabase/PostgreSQL backend shared by the LGU verification dashboard and the
Flutter citizen app. It is not a third product end, a dispatch system, or a case
manager.

## What is here

- `supabase/migrations/` — ordered SQL migrations. Apply in filename order.
- `supabase/seed.sql` — minimal local seed: two LGU accounts and one honestly
  incomplete facility. No invented contact number, coordinate, amount, or
  deadline is seeded.
- `supabase/tests/` — SQL assertion suites. `00_bootstrap.sql` creates the local
  `auth` stubs and roles; it is not a production migration.
- `tools/pg/local.ps1` — local PostgreSQL 18 cluster on port 55432.
- `tools/pg/run-tests.ps1` — recreate `emergenc_test`, apply bootstrap +
  migrations, run the non-seed tests, apply the seed, run the seed test.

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
and Storage. The bucket migration is a no-op where the `storage` schema is absent.

## Domain model

- **Accounts.** `profiles` has exactly two roles: `lgu_admin` and
  `facility_operator`. Operators must have one `assigned_facility_id`. There are
  no citizen accounts; citizens read public views anonymously and keep profile
  and saved items on the device.
- **Facilities.** `facilities` holds the Part 1.1 fields, separate building and
  entrance coordinates, audit columns, verification/publication state, and a
  `published_snapshot` used to keep the last approved version public while edits
  are re-verified.
- **Assistance.** `assistance` holds the Part 1.2 fields. Unknown amounts,
  deadlines, and eligibility conditions stay null. Past deadlines are excluded
  from the public view.
- **Sources.** `sources` stores every original title, URL, issuing organization,
  type, publication date, retrieval date, and reliability note. Multiple sources
  per record are retained. Source types carry the review priority: official
  government publication, government agency website, facility publication,
  recognized healthcare organization, credible third party, other.
- **Duplicates and merge.** `find_facility_duplicates(...)` and
  `find_programme_duplicates(...)` return similarity-scored candidates using
  normalized names, addresses, facility type, agency, and coordinates. Matching
  uses the effective published identity when a candidate is public.
  `merge_facility(...)` and `merge_programme(...)` copy non-empty fields and
  sources into the surviving record, withdraw the merged row, and preserve both
  histories. Exact published identity is protected by a unique index over the
  snapshot identity, with a separate address normalizer that does not strip
  words such as “center” or “hospital”.
- **Freshness and expiry.** Facility review is 180 days and assistance is 90
  days. Freshness considers both the review date and the newest source retrieval
  date. `private.freshness_state(...)` reports fresh, due soon, overdue, or
  unknown. `public.expire_due_assistance()` uses the effective snapshot deadline,
  moves past-deadline published programmes to `expired`, requires
  re-verification, writes history, and removes them from the public view. The LGU
  engine runs expiry on load, the public view filters past deadlines, and
  `pg_cron` schedules the transition when available.
- **History.** `verification_history` is append-only. Triggers record created and
  modified events; review and publication actions add their own rows in later
  stages. Client roles have no update or delete grant.
- **DeepSearch.** `deepsearch_searches` stores each session, its query, location,
  status, result count, and errors. `deepsearch_results` links each discovered
  facility or programme to the session that produced it.
- **Media.** `media_resources` stores approved instructional media, licensing,
  file location, checksum, language, duration, review status, reviewer, review
  date, and version. Offline distribution requires a licence, file, and SHA-256.
  Hosted Storage buckets `facility-images`, `media`, and `avatars` are created by
  the storage migration with public-read/admin-write (or owner-write) policies.
- **Public views.** `public_facilities`, `public_assistance`, and
  `public_media_resources` expose published-safe columns only to `anon`. They use
  the published snapshot and hide never-verified, rejected, needs-review,
  withdrawn, duplicate, and past-deadline records. `lgu_facilities` and
  `lgu_assistance` are the administrator projections; `operator_facility` is the
  whitelisted projection for a facility operator.

## Roles and RLS

- `anon`: select on the three public views only.
- `authenticated` citizen: not used; there are no citizen accounts.
- `facility_operator`: select on `operator_facility` (their assigned facility,
  safe columns only). Changes go through
  `public.operator_submit_facility_update(...)`, which updates only hours,
  contact, emergency availability, services, entrance note, and description, and
  returns the record to `pending_verification`. The published snapshot is not
  modified.
- `lgu_admin`: read `lgu_facilities` and `lgu_assistance`; write base records,
  sources, searches, and media; read history. Provision operators with
  `admin_provision_operator(...)` and suspend/disable accounts with
  `admin_set_account_status(...)`. Review and publish through
  `review_facility` / `publish_facility` / `withdraw_facility` and the
  `review_programme` / `publish_programme` / `withdraw_programme` equivalents.
  Those RPCs enforce the state machine, write snapshots, and append explicit
  history actions. Delete is not granted; records are withdrawn instead.
- Sources are append-friendly: the original URL, target, and record type are
  immutable, and source inserts/updates are audited. Add another source rather
  than rewriting the original link.

## Test suites

| File | Covers |
|---|---|
| `10_foundation.sql` | helper functions and name normalization |
| `20_accounts.sql` | roles, operator facility requirement, role helpers |
| `30_facilities.sql` | coordinates, phone, state constraints, services JSON |
| `40_assistance.sql` | publication requirements, documents JSON, deadlines |
| `50_provenance.sql` | multiple sources, append-only history, search sessions |
| `60_media.sql` | approval evidence, offline licensing/file/checksum, audit |
| `70_rls.sql` | public visibility, anon grants, operator scope, admin reads, RPC |
| `80_regressions.sql` | snapshot provenance, deadline projection, operator scope, provisioning, source integrity, DeepSearch links, anon denials |
| `90_lifecycle.sql` | submit, approve, needs review, reject, publish, withdraw, re-verify, expiry |
| `95_duplicates_freshness.sql` | duplicate scoring, published identity, merge, source/history survival, freshness, expiry |
| `70_seed.sql` | seed accounts and the unpublished, incomplete seed facility |

## Stage 1 scope

This stage replaces the old 27-migration history with the shared database. The
verification lifecycle RPCs, duplicate detection, freshness transitions, the LGU
dashboard, the Flutter data path, SOS guidance, and media administration follow
in Stages 2–9.

## Stage 3 scope

Duplicate detection and merge, source reliability ordering, freshness flags, and
automatic assistance expiry are implemented on top of the lifecycle. Discovery
conflicts and missing fields are retained on the record for later review.
