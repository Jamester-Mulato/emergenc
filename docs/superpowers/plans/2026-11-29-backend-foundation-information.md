# Backend Foundation & Information Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Phase 0 and Phase 1 Postgres backend — tenancy, identity, facility verification, information content, RLS, freshness views, and in-app notifications — with a local test harness that runs the real migrations.

**Architecture:** SQL-first Supabase/Postgres. Migrations live in `supabase/migrations/`, applied in order. A local PostgreSQL 18 cluster on port 55432 runs the same migrations and SQL assertion suites. RLS is forced on every table; `security definer` helpers in a `private` schema do tenant and role checks. Citizen-facing display rules live in security-invoker views, not in the Flutter client.

**Tech Stack:** PostgreSQL 18, Supabase CLI 3.x (config/link only), PowerShell scripts, plain SQL assertion tests.

**Spec:** `docs/superpowers/specs/2026-11-29-emergenc-backend-domain-design.md`

## Global Constraints

- Postgres 15+ in production; local tests run on PostgreSQL 18.
- `bigint generated always as identity` primary keys; `uuid` only for auth user ids.
- `timestamptz` for all times; `numeric` for distances and money; no `timestamp` without time zone.
- Statuses are `text` with `check` constraints, not Postgres enums.
- Every tenant table carries `lgu_id`; no client-supplied `lgu_id`, `office_id`, `status`, or `citizen_id` is trusted.
- RLS enabled and forced on every table; policies call `private` security-definer helpers wrapped in `(select ...)`.
- Public content is visible only when `status = 'published'` and `deleted_at is null`.
- Facility live status carries `reported_at`, `reported_by`, `source`, and `expires_at`; stale data is never presented as current.
- Freshness contract: ER fresh 15 min / TTL 45 min; ambulance 5 / 15; bed count 30 / 60; service 30 days / 90 days; contacts 90 days / 180 days; structural verification 180 days (90 for high-acuity).
- Timezone `Asia/Manila`; currency `PHP`.
- No product code outside `supabase/`, `tools/pg/`, `docs/`, and `.gitignore` until Phase 1 is verified.

## Review Focus

- **Tenant isolation:** a request made as LGU A staff must never return LGU B rows, even through a view or a helper.
- **Guest emergency path:** an anonymous session can read public content and must still be able to create a case in Phase 2; Phase 1 must not block the anonymous role at the schema level.
- **Facility operator scope:** a facility operator can update its own live status and hours, but cannot edit structural facts, verification, or another facility.
- **Freshness honesty:** a status past `expires_at` must render as stale/unknown, never as a current "open" or a live bed count.
- **Verification gating:** a citizen without an approved, unexpired verification cannot read assistance programmes (Phase 3 table, but the helper and gate ship now).
- **Seed idempotency:** applying `seed.sql` twice must not duplicate rows or fail.

---

### Task 1: Local Postgres and migration runner

**Files:**
- Create: `supabase/config.toml`
- Create: `tools/pg/local.ps1`
- Create: `tools/pg/run-tests.ps1`
- Create: `supabase/tests/00_bootstrap.sql`
- Modify: `.gitignore`
- Create: `supabase/migrations/.gitkeep`

**Interfaces:**
- Consumes: PostgreSQL 18 binaries at `C:\Program Files\PostgreSQL\18\bin`.
- Produces: `tools/pg/local.ps1 -Action init|start|stop|reset|status`, `tools/pg/run-tests.ps1`, a running cluster on `127.0.0.1:55432`, database `emergenc_test`, roles `anon`, `authenticated`, `service_role`, schema `auth` with `auth.uid()` and `auth.jwt()` stubs.

- [ ] **Step 1: Add local artifacts to `.gitignore`**

Append:
```gitignore
# Local backend tooling
.tmp/
supabase/.temp/
```

- [ ] **Step 2: Write `supabase/tests/00_bootstrap.sql`**

