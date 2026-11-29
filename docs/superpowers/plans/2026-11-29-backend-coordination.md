# Coordination Backend Implementation Plan (Phase 2)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the coordination backend — cases, central/partner dispatch, units, live positions, case updates, medical snapshots, SLA, and the atomic RPCs that move a case from request to closure.

**Architecture:** SQL-first Supabase/Postgres, continuing the Phase 0–1 conventions. All case mutations are `security definer` RPCs so dispatch is atomic; clients get select-only RLS on coordination tables. Tenant resolution happens inside `create_case`. Realtime publishes case changes and the latest unit position; position history stays out of the publication.

**Tech Stack:** PostgreSQL 18, existing local harness, Supabase RLS/Realtime, plain SQL tests.

**Spec:** `docs/superpowers/specs/2026-11-29-emergenc-backend-domain-design.md`

## Global Constraints

- Every coordination row carries `lgu_id` directly or through its case/unit.
- Direct `insert/update/delete` on `cases`, `case_offers`, `case_assignments`, `units`, `unit_crew`, `unit_positions`, `unit_current_position`, `case_events`, `case_medical_snapshots`, and `medical_access_grants` is revoked from clients. Mutations go through RPCs.
- RLS is forced. Reads use `private` security-definer helpers.
- Case status: `submitted, triaged, dispatching, assigned, en_route, on_scene, transporting, handed_over, resolved, closed, cancelled, failed`.
- Offer status: `pending, accepted, declined, expired, cancelled`.
- Unit status: `available, assigned, en_route, on_scene, transporting, out_of_service`.
- Offer TTL default 90 seconds. Command override can assign directly.
- One primary active assignment per case.
- Guest case creation is allowed. `origin = 'guest'` only for anonymous auth users.
- Medical snapshot is consent-only, immutable, revocable, and visible only to owner, assigned responder, or command with an active break-glass grant.
- `unit_positions` is range-partitioned monthly; `unit_current_position` is the replicated row.
- Tests must pass with `powershell -File tools/pg/run-tests.ps1`.

## Review Focus

- **Tenant resolution:** a case created at a coordinate resolves to the barangay/LGU that contains it; a point outside all boundaries falls back to home/default LGU and flags `service_area_mismatch`.
- **Guest path:** an anonymous session can create and read its own case without a profile or verification.
- **Atomic dispatch:** accepting an offer creates the assignment, cancels sibling offers, updates the unit, changes the case status, and writes events in one transaction.
- **Expiry honesty:** an expired offer cannot be accepted; the case returns to a dispatchable state and escalates.
- **Medical leakage:** a command dispatcher cannot read a snapshot without a logged grant; revocation blocks reads.
- **Position scope:** a citizen sees only the active unit position for their own case; history is staff-only.

---

### Task 1: Coordination schema

**Files:**
- Create: `supabase/migrations/20261129001100_coordination.sql`
- Test: `supabase/tests/80_coordination_schema.sql`

**Interfaces:**
- Produces `cases`, `case_offers`, `case_assignments`, `units`, `unit_crew`, `unit_current_position`, `unit_positions`, `case_updates`, `case_events`, `case_links`, `case_attachments`, `sla_policies`.
- Produces sequence `public.case_code_seq`, function `private.next_case_code()`.

- [ ] **Step 1: Write the failing test**

Assert: a case can be inserted with a generated `EMC-YYYY-NNNNNN` code; an offer with `expires_at <= offered_at` fails; a second primary active assignment for one case fails; a unit position without a partition works; `case_updates` and `case_events` accept rows.

- [ ] **Step 2: Run it and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL because `cases` does not exist.

- [ ] **Step 3: Implement the migration**

Create the tables from the design. Add:
- `cases` checks: origin/citizen pairing, lat/lng pairing, status/closed pairing.
- `case_offers` check `expires_at > offered_at`; partial unique `(case_id, office_id) where status='pending'`.
- `case_assignments` partial unique `(case_id) where primary and ended_at is null`.
- `units` unique `(lgu_id, call_sign)`.
- `unit_positions` partitioned by `recorded_at` with a default partition.
- Add `cases.current_offer_id` / `current_assignment_id` deferrable FKs after the referenced tables exist.
- Indexes for queues, offers, assignments, positions.

