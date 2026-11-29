# EmergenC Backend & Database — Domain Design

**Status:** Revised for the corrected product direction
**Date:** 2026-11-29
**Authority:** `EmergenC_DeepSeek_Product_Reset_Brief.md`
**Scope:** Postgres schema, identity, access control, publication, freshness,
composition, routing contracts, assistance discovery, notifications, and audit.
**Out of scope:** Flutter UI, visual design, LGU web layout, payment
disbursement, and any live integration with 911, PAGASA, NDRRMC, PhilHealth,
DSWD, or PCSO.

---

## 1. Intent

EmergenC has exactly two product ends and one shared backend.

- **LGU — verifier/publisher.** The City Health Office verifies and publishes
  facility information, assistance programmes, and the composition of the
  citizen app. Facility operators are a restricted account type that reports one
  facility's operational status.
- **Citizen — navigator.** Citizens discover facilities by name, location, and
  service; read verified information; navigate to a facility entrance by road;
  call verified contacts; and browse assistance programmes.
- **Backend — shared infrastructure.** The database stores, validates, versions,
  and distributes information. It is not a third product end.

The backend exists to keep the published record trustworthy: verified structural
facts, facility-reported live status with explicit freshness, source-attributed
assistance, and a versioned manifest for the citizen app.

There is no reporting, case, tracking, dispatch, responder, unit, position, or
coordination subsystem. The backend's routing function is road-network route
calculation to a facility entrance.

---

## 2. Goals

1. One multi-tenant Postgres schema serving the LGU console and the citizen app.
2. Facility records with separate building and entrance coordinates, services,
   hours, contacts, accreditation, verification, and publication state.
3. A facility operator grant scoped to exactly one facility.
4. Assistance discovery with source provenance, trust state, freshness, and LGU
   review before publication.
5. A typed, versioned client manifest compiled from LGU-authored composition.
6. Explicit freshness rules so stale status is never shown as live.
7. Database-enforced access control (RLS) for every tenant-scoped and
   person-scoped table.
8. An audit trail for content changes, verification, publication, and rollback.

## 3. Non-goals

- Real 911 integration, CAD/NG911 interoperability, or telephony.
- Incident reports, support requests, cases, or request queues.
- Dispatch, responder assignment, units, crews, or live positions.
- Response timelines, ETAs for responders, or medical case snapshots.
- Payments, disbursement, or direct PhilHealth/DSWD/PCSO claims.
- Assistance application processing or application tracking inside EmergenC.
- Turn-by-turn voice, chat, or OCR.
- A native responder app.

## 4. Constraints

- **Platform:** Supabase (Postgres 15+, Auth, Realtime, Storage, Edge Functions)
  hosted in the nearest available region. The schema is plain Postgres and can
  move to a self-hosted deployment.
- **Client:** Flutter for citizens; a web-native LGU console.
- **Jurisdiction:** Philippine LGUs. Timezone `Asia/Manila`; currency `PHP`;
  languages English, Filipino, Bisaya.
- **Privacy:** Philippine Data Privacy Act (RA 10173). Collect only what the
  product needs.
- **Connectivity:** LGU staff are online. Citizens may be offline; the backend
  must not assume a live socket.
- **Scale assumption for v1:** one LGU, low thousands of citizens, hundreds of
  facilities. The schema must not need redesign at 100×.
- **Identifiers:** internal `bigint` identity primary keys; slugs for content;
  Supabase `uuid` for auth users.

---

## 5. Decisions

### 5.1 Two login types, one restricted operator account

1. **City Health Office officer** — LGU staff role that verifies and publishes
   facility and assistance records and composes the citizen app.
2. **Facility operator** — one authorized account per facility, able to update
   only that facility's operational information.

A facility operator is not tenant-wide staff. The `facility_operators` grant
limits writes to that facility's live status, hours, hour exceptions, and public
operational note. Structural facts, verification, and operator authorization
remain officer writes.

### 5.2 Identity and access tiers

Every citizen account starts with a **phone number verified by OTP**. Anonymous
sessions may read published content. **Assistance is available to every
phone-verified account.** No PhilHealth account, government ID, or LGU
verification review is required.

| Tier | How | Sees |
|---|---|---|
| Anonymous session | Not signed in | Published facilities and assistance |
| Citizen | Phone OTP | Published content, saved items, preferences |
| Facility operator | Invited account, one facility | Own facility operational fields |
| City Health Office officer | LGU-issued account | Facility, assistance, composition, publication |