It must create roles, the `auth` schema, an `auth.users` stub table, and the helper functions before migrations run:
```sql
create schema if not exists auth;
create table if not exists auth.users (
  id uuid primary key,
  phone text,
  email text,
  is_anonymous boolean not null default false,
  created_at timestamptz not null default now()
);
create or replace function auth.uid() returns uuid
language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$$;
create or replace function auth.jwt() returns jsonb
language sql stable as $$
  select coalesce(nullif(current_setting('request.jwt.claims', true), '')::jsonb, '{}'::jsonb);
$$;
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then
    create role anon nologin;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then
    create role authenticated nologin;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then
    create role service_role nologin bypassrls;
  end if;
end $$;
grant usage on schema auth to anon, authenticated, service_role;
grant select on auth.users to authenticated, service_role;
```

- [ ] **Step 3: Write `tools/pg/local.ps1`**

Actions: `init` runs `initdb -D .tmp/pgdata -U postgres --auth=trust --encoding=UTF8 --no-locale`; appends `port = 55432` and `listen_addresses = '127.0.0.1'` to `postgresql.conf`; `start` runs `pg_ctl -D .tmp/pgdata -o "-p 55432" -l .tmp/pg.log start`; `stop` runs `pg_ctl stop`; `reset` drops and recreates `emergenc_test`; `status` runs `pg_isready`.

- [ ] **Step 4: Write `tools/pg/run-tests.ps1`**

The script:
1. drops and recreates `emergenc_test`,
2. applies `supabase/tests/00_bootstrap.sql`,
3. applies every `supabase/migrations/*.sql` in lexical order with `psql -v ON_ERROR_STOP=1 -f`,
4. applies `supabase/seed.sql`, then
5. applies every `supabase/tests/*.sql` except `00_bootstrap.sql` in lexical order.

Any non-zero `$LASTEXITCODE` stops the run.

- [ ] **Step 5: Initialize the cluster and verify the bootstrap**

Run: `powershell -File tools/pg/local.ps1 -Action init`, then `-Action start`.
Run: `& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -h 127.0.0.1 -p 55432 -U postgres -d postgres -f supabase/tests/00_bootstrap.sql -c "select auth.uid() is null as uid_stub_ok;"`.
Expected: `uid_stub_ok = t` and the roles exist.

- [ ] **Step 6: Commit**

```bash
git add .gitignore supabase/config.toml supabase/tests/00_bootstrap.sql tools/pg
git commit -m "chore(backend): local Postgres and migration harness"
```

---

### Task 2: Foundation schema

**Files:**
- Create: `supabase/migrations/20261129000100_foundation.sql`
- Test: `supabase/tests/10_foundation.sql`

**Interfaces:**
- Produces tables `lgus`, `barangays`, `offices`, `office_services`, `staff_memberships`; function `private.set_updated_at()`; helper `private.touch_updated_at()` trigger.
- `barangays.boundary_geojson jsonb` holds a GeoJSON Polygon/MultiPolygon; `latitude`/`longitude` are `double precision`.

- [ ] **Step 1: Write the failing test**

`10_foundation.sql` asserts:
```sql
begin;
insert into lgus (slug, name, region, province) values ('cabadbaran', 'Cabadbaran City', 'Caraga', 'Agusan del Norte');
insert into barangays (lgu_id, code, name, boundary_geojson) values
  ((select id from lgus where slug='cabadbaran'), 'POB-01', 'Poblacion 1', '{"type":"Polygon","coordinates":[[[125.52,9.11],[125.55,9.11],[125.55,9.14],[125.52,9.14],[125.52,9.11]]]}');
insert into offices (lgu_id, org_type, kind, name) values
  ((select id from lgus where slug='cabadbaran'), 'lgu', 'command_center', 'Cabadbaran Command Center');
insert into office_services (office_id, service_type) values
  ((select id from offices where name='Cabadbaran Command Center'), 'medical_transport');
insert into staff_memberships (user_id, lgu_id, office_id, role) values
  ('00000000-0000-0000-0000-000000000001', (select id from lgus where slug='cabadbaran'), null, 'lgu_admin');
do $$ begin
  begin
    insert into staff_memberships (user_id, lgu_id, office_id, role)
    values ('00000000-0000-0000-0000-000000000001', (select id from lgus where slug='cabadbaran'), null, 'lgu_admin');
    raise exception 'duplicate membership accepted';
  exception when unique_violation then null;
  end;
end $$;
rollback;
```

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `lgus` does not exist.