- [ ] **Step 4: Run the test to verify it passes**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001100_coordination.sql supabase/tests/80_coordination_schema.sql
git commit -m "feat(db): coordination schema"
```

---

### Task 2: Medical snapshot and SLA schema

**Files:**
- Create: `supabase/migrations/20261129001200_medical_sla.sql`
- Test: `supabase/tests/81_medical_sla.sql`

**Interfaces:**
- Produces `case_medical_snapshots`, `medical_access_grants`, `data_access_log`, `sla_policies`.

- [ ] **Step 1: Write the failing test**

Assert: a snapshot requires `consented_at`; `expires_at > consented_at`; `revoked_at >= consented_at`; a grant requires a reason; a grant expires; SLA policies accept a null office (default policy).

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement**

Create the four tables with indexes and checks. `data_access_log` records actor, subject, entity, reason.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001200_medical_sla.sql supabase/tests/81_medical_sla.sql
git commit -m "feat(db): medical snapshots, grants, and SLA"
```

---

### Task 3: Coordination RLS and helpers

**Files:**
- Create: `supabase/migrations/20261129001300_coordination_rls.sql`
- Test: `supabase/tests/82_coordination_rls.sql`

**Interfaces:**
- Consumes the Phase 1 helpers.
- Produces `private.is_case_owner`, `private.is_case_command_staff`, `private.is_case_office_member`, `private.is_case_responder`, `private.is_case_participant`, `private.has_active_medical_grant`, `private.is_unit_crew`.

- [ ] **Step 1: Write the failing test**

As a citizen, see only own cases. As command staff of LGU A, see LGU A cases but not B. As a partner office, see offered/assigned cases only. As a responder on a unit, see the assigned case. As an unrelated citizen, see no case updates or positions.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement helpers and policies**

Enable/force RLS on all coordination tables. Select policies as above. Revoke direct writes on the mutation-only tables. Grant select on cases/offers/assignments/updates/units/positions to authenticated; public cases are never anonymous-readable.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001300_coordination_rls.sql supabase/tests/82_coordination_rls.sql
git commit -m "feat(db): coordination RLS"
```

---

### Task 4: Case creation RPC and tenant resolution

**Files:**
- Create: `supabase/migrations/20261129001400_case_rpc.sql`
- Test: `supabase/tests/83_case_create.sql`

**Interfaces:**
- Produces `private.resolve_case_tenant`, `private.default_lgu_id`, `private.pick_primary_office`, `public.create_case(...) returns table(id bigint, public_code text, lgu_id bigint, status text)`.

- [ ] **Step 1: Write the failing test**

Create a point inside a seeded barangay polygon as a citizen; assert the case lands in that LGU/barangay. Create a point outside every polygon; assert default LGU + `service_area_mismatch`. Create as an anonymous user; assert `origin='guest'` and the owner can select it. Create with medical consent; assert a snapshot exists.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement**

`resolve_case_tenant` accepts an optional barangay id and point, checks boundaries, then home LGU, then default. `create_case` derives origin, resolves tenant, picks the primary office by service type, applies SLA defaults, inserts the case/event, inserts the consented snapshot, and notifies the primary office + command staff. Revoke direct case inserts.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001400_case_rpc.sql supabase/tests/83_case_create.sql
git commit -m "feat(db): case creation and tenant resolution"
```

---

### Task 5: Dispatch RPCs

**Files:**
- Create: `supabase/migrations/20261129001500_dispatch_rpc.sql`
- Test: `supabase/tests/84_dispatch.sql`

**Interfaces:**
- Produces `public.triage_case`, `public.offer_case`, `public.accept_offer`, `public.decline_offer`, `public.assign_case`, `public.transition_case`, `public.cancel_case`, `public.escalate_case`, `public.expire_offers`.

- [ ] **Step 1: Write the failing test**

Offer a case; accept it; assert one assignment, unit assigned, case `assigned`, sibling offers cancelled, citizen update written. Decline a second case; assert it returns to `triaged` and escalates. Set an offer expiry in the past; assert accept fails and `expire_offers` returns it. Command-assign directly. Move `assigned → en_route → on_scene → resolved → closed`. Cancel an active case and assert the unit is freed.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement**