`citizen_verifications` and `account_tier` may remain for an optional future
trust badge. They do not gate assistance; the policy checks
`private.is_phone_verified()` only.

### 5.3 Multi-LGU from day one

Every tenant-scoped table carries `lgu_id`. Content, facilities, programmes,
composition, and audit are scoped. The launch tenant is Cabadbaran. No
client-supplied `lgu_id`, `facility_id`, or publication status is trusted;
triggers and functions derive or validate them.

### 5.4 Structural facts versus live status

The LGU verifies slow-changing structural facts. The facility operator reports
fast-changing operational status. The system derives the rest.

Live status always carries `reported_at`, `reported_by`, `source`, and
`expires_at`. A stale value is shown as unconfirmed ("call to confirm"), never as
current. Facility visibility and navigation do not depend on a live ER status.

### 5.5 Assistance is discovery, not application processing

The backend discovers public programme information, extracts and normalizes it,
deduplicates it, and stores provenance and trust state. The LGU reviews and
publishes. The citizen applies through the responsible agency using its official
process. EmergenC does not receive, review, approve, or track applications.

Trust states: `lgu_verified`, `source_verified`, `discovered`, `stale`,
`archived`. A discovered item is never presented as LGU-verified. Every item
shows its source and last-checked date.

### 5.6 Composition is data, never code

The LGU authors screens, sections, component types, data bindings, ordering, and
visibility. The backend validates and publishes a typed, versioned manifest.
The Flutter app renders registered native components. The backend never sends
HTML, JavaScript, arbitrary Flutter code, or fixed pixel positions.

### 5.7 Routing is geographic guidance

The backend accepts an origin and a destination **entrance coordinate**, requests
a road-network route from the routing provider (Mapbox), and returns
provider-sourced geometry, distance, ETA, and instructions when available. It
caches valid results. It returns explicit failure states. It never fabricates a
route, ETA, or instruction, and it does not assign or track a vehicle.

### 5.8 Time is driven by the database

`pg_cron` runs freshness expiry, verification review reminders, source
discovery schedules, retention jobs, and notification retries. Read views also
filter expiry as a defence, but the sweep changes state. Cron writes audit
events with a `system` actor.

### 5.9 Realtime

Postgres Changes only, no Broadcast channels in v1. Published content,
`facility_status`, `assistance_programmes`, and `notifications` are replicated
where RLS permits. Realtime is a convenience; every screen still works from a
normal fetch after reconnect.

### 5.10 Other conventions

- Statuses are `text` with `check` constraints, not Postgres enums.
- `timestamptz` everywhere. `numeric` for distances and money.
- Phase 0/1 stores `latitude`/`longitude` as `double precision`; PostGIS
  generated `geography` columns and GiST indexes are a later additive migration.
- Soft delete (`deleted_at`) for content.
- Cursor (keyset) pagination for every list endpoint.
- Every state transition runs in a `security definer` Postgres function so it is
  atomic and audited.

---

## 6. Domain model

```
LGU ──< Barangay
 │
 ├──< Facility ──< Facility service
 │             ├──< Facility status
 │             ├──< Facility hours / exceptions
 │             ├──< Facility contact
 │             ├──< Facility accreditation
 │             ├──< Facility public info
 │             ├──< Facility verification
 │             └──< Facility operator
 │
 ├──< Assistance programme ──< Requirement
 │        └──< Source link
 │
 ├──< Assistance source ──< Discovery run ──< Candidate
 │
 ├──< App screen ──< App section ──< Section binding
 │
 ├──< App component registry
 ├──< App manifest version
 │
 └──< Audit event

Citizen (auth user) ──< Citizen profile
                    ├──< Verification (optional badge)
                    ├──< Saved facility
                    └──< Saved programme
```

Facility is the central verified record. Assistance programme is the central
discovered/published record. There is no case, offer, assignment, unit, position,
or response record in the model.

---

## 7. Schema blueprint

All tables are in `public` unless noted. Every table has `created_at
timestamptz not null default now()`; mutable tables also have `updated_at`.
Foreign-key columns are indexed.

### 7.1 Tenancy, geography, and identity

