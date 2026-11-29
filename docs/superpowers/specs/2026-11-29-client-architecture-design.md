# EmergenC Client Architecture

**Status:** Revised for the corrected product direction
**Date:** 2026-11-29
**Authority:** `EmergenC_DeepSeek_Product_Reset_Brief.md`
**Scope:** The citizen app (Flutter) and the LGU console (web), their shared
contract, authentication, data access, offline behaviour, realtime, and
phone-verified access.
**Backend:** `supabase/`. **Design:** `design/` (HTML prototype).

---

## 1. Intent

Two product ends, one shared backend.

- **Citizen app (Flutter):** a practical healthcare information and navigation
  instrument. Discover facilities by name, location, and service; read verified
  information; navigate to the entrance; call verified contacts; browse
  assistance.
- **LGU console (web):** a verifier/publisher workspace with exactly three tabs —
  Facilities, Assistance, Settings. It maintains verified records, operator
  accounts, assistance programmes, and the composition of the citizen app.
- **One contract:** the Postgres schema, views, functions, status vocabulary, and
  design tokens. Neither client invents its own truth.

The product rules the clients must encode:

1. **911 remains the emergency channel.** Call 911 is a plain call shortcut, not
   a record, form, case, or tracked request.
2. **A phone-verified account is the citizen identity.** Published information is
   readable anonymously; saving and preferences need a confirmed phone.
3. **Every phone-verified account has the full citizen surface.** No PhilHealth,
   government ID, or LGU verification gate. Assistance is available to everyone.
4. **Facility operators are a restricted LGU-side account type**, one per
   facility, not a third product end.
5. **Routing is road-network guidance to a facility entrance.** It is not
   dispatch and does not track a responder or vehicle.

---

## 2. Goals

1. A citizen app that is fast, legible under stress, usable offline, and honest
   about freshness and route failure.
2. An LGU console that handles facility records, map plotting, editors, tables,
   forms, assistance review, and manifest composition without fighting the
   platform.
3. One generated contract so a schema change lands in both clients deliberately.
4. A citizen surface that cannot leak a private profile or saved item through
   navigation or deep links.
5. Realtime that updates the right surface and degrades to refetch on reconnect.
6. A migration path from the current Flutter prototype without a big-bang
   rewrite.

## 3. Non-goals

- Replacing 911, CAD, telephony, or radio.
- A native LGU mobile app.
- Citizen reporting, support requests, cases, tracking, dispatch, responders, or
  units.
- Offline LGU publishing.
- AI triage, chat, voice, or payments.
- Assistance application processing inside EmergenC.
- A second design system for the web.
- Domain logic duplicated in widgets.

## 4. Anti-goals

The client architecture fails if:

- A phone-verified user can reach another user's saved items or profile.
- A stale facility status is shown as current.
- The app fabricates a route, ETA, or service availability.
- The LGU console turns into a report inbox or a command center.
- A schema change silently breaks a client type.
- Offline mode hides that content may be stale.
- The map blocks the sheet, or the sheet blocks the map.
- The app needs a network round trip to render the last known care record.

---

## 5. Approaches considered

### A. One Flutter codebase for both surfaces

Citizen APK and LGU web both built from Flutter.

**Pros:** one language, one widget system.
**Cons:** Flutter web is weak for dense admin tables, keyboard-heavy editors,
deep links, accessible forms, and print/export. The LGU console is a desktop
authoring surface, not a phone app.

### B. Flutter citizen + web LGU + shared contract (chosen)

`apps/citizen` is Flutter. `apps/lgu` is a web app (Next.js/TypeScript is the
recommended stack). Both consume the same Supabase schema and generated contract.
Design tokens are shared.

**Pros:** the right tool per surface; mature web tables, forms, routing, and
accessibility; the citizen app keeps native map, location, and telephony
strength.
**Cons:** two languages. Mitigated by generated types, a small shared status
vocabulary, and contract tests against the same local Postgres.

### C. Flutter citizen + Flutter web LGU as separate apps

Two Flutter apps sharing Dart packages.

**Pros:** one language, two builds, shared widgets.
**Cons:** still Flutter web for the authoring surface, with more separation
overhead than A and none of B's web advantages.

**Why B:** the two jobs are genuinely different. Sharing the contract is more
valuable than sharing the widget tree.

---

## 6. System shape

