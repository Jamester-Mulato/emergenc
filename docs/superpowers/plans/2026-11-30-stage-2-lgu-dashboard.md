# Stage 2 — LGU Dashboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the LGU verification dashboard as a working Flutter web console with exactly Facilities, Assistance, and Settings, backed by a real lifecycle engine, both DeepSearch flows, and an officer review overlay.

**Architecture:** Add lifecycle RPCs to PostgreSQL (submit, approve, needs review, reject, publish, withdraw, re-verify) that write snapshots and history. Build a Flutter `LguEngine` with a repository interface: `DemoLguRepository` (persistent in-memory engine for local use, clearly labelled) and `SupabaseLguRepository` (GoTrue + PostgREST + RPCs for hosted). DeepSearch uses a provider contract with a deterministic fixture provider locally and an Edge Function provider when configured. The UI reads through the engine and never fabricates approval or publication.

**Tech Stack:** Flutter web, existing EmergenC theme/widgets, PostgreSQL RPCs, Supabase Auth/PostgREST, `url_launcher`, `shared_preferences`.

**Spec:** `docs/superpowers/specs/2026-11-30-emergenc-complete-implementation-spec.md`
**Design:** `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md`

## Global Constraints

- Exactly three primary sections: Facilities, Assistance, Settings. No fourth.
- Facility operators see only their assigned facility and cannot approve or publish.
- DeepSearch never approves or publishes. Discovered records start `discovered` + `unpublished`.
- Verified and published are separate. Publishing requires verification and a snapshot.
- Unknown stays unknown. No invented contacts, coordinates, amounts, or deadlines.
- Demo mode is labelled everywhere. It never claims to be a live hosted backend.
- Every source link is retained and clickable; no AI summary is presented as proof.

## Review Focus

- An officer must not be able to publish a record that has never been verified.
- A rejected or needs-review record must not remain citizen-visible.
- An operator must not see or mutate another facility, even by id.
- A past assistance deadline must not be publishable or publicly active.
- DeepSearch discoveries must never appear public until a separate approval and publication.

---

### Task 1: Lifecycle RPC engine

**Files:**
- Create: `supabase/migrations/20261130001000_lifecycle_rpcs.sql`
- Test: `supabase/tests/90_lifecycle.sql`

**Interfaces:**
- Produces: `public.review_facility(uuid, text, text)`, `public.publish_facility(uuid)`, `public.withdraw_facility(uuid, text)`, and the assistance equivalents.
- Produces: history actions `submitted`, `approved`, `needs_review`, `rejected`, `published`, `withdrawn`, `reverified`.

- [ ] **Step 1: Write the failing lifecycle test**

Discover → submit → approve → publish → public view shows; withdraw → hidden; reject → hidden; needs review → hidden; publish without a source or verification fails; operator calls fail with `42501`; assistance with a past deadline cannot publish.

- [ ] **Step 2: Run and confirm failure**

Run: `powershell -File tools/pg/run-tests.ps1`
Expected: FAIL because the RPCs do not exist.

- [ ] **Step 3: Implement the RPCs**

Admin-only, `security definer`, `set search_path = ''`. Approve sets verifier/timestamp and a 180/90-day review date. Publish builds the complete snapshot, increments the version, and requires verified status plus at least one source. Reject/needs-review withdraw a published record. Withdraw preserves the snapshot and history.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261130001000_lifecycle_rpcs.sql supabase/tests/90_lifecycle.sql
git commit -m "feat(db): add verification and publication lifecycle rpcs"
```

---

### Task 2: LGU models and local engine

**Files:**
- Create: `lib/emergenc/lgu/models/lgu_models.dart`
- Create: `lib/emergenc/lgu/data/lgu_repository.dart`
- Create: `lib/emergenc/lgu/data/demo_lgu_repository.dart`
- Test: `test/lgu/lgu_engine_test.dart`

**Interfaces:**
- Produces: `LguFacility`, `LguProgramme`, `LguSource`, `LguHistoryEntry`, `LguSearchSession`, `LguUser`, `LguRole`, `ReviewAction`.
- Produces: `LguRepository` with `facilities`, `programmes`, `saveFacility`, `saveProgramme`, `reviewFacility`, `publishFacility`, `withdrawFacility`, `reviewProgramme`, `publishProgramme`, `withdrawProgramme`, `sourcesFor`, `historyFor`, `runFacilitySearch`, `runAssistanceSearch`, `saveDiscovery`, `provisionOperator`, `setAccountStatus`.

- [ ] **Step 1: Write failing engine tests**

A discovered facility can be submitted, approved, published, and is then visible in the public projection; a past-deadline programme cannot publish; an operator cannot review or publish; a review writes history.

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test test/lgu/lgu_engine_test.dart`
Expected: FAIL because the models/repository do not exist.