| Table | Purpose | Key columns |
|---|---|---|
| `lgus` | Tenant | `id`, `slug unique`, `name`, `region`, `province`, `timezone`, `status` |
| `barangays` | Geography | `id`, `lgu_id`, `code`, `name`, `boundary_geojson jsonb` |
| `staff_memberships` | Officer ↔ LGU ↔ role | `id`, `user_id uuid`, `lgu_id`, `role`, `status`, unique `(user_id, lgu_id, role)` |
| `citizen_profiles` | Citizen basics | `user_id uuid pk`, `home_lgu_id`, `display_name`, `phone`, `phone_verified_at`, `account_tier`, `locale`, `last_seen_at` |
| `citizen_verifications` | Optional trust badge | `id`, `user_id`, `id_type`, `id_last4`, `document_path`, `status`, `reviewed_by`, `reviewed_at`, `expires_at` |
| `saved_facilities` | Citizen short list | `user_id`, `facility_id`, `alias`, `saved_at` |
| `saved_programmes` | Saved assistance | `user_id`, `programme_id`, `saved_at` |

Staff roles: `lgu_admin`, `verifier`, `publisher`. Facility operators are not
staff memberships; they are granted per facility.

### 7.2 Facilities

| Table | Purpose | Key columns |
|---|---|---|
| `facilities` | Verified care location | `id`, `lgu_id`, `slug`, `name`, `common_name`, `kind`, `ownership`, `operator_name`, `facility_level`, `barangay_id`, `address_line`, `landmark`, `latitude`, `longitude`, `entrance_latitude`, `entrance_longitude`, `access_notes`, `phone`, `emergency_phone`, `open_24`, `verification_status`, `last_verified_at`, `next_review_at`, `verified_by`, `public_listing`, `provenance`, `status`, `version`, `published_at`, `published_by` |
| `facility_services` | Capability | `facility_id`, `service_code`, `state`, `state_reported_at`, `state_expires_at`, `state_source`, `note` |
| `facility_status` | Current live state | `facility_id pk`, `er_status`, `er_reported_at`, `er_expires_at`, `er_source`, `admissions_status`, `ambulance_status`, `ambulance_reported_at`, `ambulance_expires_at`, `bed_available`, `bed_reported_at`, `bed_expires_at`, `bed_visibility`, `note`, `updated_by`, `updated_at` |
| `facility_status_events` | Status history | `id`, `facility_id`, `er_status`, `admissions_status`, `ambulance_status`, `bed_available`, `note`, `reported_by`, `reported_at` |
| `facility_verifications` | Verification record | `id`, `facility_id`, `lgu_id`, `status`, `scope`, `source`, `evidence_path`, `verified_by`, `verified_at`, `next_review_at`, `notes` |
| `facility_operators` | Facility-authorized updaters | `id`, `facility_id`, `user_id`, `authorized_by`, `authorized_at`, `status` |
| `facility_hours` | Structured opening hours | `id`, `facility_id`, `day_of_week`, `opens_at`, `closes_at`, `is_24h`, `service_code`, `valid_from`, `valid_to` |
| `facility_hour_exceptions` | Holidays/temporary hours | `id`, `facility_id`, `date`, `closed`, `opens_at`, `closes_at`, `reason` |
| `facility_contacts` | Verified numbers | `id`, `facility_id`, `kind`, `label`, `phone`, `hours`, `is_emergency` |
| `facility_accreditations` | Licenses/accreditation | `id`, `facility_id`, `type`, `number`, `issuer`, `valid_from`, `valid_to`, `status` |
| `facility_public_info` | Citizen-facing notes | `id`, `facility_id`, `section`, `label`, `body`, `position`, `status` |
| `service_catalog` | Service definitions | `code pk`, `label`, `category`, `citizen_visible`, `sort_order` |

Facility verification status: `unverified`, `lgu_verified`,
`lgu_verified_with_live_status`, `suspended`. Only verified states may be
publicly listed.

`facility_status.er_status`: `open`, `divert`, `limited`, `closed`, `unknown`.

`facility_services.state`: `available`, `limited`, `unavailable`, `unknown`.

### 7.3 Assistance discovery