- [ ] **Step 3: Implement the migration**

Create the tables with the design's columns, `id bigint generated always as identity primary key`, `created_at`/`updated_at`, `status` checks, and these constraints:
- `lgus.slug` unique.
- `barangays` unique `(lgu_id, code)`; index `(lgu_id)`.
- `offices` index `(lgu_id, kind)`; `org_type in ('lgu','national_agency','hospital','ngo','private_provider')`.
- `office_services` primary key `(office_id, service_type)`.
- `staff_memberships` unique `(user_id, office_id, role)` with `office_id` nullable, and index `(user_id, status)`.
- All FKs indexed.
- `private.set_updated_at()` trigger on every mutable table.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000100_foundation.sql supabase/tests/10_foundation.sql
git commit -m "feat(db): tenancy and staff foundation"
```

---

### Task 3: Identity and personal readiness

**Files:**
- Create: `supabase/migrations/20261129000200_identity.sql`
- Test: `supabase/tests/20_identity.sql`

**Interfaces:**
- Produces `citizen_profiles`, `citizen_verifications`, `medical_profiles`, `emergency_contacts`, `household_members`, `saved_facilities`, `saved_guides`.
- `citizen_verifications.status` is `pending|approved|rejected|expired`; `expires_at` is required for `approved`.

- [ ] **Step 1: Write the failing test**

Assert: a profile can be created for an auth user; an approved verification with `expires_at > now()` passes; an approved verification without `expires_at` fails; a saved facility is unique per `(user_id, facility_id)`; an emergency contact requires a name and phone. Use `begin; ... rollback;`.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `citizen_profiles` does not exist.

- [ ] **Step 3: Implement the migration**

Create the tables. Add:
- `citizen_profiles.home_lgu_id` FK to `lgus`, nullable.
- `citizen_verifications` check `status in (...)`, `expires_at not null` when status is `approved`, index `(user_id, status)`, unique partial index one active verification per user.
- `saved_facilities` unique `(user_id, facility_id)`; `alias text`; `is_primary boolean`; `saved_at`.
- `saved_guides` unique `(user_id, guide_id)`; `pinned boolean`.
- `emergency_contacts` with `name`, `phone`, `relationship`, `is_primary`.
- All user tables FK `user_id` to `auth.users(id) on delete cascade` in Supabase; in local tests the stub table satisfies it.
- Indexes on every FK.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000200_identity.sql supabase/tests/20_identity.sql
git commit -m "feat(db): citizen identity and readiness"
```

---

### Task 4: Facility and verification schema

**Files:**
- Create: `supabase/migrations/20261129000300_facilities.sql`
- Test: `supabase/tests/30_facilities.sql`

**Interfaces:**
- Produces `service_catalog`, `facilities`, `facility_services`, `facility_status`, `facility_status_events`, `facility_verifications`, `facility_operators`, `facility_hours`, `facility_hour_exceptions`, `facility_contacts`, `facility_accreditations`, `facility_public_info`, `facility_issues`.
- `facilities.verification_status in ('unverified','lgu_verified','lgu_verified_with_live_status','suspended')`.
- `facility_status.er_status in ('open','divert','limited','closed','unknown')`.

- [ ] **Step 1: Write the failing test**

Assert: a facility can be created with `latitude`/`longitude`; `ownership` rejects an unknown value; a facility operator row is unique per `(facility_id, user_id)`; `facility_hours` rejects `closes_at <= opens_at` unless `is_24h`; `facility_status` accepts an ER status and reports; a stale `er_expires_at` is allowed but a status with `er_status != 'unknown'` requires `er_reported_at` and `er_expires_at`.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `facilities` does not exist.

- [ ] **Step 3: Implement the migration**