- [ ] **Step 3: Implement models and the demo repository**

Mirror the SQL rules in Dart. Persist the demo database to `SharedPreferences` as JSON. Label `isDemo`.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/models lib/emergenc/lgu/data test/lgu/lgu_engine_test.dart
git commit -m "feat(lgu): add models and demo lifecycle engine"
```

---

### Task 3: Auth, session, and DeepSearch provider

**Files:**
- Create: `lib/emergenc/lgu/data/lgu_auth.dart`
- Create: `lib/emergenc/lgu/data/discovery.dart`
- Create: `lib/emergenc/lgu/data/supabase_lgu_repository.dart`
- Test: `test/lgu/lgu_auth_test.dart`, `test/lgu/discovery_test.dart`

**Interfaces:**
- Produces: `LguAuthService.signIn(email, password) -> LguSession`, `signOut()`, `isHosted`.
- Produces: `DiscoveryProvider.search(DiscoveryRequest) -> DiscoveryResult`; `FixtureDiscoveryProvider`; `EdgeDiscoveryProvider`.
- Produces: `SupabaseLguRepository` using `/auth/v1`, `/rest/v1`, and the lifecycle RPCs.

- [ ] **Step 1: Write failing tests**

Demo admin signs in and is `lgu_admin`; operator signs in with a facility; wrong password fails; fixture facility search returns sources, missing fields, conflicts, and at least one duplicate candidate; fixture assistance search returns programmes.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL because the services do not exist.

- [ ] **Step 3: Implement**

Demo credentials: `cho@emergenc.local` / `demo1234` and `operator@emergenc.local` / `demo1234`. Hosted mode uses GoTrue REST with the anon key. Fixture discoveries are clearly labelled and never auto-published.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/data test/lgu/lgu_auth_test.dart test/lgu/discovery_test.dart
git commit -m "feat(lgu): add auth, session and discovery providers"
```

---

### Task 4: Login and shell

**Files:**
- Create: `lib/emergenc/lgu/lgu_login.dart`
- Create: `lib/emergenc/lgu/lgu_shell.dart`
- Modify: `lib/emergenc/emergenc_app.dart`
- Test: `test/lgu/lgu_shell_test.dart`

**Interfaces:**
- Consumes: `LguAuthService`, `LguEngine`.
- Produces: `LguLoginScreen`, `LguWebsiteShell` with exactly Facilities, Assistance, Settings; operator sees My Facility only.

- [ ] **Step 1: Write failing widget tests**

Sign in as CHO → three section labels; operator → no Assistance/Settings; sign out returns to login; mode badge says Local demo.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL.

- [ ] **Step 3: Implement login and shell**

Reuse `EcTheme`, `EcColors`, `EcButton`, `EcBrand`. Provide demo quick sign-in only when the auth service is demo.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/lgu_login.dart lib/emergenc/lgu/lgu_shell.dart lib/emergenc/emergenc_app.dart test/lgu/lgu_shell_test.dart
git commit -m "feat(lgu): rebuild login and three-section shell"
```

---

### Task 5: Facilities list, form, detail, and actions

**Files:**
- Create: `lib/emergenc/lgu/facilities/facilities_screen.dart`
- Create: `lib/emergenc/lgu/facilities/facility_form.dart`
- Create: `lib/emergenc/lgu/facilities/facility_detail.dart`
- Test: `test/lgu/facilities_screen_test.dart`

**Interfaces:**
- Consumes: `LguEngine`.
- Produces: search, type/ownership/verification/publication filters, add/edit, detail, submit/approve/needs-review/reject/publish/withdraw.

- [ ] **Step 1: Write failing widget tests**

The list filters by verification; the form validates coordinates and phone; editing one field preserves the rest; approve then publish makes the record published; reject hides it; operator cannot see publish.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL.

- [ ] **Step 3: Implement the screens**

Use a data table/card list and a side detail panel. Keep the form to the 17 required fields plus sources. Show missing/conflicting fields.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/facilities test/lgu/facilities_screen_test.dart
git commit -m "feat(lgu): add facilities workspace"
```