```
                         Supabase
        Postgres · Auth · Realtime · Storage · Edge Functions
                 │                 │
      generated contract      generated contract
                 │                 │
        ┌────────▼──────┐   ┌──────▼─────────┐
        │ Citizen app   │   │ LGU console    │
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
        care/              facility search, service discovery, cards
        map/               map, filters, entrance route
        saved/             facilities, programmes, contacts
        you/               profile, preferences, privacy
        sos/               Call 911 shortcut
        facility/          facility record
        assistance/        catalogue and detail
      shared/              design system, motion, layout
    test/
  lgu/                     Web console
    src/
      app/
        (auth)/login
        (workspace)/facilities
        (workspace)/facilities/new
        (workspace)/facilities/[id]
        (workspace)/assistance
        (workspace)/settings
      components/          shell, tables, maps, editors, forms
      features/            facilities, assistance, settings, composition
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
- Dart: generate row/view types from the same schema. The rule is one schema,
  two generated outputs, no drift.
- View and function wrappers are typed per surface, e.g. `getFacilityCard()`,
  `listAssistance()`, `saveFacility()`. UI never calls a stringly-typed RPC.

### Status vocabulary

One source of truth for labels, colours, ordering, and transition metadata:
`packages/contracts/status.json`, generated into a Dart enum map and a TS
constant map. This keeps Care cards, Map pins, facility detail, and LGU filters
saying the same thing.

### Error contract

Functions raise stable SQLSTATE codes and messages. The clients map them to copy:

- `phone_unverified`
- `facility_not_published`
- `route_unavailable`
- `manifest_invalid`
- `not_facility_operator`
- `invalid_transition`

No raw database error is shown to a citizen. The LGU gets the operation, the
record id, and a retry path.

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
PostgREST views / functions  cached content, saved items, manifest
```

- Widgets own layout and motion only.
- Controllers own orchestration, loading/error state, and optimistic updates.
- Repositories own mapping and cache policy.
- Data sources own transport. No Supabase call from a widget.

### 8.2 State

**Riverpod 3 with code generation.** The current `EcAppState` ChangeNotifier
becomes a set of providers:

- `sessionProvider` — Supabase session, phone confirmation.
- `profileProvider` — identity, preferences, account.
- `careProvider` — facilities, service filters, ranking, selected facility.
- `mapProvider` — camera, pins, entrance, route cache, follow mode.
- `savedProvider` — facilities, programmes, contacts, local persistence.
- `facilityProvider.family(slug)` — full facility record.
- `assistanceProvider` — catalogue, filters, selected programme.
- `manifestProvider` — composition, last good cache, stale state.

Use `AsyncValue` for remote reads. Keep ephemeral UI state in the widget; keep
business state in providers.

### 8.3 Navigation

**GoRouter** with a `StatefulShellRoute.indexedStack` for Care / Map / Saved /
You. Each tab keeps its scroll and map state. SOS, facility, contacts, and
assistance are nested routes. Deep links:

- `emergenc://facility/{slug}` → facility record.
- `emergenc://assistance/{slug}` → programme detail.
- `https://app.emergenc.ph/...` app links map to the same routes.

**Route guards:**

1. No session → welcome / browse published content.
2. Session but phone not confirmed → phone verification for save and account.
3. LGU staff routes → the web surface, not the citizen app.

Assistance has no tier guard. Once a phone is confirmed, the full citizen route
table is available.

### 8.4 Authentication

- Supabase Auth **phone OTP** is the citizen identity. The number must be
  confirmed for saved items and preferences.
- There is no PhilHealth, government ID, or LGU verification gate. Every
  phone-verified account sees assistance.
- `citizen_verifications` and `account_tier` may remain for a future optional
  trust badge; they are not read by the assistance route.

### 8.5 Call 911

1. SOS opens with full-screen, high-contrast **Call 911**.
2. `tel:911` via `url_launcher`; a short confirmation only, never a form.
3. The screen may show the nearest ER and the citizen's saved emergency
   contacts.
4. There is no "request support", case creation, assignment, tracking, or
   response status.

### 8.6 Data access

- Reads use the facility, assistance, and composition **views**, not ad-hoc
  joins.
- Writes use typed functions. The client never inserts a facility, programme, or
  manifest directly.
- Every list is keyset-paginated. The client passes `(created_at, id)`.
- Route requests use the backend routing contract (Mapbox Directions);
  distance/ETA is provider-derived, never invented.