Each RPC locks the case/offer, checks the caller, validates the state transition, updates the case/offer/assignment/unit, writes a `case_event`, writes a citizen-visible `case_update` for status changes, and notifies the affected parties. `accept_offer` cancels sibling pending offers. `expire_offers` returns the case to `triaged` and raises an escalation event when no offers remain. `check_sla_breaches` writes one breach event per due milestone.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001500_dispatch_rpc.sql supabase/tests/84_dispatch.sql
git commit -m "feat(db): atomic dispatch RPCs"
```

---

### Task 6: Live positions and case updates

**Files:**
- Create: `supabase/migrations/20261129001600_positions_updates.sql`
- Test: `supabase/tests/85_positions_updates.sql`

**Interfaces:**
- Produces `public.update_unit_position`, `public.add_case_update`, `public.revoke_medical_consent`, `public.grant_medical_access`.

- [ ] **Step 1: Write the failing test**

A responder on the assigned unit writes a position; assert history + current row + unit timestamp. A citizen writes an update; assert it is visible. A command dispatcher tries to read the medical snapshot without a grant; assert 0 rows. Grant break-glass; assert 1 row and an access-log row. Revoke consent; assert 0 rows.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement**

`update_unit_position` checks unit crew/case participation, inserts history, upserts `unit_current_position`, updates `units.last_position_at`. `add_case_update` checks owner/participant and sets visibility. `grant_medical_access` checks command staff, writes `data_access_log`, `audit_events`, and a 15-minute grant. `revoke_medical_consent` checks owner/command and sets `revoked_at`.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001600_positions_updates.sql supabase/tests/85_positions_updates.sql
git commit -m "feat(db): live positions and medical access"
```

---

### Task 7: Coordination views and realtime

**Files:**
- Create: `supabase/migrations/20261129001700_coordination_views.sql`
- Test: `supabase/tests/86_coordination_views.sql`

**Interfaces:**
- Produces `public_case_thread`, `lgu_case_queue`, `responder_case`, `case_map`; adds cases/offers/assignments/updates/unit_current_position to the realtime publication.

- [ ] **Step 1: Write the failing test**

Citizen thread hides staff-only fields and masks anonymous reporters. LGU queue shows SLA deadlines and overdue flags. Responder view exposes destination/contact but not medical data. Case map returns active cases only. Anonymous cannot select the LGU queue.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL.

- [ ] **Step 3: Implement**

Create security-invoker views. Add a conditional `alter publication` block for `supabase_realtime`.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations/20261129001700_coordination_views.sql supabase/tests/86_coordination_views.sql
git commit -m "feat(db): case thread, queue, responder, and map views"
```

---

### Task 8: Seed units, SLA, and verification

**Files:**
- Modify: `supabase/seed.sql`
- Modify: `supabase/tests/70_seed.sql`

**Interfaces:**
- Produces four units, SLA policies, and at least one availability record.

- [ ] **Step 1: Add the failing seed assertions**

Assert four units, at least four SLA policies, and no seeded cases.

- [ ] **Step 2: Run and watch it fail**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: FAIL on unit count.

- [ ] **Step 3: Implement**

Add idempotent units (two ambulances, one fire truck, one patrol) and SLA policies. Use `on conflict`/`where not exists`.

- [ ] **Step 4: Run the test**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/seed.sql supabase/tests/70_seed.sql
git commit -m "feat(db): coordination seed"
```

---

### Task 9: Full verification and README

**Files:**
- Modify: `supabase/README.md`
- Modify: `README.md`

- [ ] **Step 1: Run the full suite**

Run: `powershell -File tools/pg/run-tests.ps1`. Expected: all suites pass.

- [ ] **Step 2: Run the analyzer**

Run: `flutter analyze`. Expected: `No issues found!`.

- [ ] **Step 3: Document Phase 2**

Add the case life cycle, RPC names, role rules, and the realtime tables to `supabase/README.md`.

- [ ] **Step 4: Commit**

```bash
git add supabase/README.md README.md
git commit -m "docs(backend): phase 2 coordination"
```

---

## Self-Review

- **Spec coverage:** cases/offers/assignments/units/positions (Task 1), medical/SLA (Task 2), RLS (Task 3), tenant resolution and creation (Task 4), dispatch/transition/cancel/expiry (Task 5), positions/updates/break-glass (Task 6), views/realtime (Task 7), seed (Task 8).
- **Type consistency:** `case_id bigint`, `unit_id bigint`, `lgu_id bigint`, `public_code text`, `status text`; `create_case` returns `(id, public_code, lgu_id, status)`.
- **Review Focus tests:** tenant resolution in Task 4; guest path in Tasks 3–4; atomic dispatch and expiry in Task 5; medical leakage in Task 6; position scope in Tasks 3 and 6.
- **Deferred:** push worker, SMS gateway, after-action views, and assistance are Phase 3–4.
