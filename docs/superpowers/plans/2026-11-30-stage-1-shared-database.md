# Stage 1 — Shared Database Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the old schema with a fresh Supabase/PostgreSQL database for facilities, assistance, sources, accounts, verification history, DeepSearch sessions, and media, with RLS and SQL tests.

**Architecture:** Ordered SQL migrations create public tables, private security-definer helpers, append-only history triggers, published-only views, and role policies. A local PostgreSQL 18 cluster (port 55432) runs bootstrap + migrations + assertion suites through `tools/pg/run-tests.ps1`. No citizen accounts exist; citizens are `anon` readers. Verification and publication stay separate.

**Tech Stack:** PostgreSQL 18, Supabase-style `auth` stubs, pgcrypto, pg_trgm, PowerShell test runner.

**Spec:** `docs/superpowers/specs/2026-11-30-emergenc-complete-implementation-spec.md`
**Design:** `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md`

## Global Constraints

- One database shared by LGU web and Flutter; no per-app database.
- Unknown stays null. Never fabricate contacts, coordinates, amounts, or deadlines.
- Verification status and publication status are separate columns.
- Citizens (`anon`) read only published public views; no base-table access.
- Facility operators read/update only their assigned facility; no approval or publication.
- Only `lgu_admin` approves and publishes.
- History is append-only; no hard deletes of facilities, assistance, sources, or history.
- Building and entrance coordinates are separate; entrance wins for navigation.
- No citizen accounts and no `profiles` row for citizens.

## Review Focus

- A record with `publication_status = 'published'` but `verification_status != 'verified'` must never appear publicly.
- An operator must never read or write a facility other than the assigned one, even by guessing a UUID.
- Null/unknown contact, amount, or deadline must remain null and must not render as a plausible value.
- A source URL added to any record must survive every update and merge.
- A past assistance deadline must remove the programme from active public listings.

---

### Task 1: Clean slate and test harness

**Files:**
- Delete: `supabase/migrations/*.sql`, `supabase/seed.sql`, `supabase/tests/*.sql`
- Delete: `lib/emergenc/lgu/web/**` and old LGU-only login/state wiring
- Modify: `lib/emergenc/emergenc_app.dart` (temporary rebuild placeholder for the LGU web surface)
- Create: `supabase/tests/00_bootstrap.sql`
- Modify: `tools/pg/run-tests.ps1`

**Interfaces:**
- Produces: `auth.users`, `auth.uid()`, `auth.jwt()`, roles `anon`/`authenticated`/`service_role`, `tests.assert_true(bool,text)`, `tests.assert_eq(anyelement,anyelement,text)`, `tests.set_user(uuid)`, `tests.clear_user()`.
- Produces: a passing empty migration run and a `supabase/migrations/` directory ready for ordered files.

- [ ] **Step 1: Delete the old backend and LGU web code**

Remove all old migration/seed/test SQL and `lib/emergenc/lgu/web`. Replace the LGU branch in `emergenc_app.dart` with a temporary `_LguRebuildPlaceholder` so `flutter analyze` can still run during Stage 1.

- [ ] **Step 2: Recreate `00_bootstrap.sql`**

Keep the existing auth stubs and assertion helpers. Add `auth.uid()` reading `request.jwt.claim.sub`, `auth.jwt()`, `tests.set_user`, `tests.clear_user`, and the three roles. Grant `usage` on `auth` and `tests`.

- [ ] **Step 3: Update the runner**

Keep `run-tests.ps1` applying bootstrap → migrations in filename order → tests. Keep the optional seed pass keyed on `70_seed.sql`.

- [ ] **Step 4: Verify the empty run**

Run: `powershell -File tools/pg/run-tests.ps1`
Expected: database recreated, bootstrap applied, no migrations/tests, “All backend tests passed.”

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "chore: clear old backend and lgu web for rebuild"
```

---

### Task 2: Foundation migration

**Files:**
- Create: `supabase/migrations/20261130000100_foundation.sql`
- Test: `supabase/tests/10_foundation.sql`

**Interfaces:**
- Produces: extensions `pgcrypto`, `pg_trgm`; schema `private`; `private.set_updated_at() returns trigger`; `private.normalize_name(text) returns text`.

- [ ] **Step 1: Write the failing test**

Assert `private.set_updated_at()` exists and that `private.normalize_name('Cabadbaran District Hospital, Inc.')` returns `cabadbaran district hospital`.

- [ ] **Step 2: Run it and confirm failure**

Run: `powershell -File tools/pg/run-tests.ps1`
Expected: FAIL because the function does not exist.

- [ ] **Step 3: Implement the migration**

Create the extensions, schema, `set_updated_at`, and `normalize_name` (lower-case, strip punctuation, collapse whitespace, drop `hospital|center|centre|inc|city of` only for comparison output).

- [ ] **Step 4: Run tests to verify they pass**

Run: `powershell -File tools/pg/run-tests.ps1`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000100_foundation.sql supabase/tests/10_foundation.sql
git commit -m "feat(db): add foundation helpers"
```

