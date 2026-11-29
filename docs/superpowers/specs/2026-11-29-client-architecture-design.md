# EmergenC Client Architecture

**Status:** Proposed
**Date:** 2026-11-29
**Scope:** The citizen Android app (Flutter) and the LGU information console
(Next.js), their shared contract, authentication, data access, offline behaviour,
realtime, and phone-verified access.
**Backend:** `supabase/` (Phases 0–2 built). **Design:** `design/` (HTML
prototype).

---

## 1. Intent

Two surfaces, one source of truth.

- **Citizen app (APK):** a calm field guide for finding verified care, calling
  911, asking the LGU for support, and watching what happens next.
- **LGU workspace (web):** an information console for publishing verified care
  records, keeping facility status fresh, and coordinating LGU support after 911.
- **One contract:** the Postgres schema, RPCs, views, status vocabulary, and
  design tokens. Neither client invents its own truth.

The product rules the client must encode:

1. **911 is the emergency dispatch owner.** The app never pretends to be a PSAP.
2. **A phone-verified account is required for every citizen action.** There is no
   anonymous case creation.
3. **Every phone-verified account has the full citizen surface.** No PhilHealth,
   government ID, or LGU verification gate. Assistance is available to everyone.
4. **Verified citizens**, if we add optional ID review later, are a trust badge —
   not an access tier.
5. **LGU staff** publish information and coordinate LGU support; the database
   enforces office scope.

---

## 2. Goals

1. A citizen app that is fast, legible under stress, usable offline, and honest
   about freshness and dispatch ownership.
2. An LGU information console that handles facility records, map plotting,
   editors, tables, forms, and support assignment without fighting the platform.
3. One generated contract so a schema change lands in both clients deliberately.
4. A phone-verified citizen surface that cannot leak a case, medical record, or
   private profile through navigation or deep links.
5. Realtime that updates the right surface and degrades to refetch on reconnect.
6. A migration path from the current Flutter prototype without a big-bang
   rewrite.

## 3. Non-goals

- Replacing 911 CAD, telephony, or radio.
- A native LGU mobile app.
- Offline LGU dispatching.
- AI triage, chat, voice, or payments.
- A second design system for the web.
- Domain logic duplicated in widgets.

## 4. Anti-goals

The client architecture fails if:

- A phone-verified user can reach a case or medical record that is not theirs.
- A stale facility status is shown as current.
- A case is created without a verified phone.
- The LGU web claims to dispatch a 911 emergency or turns into a report inbox.
- A schema change silently breaks a client type.
- Offline mode hides the fact that a request has not reached the LGU.
- The map blocks the sheet, or the sheet blocks the map.
- The app needs a network round trip to render the last known care record.

---

## 5. Approaches considered

### A. One Flutter codebase for both surfaces (current pattern)

Citizen APK and LGU web both built from the existing Flutter app, sharing
`EcAppState` and screens.

**Pros:** one language, one widget system, fastest to keep alive.
**Cons:** Flutter web is weak for dense admin tables, keyboard-heavy queues,
deep links, accessible forms, and the kind of print/export the LGU needs. The
current app already carries LGU screens that are not the product's best surface.

### B. Flutter citizen + Next.js LGU + shared contract (chosen)

`apps/citizen` is Flutter. `apps/lgu` is Next.js/TypeScript. Both consume the
same Supabase schema and generated contract. Design tokens are shared.

**Pros:** the right tool per surface; mature web tables, forms, routing, and
accessibility; the citizen app keeps its native map/location/telephony strength.
**Cons:** two languages. Mitigated by generated types, a small shared status
vocabulary, and contract tests against the same local Postgres.

### C. Flutter citizen + Flutter web LGU as separate apps

Two Flutter apps sharing Dart packages.

**Pros:** one language, two builds, shared widgets.
**Cons:** still Flutter web for the admin surface, with more separation overhead
than A and none of B's web advantages.

**Why B:** the two jobs are genuinely different. The citizen app is a native
instrument; the LGU workspace is a desktop operations console. Sharing the
contract is more valuable than sharing the widget tree.

---

## 6. System shape