| Table | Purpose | Key columns |
|---|---|---|
| `assistance_sources` | Source registry | `id`, `lgu_id`, `agency`, `url`, `source_type`, `retrieval_method`, `cadence`, `reliability`, `last_run_at`, `last_success_at`, `health_state` |
| `assistance_discovery_runs` | Scheduled run log | `id`, `source_id`, `started_at`, `finished_at`, `status`, `error` |
| `assistance_documents` | Fetched page/document | `id`, `source_id`, `url`, `content_type`, `storage_path`, `fetched_at`, `checksum` |
| `assistance_candidates` | Extracted, unreviewed record | `id`, `document_id`, `programme_id`, `extracted jsonb`, `confidence`, `status`, `issues` |
| `assistance_programmes` | Canonical catalogue | `id`, `lgu_id`, `slug`, `name`, `agency`, `category`, `summary`, `coverage`, `eligibility`, `application_location`, `application_instructions`, `contact`, `source_url`, `trust_state`, `last_checked_at`, `status`, `version`, `published_at` |
| `assistance_requirements` | Documents/conditions | `id`, `programme_id`, `label`, `kind`, `required`, `position` |
| `assistance_locations` | Geographic coverage | `id`, `programme_id`, `barangay_id`, `scope_note` |
| `assistance_source_links` | Provenance | `id`, `programme_id`, `source_id`, `url`, `last_checked_at` |
| `assistance_search_index` | Search projection | `programme_id`, `search_vector`, `updated_at` |

Programme status: `draft`, `published`, `archived`. Trust states:
`lgu_verified`, `source_verified`, `discovered`, `stale`, `archived`.

There is no `assistance_applications` table and no application lifecycle.

### 7.4 Composition

| Table | Purpose | Key columns |
|---|---|---|
| `app_screens` | One row per citizen screen | `id`, `lgu_id`, `key`, `title`, `status`, `version` |
| `app_sections` | A section on a screen | `id`, `screen_id`, `key`, `component_type`, `slot`, `priority`, `payload jsonb`, `layout jsonb`, `visibility jsonb`, `status` |
| `app_component_registry` | Allowed native component types | `component_type`, `label`, `payload_schema jsonb`, `platforms`, `status` |
| `section_bindings` | Query a section resolves | `section_id`, `source`, `filter jsonb`, `sort`, `limit` |
| `app_manifest_versions` | Immutable published manifests | `id`, `lgu_id`, `version`, `manifest jsonb`, `status`, `published_at`, `published_by` |

Screens: `care`, `map`, `saved`, `you`, `facility`, `assistance`. There is no
tracking screen.

Component types include `map_band`, `facility_map`, `facility_card`,
`facility_list`, `search_bar`, `service_filter`, `assistance_cards`,
`info_sections`, `contact_list`, `text_block`, `image_banner`, `quick_actions`,
`stat_row`. There is no support or tracking component.

### 7.5 Routing cache

| Table | Purpose | Key columns |
|---|---|---|
| `route_cache` | Valid provider route results | `id`, `origin geohash`, `destination_facility_id`, `destination_hash`, `provider`, `geometry jsonb`, `distance_m`, `duration_s`, `steps jsonb`, `provider_fetched_at`, `expires_at` |

Only provider-sourced results are stored. A cache miss or provider failure is
returned as an explicit failure state.

### 7.6 Operations, notifications, audit

| Table | Purpose | Key columns |
|---|---|---|
| `device_tokens` | Push targets | `user_id`, `token`, `platform`, `last_seen_at` |
| `notifications` | In-app inbox | `id`, `user_id`, `kind`, `title`, `body`, `entity_type`, `entity_id`, `read_at` |
| `notification_outbox` | Delivery queue | `id`, `channel`, `recipient`, `template`, `payload`, `status`, `attempts`, `next_attempt_at` |
| `audit_events` | LGU action audit | `id`, `lgu_id`, `actor_id`, `actor_role`, `action`, `entity_type`, `entity_id`, `before jsonb`, `after jsonb`, `created_at` |
| `content_revisions` | Published content snapshot | `id`, `lgu_id`, `entity_type`, `entity_id`, `revision`, `snapshot jsonb`, `actor_id` |

Notification kinds: `facility_status`, `facility_stale`, `verification`,
`assistance_review`, `manifest`, `system`. There are no case, assignment, or
response notifications.

---

## 8. Freshness and display

**Principle.** Verify what changes slowly. Let the facility report what changes
fast. Derive what can be computed. Never present stale data as live.

### 8.1 Field classes

**A. Structural facts — LGU verifies and owns.**
Legal and common name, ownership, type, level, address, barangay, building pin,
entrance pin, landmark, verified contacts, regular and ER hours, service
catalogue, accreditation, public information, verification provenance, public
listing switch.

**B. Scheduled operations — facility operator maintains.**
Hours, holiday exceptions, service disruptions, temporary closures, changed
operating hours.

**C. Live status — facility operator reports.**
ER status, admission acceptance, ambulance availability, and optional bed
information where the facility opts in. A one-tap status board updates these.