---

### Task 6: DeepSearch flows and discovery review

**Files:**
- Create: `lib/emergenc/lgu/facilities/facility_deepsearch.dart`
- Create: `lib/emergenc/lgu/facilities/discovery_review.dart`
- Create: `lib/emergenc/lgu/facilities/assistance_deepsearch.dart`
- Test: `test/lgu/deepsearch_flow_test.dart`

**Interfaces:**
- Consumes: `DiscoveryProvider`, `LguEngine`.
- Produces: Facility DeepSearch and Assistance DeepSearch buttons in Facilities; review panel with retrieved fields, sources, original links, missing fields, conflicts, duplicate candidates, retrieval date; save as pending; never publish.

- [ ] **Step 1: Write failing flow tests**

Click Facility DeepSearch → run → results → open review → save → record appears in Facilities as discovered/unpublished with sources. Click Assistance DeepSearch → save → artifact appears in Assistance, not public.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL.

- [ ] **Step 3: Implement the flow**

Search buttons live in Facilities. Assistance results are saved to the Assistance workspace with a discovery banner. Links open externally.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/facilities test/lgu/deepsearch_flow_test.dart
git commit -m "feat(lgu): add facility and assistance deepsearch flows"
```

---

### Task 7: Assistance workspace and review overlay

**Files:**
- Create: `lib/emergenc/lgu/assistance/assistance_screen.dart`
- Create: `lib/emergenc/lgu/assistance/assistance_overlay.dart`
- Create: `lib/emergenc/lgu/assistance/assistance_form.dart`
- Test: `test/lgu/assistance_screen_test.dart`

**Interfaces:**
- Consumes: `LguEngine`.
- Produces: search, category/status filters, discovery date, review overlay with all Step 11 fields and clickable links, approve/needs-review/reject, edit, withdraw, expiry detection.

- [ ] **Step 1: Write failing widget tests**

The overlay shows every Step 11 field and source links; approve allows publish; needs review hides it; reject requires a reason and hides it; expired deadline shows "Expired" and cannot publish.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL.

- [ ] **Step 3: Implement the workspace**

Use a full-width list and a modal overlay. Keep the form editable per field. Publish is a separate action after approval.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/assistance test/lgu/assistance_screen_test.dart
git commit -m "feat(lgu): add assistance workspace and review overlay"
```

---

### Task 8: Settings

**Files:**
- Create: `lib/emergenc/lgu/settings/settings_screen.dart`
- Test: `test/lgu/settings_screen_test.dart`

**Interfaces:**
- Consumes: `LguEngine`, auth service.
- Produces: officer profile, display name, profile image, password management, account security, notification preferences, dashboard appearance, session management, sign out. No records management.

- [ ] **Step 1: Write failing widget tests**

Settings shows only account/personalisation groups; changing display name persists; sign out works; no facility/assistance management controls exist.

- [ ] **Step 2: Run and confirm failure**

Expected: FAIL.

- [ ] **Step 3: Implement Settings**

Use local preferences for appearance/notifications. Password management delegates to Supabase Auth in hosted mode and is disabled with an explanation in demo mode.

- [ ] **Step 4: Run tests to verify they pass**

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/emergenc/lgu/settings test/lgu/settings_screen_test.dart
git commit -m "feat(lgu): add settings"
```

---

### Task 9: Stage 2 verification

- [ ] **Step 1:** Run `powershell -File tools/pg/run-tests.ps1` — all backend tests pass.
- [ ] **Step 2:** Run `flutter analyze` — no issues.
- [ ] **Step 3:** Run `flutter test` — all tests pass.
- [ ] **Step 4:** Run `flutter build web` — builds.
- [ ] **Step 5:** Report completed/incomplete work and wait for approval before Stage 3.