```
                         Supabase
        Postgres · Auth · Realtime · Storage · Edge Functions
                 │                 │
      generated contract      generated contract
                 │                 │
        ┌────────▼──────┐   ┌──────▼─────────┐
        │ Citizen APK   │   │ LGU web        │
        │ Flutter       │   │ Next.js / TS   │
        │ Riverpod      │   │ TanStack Query │
        │ GoRouter      │   │ App Router     │
        │ Drift/SQLite  │   │ Supabase SSR   │
        └───────────────┘   └────────────────┘
```

### Repository layout

```
apps/
  citizen/                 Flutter app (Android first)
    lib/
      app/                 bootstrap, router, theme, env
      core/                result, failures, logging, extensions
      domain/              entities, value objects, repository contracts
      data/                Supabase sources, DTO mappers, local cache
      features/
        auth/              phone OTP, session
        care/              verified care, facility card, care thread
        map/               map, filters, route preview
        saved/             facilities, guides, contacts, aid
        you/               identity, Medical ID, ICE, settings
        sos/               911-first, LGU request
        coordination/      case thread, live unit, updates
        alerts/            advisories, hazard map
        facility/          facility record
        assistance/        available to every phone-verified user
        reports/           citizen report flow
      shared/              design system, motion, layout
    test/
  lgu/                     Next.js app
    src/
      app/
        (auth)/login
        (workspace)/overview
        (workspace)/facilities
        (workspace)/facilities/new
        (workspace)/facilities/[id]
        (workspace)/advisories
        (workspace)/library
        (workspace)/assistance
        (workspace)/support
        (workspace)/offices
        (workspace)/settings
      components/          shell, tables, maps, charts, editors, forms
      features/            overview, facilities, advisories, library, assistance, support, offices
      lib/                 supabase clients, query keys, auth
      styles/              tokens, base, modules
packages/
  contracts/               generated TS + Dart row types, status maps
  design-tokens/           tokens.json → CSS variables + Dart tokens
supabase/                  schema, RLS, seed, tests
tools/                     local Postgres, codegen, CI
```

The current Flutter app moves into `apps/citizen` incrementally. Do not delete the
prototype until the new shell is proven on device.

---

## 7. The contract

### Generated types

- Postgres is the source. `packages/contracts` is generated, not hand-edited.
- TypeScript: `supabase gen types typescript --local`.
- Dart: generate row/view types from the same schema (Supabase CLI Dart output if
  available, otherwise a checked-in generator or thin handwritten wrappers). The
  rule is one schema, two generated outputs, no drift.
- RPCs are wrapped in typed functions per surface, e.g.
  `createCase()`, `offerCase()`, `acceptOffer()`, `setCaseDispatch()`.
  UI never calls `rpc('...')` with stringly-typed payloads.

### Status vocabulary

One source of truth for labels, colours, ordering, and transition metadata:
`packages/contracts/status.json`, generated into a Dart enum map and a TS
constant map. This keeps the citizen thread, LGU queue, web charts, and filters
saying the same thing.

### Error contract

RPCs raise stable SQLSTATE codes and messages. The clients map them to copy:

- `phone_unverified`
- `case_closed`
- `offer_expired`
- `not_case_participant`
- `assistance_requires_verification`
- `invalid_transition`

No raw database error is shown to a citizen. The LGU gets the operation, the
case id, and a retry path.

---

## 8. Citizen app (Flutter)

### 8.1 Layers

```
Widget / Page
   ↓ reads state, sends intents
Controller (Riverpod AsyncNotifier)
   ↓ calls
Repository (domain contract)
   ↓
Supabase data source        Local data source (Drift/SQLCipher)
   ↓                              ↓
PostgREST views / RPCs       cached content, saved items, drafts
```

- Widgets own layout and motion only.
- Controllers own orchestration, loading/error state, and optimistic updates.
- Repositories own mapping and cache policy.
- Data sources own transport. No Supabase call from a widget.

### 8.2 State

**Riverpod 3 with code generation.** Reasons: async data, dependency injection,
fine-grained rebuilds, test overrides, and no single god object. The current
`EcAppState` ChangeNotifier becomes a set of providers:

- `sessionProvider` — Supabase session, phone confirmation, account tier.
- `profileProvider` — identity, Medical ID, ICE, tier.
- `careProvider` — facilities, filters, ranking, selected facility.
- `mapProvider` — camera, pins, route cache, follow mode.
- `savedProvider` — facilities, guides, contacts, local persistence.
- `caseProvider.family(caseId)` — thread, updates, unit position, realtime.
- `sosProvider` — location accuracy, consent, call/request state.
- `alertsProvider` — advisories, filters, saved alerts.
- `assistanceProvider` — mounted for every phone-verified session.

Use `AsyncValue` for remote reads. Keep ephemeral UI state in the widget; keep
business state in providers.

### 8.3 Navigation

**GoRouter** with a `StatefulShellRoute.indexedStack` for Care / Map / Saved / You.
Each tab keeps its scroll and map state. SOS, tracking, report, alerts, and
facility are nested routes. Deep links:

- `emergenc://case/{id}` → tracking or the LGU case file.
- `emergenc://facility/{slug}` → facility record.
- `emergenc://advisory/{slug}` → advisory sheet.
- `https://app.emergenc.ph/...` app links map to the same routes.

**Route guards:**

1. No session → welcome / phone login.
2. Session but phone not confirmed → phone verification.
3. LGU staff routes → the web surface, not the citizen app.

Assistance has no tier guard. Once the phone is confirmed, the full citizen route
table is available, including Assistance. Optional ID review, if added later, is
a trust badge and does not change this route table.

### 8.4 Authentication

- Supabase Auth **phone OTP** is the only citizen entry. The number must be
  confirmed; the app does not allow “continue as guest” without it.
- There is no PhilHealth, government ID, or LGU verification gate. Every
  phone-verified account sees Assistance.
- `citizen_verifications` and `account_tier` may remain for a future optional
  trust badge; they are not read by the assistance route.
- The verified phone is the callback number for 911 referrals and LGU support.
  The app never places a call from an unverified number.

### 8.5 911-first flow

1. SOS opens with full-screen, high-contrast **Call 911**.
2. `tel:911` via `url_launcher`; a short confirmation only, never a form.
3. The secondary action is **Ask the LGU for help**, with a plain explanation of
   what the LGU can and cannot do.
4. The LGU request calls `create_case` with `service_type` and (if the person
   called 911) `set_case_dispatch('911', 'call', ref)`. The thread shows
   `911 referral · LGU support`.
5. The LGU never dispatches emergency medical transport. It coordinates its own
   units and support.

### 8.6 Data access

- Reads use the facility and case **views** from the backend, not ad-hoc joins.
- Writes use RPCs. The client never inserts a case, offer, assignment, or
  position directly.
- Every list is keyset-paginated. The client passes `(created_at, id)`.
- Route requests use Mapbox Directions; distance/ETA is computed, never invented.
- Facility freshness is rendered from the view fields (`er_status`,
  `er_freshness`, `er_age_minutes`), not reconstructed in Dart.

### 8.7 Offline

- **SQLCipher-backed Drift** for cached published content, saved facilities,
  guides, contacts, and the active case snapshot.
- In-memory route cache; last known map view; a visible “map may be stale” state.
- **Outbox** for case drafts and case updates. A draft has a client request id so
  a retry cannot create two cases. The case creation RPC should accept that id
  (additive backend change).
- Offline emergency action is a **call**. The app must not suggest an offline
  request has reached the LGU. If a request is queued, the UI says “queued, not
  sent” until the RPC succeeds.
- The offline pack is versioned by `updated_at`; it downloads facilities,
  services, hours, contacts, guides, and the current advisories.

### 8.8 Realtime

Subscribe only to what the screen is allowed to see:

- `cases` and `case_updates` for the active case.
- `unit_current_position` for that case.
- `notifications` for the signed-in user.
- `advisories` for the home/alerts city watch.
- `facility_status` for saved facilities.

Reconnect rule: on `SUBSCRIBED`, refetch the current view once; do not trust
events missed while offline.

### 8.9 Location, calls, push

- `geolocator` foreground location; permission rationale; manual barangay
  fallback.
- Share live location only while a case is active; visible stop control.
- `url_launcher` for `tel:`; 911 confirmation; LGU numbers from the directory.
- FCM token to `device_tokens`; notification taps deep link; no PII in push body
  beyond what the lock screen can tolerate.

### 8.10 Design system

- Tokens from `packages/design-tokens` → `EcV2Colors`, `EcV2Type`, spacing,
  radius, motion.