---

### Task 3: Accounts and profiles

**Files:**
- Create: `supabase/migrations/20261130000200_accounts.sql`
- Test: `supabase/tests/20_accounts.sql`

**Interfaces:**
- Produces: `public.profiles(user_id, full_name, email, account_role, assigned_facility_id, account_status, avatar_url, notification_preferences, created_at, updated_at)`.
- Produces: `private.is_admin() returns boolean`, `private.is_operator() returns boolean`, `private.operator_facility_id() returns uuid`.
- Produces: RLS `profiles_select_self`, `profiles_admin_all`.

- [ ] **Step 1: Write the failing test**

Insert an admin profile and an operator profile; assert the operator row is rejected without `assigned_facility_id`; assert an admin row is rejected with one; assert `private.is_admin()` is true only for an active admin.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because `public.profiles` does not exist.

- [ ] **Step 3: Implement the migration**

Create the table with the role/status checks and the operator-facility check. Add `updated_at` trigger. Add security-definer helpers `set search_path = ''`. Enable and force RLS. Add self-read and admin-all policies. Grant select/insert/update to `authenticated`, no delete.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000200_accounts.sql supabase/tests/20_accounts.sql
git commit -m "feat(db): add lgu accounts and role helpers"
```

---

### Task 4: Facilities

**Files:**
- Create: `supabase/migrations/20261130000300_facilities.sql`
- Test: `supabase/tests/30_facilities.sql`

**Interfaces:**
- Produces: `public.facilities` with all Part 1.1 columns, audit columns, `published_snapshot jsonb`, `published_version int`, `duplicate_of uuid`, `rejection_reason text`, `last_source_retrieved_at timestamptz`, `next_review_at timestamptz`.
- Produces: `profiles.assigned_facility_id → facilities.facility_id` FK.
- Produces: trigram index on `official_name`, `common_name`; index on `publication_status`, `verification_status`.

- [ ] **Step 1: Write the failing test**

Assert a valid facility inserts; a latitude without longitude fails; a phone with letters fails; `verification_status='verified'` without `verified_by`/`verified_at` fails; `publication_status='published'` with `verification_status='discovered'` fails; entrance coordinates are stored separately from building coordinates.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the table does not exist.

- [ ] **Step 3: Implement the migration**

Create the table, constraints, indexes, and the profile FK (`on delete restrict`). Add `updated_at` trigger. Enable and force RLS but add policies in Task 7.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000300_facilities.sql supabase/tests/30_facilities.sql
git commit -m "feat(db): add facilities schema"
```

---

### Task 5: Assistance

**Files:**
- Create: `supabase/migrations/20261130000400_assistance.sql`
- Test: `supabase/tests/40_assistance.sql`

**Interfaces:**
- Produces: `public.assistance` with all Part 1.2 columns plus `published_snapshot jsonb`, `published_version int`, `duplicate_of uuid`, `rejection_reason text`, `last_source_retrieved_at timestamptz`, `next_review_at timestamptz`.
- Produces: trigram indexes on `program_name`; index on `assistance_category`, `application_deadline`.

- [ ] **Step 1: Write the failing test**

Assert a valid programme inserts; a published unverified programme fails; a negative or non-numeric `benefit_amount` is allowed only as text/null (no numeric default); a past deadline is stored but `publication_status` cannot be `published` after expiry (enforced in Stage 3; here assert the value is preserved).

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the table does not exist.

- [ ] **Step 3: Implement the migration**