Create the tables with the design's columns. Add:
- `facilities` unique `(lgu_id, slug)`; indexes `(lgu_id, status)`, `(barangay_id)`, `(office_id)`, `(latitude, longitude)`, `(verification_status)`.
- `facility_services` primary key `(facility_id, service_code)`; `state in ('available','limited','unavailable','unknown')`.
- `facility_status` primary key `facility_id`, check `er_status`, check that non-unknown ER status has both timestamps.
- `facility_status_events` append-only, index `(facility_id, reported_at desc)`.
- `facility_verifications` status check, index `(facility_id, verified_at desc)`.
- `facility_operators` unique `(facility_id, user_id)`, index `(user_id, status)`.
- `facility_hours` check `is_24h or (opens_at is not null and closes_at is not null and closes_at > opens_at)`.
- `facility_issues` status check `open|resolved|dismissed`, index `(status, created_at)`.
- `service_catalog` lookup with `code`, `label`, `category`, `citizen_visible`, `sort_order`.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000300_facilities.sql supabase/tests/30_facilities.sql
git commit -m "feat(db): facilities, hours, live status, verification"
```

---

### Task 5: Information content

**Files:**
- Create: `supabase/migrations/20261129000400_information.sql`
- Test: `supabase/tests/35_information.sql`

**Interfaces:**
- Produces `advisories`, `guides`, `guide_steps`, `directory_entries`, `content_revisions`.
- Content statuses: `draft|published|archived`; advisories add `scheduled|active|expired`.

- [ ] **Step 1: Write the failing test**

Assert: an advisory with `starts_at > ends_at` fails; a published advisory requires `published_at`; `guide_steps` positions are unique per guide; a directory entry requires a name and phone; a content revision accepts an arbitrary JSON snapshot.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `advisories` does not exist.

- [ ] **Step 3: Implement the migration**

Create the tables. Add:
- `advisories` check `ends_at is null or ends_at > starts_at`; index `(lgu_id, status, starts_at desc)`; `barangay_ids bigint[]`.
- `guides` unique `(lgu_id, slug)`.
- `guide_steps` unique `(guide_id, position)`.
- `directory_entries` index `(lgu_id, category)`.
- `content_revisions` index `(lgu_id, entity_type, entity_id, revision desc)`; `snapshot jsonb not null`.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000400_information.sql supabase/tests/35_information.sql
git commit -m "feat(db): advisories, guides, directory, revisions"
```

---

### Task 6: RLS helper functions

**Files:**
- Create: `supabase/migrations/20261129000500_private_helpers.sql`
- Test: `supabase/tests/40_helpers.sql`

**Interfaces:**
- Produces `private.is_anonymous()`, `private.current_lgu_ids() returns setof bigint`, `private.office_ids_for_current_user() returns setof bigint`, `private.has_lgu_role(bigint, text[])`, `private.is_office_member(bigint)`, `private.is_command_staff(bigint)`, `private.is_verified_citizen()`, `private.is_facility_operator(bigint)`, `private.freshness_state(timestamptz, timestamptz) returns text`.
- All are `security definer`, `set search_path = ''`, and read `auth.uid()` internally.

- [ ] **Step 1: Write the failing test**

Set `request.jwt.claim.sub` to a membership user and assert:
```sql
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
select private.has_lgu_role((select id from lgus where slug='cabadbaran'), array['lgu_admin']);
-- expected: true
```
Assert an unrelated user gets `false`; an anonymous JWT gets `is_anonymous() = true`; `freshness_state(now(), now() + interval '10 minutes') = 'fresh'`; `freshness_state(now() - interval '1 hour', now() - interval '5 minutes') = 'stale'`.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `private.has_lgu_role` does not exist.

- [ ] **Step 3: Implement the helpers**