- Facility freshness is rendered from the view fields (`er_status`,
  `er_freshness`, `er_age_minutes`), not reconstructed in Dart.

### 8.7 Offline

- **SQLCipher-backed Drift** for cached published content, saved facilities,
  saved programmes, contacts, and the last good manifest.
- In-memory route cache; last known map view; a visible "map may be stale" state.
- The offline pack is versioned by `updated_at`; it downloads facilities,
  services, hours, contacts, and programme essentials.
- Offline emergency action is a **call**. The app must not imply that content is
  current when it cannot refresh.
- Cached data is labelled as cached, not live.

### 8.8 Realtime

Subscribe only to what the screen is allowed to see:

- `facilities` and `facility_status` for saved facilities and the current view.
- `assistance_programmes` for the catalogue.
- `app_manifest_versions` for composition changes.
- `notifications` for the signed-in user.

Reconnect rule: on `SUBSCRIBED`, refetch the current view once; do not trust
events missed while offline.

### 8.9 Location, calls, push

- `geolocator` foreground location; permission rationale; manual barangay
  fallback.
- `url_launcher` for `tel:`; 911 confirmation; facility numbers from verified
  contacts.
- FCM token to `device_tokens`; notification taps deep link; no PII in push body.

### 8.10 Design system

- Tokens from `packages/design-tokens` → colours, type, spacing, radius, motion.
- Components: `EcScaffold`, `EcSheet`, `EcButton`, `EcCard`, `EcStatus`,
  `EcMapChrome`, `EcSosPanel`, `EcFacilityCard`, `EcListGroup`.
- Motion: springs from the design spec; press feedback on pointer-down;
  interruptible sheets; reduced-motion cross-fades.
- No screen invents a duration or a colour.

### 8.11 Testing

- Unit: repositories, cache policy, status mapping, route guards.
- Widget: each screen at 360/390 dp, text scale 1.0/1.3, reduced motion.
- Golden: Care, Map, Saved, You, SOS, Facility, Assistance.
- Integration: phone OTP → save facility; phone OTP → assistance; anonymous
  browse → save blocked.
- Contract: the app runs against the local Supabase stack from `supabase/`.

---

## 9. LGU console (web)

The LGU surface is a verifier/publisher workspace: exactly **Facilities**,
**Assistance**, and **Settings**. It is not an incident inbox, command center,
coordination board, or response tracker.

### 9.1 Stack

- Next.js App Router, React 19, TypeScript.
- `@supabase/ssr` for cookie sessions; middleware protects the workspace.
- TanStack Query for client state and realtime invalidation.
- TanStack Table for facility and assistance tables.
- React Hook Form + Zod for the facility editor, assistance review, and
  composition forms.
- Radix UI primitives for accessible dialogs, menus, tabs, popovers.
- Mapbox GL JS for the facility map and pin picker.
- CSS Modules + design tokens.

### 9.2 Routes

```
/login
/facilities
/facilities/new          plot a new facility
/facilities/[id]         facility record editor
/assistance              programme catalogue and discovery review
/settings                publication, freshness, composition, integrations
```

There is no `/overview`, `/advisories`, `/library`, `/support`, or `/offices`.

### 9.3 Roles and scope

- **City Health Office officer:** owns facility records, verification, services,
  hours, contacts, accreditation, public information, assistance review,
  publication, and composition.
- **Facility operator:** signs in separately; updates one facility's live
  status, hours, and public operational note; cannot edit structural facts or
  verification.
- The rail is exactly three items: Facilities, Assistance, Settings. Facility
  operator management lives inside the facility record. Composition lives inside
  Settings.

### 9.4 Facility workflow (the core)

1. **Plot:** drop a pin, add name, type, ownership, barangay, address, and first
   contact. Save as a draft.
2. **Complete:** add building and entrance coordinates, services, hours,
   contacts, accreditation, public information sections, and verification
   provenance.
3. **Publish:** an officer publishes the record to the citizen app. The citizen
   card and facility page use backend views, not bespoke web joins.
4. **Keep fresh:** the facility operator confirms ER status, admission
   acceptance, ambulance availability, and hours. Stale status decays to "call to
   confirm".
5. **Add sections:** the public-information editor is a list of label/body
   sections. An officer can add visiting rules, parking, accessibility, payment
   notes, dialysis, or any other public section without a schema change.
6. **Audit:** every publish writes a content revision and an audit event.

### 9.5 Assistance workspace