**D. Derived — the system computes.**
Open/closed from hours and exceptions; distance and ETA from routing; freshness
from `reported_at` and `expires_at`; "last verified" from the verification
record. Derived values are labelled as derived, never as verified facts.

### 8.2 Freshness contract

| Field | Fresh | TTL | On stale |
|---|---|---|---|
| ER status | 15 min | 45 min | "ER status not confirmed · Call to confirm" |
| Ambulance availability | 5 min | 15 min | "Ambulance availability not confirmed" |
| Bed count (optional) | 30 min | 60 min | Hide count; show "Call ER" |
| Admission acceptance | 15 min | 45 min | "Admission status not confirmed" |
| Service state | 30 days | 90 days | Show last confirmed date |
| Contacts | 90 days | 180 days | Show "May be outdated" |
| Hours | schedule | review annually | Derived open/closed still uses posted hours |
| Accreditation | valid_to date | expiry | Hide expired; flag for review |
| Structural verification | — | 180 days; 90 days for high-acuity | "Verification due" in LGU queue; citizen sees last verified |

Freshness labels: `fresh`, `aging`, `stale`, `unknown`. Stale is never displayed
as live.

### 8.3 Display by end

| Surface | Shows | Never shows |
|---|---|---|
| Citizen Care card | Name, type, ownership, verified badge, distance/ETA, derived open/closed, fresh ER status, top services | Bed counts, stale ER status as current |
| Citizen Map | Pin by type, ER badge only when fresh, "call to confirm" when stale | Room counts, invented capacity |
| Citizen Facility | Full verified record, provenance, hours, ER status with age, services with states, accreditation, public info, call/route/save/share | Clinical advice, unpublished prices |
| Citizen Saved | Live status and freshness for saved facilities | Stale status without a timestamp |
| LGU Facilities | Verification state, last verified, next review, stale flags, coverage gaps | — |
| LGU verification | Evidence, field diff, approve/reject, provenance, publish preview | — |
| Facility operator | Only its facility; one-tap ER/ambulance update; "still open" confirm; stale reminder | Other facilities, citizen data |

**Read models.** Four security-barrier views centralize display rules:

- `public_facility_card` — citizen list/card fields, freshness labels.
- `public_facility_detail` — citizen record with provenance, hours, services,
  accreditation, public info.
- `lgu_facility_admin` — all fields plus verification and stale flags.
- `public_assistance_card` / `public_assistance_detail` — trust state, source,
  last checked, requirements.

Clients read these views; they do not reconstruct display rules from base tables.

---

## 9. Access model

RLS is enabled and forced on every table. Policies call `security definer`
helpers in the `private` schema, wrapped in `(select ...)` so they are evaluated
once per statement. Helpers check `auth.uid()` internally, live outside the
exposed schema, and have `execute` revoked from `public`, `anon`, `authenticated`,
and `service_role`.

Helpers:

- `private.current_lgu_ids()` — LGUs where the caller has an active staff
  membership.
- `private.has_lgu_role(lgu_id, roles[])`.
- `private.is_phone_verified()`.
- `private.is_facility_operator(facility_id)`.
- `private.freshness_state(reported_at, expires_at)`.

### 9.1 Read/write matrix

| Data | Anonymous | Citizen | Facility operator | Officer |
|---|---|---|---|---|
| Published facilities, services, hours, contacts | R | R | R | R/W |
| Live facility status | R | R | R/W own | R |
| Facility verification, operator grant | — | — | — | W |
| Saved facilities / programmes | — | W own | W own | — |
| Published assistance programmes | R | R | R | R/W |
| Assistance sources, candidates, review | — | — | — | W |
| App composition and manifest | read published | read published | — | W |
| Audit events | — | — | — | R |

Additional rules:

- A phone-verified account can read published assistance; anonymous sessions can
  read published facilities and programmes but cannot save.
- A facility operator can update only `facility_status`, `facility_hours`,
  `facility_hour_exceptions`, and the public operational note for its facility.
- Structural facts and verification are officer writes.
- No client may set `status`, `lgu_id`, `verification_status`, or
  `trust_state` directly; functions derive or validate them.

### 9.2 Storage buckets

| Bucket | Visibility | Path | Policy |
|---|---|---|---|
| `verification-documents` | private | `{lgu_id}/{facility_id}/{uuid}` | officer upload/read |
| `assistance-documents` | private | `{lgu_id}/{source_id}/{uuid}` | discovery worker write; officer read |
| `content-media` | public | `{lgu_id}/{entity}/{uuid}` | officer write; public read when published |
| `avatars` | public | `{user_id}` | owner write; public read |