Use `auth.uid()` and `auth.jwt()`; return `false`/empty when `auth.uid()` is null. `freshness_state` returns `unknown` when `reported_at` is null, `stale` when `expires_at <= now()`, `fresh` when `reported_at >= now() - fresh_window`, otherwise `aging`. Use the 15-minute ER fresh window for the generic helper; facility-specific views pass their own windows.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000500_private_helpers.sql supabase/tests/40_helpers.sql
git commit -m "feat(db): RLS helper functions"
```

---

### Task 7: RLS policies and grants

**Files:**
- Create: `supabase/migrations/20261129000600_rls.sql`
- Test: `supabase/tests/45_rls.sql`

**Interfaces:**
- Consumes the Task 6 helpers.
- Produces policies for every Phase 0/1 table; `alter table ... enable row level security` and `force row level security`.

- [ ] **Step 1: Write the failing test**

As `authenticated`:
- A citizen sees only its own `citizen_profiles`, `saved_facilities`, `emergency_contacts`, `medical_profiles`.
- An LGU A staff member sees LGU A facilities and not LGU B.
- A facility operator can update its own `facility_status` but not another facility's.
- An anonymous session sees published facilities only.
- A citizen cannot update a facility.
- A verifier can insert a `facility_verifications` row for its LGU.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because policies are missing (rows leak or operations are denied incorrectly).

- [ ] **Step 3: Implement the policies**

For each table:
- `select` policy for the intended audience.
- `insert`/`update`/`delete` policies only where the design allows.
- Public content: `to anon, authenticated` + `status='published' and deleted_at is null`.
- Staff content: `to authenticated` + `private.is_office_member(office_id)` or `private.has_lgu_role(lgu_id, array[...])`.
- Facility status: `update` for `private.is_facility_operator(facility_id)` or command/admin.
- Citizen tables: `user_id = (select auth.uid())`.
- Verification: owner insert/read; verifier read/write.
- `grant usage on schema public to anon, authenticated;` and explicit table grants.
- Wrap all helper calls in `(select ...)`.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000600_rls.sql supabase/tests/45_rls.sql
git commit -m "feat(db): row-level security and grants"
```

---

### Task 8: Freshness and facility views

**Files:**
- Create: `supabase/migrations/20261129000700_facility_views.sql`
- Test: `supabase/tests/50_freshness.sql`

**Interfaces:**
- Produces `public_facility_card`, `public_facility_detail`, `lgu_facility_admin`, `responder_facility_status`; all `with (security_invoker = true)`.
- Produces `private.facility_er_display(facility_id)` and `private.facility_er_age_minutes(facility_id)` or equivalent view expressions.

- [ ] **Step 1: Write the failing test**

Seed one facility with `er_status='open'`, `er_reported_at=now() - 5 min`, `er_expires_at=now() + 40 min`; assert the card shows `open` and `fresh`. Update to `er_reported_at=now() - 2 hours`, `er_expires_at=now() - 1 hour`; assert the card shows `unknown` and the label contains `Call to confirm`. Set an unexpired `override_status='divert'`; assert the card shows `divert` and source `command override`.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because the views do not exist.

- [ ] **Step 3: Implement the views**

`public_facility_card` selects only citizen-safe fields: id, slug, name, kind, ownership, latitude, longitude, verification label, last verified, derived open/closed, ER display, ER age, freshness, top three visible services. `public_facility_detail` adds address, contacts, hours, services, accreditations, public info, provenance, and `can_report_outdated`. `lgu_facility_admin` adds verification, operator, and stale flags. `responder_facility_status` exposes operational fields only.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000700_facility_views.sql supabase/tests/50_freshness.sql
git commit -m "feat(db): freshness-aware facility views"
```

---

### Task 9: Notifications and facility triggers

**Files:**
- Create: `supabase/migrations/20261129000800_notifications.sql`
- Test: `supabase/tests/60_notifications.sql`

**Interfaces:**
- Produces `device_tokens`, `notifications`, `notification_outbox`; trigger `private.on_facility_status_change()`; trigger `private.on_content_publish()`.
- Notification kinds: `facility_status`, `facility_stale`, `verification`, `advisory`, `system`.

- [ ] **Step 1: Write the failing test**

A user saves a facility. Updating the facility's `er_status` to `divert` inserts one `notifications` row for that user and one `notification_outbox` row with channel `push`. Updating an unsaved facility inserts none. Publishing an advisory inserts a notification for users in the LGU (or records an outbox row). A stale transition inserts a notification for the facility's operators.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because the tables/triggers do not exist.

- [ ] **Step 3: Implement the tables and triggers**

- `notifications` with `user_id`, `kind`, `title`, `body`, `entity_type`, `entity_id`, `read_at`, `created_at`; index `(user_id, created_at desc)` and partial unread.
- `notification_outbox` with `channel in ('push','sms','email')`, `recipient`, `template`, `payload jsonb`, `status pending|sent|failed`, `attempts`, `next_attempt_at`.
- `device_tokens` unique `(user_id, token)`.
- `on_facility_status_change` writes a `facility_status_events` row, sets expiry defaults when null, and notifies saved users on a change to `divert|limited|closed`.
- `on_content_publish` writes a `content_revisions` row when a published content item changes.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129000800_notifications.sql supabase/tests/60_notifications.sql
git commit -m "feat(db): notifications and facility triggers"
```