- Components: `EcScaffold`, `EcSheet`, `EcButton`, `EcCard`, `EcStatus`,
  `EcMapChrome`, `EcSosPanel`, `EcThread`, `EcListGroup`.
- Motion: springs from the design spec; press feedback on pointer-down;
  interruptible sheets; reduced-motion cross-fades.
- No screen invents a duration or a colour.

### 8.11 Testing

- Unit: repositories, cache policy, status mapping, route guards.
- Widget: each screen at 360/390 dp, text scale 1.0/1.3, reduced motion.
- Golden: Care, Map, Saved, You, SOS, Track, Facility.
- Integration: phone OTP → coordination case → LGU support → tracking; phone OTP
  → Assistance; anonymous deep link to a case blocked.
- Contract: the app runs against the local Supabase stack from `supabase/`.

---

## 9. LGU web (Next.js)

The LGU surface is an **information console first, coordination board second**.
It publishes and maintains verified care records and coordinates LGU support
after 911. It is not an incident report inbox, an EOC, or a response-progress
tracker.

### 9.1 Stack

- Next.js App Router, React 19, TypeScript.
- `@supabase/ssr` for cookie sessions; middleware protects the workspace.
- TanStack Query for client state and realtime invalidation.
- TanStack Table for facility, content, programme, and support tables.
- React Hook Form + Zod for the facility and content editors.
- Radix UI primitives for accessible dialogs, menus, tabs, popovers.
- Mapbox GL JS for the facility map and pin picker.
- CSS Modules + design tokens; no utility-class soup for a custom brand.

### 9.2 Routes

```
/login
/overview
/facilities
/facilities/new          plot a new facility
/facilities/[id]         facility record editor
/advisories
/library                 guides + directory
/assistance              programme catalogue
/support                 LGU support requests after 911
/offices                 offices, operators, units
/settings
```

Server components render the shell and initial data. Client components own the
facility editor, map picker, realtime, and optimistic saves. Route handlers are
not a second API; Supabase RLS is the boundary.

### 9.3 Roles and scope

- **City Health Office / verifier:** owns facility records, verification,
  services, hours, contacts, accreditation, public information, publishes.
- **Facility operator:** updates one facility's live status, hours, and public
  notes; cannot edit structural facts or verification.
- **Command Center / coordination:** assigns LGU support requests to an office or
  unit and records the 911 referral; does not triage incidents.
- **LGU admin:** workspace, offices, operators, publication rules.
- The sidebar is generated from staff memberships. RLS is the authority.

### 9.4 Facility workflow (the core)

1. **Plot:** drop a pin on the map, add name, type, ownership, barangay, address,
   and first contact. Save as a draft.
2. **Complete:** add services, hours, contacts, accreditation, public
   information sections, and verification provenance.
3. **Publish:** a verifier publishes the record to the citizen app. The citizen
   card and facility page use the backend views, not bespoke web joins.
4. **Keep fresh:** the facility operator confirms ER status, ambulance
   availability, and hours. Stale status decays to “call to confirm.”
5. **Add sections:** the public-information editor is a list of label/body
   sections. A verifier can add visiting rules, parking, accessibility, payment
   notes, dialysis, or any other public section without a schema change.
6. **Audit:** every publish writes a content revision and an audit event.

### 9.5 Coordination board

- Shows only LGU support requests and recorded 911 referrals.
- Columns: **Waiting for assignment** and **Assigned to LGU**.
- Actions: assign office/unit, update status, close. No incident timeline, no
  response analytics, no “reports” queue.
- A persistent note: 911 owns the emergency response; the board coordinates LGU
  support only.

### 9.6 Content surfaces

- **Advisories:** title, level, area, body, start/end, source; publish, schedule,
  expire.
- **Guides & directory:** first-aid steps and verified hotlines.
- **Assistance:** programme catalogue. Visible to every phone-verified citizen;
  the LGU manages content, not access.
- **Overview:** publication health, facilities needing review, stale statuses,
  coverage gaps, support requests, recent publishes.

### 9.7 Realtime and keyboard

- Realtime invalidates facility, facility status, advisory, programme, and
  support-request queries.