- Published programmes, discovered candidates, sources and last-run health.
- Programme detail with provenance, extraction issues, and duplicates.
- Actions: edit, verify, publish, archive, merge duplicate, rerun source.
- No application intake, screening, decision, or applicant records.

### 9.6 Settings

- **Citizen app composition:** screens, sections, component types, data
  bindings, ordering, visibility, phone preview, publish, rollback.
- Publication rules, freshness TTLs, map/routing configuration, workspace
  identity, and integration connectors.

### 9.7 Realtime and keyboard

- Realtime invalidates facility, facility status, assistance, and manifest
  queries.
- Keyboard: `/` search, `E` edit the selected facility, `S` save, `Esc` close.
- Optimistic saves with rollback on function failure.
- Every table has an empty, loading, error, and stale state.

### 9.8 Testing

- Vitest for query keys, status mapping, route guards, facility form validation.
- Playwright for login → plot facility → add public section → publish → citizen
  view; login → review assistance candidate → publish.
- RLS contract tests shared with the backend suite.
- Visual regression for the facility editor, facility table, assistance review,
  and settings composition.

---

## 10. Cross-cutting rules

### 10.1 Phone-verified access

| Surface | Anonymous | Phone-verified |
|---|---|---|
| Published facilities and assistance | Yes | Yes |
| Save a facility or programme | No | Yes |
| Preferences and profile | No | Yes |
| Call 911 | Yes (device call) | Yes (device call) |
| Assistance catalogue | Yes | Yes |

There is no PhilHealth or government ID gate. The backend
`assistance_programmes` policy checks `private.is_phone_verified()`; the client
guard only requires a confirmed phone for saving.

### 10.2 Phone-first

- Phone OTP identifies the citizen account.
- Changing the phone requires re-verification and is audited.
- The phone is not used for dispatch, cases, or responder callback.

### 10.3 Routing, not dispatch

- The Map tab requests a road route to the facility entrance.
- The backend returns provider geometry, distance, ETA, and instructions.
- If routing fails, the app says "route unavailable"; a straight-line estimate is
  allowed only when explicitly labelled as such.
- There is no vehicle, unit, responder, live position, or route tracking.

### 10.4 Privacy

- Tokens in `flutter_secure_storage`; local cache encrypted with SQLCipher.
- No PII in logs, analytics, or push titles.
- Deep links validate the record id and re-check RLS; a link is not a capability.

### 10.5 Observability

- Client events: screen open, search, facility opened, route requested, call
  tapped, assistance opened, realtime reconnect, cache hit.
- No phone numbers, free-text notes, or precise location history in analytics.
- Sentry/Crashlytics with PII scrubbing; web error boundary with a record id.

---

## 11. Migration and phasing

**Phase A — Contract and shell.** Move the current Flutter app into
`apps/citizen`; add `apps/lgu`; generate contract types; add phone OTP and the
phone-confirmation guard; keep the existing screens running against sample data.

**Phase B — Citizen information.** Wire Care, Map, Saved, You, Facility, and
Assistance to the Phase 1 views. Add offline cache and the offline pack. Run on
the Infinix device at 360/390 dp.

**Phase C — Map and routing.** Wire building and entrance pins, the routing
contract, distance/ETA, and honest failure states.

**Phase D — LGU information console.** Build the shell and login, then
Facilities, the facility record editor, plot a new facility, Assistance review,
and Settings. There is no Overview, support inbox, coordination board, EOC, or
response analytics.

**Phase E — Composition and assistance.** Build the manifest composition UI and
publish/rollback; connect the assistance catalogue for every phone-verified user
in both surfaces. There is no verification tier gate.

---

## 12. Decisions left open

1. **LGU web stack:** Next.js is recommended; confirm it is acceptable to leave
   Flutter web behind for the LGU.
2. **Push provider:** FCM directly vs OneSignal.
3. **Map:** keep Mapbox for both surfaces.
4. **Offline encryption:** SQLCipher vs secure-storage-only drafts.
5. **iOS:** build the same Flutter app, or Android-only for the first release.
6. **SMS gateway** and Philippine sender ID for OTP and notifications.

---

## 13. Approval

This document proposes the client architecture. Once approved, the next step is a
Phase A implementation plan: monorepo move, contract generation, phone OTP, the
phone-confirmation guard, and the new Flutter shell, with the three-tab LGU
console scaffold in parallel.