---

### Task 10: Cabadbaran seed

**Files:**
- Create: `supabase/seed.sql`
- Test: `supabase/tests/70_seed.sql`

**Interfaces:**
- Produces one LGU, three barangays with GeoJSON boundaries, the core offices, the service catalogue, eight facilities with hours/services/contacts/accreditations/public info, one advisory, three guides, and six directory entries.

- [ ] **Step 1: Write the failing test**

Assert after applying `seed.sql`: one LGU, three barangays, at least five offices, eight facilities, at least ten service catalogue rows, one published advisory, three guides, six directory entries. Re-apply `seed.sql` and assert the same counts (idempotent).

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: FAIL because `supabase/seed.sql` does not exist.

- [ ] **Step 3: Implement the seed**

Use `insert ... on conflict (slug) do update` for LGU, facilities, guides; `on conflict do nothing` for join rows. Set one facility `er_status='divert'` fresh, one `open` stale, one `unknown`, and one `lgu_verified` without live status. Use the eight sample facilities from `lib/emergenc/citizen/care/care_data.dart` as the data source.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/seed.sql supabase/tests/70_seed.sql
git commit -m "feat(db): Cabadbaran seed data"
```

---

### Task 11: Full verification and backend README

**Files:**
- Create: `supabase/README.md`
- Modify: `README.md` (one link to the backend README)

**Interfaces:**
- Produces the commands a new builder runs: local init/start, run tests, apply to Supabase.

- [ ] **Step 1: Run the full suite**

Run: `powershell -File tools/pg/run-tests.ps1`.
Expected: all test files print `PASS` and the process exits 0.

- [ ] **Step 2: Verify the Flutter app is untouched**

Run: `flutter analyze`.
Expected: `No issues found!`

- [ ] **Step 3: Write the backend README**

Document: requirements (PostgreSQL 18, PostGIS bundle, npx Supabase CLI), local commands, migration order, test layout, how to link a hosted Supabase project, and the Phase 2 boundary (cases/dispatch are not in this plan).

- [ ] **Step 4: Commit**

```bash
git add supabase/README.md README.md
git commit -m "docs(backend): setup and test guide"
```

---

## Self-Review

- **Spec coverage:** Phase 0 tables (Task 2–3), Phase 1 facilities and content (Task 4–5), RLS (Task 6–7), freshness views (Task 8), notifications (Task 9), seed (Task 10). Cases, dispatch, assistance, and audit are explicitly Phase 2–4 and have their own plans.
- **Type consistency:** `lgu_id bigint`, `facility_id bigint`, `user_id uuid`, `status text`, `latitude`/`longitude double precision`; view names match the design.
- **Review Focus tests:** tenant isolation and facility operator scope in Task 7; freshness honesty in Task 8; verification gating helper in Task 6; seed idempotency in Task 10; guest read path in Task 7.
- **Deliberate deviation:** coordinates are stored as `latitude`/`longitude` plus GeoJSON boundaries for the first migration, not PostGIS `geography`. This keeps local tests runnable without a PostGIS build; a later migration can add generated `geography` columns and GiST indexes without changing the API. The design's PostGIS choice remains the target for production spatial indexing.
