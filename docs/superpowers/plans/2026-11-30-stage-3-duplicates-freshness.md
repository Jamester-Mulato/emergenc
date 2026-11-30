# Stage 3 — Duplicates, Source Reliability, and Freshness Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Complete Part 3: preserve discovery conflicts, detect and merge duplicates before they become public, rank sources by reliability, and flag or expire stale information without creating new records.

**Architecture:** Add SQL duplicate-search functions, merge RPCs, published-identity unique indexes, and an expiry function. Mirror the same rules in the demo engine. The LGU console shows duplicate warnings before saving, offers merge/update, ranks sources, and displays freshness states. Expired assistance is hidden publicly and marked `expired`.

**Tech Stack:** PostgreSQL/pg_trgm, Flutter LGU engine, existing theme/widgets.

**Spec:** `docs/superpowers/specs/2026-11-30-emergenc-complete-implementation-spec.md` (Part 3)
**Design:** `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md` (§8, §18.4–18.5)

## Global Constraints

- Verification and publication stay separate.
- Duplicate matching is a warning before save and a hard block only for exact published identity.
- Merge never deletes rows; sources and history survive.
- Unknown stays unknown.
- Expired or withdrawn assistance disappears from public listings.
- Re-verification updates the same record; it never creates a duplicate.

## Review Focus

- Two published facilities with the same normalized name and address must not both be public.
- Merging must copy sources and preserve the merged record's history.
- A past deadline must transition to expired and disappear.
- Freshness flags must not claim a record is current when its review date has passed.
- Duplicate checks must exclude the record being edited.

---

### Task 1: SQL duplicate, merge, freshness, expiry

**Files:**
- Create: `supabase/migrations/20261130001100_duplicates_freshness.sql`
- Test: `supabase/tests/95_duplicates_freshness.sql`

**Interfaces:**
- Produces: `public.find_facility_duplicates(...)`, `public.find_programme_duplicates(...)`.
- Produces: `public.merge_facility(uuid, uuid)`, `public.merge_programme(uuid, uuid)`.
- Produces: `private.freshness_state(timestamptz, integer)`, `public.expire_due_assistance()`.
- Produces: unique published-identity indexes for facilities and assistance.
- Produces: `source_conflicts` and `discovery_missing_fields` columns.

- [ ] **Step 1: Write the failing SQL tests** for duplicate matching, published identity blocking, merge source/history preservation, freshness buckets, and expiry.
- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement the migration.**
- [ ] **Step 4: Run tests and confirm pass.**
- [ ] **Step 5: Commit.**

---

### Task 2: Engine models and demo parity

**Files:**
- Modify: `lib/emergenc/lgu/models/lgu_models.dart`
- Modify: `lib/emergenc/lgu/data/lgu_backend.dart`
- Modify: `lib/emergenc/lgu/data/demo_lgu_backend.dart`
- Modify: `lib/emergenc/lgu/data/supabase_lgu_backend.dart`
- Test: `test/lgu/lgu_engine_test.dart`

**Interfaces:**
- Produces: `DuplicateMatch`, `findFacilityDuplicates`, `findProgrammeDuplicates`, `mergeFacility`, `mergeProgramme`, `expireDueAssistance`.
- Produces: model fields `sourceConflicts`, `discoveryMissingFields`, `freshness`.

- [ ] **Step 1: Write failing engine tests** for duplicate detection, merge, exact published-identity blocking, conflict persistence, freshness, and expiry.
- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement models and backend parity.**
- [ ] **Step 4: Run tests and confirm pass.**
- [ ] **Step 5: Commit.**

---

### Task 3: UI — duplicate warning/merge, reliability, freshness

**Files:**
- Create: `lib/emergenc/lgu/duplicates.dart`
- Modify: `lib/emergenc/lgu/facilities/facilities_screen.dart`
- Modify: `lib/emergenc/lgu/facilities/facility_detail.dart`
- Modify: `lib/emergenc/lgu/assistance/assistance_screen.dart`
- Modify: `lib/emergenc/lgu/facilities/facility_deepsearch.dart`
- Modify: `lib/emergenc/lgu/lgu_ui.dart`
- Test: `test/lgu/lgu_shell_test.dart`

**Interfaces:**
- Consumes: duplicate/merge/freshness engine methods.
- Produces: duplicate dialog with Open existing / Merge / Save anyway; source reliability rank labels; freshness pills; expired badges.

- [ ] **Step 1: Write failing widget tests** for duplicate warning before save, merge action, freshness pill, and expired programme.
- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement the UI.**
- [ ] **Step 4: Run tests and confirm pass.**
- [ ] **Step 5: Commit.**

---

### Task 4: Stage 3 verification

- [ ] Run `powershell -File tools/pg/run-tests.ps1`.
- [ ] Run `flutter analyze`.
- [ ] Run `flutter test`.
- [ ] Run `flutter build web --no-wasm-dry-run`.
- [ ] Report and wait for approval before Stage 4.