- Keyboard: `/` search, `E` edit the selected facility, `S` save, `Esc` close.
- Optimistic saves with rollback on RPC failure.
- Every table has an empty, loading, error, and stale state.

### 9.8 Testing

- Vitest for query keys, status mapping, route guards, facility form validation.
- Playwright for login → plot facility → add public section → publish → citizen
  view; login → support request → assign → close.
- RLS contract tests shared with the backend suite.
- Visual regression for the facility editor, facility table, overview, and
  support board.

---

## 10. Cross-cutting rules

### 10.1 Phone-verified access

| Surface | Phone-verified | Not signed in |
|---|---|---|
| Published information | Yes | Yes |
| 911 referral | Yes | No |
| LGU coordination case | Yes | No |
| Track own case | Yes | No |
| Medical ID / ICE | Yes | No |
| Assistance catalogue | Yes | No |
| Assistance application | Yes | No |
| Benefits wallet | Yes | No |

There is no PhilHealth or government ID gate. The citizen app renders Assistance
for every signed-in, phone-verified account. The backend
`assistance_programmes` policy checks `private.is_phone_verified()`; the client
guard only requires a confirmed phone. An anonymous session may read published
information but cannot create a case or open Assistance.

### 10.2 Phone-first

- Phone OTP is required before any case, report, or SOS request.
- The verified phone is the callback number; it is shown in the case detail to
  the LGU and responders.
- Changing the phone requires re-verification and is audited.

### 10.3 911-first

- The SOS primary action is `tel:911`.
- The LGU request is explicitly “support,” not “dispatch.”
- Cases carry `dispatch_owner`, `handoff_channel`, and `external_ref`.
- The LGU support board separates 911 referrals from LGU support requests.

### 10.4 Privacy

- Tokens in `flutter_secure_storage`; local case cache encrypted with SQLCipher.
- No PII in logs, analytics, or push titles.
- Medical snapshot only after explicit consent; revoke before arrival.
- Break-glass access is LGU-only, logged, and time-boxed.
- Deep links validate the case id and re-check RLS; a link is not a capability.

### 10.5 Observability

- Client events: screen open, case created, call 911 tapped, LGU request sent,
  realtime reconnect, cache hit.
- No medical values, phone numbers, or free-text notes in analytics.
- Sentry/Crashlytics with PII scrubbing; web error boundary with a case id.

---

## 11. Migration and phasing

**Phase A — Contract and shell.** Move the current Flutter app into
`apps/citizen`; add `apps/lgu`; generate contract types; add phone OTP and the
phone-confirmation guard; keep the existing screens running against sample data.

**Phase B — Citizen information.** Wire Care, Map, Saved, You, Facility, and
Alerts to the Phase 1 views. Add offline cache and the offline pack. Run on the
Infinix device at 360/390 dp.

**Phase C — Citizen coordination.** Wire SOS, Report, Tracking, and the live unit
position to the Phase 2 RPCs. Enforce phone-first and 911-first. Test the
phone-verified path end to end.

**Phase D — LGU information console.** Build the shell and login, then Overview,
Facilities, the facility record editor, plot a new facility, Advisories, Guides &
directory, Assistance, Support requests, Offices & operators, and Settings. There
is no reports inbox, crisis/EOC, incident analytics, or after-action. Reuse the
contract and tokens; do not reuse the Flutter widgets.

**Phase E — Assistance.** Build the catalogue and application flow for every
phone-verified user in both surfaces. There is no verification tier gate.

---

## 12. Decisions left open

1. **LGU web stack:** Next.js is recommended; confirm it is acceptable to leave
   Flutter web behind for the LGU.
2. **Push provider:** FCM directly vs OneSignal.
3. **Map:** keep Mapbox for both surfaces.
4. **Offline encryption:** SQLCipher vs secure-storage-only drafts.
5. **Idempotent case creation:** add a client request id to `create_case` before
   the offline outbox ships.
6. **iOS:** build the same Flutter app, or Android-only for the first release.
7. **SMS gateway** and Philippine sender ID for OTP and notifications.

---

## 13. Approval

This document proposes the client architecture. Once approved, the next step is a
Phase A implementation plan: monorepo move, contract generation, phone OTP, the
phone-confirmation guard, and the new Flutter shell, with the LGU information
console scaffold in parallel.