Create the table, checks, indexes, and `updated_at` trigger. Enable and force RLS; policies in Task 7.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000400_assistance.sql supabase/tests/40_assistance.sql
git commit -m "feat(db): add assistance schema"
```

---

### Task 6: Sources, history, and DeepSearch sessions

**Files:**
- Create: `supabase/migrations/20261130000500_provenance.sql`
- Test: `supabase/tests/50_provenance.sql`

**Interfaces:**
- Produces: `public.sources`, `public.verification_history`, `public.deepsearch_searches`.
- Produces: `private.audit_facility()` and `private.audit_assistance()` triggers writing history with `action`, `previous_values`, `updated_values`, `responsible_user`, `remarks`.
- Produces: history append-only policies; no update/delete grants.

- [ ] **Step 1: Write the failing test**

Insert two sources for one facility and assert both remain. Update the facility and assert a history row is written with the changed values. Attempt to update/delete a history row as `authenticated` and assert it fails. Insert a search session with two results and assert it is distinguishable by `search_id`.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the tables do not exist.

- [ ] **Step 3: Implement the migration**

Create the tables and checks. Add audit triggers on facilities/assistance insert/update. Revoke update/delete on history from all client roles. Enable and force RLS; policies in Task 7.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000500_provenance.sql supabase/tests/50_provenance.sql
git commit -m "feat(db): add sources, audit history and deepsearch sessions"
```

---

### Task 7: Media resources

**Files:**
- Create: `supabase/migrations/20261130000600_media.sql`
- Test: `supabase/tests/60_media.sql`

**Interfaces:**
- Produces: `public.media_resources` with all Part 1.7 columns plus `source_url`, `sha256`, `offline_allowed`, `created_at`.
- Produces: review-status check and append-only review history through `verification_history` (`record_type='media'`).

- [ ] **Step 1: Write the failing test**

Assert a pending media row inserts; an approved row without reviewer/reviewed_at fails; `offline_allowed=true` without `licensing_permission` fails; a withdrawn row remains readable by an admin.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the table does not exist.

- [ ] **Step 3: Implement the migration**

Create the table and checks. Add trigger to audit media review changes. Enable and force RLS; policies in Task 8.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000600_media.sql supabase/tests/60_media.sql
git commit -m "feat(db): add media resources"
```

---

### Task 8: Public views and RLS policies

**Files:**
- Create: `supabase/migrations/20261130000700_rls_views.sql`
- Test: `supabase/tests/70_rls.sql`

**Interfaces:**
- Produces: `public.public_facilities`, `public.public_assistance`, `public.public_media_resources`.
- Produces: grants `select` on views to `anon, authenticated`; no base-table grants to `anon`; admin CRUD on base tables; operator select on own facility.
- Produces: `public.operator_submit_facility_update(...)` restricted RPC.

- [ ] **Step 1: Write the failing test**

For each of the eight states, assert the public views expose only verified+published and hide the rest. Assert `anon` cannot `select` base facilities. Assert an admin can read drafts. Assert an operator sees only the assigned facility and cannot insert/update another. Assert an operator cannot change `verification_status` or `publication_status` directly.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the views/policies do not exist.

- [ ] **Step 3: Implement the migration**

Create views with explicit safe column lists and filters. Revoke all on base tables from `anon`; grant read on views. Add admin and operator policies. Add the operator RPC as `security definer` with an explicit search path; it updates only the six allowed fields and sets `pending_verification`.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130000700_rls_views.sql supabase/tests/70_rls.sql
git commit -m "feat(db): add public views, rls and operator rpc"
```

---

### Task 9: Minimal seed

**Files:**
- Create: `supabase/seed.sql`
- Test: `supabase/tests/70_seed.sql`

**Interfaces:**
- Produces: two auth users (`admin@emergenc.local`, `operator@emergenc.local`) and matching profiles, plus one unverified facility with null contact/coordinates and no sources. No invented public facts.

- [ ] **Step 1: Write the failing test**

Assert exactly two profiles exist; one admin and one operator; the operator is assigned to the seed facility; the seed facility is not published and has null contact/coordinates.

- [ ] **Step 2: Run it and confirm failure**

Expected: FAIL because the seed does not exist.

- [ ] **Step 3: Implement the seed**

Insert `auth.users` and `profiles` idempotently with fixed UUIDs. Insert one `discovered` facility with `publication_status='unpublished'` and null unknown fields.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/seed.sql supabase/tests/70_seed.sql
git commit -m "feat(db): add minimal seed accounts"
```

---

### Task 10: Stage 1 verification

**Files:**
- Modify: `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md` only if a decision changed.

- [ ] **Step 1: Run the backend suite**

Run: `powershell -File tools/pg/run-tests.ps1`
Expected: every migration applies and every test passes.

- [ ] **Step 2: Run Flutter static checks**

Run: `flutter analyze`
Expected: no issues (temporary LGU placeholder included).

- [ ] **Step 3: Report**

Report tables, policies, tests, known gaps, and the Stage 2 start. Wait for approval.