Signed URLs for private buckets expire in 5 minutes. Uploads are size- and
MIME-checked by the Edge Function that issues the signed URL.

---

## 10. Notifications

A trigger in the same transaction as the domain event writes a `notifications`
row (the in-app inbox). External delivery rows go to `notification_outbox` for
`push`, `sms` (modelled, off), and `email` (staff only). The outbox worker claims
rows with `for update skip locked`, sends, and records attempts. Templates live
in code, not the database.

Events that notify:

- Facility live status changed to divert, limited, or closed — only to citizens
  who saved the facility, plus the LGU exception board.
- Facility status went stale — to the facility operator and the LGU.
- Facility verification due or overdue — to the LGU.
- Assistance candidate ready for review — to the LGU.
- Programme published, corrected, or archived — to citizens who saved it.
- Manifest published or rolled back — to the LGU audit trail.
- Verification decision.

---

## 11. Privacy, retention, and audit

- **Minimization:** collect only the citizen profile fields the product uses. No
  medical case file, no government ID images in the general record.
- **Retention:** citizen profiles until account deletion; saved items until
  removed; facility status events 2 years; facility verification records 7 years;
  assistance documents until superseded + 90 days; notifications 1 year; audit
  events 7 years.
- **Redaction:** after the retention window, personal fields are nulled and
  aggregate history remains.
- **Audit:** every staff write to published content, verification decision,
  operator grant, publication, rollback, and sensitive read writes to
  `audit_events`.
- **Assistance sources:** public/trusted only. Private information is never
  scraped.

---

## 12. Data conventions and performance

- `bigint generated always as identity` primary keys; `slug` for content.
- Index every foreign key. Composite indexes:
  - `facilities (lgu_id, status, published_at desc)`
  - `facilities (barangay_id)`
  - `facilities (latitude, longitude)`
  - `facility_status (er_expires_at) where er_status is not null`
  - `facility_verifications (facility_id, verified_at desc)`
  - `facility_hours (facility_id, day_of_week)`
  - `assistance_programmes (lgu_id, status, trust_state)`
  - `assistance_source_links (programme_id)`
  - `assistance_candidates (status, created_at)`
  - `app_sections (screen_id, slot, priority)`
  - `route_cache (destination_facility_id, expires_at)`
- Lists use keyset pagination. The client passes `(created_at, id)`.
- Every mutable table has `updated_at` maintained by trigger.
- `updated_at`, `status`, `lgu_id`, and publication fields are never trusted from
  the client on insert/update; triggers or functions set them.
- Full-text search indexes on facility name/services and programme
  name/summary/eligibility. Trigram indexes for fuzzy facility search.

---

## 13. Phasing

**Phase 0 — Foundation.** `lgus`, `barangays`, `staff_memberships`,
`citizen_profiles`, `citizen_verifications`; auth hooks and RLS helpers;
`pg_cron`; policy test harness (pgTAP).

**Phase 1 — Facilities.** Facilities, verification, operators, hours and
exceptions, contacts, accreditations, public information, services, live status
with freshness, facility views, storage, Postgres Changes on published content,
transactional in-app notifications, outbox basics.

**Phase 2 — Citizen discovery and routing.** Service-level search indexes, map
views, route cache, routing provider contract, manifest delivery. The citizen app
can be fed by a real backend with an honest freshness contract.

**Phase 3 — Assistance discovery.** Source registry, retrieval, extraction,
normalization, deduplication, provenance, candidates, review, publication,
search index.

**Phase 4 — Composition and hardening.** Component registry, manifest
compilation, draft/publish/rollback, phone preview; audit views, retention jobs,
push worker, load tests, accessibility.

---

## 14. Left to the builder

- Exact check value lists and copy for each status.
- The exact freshness windows per service type; §8.2 is the starting contract.
- Which facilities may publish bed counts, and the opt-in agreement.
- Facility onboarding and evidence collection (field survey form, document
  upload).
- When to add PostGIS generated columns and GiST indexes.
- Seed data for Cabadbaran and the demo facilities.
- Migration tooling and CI (Supabase CLI, `supabase db diff`, pgTAP in CI).
- The exact row-level policy expressions and test cases.
- Source access rules and discovery cadence per agency.
- Map/routing provider caching policy and failure copy.
