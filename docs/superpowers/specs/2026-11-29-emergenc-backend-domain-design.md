# EmergenC Backend & Database — Domain Design

**Status:** Approved
**Date:** 2026-11-29
**Implementation:** Phases 0–2 are built in `supabase/`; assistance remains a later plan.
**Scope:** Postgres schema, identity, access control, realtime, storage, and the
backend contracts the citizen and LGU surfaces will share.
**Out of scope:** Flutter UI, visual design, LGU web layout, payment disbursement,
and any live integration with 911, PAGASA, NDRRMC, PhilHealth, DSWD, or PCSO.

---

## 1. Intent

EmergenC is one system with two audiences and one source of truth.

- **Citizens** read LGU-verified information and, when they need help, ask for a
  response.
- **LGU staff** publish and update that information and coordinate the response.
- The **database** is the contract between them. When the LGU changes something,
  citizens see it; when a citizen asks for help, the right office sees it and the
  citizen sees what is happening.

The four product purposes are the internal spine:

- **Information** — verified public content: facilities, advisories, guides,
  hotlines, office directory.
- **Assistance** — a gated part of information: programmes, eligibility,
  applications, benefits. It belongs to information but is only visible to
  identity-verified citizens.
- **Routing** — choosing the responsible office, unit, and destination for a case.
- **Coordination** — the operational job of getting a unit to the case and moving
  the case through response to closure.

Routing and coordination are one feature. Routing alone describes a map; the job
is getting transport and response to a person in need, and coordinating who is
coming until handover.

The current Flutter app is a UI prototype with in-memory sample data. This design
replaces that data layer. The UI will be adjusted afterwards; nothing here is
shaped by the current screen layout.

---

## 2. Goals

1. One multi-tenant Postgres schema serving citizen, LGU, and responder clients.
2. Real-time propagation of LGU content changes, case status, dispatch offers, and
   unit position to the clients that are allowed to see them.
3. A single case model that handles emergency transport, fire, rescue, police, and
   welfare requests, whether created by a citizen, a guest, or an LGU operator.
4. A dispatch model that supports both a central command queue and partner-office
   queues, with accept/decline, timeout escalation, and command override.
5. Identity tiers that gate assistance without blocking emergency access.
6. Database-enforced access control (RLS) for every tenant-scoped and
   person-scoped table.
7. An audit trail good enough for a government after-action review.
8. A schema that can launch with one LGU and grow to many without a rewrite.

## 3. Non-goals

- Real 911 integration, CAD/NG911 interoperability, or telephony.
- Payments, disbursement, or direct PhilHealth/DSWD/PCSO claims.
- Turn-by-turn navigation, voice, chat, or OCR.
- A native responder app in this phase (the responder surface can be a restricted
  web view or a later app; the schema supports it).
- Analytics warehouses, ML dispatch, or predictive routing.
- Migrating the current sample data.

## 4. Anti-goals

The backend fails if:

- A guest cannot ask for emergency help.
- A citizen can read another citizen's case, medical data, or application.
- A partner office can read cases outside its offers and assignments.
- A dispatcher has to leave the system to know whether an offer was accepted.
- An LGU staff edit is not attributable to a person and an office.
- A wrong tenant filter in application code can expose another LGU's data.
- The schema cannot represent a case that changes service type or needs a second
  unit.
- Real-time load from unit positions degrades case updates.

---

## 5. Constraints

- **Platform:** Supabase (Postgres 15+, Auth, Realtime, Storage, Edge Functions)
  hosted in the nearest available region. The schema is plain Postgres and can
  move to a self-hosted deployment.
- **Client:** Flutter for citizens and responders; Flutter web for the LGU
  workspace.
- **Jurisdiction:** Philippine LGUs. Timezone `Asia/Manila`; currency `PHP`;
  languages English, Filipino, Bisaya.
- **Privacy:** Philippine Data Privacy Act (RA 10173). Medical data and
  government IDs are sensitive personal information. Consent and access logging
  are required.
- **Connectivity:** LGU operators are online. Citizens may be offline or on SMS;
  the backend must not assume a live socket.
- **Scale assumption for v1:** one LGU, low thousands of citizens, tens of
  concurrent cases, dozens of units. The schema must not need redesign at 100×.
- **Identifiers:** internal `bigint` identity primary keys; human-facing codes for
  cases and slugs for content. Auth users use Supabase `uuid`.

---

## 6. Decisions

These were the open questions. The calls below are the design.

### 6.1 One case model, not a transport-only model

A citizen action can be "send me transport" or "something is happening, send
help". The LGU can also log a caller's case. All of them become a **Case** with:

- `origin`: citizen, guest, operator, partner, system.
- `service_type`: medical transport, fire suppression, rescue, police, welfare,
  other.
- `severity`: critical, major, minor, unknown.

Transport is a service on the case, not a separate record. A case can add a
supporting unit or change service type without losing its history.

### 6.2 Identity tiers

Every citizen account starts with a **phone number verified by OTP**. There is no
anonymous case creation. The phone is the callback number used for 911 referrals
and LGU coordination. A guest is a phone-verified account without identity
verification, not an anonymous session.

| Tier | How | Sees |
|---|---|---|
| Anonymous session | Not signed in | Published information only; cannot create a case |
| Guest | Phone OTP, no ID verification | Public information; 911 referrals and LGU coordination; own cases; no Assistance |
| Verified citizen | Phone OTP + government ID approved by an LGU verifier | Everything a guest sees, plus Assistance programmes and applications |
| LGU staff | Email/password or SSO, membership in an office | Office-scoped content, queues, cases, and reports |
| Responder | Staff account with responder role and unit crew assignment | Assigned cases, medical snapshot, position streaming |

`citizen_profiles.phone_verified_at` records the OTP confirmation;
`account_tier` is `guest` until an approved, unexpired verification promotes it to
`verified`. The case insert trigger requires a verified phone for citizen and
guest cases and fills `reporter_phone` from the profile when the client did not
supply one.

Government ID types accepted at launch: PhilSys national ID, passport, driver's
license, UMID, PhilHealth ID, voter's ID, senior citizen ID, PWD ID, and barangay
certificate. Verification is manual review with `pending → approved / rejected →
expired`. Approved verification is valid for 24 months or until the document's
expiry, whichever is sooner.

Guests keep emergency and coordination access. Losing the phone number loses the
account; Assistance is not visible anywhere in the guest surface.

### 6.3 Multi-LGU from day one

Every tenant-scoped table carries `lgu_id`. Content, offices, staff, cases,
programmes, and audit are scoped. The launch tenant is Cabadbaran.

**Case tenant resolution.** `cases.lgu_id` is `not null` and is derived at
creation, never supplied by the client:

1. Resolve `barangay_id` and `lgu_id` by point-in-polygon against
   `barangays.boundary_geojson` using the case coordinates and
   `private.geo_point_in_geojson(...)`.
2. If the point is outside every barangay, fall back to the citizen's
   `home_lgu_id`.
3. If there is no home LGU (guest), fall back to the platform's configured
   default LGU.
4. If the point resolved to a barangay outside the fallback LGU, set
   `service_area_mismatch = true` so command can review or transfer the case.

Barangay boundaries are therefore loaded in Phase 0, not deferred. Case creation
is an RPC (`public.create_case(...)`), not a direct table insert; direct `insert`
on `cases` is revoked from clients. A case can be transferred between LGUs by a
command dispatcher through an audited RPC that updates `lgu_id`, records a
`case_event`, and notifies both command centers.

A citizen's `home_lgu_id` is set on first verification or in profile completion.
It is required before the citizen can use **Assistance**; it is optional for
emergency cases because people travel.

### 6.4 Dispatch: central queue plus partner queues

**911 owns emergency dispatch.** EmergenC does not replace 911. The command
center coordinates LGU support and referrals; it can record a 911 referral and
assign LGU units only where the LGU owns the service. `cases.dispatch_owner` is
`911`, `lgu`, or `partner`; `handoff_channel` and `external_ref` record the
bridge. LGU SLAs measure acknowledgement and coordination, not 911 dispatch.

A case is first triaged by the command center. The command center can:

- assign a unit directly, or
- offer the case to one or more partner offices.

An offer has an expiry (default 90 seconds). The partner can accept or decline.
Timeout returns the case to the command queue and raises an escalation event. The
command center can override, reassign, or cancel an offer at any time. A case has
one primary assignment and any number of supporting assignments.

### 6.5 Live tracking

The responder device streams position while a case is assigned. The citizen sees
the current vehicle position and ETA for their active case. Full position history
is visible to the LGU for audit, not to citizens. Positions are written at most
once every 5 seconds, partitioned monthly, and retained for 30 days.

### 6.6 Assistance depth

Assistance is catalogue + eligibility + application + decision. No money moves
through EmergenC. A programme has requirements and an owning office; an
application moves through `draft → submitted → under_review → needs_info →
approved / denied → released / withdrawn`. Documents are stored privately and
reviewed by the owning office.

### 6.7 Medical data

Medical ID is stored on the device by default. A verified citizen may opt into
server-side storage so it survives a lost phone. When a case is created with
consent, an immutable **medical snapshot** is attached to that case. Only the
case owner, the assigned responders, and the command center under a logged
break-glass action can read it. The snapshot expires 30 days after case closure.

### 6.8 Content is versioned and owned

Facilities, advisories, guides, directory entries, and programmes follow
`draft → published → archived`. Each has an owning office. The owning office
edits; an LGU admin approves publication for citizen-facing content. Every
change writes a content revision with the actor and a JSON snapshot.

### 6.9 Delivery channels and phone verification

In-app realtime and push notifications at launch. SMS is modeled as a channel in
the notification outbox but is not wired until a gateway and sender ID are
chosen. A case can be created over the phone by an operator and later linked to a
citizen account.

Phone OTP is the citizen identity provider. Supabase Auth is configured with a
supported SMS provider (default: Twilio) behind a thin adapter so a Philippine
aggregator can replace it. Phase 0 and Phase 1 use test OTPs and a staging
number. Production launch is gated on a Philippine sender ID registration; that
registration has lead time and is the one external dependency that can delay
launch without changing the schema. OTP SMS and notification SMS may use
different vendors; the domain only sees an outbox channel.

### 6.10 Platform

Supabase Postgres, Auth, Realtime, Storage, and Edge Functions. Direct client
access is allowed only through RLS. **Every state transition lives in a
Postgres function (`security definer`) so it is atomic:** case creation,
triaging, offering, accept/decline, assignment, status changes, cancellation,
verification decisions, application decisions, break-glass grants, and guest-case
claiming. Each function validates the caller, appends `case_events` and
`audit_events`, and enqueues notifications in the same transaction. Edge
Functions are reserved for external I/O: push delivery, signed upload URLs, SMS,
and scheduled jobs that need the network. They call the same RPCs; they do not
write domain tables directly with the service role.

### 6.11 Other conventions

- Statuses are `text` with `check` constraints, not Postgres enums, so adding a
  state is a normal migration. Open sets (service categories, programme types)
  use lookup tables.
- `timestamptz` everywhere. `numeric` for distances and money. **Phase 0/1
  stores `latitude`/`longitude` as `double precision` and barangay boundaries as
  GeoJSON `jsonb`**, with a tested point-in-polygon SQL function. PostGIS
  generated `geography` columns and GiST indexes are a later, additive migration;
  the API does not change.
- Soft delete (`deleted_at`) for content; hard delete or retention jobs for
  positions and expired snapshots.
- Cursor (keyset) pagination for every list endpoint.
- No client-supplied `lgu_id`, `office_id`, or `status` is trusted; triggers and
  functions derive or validate them.

### 6.12 Time is driven by the database

`pg_cron` is the clock. It runs:

- every 10 seconds: `private.expire_offers()` — expire pending offers, return
  the case to `dispatching`, raise an escalation event.
- every minute: `private.check_sla_breaches()`; the outbox worker runs as a
  scheduled Edge Function and retries due deliveries.
- daily: verification expiry, snapshot expiry, retention jobs.
- monthly: create the next `unit_positions` partition and drop partitions older
  than 30 days.

Read views also filter `expires_at > now()` as a defence, but the cron sweep is
what changes state. Cron writes audit events with a `system` actor. This makes
"a case is dispatching while an offer is pending" true even if no client is
connected. The guest-case claim window is enforced inside
`private.claim_guest_cases()`, not by a sweep.

### 6.13 Realtime transport

**Postgres Changes only in v1; no Broadcast channels.** Low-frequency domain
changes use table RLS directly: `cases`, `case_offers`, `case_assignments`,
`case_updates`, `advisories`, `facility_status`, `assistance_applications`, and
`notifications`.

Unit position is split in two:

- `unit_current_position` — one row per unit, replicated. Clients filter by
  `case_id` and RLS checks case participation. Low write volume, no partition
  problem.
- `unit_positions` — append-only history, partitioned monthly, **not** in the
  realtime publication. Written by the same trigger that upserts the current
  position.

This keeps position traffic off the case/update stream and avoids broadcasting
per ping.

---

## 7. Approaches considered

### A. Supabase, RLS-first, clients read and write directly (chosen)

Postgres is the source of truth. RLS enforces tenancy and ownership. Auth,
Realtime, and Storage come with the platform. State transitions run in Postgres
RPCs; Edge Functions handle only external I/O.

**Why:** the access model is the hard part, and RLS puts it in one place. It is
the least backend code for a two-sided real-time product, and it keeps the schema
portable. **Trade-off:** complex policies need a test harness and helper
functions; a policy mistake is a data leak, so policies are tested like code.

### B. Custom API over Postgres

A Node/Go service owns every query; clients never touch the database. This gives
one authorization layer in application code and easier complex transactions, but
it doubles the surface area, needs its own realtime fan-out, and moves the
security boundary into code that must be maintained.

**Why not now:** it is more work without removing the need for careful
authorization. It can be added later for specific workflows (e.g. a dispatch
service) while keeping the schema.

### C. Firebase/Firestore

Fast realtime and auth, but weak relational modelling for offices, offers,
assignments, applications, and audit; expensive fan-out for content; and a
document model that would fight the reporting and after-action requirements.

**Why not:** the domain is relational and government-audited.

### Case history: mutable case + append-only events (chosen) vs event sourcing

The case row holds current state for fast reads and realtime. `case_events` is an
append-only log of every transition. This gives auditability without forcing
every read through a projection. Event sourcing was rejected as unnecessary
complexity for v1.

---

## 8. Domain model

```
LGU ──< Office ──< Staff membership
 │         │
 │         └──< Unit ──< Position
 │
 ├──< Barangay
 ├──< Facility ──< Facility service / Status event
 ├──< Advisory
 ├──< Guide ──< Guide step
 ├──< Directory entry
 ├──< Assistance programme ──< Requirement
 │                              └──< Application ──< Document / Event
 │
 └──< Case ──< Offer
           ├──< Assignment ──< Unit
           ├──< Case update
           ├──< Case event
           ├──< Attachment
           ├──< Medical snapshot
           └──< Case link

Citizen (auth user) ──< Citizen profile
                    ├──< Verification
                    ├──< Medical profile
                    ├──< Household member
                    ├──< Case
                    └──< Application
```

**Case** is the central coordination record. **Offer** is a time-boxed invitation
to an office or unit. **Assignment** is accepted responsibility. **Unit** is a
vehicle or team. **Position** is a GPS ping. **Update** is what the citizen sees;
**event** is what the audit sees.

---

## 9. Schema blueprint

All tables are in `public` unless noted. Every table has `created_at
timestamptz not null default now()`; mutable tables also have `updated_at`.
Foreign-key columns are indexed.

### 9.1 Tenancy, geography, and identity

| Table | Purpose | Key columns |
|---|---|---|
| `lgus` | Tenant | `id`, `slug unique`, `name`, `region`, `province`, `timezone`, `status` |
| `barangays` | Geography | `id`, `lgu_id`, `code`, `name`, `boundary_geojson jsonb` |
| `offices` | Responding or publishing unit | `id`, `lgu_id`, `org_type`, `external_agency`, `kind`, `name`, `parent_office_id`, `service_area`, `contact`, `status` |
| `office_services` | What an office handles | `office_id`, `service_type` |
| `staff_memberships` | Staff ↔ office ↔ role | `id`, `user_id uuid`, `lgu_id`, `office_id`, `role`, `status`, unique `(user_id, office_id, role)` |
| `citizen_profiles` | Citizen basics | `user_id uuid pk`, `home_lgu_id`, `display_name`, `phone`, `phone_verified_at`, `account_tier`, `locale`, `last_seen_at` |
| `citizen_verifications` | Assistance gate | `id`, `user_id`, `id_type`, `id_last4`, `document_path`, `status`, `reviewed_by`, `reviewed_at`, `expires_at` |
| `medical_profiles` | Optional server Medical ID | `user_id pk`, `blood_type`, `allergies text[]`, `conditions text[]`, `medications`, `organ_donor`, `emergency_contact_name`, `emergency_contact_phone` |
| `emergency_contacts` | Citizen ICE contacts | `id`, `user_id`, `name`, `phone`, `relationship`, `is_primary` |
| `household_members` | Assistance eligibility | `id`, `user_id`, `name`, `relationship`, `birth_date`, `is_dependent` |
| `saved_facilities` | Citizen short list | `user_id`, `facility_id`, `alias`, `is_primary`, `saved_at` |
| `saved_guides` | Pinned guides | `user_id`, `guide_id`, `pinned`, `saved_at` |

Staff roles: `lgu_admin`, `command_dispatcher`, `office_manager`, `office_staff`,
`responder`, `verifier`. A person can hold more than one membership.

### 9.2 Information

| Table | Purpose | Key columns |
|---|---|---|
| `facilities` | Verified care location | `id`, `lgu_id`, `slug`, `name`, `kind`, `ownership`, `operator_name`, `facility_level`, `barangay_id`, `address_line`, `latitude`, `longitude`, `entrance_latitude`, `entrance_longitude`, `phone`, `emergency_phone`, `open_24`, `office_id`, `verification_status`, `last_verified_at`, `next_review_at`, `verified_by`, `public_listing`, `provenance`, `status`, `version`, `published_at`, `published_by` |
| `facility_services` | Capability | `facility_id`, `service_code`, `state`, `state_reported_at`, `state_expires_at`, `state_source`, `note` |
| `facility_status` | Current live state | `facility_id pk`, `er_status`, `er_reported_at`, `er_expires_at`, `er_source`, `ambulance_status`, `ambulance_reported_at`, `ambulance_expires_at`, `bed_available`, `bed_reported_at`, `bed_expires_at`, `bed_visibility`, `override_status`, `override_reason`, `override_reported_by`, `override_reported_at`, `override_expires_at`, `note`, `updated_by`, `updated_at` |
| `facility_status_events` | Status history | `id`, `facility_id`, `er_status`, `ambulance_status`, `bed_available`, `note`, `reported_by`, `reported_at` |
| `facility_verifications` | Verification record | `id`, `facility_id`, `lgu_id`, `status`, `scope`, `source`, `evidence_path`, `verified_by`, `verified_at`, `next_review_at`, `notes` |
| `facility_operators` | Facility-authorized updaters | `id`, `facility_id`, `user_id`, `role`, `authorized_by`, `authorized_at`, `status` |
| `facility_hours` | Structured opening hours | `id`, `facility_id`, `day_of_week`, `opens_at`, `closes_at`, `is_24h`, `service_code`, `valid_from`, `valid_to` |
| `facility_hour_exceptions` | Holidays/temporary hours | `id`, `facility_id`, `date`, `closed`, `opens_at`, `closes_at`, `reason` |
| `facility_contacts` | Verified numbers | `id`, `facility_id`, `kind`, `label`, `phone`, `hours`, `is_emergency` |
| `facility_accreditations` | Licenses/accreditation | `id`, `facility_id`, `type`, `number`, `issuer`, `valid_from`, `valid_to`, `status` |
| `facility_public_info` | Citizen-facing notes | `id`, `facility_id`, `section`, `label`, `body`, `position`, `status` |
| `facility_issues` | "Report outdated" queue | `id`, `facility_id`, `reporter_id`, `reason`, `note`, `status`, `resolved_by`, `resolved_at` |
| `service_catalog` | Service definitions | `code pk`, `label`, `category`, `citizen_visible`, `sort_order` |
| `advisories` | Hazard/event notice | `id`, `lgu_id`, `slug`, `title`, `body`, `level`, `category`, `area`, `barangay_ids`, `source`, `starts_at`, `ends_at`, `status`, `version` |
| `guides` | Readiness content | `id`, `lgu_id`, `slug`, `title`, `category`, `status`, `version` |
| `guide_steps` | Guide body | `guide_id`, `position`, `title`, `body` |
| `directory_entries` | Verified hotline/desk | `id`, `lgu_id`, `office_id`, `name`, `category`, `phone`, `alt_phone`, `hours`, `is_emergency`, `status`, `version` |
| `content_revisions` | Audit of published content | `id`, `lgu_id`, `entity_type`, `entity_id`, `revision`, `snapshot jsonb`, `actor_id` |

Content status: `draft`, `published`, `archived`. Advisory status adds
`scheduled`, `active`, `expired`.

### 9.3 Coordination

| Table | Purpose | Key columns |
|---|---|---|
| `cases` | Central request | `id`, `public_code unique`, `lgu_id`, `citizen_id`, `origin`, `service_type`, `incident_type`, `severity`, `status`, `anonymity`, `reporter_name`, `reporter_phone`, `barangay_id`, `latitude`, `longitude`, `location_accuracy_m`, `service_area_mismatch`, `landmark`, `description`, `requested_helpers text[]`, `primary_office_id`, `dispatch_owner`, `handoff_channel`, `external_ref`, `current_offer_id`, `current_assignment_id`, `escalation_level`, `ack_due_at`, `dispatch_due_at`, `resolve_due_at`, `submitted_at`, `acknowledged_at`, `dispatched_at`, `arrived_at`, `closed_at`, `close_reason` |
| `case_offers` | Time-boxed invitation | `id`, `case_id`, `office_id`, `unit_id`, `offered_by`, `offered_at`, `expires_at`, `status`, `responded_at`, `responded_by`, `decline_reason` |
| `case_assignments` | Accepted responsibility | `id`, `case_id`, `office_id`, `unit_id`, `primary`, `assigned_by`, `assigned_at`, `accepted_at`, `ended_at`, `end_reason` |
| `units` | Vehicle/team | `id`, `lgu_id`, `office_id`, `call_sign`, `kind`, `plate`, `status`, `current_case_id`, `last_position_at`, `active` |
| `unit_crew` | Who is on a unit | `unit_id`, `user_id`, `role`, `started_at`, `ended_at` |
| `unit_current_position` | Latest position per unit (replicated) | `unit_id pk`, `case_id`, `latitude`, `longitude`, `heading`, `speed_kph`, `accuracy_m`, `recorded_at` |
| `unit_positions` | GPS pings (partitioned monthly, not replicated) | `id`, `unit_id`, `case_id`, `latitude`, `longitude`, `heading`, `speed_kph`, `accuracy_m`, `recorded_at` |
| `case_updates` | Citizen-visible updates | `id`, `case_id`, `author_type`, `author_id`, `kind`, `body`, `visibility`, `created_at` |
| `case_events` | Append-only audit | `id`, `case_id`, `event_type`, `actor_id`, `actor_role`, `payload jsonb`, `created_at` |
| `case_links` | Duplicates/related | `case_id`, `linked_case_id`, `kind`, `created_by` |
| `case_attachments` | Photos/documents | `id`, `case_id`, `uploader_id`, `kind`, `storage_path`, `content_type`, `size_bytes` |
| `case_medical_snapshots` | Consented snapshot | `id`, `case_id unique`, `citizen_id`, `blood_type`, `allergies`, `conditions`, `medications`, `emergency_contact_name`, `emergency_contact_phone`, `consented_at`, `revoked_at`, `expires_at` |
| `medical_access_grants` | Time-boxed break-glass read | `id`, `case_id`, `actor_id`, `reason`, `granted_at`, `expires_at` |
| `sla_policies` | Response targets | `id`, `lgu_id`, `office_id`, `service_type`, `severity`, `ack_seconds`, `dispatch_seconds`, `resolve_seconds` |

Case status: `submitted`, `triaged`, `dispatching`, `assigned`, `en_route`,
`on_scene`, `transporting`, `handed_over`, `resolved`, `closed`, `cancelled`,
`failed`.

Offer status: `pending`, `accepted`, `declined`, `expired`, `cancelled`.

Unit status: `available`, `assigned`, `en_route`, `on_scene`, `transporting`,
`out_of_service`.

Escalation is `escalation_level` + events, not a case status, so a case can be
escalated while en route without losing its operational state.

Circular references (`cases.current_offer_id`, `cases.current_assignment_id`,
`units.current_case_id`) are created as deferrable foreign keys, or set by
trigger after both rows exist. Migrations add the columns first and the
constraints after the referenced tables exist.

### 9.4 Assistance

| Table | Purpose | Key columns |
|---|---|---|
| `assistance_programmes` | Catalogue | `id`, `lgu_id`, `slug`, `name`, `agency`, `category`, `summary`, `coverage`, `eligibility`, `office_id`, `processing_days`, `status`, `version`, `published_at` || `programme_requirements` | What an application needs | `id`, `programme_id`, `label`, `kind`, `required`, `position` |
| `assistance_applications` | Citizen application | `id`, `public_code unique`, `lgu_id`, `citizen_id`, `programme_id`, `beneficiary_type`, `beneficiary_household_member_id`, `beneficiary_name`, `status`, `submitted_at`, `decided_at`, `decided_by`, `decision_note` |
| `application_documents` | Uploaded evidence | `id`, `application_id`, `requirement_id`, `storage_path`, `status`, `reviewed_by`, `reviewed_at` |
| `application_events` | Application history | `id`, `application_id`, `status`, `note`, `actor_id`, `created_at` |

Application status: `draft`, `submitted`, `under_review`, `needs_info`,
`approved`, `denied`, `released`, `withdrawn`.

Programme tenancy: a verified citizen sees programmes where
`programme.lgu_id = citizen.home_lgu_id`; an application inherits `lgu_id` from
its programme. If `home_lgu_id` is null, Assistance is behind a "set your LGU"
step. An application names a beneficiary: self, a household member, or another
person by name. Requirements and documents attach to the application, so a
dependent's documents do not need a separate account.

### 9.5 Notifications, audit, and support

| Table | Purpose | Key columns |
|---|---|---|
| `device_tokens` | Push targets | `user_id`, `token`, `platform`, `last_seen_at` |
| `notifications` | In-app inbox | `id`, `user_id`, `kind`, `title`, `body`, `entity_type`, `entity_id`, `read_at` |
| `notification_outbox` | Delivery queue | `id`, `channel`, `recipient`, `template`, `payload`, `status`, `attempts`, `next_attempt_at` |
| `audit_events` | LGU action audit | `id`, `lgu_id`, `actor_id`, `actor_role`, `action`, `entity_type`, `entity_id`, `before jsonb`, `after jsonb`, `created_at` |
| `data_access_log` | Who read sensitive data | `id`, `actor_id`, `subject_user_id`, `entity_type`, `entity_id`, `reason`, `created_at` |

### 9.6 Facility verification, freshness, and display

**Principle.** Verify what changes slowly. Let the facility report what changes
fast. Derive what can be computed. Never present stale data as live.

Every facility field belongs to one of four classes:

**A. Structural facts — the LGU verifies and owns.**

1. Legal name, common name, slug.
2. Ownership (`public`, `private`, `mixed`), operator/network, facility type
   (hospital level 1–3, infirmary, birthing home, clinic, pharmacy, laboratory,
   dialysis, diagnostic), DOH license number and expiry.
3. Address, barangay, map pin, entrance pin, landmark.
4. Verified contacts: main line, ER line, admin line, ambulance line.
5. Regular and ER hours, service-specific hours, holiday exceptions.
6. Service catalogue and capability states.
7. Accreditations: DOH, PhilHealth, HMO, specialty.
8. Public information: requirements, referral rules, parking, visiting,
   accessibility, payment notes.
9. Verification provenance: source (field survey, phone confirmation, official
   document), evidence file, verifier, verified date, next review date.
10. Public listing switch and which fields are citizen-visible.

The LGU does **not** verify live bed counts, room availability, queue length, or
clinical appropriateness. Those are not LGU-maintained facts.

**B. Scheduled operations — the owning office or facility operator maintains.**

Hours, holiday exceptions, service disruptions, temporary closures, and
service-specific availability. These change on a schedule, not every minute.

**C. Live status — the facility reports, the LGU supervises.**

`er_status` (`open`, `divert`, `limited`, `closed`, `unknown`), ambulance
availability, and — only if the facility opts in and can maintain it — a bed
count. A facility operator updates these from a one-tap status board. The command
center can override during a mass-casualty event, with a reason and expiry.

**D. Derived — the system computes.**

Open/closed from hours and exceptions; distance and ETA from routing; freshness
from `reported_at` and `expires_at`; "last verified" from the verification record.
Derived values are labeled as derived, never as verified facts.

**Verification status.** `unverified`, `lgu_verified`,
`lgu_verified_with_live_status`, `suspended`. Only the last three can be publicly
listed; `unverified` is LGU-internal. A suspended facility shows a closure notice
if it is still linked to an active case.

**Who writes what.**

| Field group | LGU verifier | Owning office | Facility operator | Command center | System |
|---|---|---|---|---|---|
| Identity, ownership, type, address, pin | W | — | — | — | — |
| Contacts, hours, services, accreditation | W | W own | propose | — | — |
| Public information | W | W own | propose | — | — |
| Verification status and provenance | W | — | — | — | — |
| ER status, ambulance, bed count | R | R | W | override | — |
| Open/closed, distance/ETA, freshness | R | R | R | R | W |
| Temporary closure / diversion | R | W own | W | override | — |

A facility operator is authorized by the LGU (`facility_operators`). The LGU can
revoke that authorization; the facility then falls back to LGU-only updates.

**Freshness contract.** Every live field carries `reported_at`, `reported_by`,
`source`, and `expires_at`. Views compute:

- `fresh` — within the fresh window.
- `aging` — within the TTL but past the fresh window.
- `stale` — past `expires_at`; the field is not shown as current.
- `unknown` — never reported or explicitly cleared.

| Field | Fresh | TTL | On stale |
|---|---|---|---|
| ER status | 15 min | 45 min | "ER status not confirmed for X · Call to confirm" |
| Ambulance availability | 5 min | 15 min | "Ambulance availability not confirmed" |
| Bed count (optional) | 30 min | 60 min | Hide count; show "Call ER" |
| Service state | 30 days | 90 days | Show last confirmed date |
| Contacts | 90 days | 180 days | Show "May be outdated" |
| Hours | schedule | review annually | Derived open/closed still uses posted hours |
| Accreditation | valid_to date | expiry | Hide expired; flag for review |
| Structural verification | — | 180 days; 90 days for high-acuity | "Verification due" in LGU queue; citizen sees last verified |
| Advisory | active window | `ends_at` | Archive |

**Display by end.**

| Surface | Shows | Never shows |
|---|---|---|
| Citizen Care card | Name, type, ownership, verified badge, distance/ETA, derived open/closed, fresh ER status, top services | Bed counts, stale ER status as current |
| Citizen Map | Pin by type, ER badge, status dot only when fresh, "call to confirm" when stale | Room counts, traffic-style live bed data |
| Citizen Facility | Full verified record, provenance, hours, ER status with age, services with states, accreditation, public info, report-outdated, call/route/save/share | Clinical advice, unpublished prices |
| Citizen Saved | Live status and freshness for saved facilities | Stale status without a timestamp |
| Citizen SOS/Tracking | Destination ER status, divert warning, entrance, phone | Full facility content |
| LGU directory | Verification state, last verified, next review, stale flags, coverage gaps | — |
| LGU verification | Evidence, field diff, approve/reject, provenance, publish preview | — |
| LGU live board | Exception queue (stale, divert, closure), overrides with reason/expiry | A per-minute polling chore |
| Facility operator | Only its facility; one-tap ER/ambulance/bed update; "still open" confirm; stale reminder | Other facilities, citizen data |
| Responder | Destination ER status, divert, entrance, phone | Facility marketing content |
| PNP/partner office | Cases only | Facility content unless explicitly authorized |

**Precedence.** When values conflict: command-center override > facility live
report > schedule/derived state > last verified structural fact. The displayed
value always carries its source and age.

**The impractical part, handled.** LGU staff do not check ER rooms every minute.
The system never asks them to:

- A facility that can maintain a live status publishes it; a facility that cannot
  shows "Not reported — call ER."
- Status is event-driven and expires. A stale status is visibly stale, not a
  false "open."
- The LGU works an exception queue, not a checklist: "4 facilities have not
  confirmed in 2 hours" and "2 facilities are on divert."
- Bed/room counts are optional, facility-published, and hidden when stale. They
  are never an LGU verification requirement.
- Verification is periodic: 180 days standard, 90 days for high-acuity services,
  with a next-review date and an overdue queue.

**Read models.** Four security-barrier views centralize display rules:

- `public_facility_card` — citizen list/card fields, freshness labels, no
  sensitive fields.
- `public_facility_detail` — citizen record with provenance, hours, services,
  accreditation, public info.
- `lgu_facility_admin` — all fields plus verification and stale flags.
- `responder_facility_status` — operational fields only.

Clients read these views; they do not reconstruct display rules from base tables.
A change to a freshness threshold or a hidden field is one view migration, not a
client release.

**Notifications.** A live status change notifies only citizens who saved the
facility or whose active case is destined for it, plus the LGU exception board.
A stale status notifies the facility operator and the owning office. The system
does not broadcast every hospital status change to every citizen.

---

## 10. State machines

### Case

```
submitted ──> triaged ──> dispatching ──> assigned ──> en_route ──> on_scene
                                                   │                    │
                                                   │                    v
                                                   │               transporting
                                                   │                    │
                                                   v                    v
                                                failed            handed_over
                                                                        │
                                                                        v
                                                                     resolved
                                                                        │
                                                                        v
                                                                      closed

any active state ──> cancelled
```

Rules:

- A case is `dispatching` while at least one offer is `pending`.
- Accepting an offer creates an assignment and moves the case to `assigned`.
- Declining or expiring the last offer returns the case to `dispatching` and
  raises an escalation event.
- Command can move the case directly to `assigned` by creating an assignment
  without an offer.
- `resolved` requires a closure note; `closed` is the archival state after the
  after-action window.
- `failed` means no unit could be found; it is not the same as `cancelled`.

### Offer

```
pending ──> accepted
   │    └─> declined
   ├──────> expired
   └──────> cancelled
```

### Verification

```
pending ──> approved ──> expired
   └─────> rejected
```

### Application

```
draft ──> submitted ──> under_review ──> needs_info ──> under_review
                               ├──────> approved ──> released
                               └──────> denied
any pre-decision ──> withdrawn
```

---

## 11. Access model

RLS is enabled and forced on every table. Policies call `security definer`
helpers in the `private` schema, wrapped in `(select ...)` so they are evaluated
once per statement. Helper functions check `auth.uid()` internally, live outside
the exposed schema, and have `execute` revoked from `public`, `anon`,
`authenticated`, and `service_role`.

Helpers:

- `private.current_lgu_ids()` — LGUs where the caller has an active staff
  membership.
- `private.office_ids_for_current_user()` — offices the caller belongs to.
- `private.has_lgu_role(lgu_id, roles[])`.
- `private.is_office_member(office_id)`.
- `private.is_command_staff(lgu_id)`.
- `private.is_verified_citizen()`.
- `private.is_anonymous_user()`.
- `private.is_case_participant(case_id)` — owner, assigned responder, command
  staff, or the office that owns a pending offer.
- `private.is_case_responder(case_id)`.
- `private.has_active_medical_grant(case_id)`.

### Read/write matrix

| Data | Guest | Citizen | Verified | Office staff | Command | Admin |
|---|---|---|---|---|---|---|
| Published facilities, advisories, guides, directory | R | R | R | R | R | R |
| Live facility status | R | R | R | R/W own | R/W | R/W |
| Facility verification, operators, accreditation | — | — | — | verifier W own | W | W |
| Facility issues ("report outdated") | — | W own | W own | R/W own | R/W | R/W |
| Assistance programmes | — | — | R | R/W own | R | R/W |
| Applications | — | — | R/W own | R/W own office | R | R |
| Own case | R/W | R/W | R/W | — | — | — |
| Cases in office / offers | — | — | — | R/W | R/W all LGU | R |
| Case updates | own visible | own visible | own visible | R/W assigned | R/W | R |
| Unit positions | own active case, latest | same | same | assigned case | all LGU | all |
| Medical snapshot | — | own | own | assigned responder | break-glass | break-glass |
| Audit events | — | — | — | office manager | R | R |
| Verification documents | — | own upload | own upload | verifier | — | R |

Additional rules:

- A guest may create a case only through `public.create_case(...)`, which forces
  `origin = 'guest'` and `citizen_id = auth.uid()`. A verified citizen uses the
  same RPC with `origin = 'citizen'`. Direct `insert` on `cases` is revoked.
- A guest cannot select programmes or applications.
- Guest accounts are phone-verified but read zero `assistance_programmes` rows;
  the table is gated by `private.is_verified_citizen()`. The client must hide the
  Assistance surface entirely for a guest, not render an empty catalogue.
- Staff can never read a citizen's verification document unless they hold the
  `verifier` role for that LGU.
- A facility operator is not a tenant-wide staff role. The `facility_operators`
  grant limits writes to that facility's live status, hours, hour exceptions,
  and status notes. Structural facts, verification, and operator authorization
  remain verifier or admin writes.
- Citizens can create a `facility_issues` row (report outdated) for any publicly
  listed facility; they cannot edit the facility. The owning office resolves it.
- Anonymity is an explicit masking contract, not a no-op. When `anonymity = true`,
  `reporter_name` and `reporter_phone` are nulled in every view and update
  exposed beyond the case owner, assigned responders, and the command dispatcher
  handling the case. After-action and aggregate views show "Anonymous". The
  `citizen_id` remains for RLS and audit.
- Command break-glass medical access uses `medical_access_grants`. An RPC
  (`private.grant_medical_access(case_id, reason)`) writes `data_access_log`,
  `audit_events`, and a grant row valid for 15 minutes. The snapshot SELECT
  policy requires an active, unexpired grant for the calling actor. There is no
  direct read path for command staff.
- Consent revocation sets `case_medical_snapshots.revoked_at`; the SELECT policy
  requires `revoked_at is null`. The medical values remain immutable for audit
  until the retention job purges the row. Revocation stops reads and future
  shares; it does not rewrite history.
- Guest-to-citizen conversion uses Supabase's in-place identity conversion so
  the same `uid` keeps the cases. If a guest later signs in to an existing
  account, an audited `private.claim_guest_cases()` RPC may re-parent cases whose
  `reporter_phone` matches the newly verified phone, within 30 days of creation.
  The RPC is the only path that may change `cases.citizen_id`; direct updates are
  blocked by policy.

### Storage buckets

| Bucket | Visibility | Path | Policy |
|---|---|---|---|
| `verification-documents` | private | `{user_id}/{uuid}` | owner upload/read; verifier read |
| `case-attachments` | private | `{lgu_id}/{case_id}/{uuid}` | case participants |
| `content-media` | public | `{lgu_id}/{entity}/{uuid}` | staff write; public read when published |
| `avatars` | public | `{user_id}` | owner write; public read |

Signed URLs for private buckets expire in 5 minutes. Uploads are size- and
MIME-checked by the Edge Function that issues the signed URL.

---

## 12. Realtime and notifications

### Realtime

**Postgres Changes only.** No Broadcast channels in v1. Enabled for:

- `advisories`, `facility_status`, `facilities` — published changes.
- `cases`, `case_offers`, `case_assignments`, `case_updates` — clients filter by
  `case_id`; table RLS decides which rows survive.
- `unit_current_position` — the latest position per unit, filtered by `case_id`.
- `assistance_applications` — owner and owning office.
- `notifications` — the recipient.

Rules:

- `unit_positions` (history) is **not** in the realtime publication. Only
  `unit_current_position` is replicated.
- Position writes are throttled to one per 5 seconds per unit. A trigger upserts
  the current row and appends to history.
- `case_medical_snapshots` is never replicated. An authorized client fetches it
  once.
- Realtime is a convenience. Every screen must still work from a normal fetch
  after reconnect.

### Notifications

A trigger in the same transaction as the domain event writes a `notifications`
row (the in-app inbox). External delivery rows go to `notification_outbox` for
`push`, `sms` (modeled, off), and `email` (staff only). The outbox worker claims
rows with `for update skip locked`, sends, and records attempts. There is no
`in_app` outbox channel, so the inbox cannot be empty because a worker is down.
Templates live in code, not the database, so copy changes do not need a
migration.

Events that notify:

- Advisory published or escalated.
- Facility live status changed to divert, limited, or closed — only to citizens
  who saved it or whose active case is destined for it, plus the LGU board.
- Facility status went stale — to the facility operator and owning office.
- Facility verification due or overdue — to the owning office.
- Case created to the responsible office.
- Offer created, expiring, accepted, declined.
- Case status change to the citizen.
- Unit assigned and en route.
- Application status change.
- Verification decision.

---

## 13. Privacy, retention, and audit

- **Consent:** Medical ID sharing is per case, explicit, and revocable before the
  unit arrives. Guest cases store only the reporter contact.
- **Minimization:** No medical data on guest profiles. No government ID images in
  the case record. Verification documents are separate and restricted.
- **Retention:** case metadata 5 years; case events 5 years; unit positions 30
  days; medical snapshots 30 days after closure or revocation; medical access
  grants 30 days after expiry; verification documents until verification expiry
  + 90 days; application records 5 years; in-app notifications 1 year; facility
  status events 2 years; facility verification records 7 years; facility issues
  2 years; audit events 7 years; access logs 7 years.
- **Guest claim window:** an anonymous case can be re-parented to a verified
  account for 30 days after creation; after that it remains an anonymous case.
- **Redaction:** after the retention window, personal fields are nulled and the
  case remains as aggregate history.
- **Audit:** every staff write to published content, dispatch action, verification
  decision, application decision, and sensitive read writes to `audit_events` or
  `data_access_log`.
- **After-action:** views over `cases`, `case_events`, `case_updates`, and
  `sla_policies` provide response times and outcomes. No separate warehouse in v1.

---

## 14. Data conventions and performance

- `bigint generated always as identity` primary keys; `public_code` for cases
  (`EMC-YYYY-NNNNNN`); `slug` for content.
- Index every foreign key. Use composite indexes for queue queries:
  - `cases (lgu_id, status, created_at desc)`
  - partial `cases (lgu_id, created_at desc) where status in (...)`
  - `case_offers (office_id, expires_at) where status = 'pending'`
  - `unit_current_position (case_id)`
  - `unit_positions (case_id, recorded_at desc)`
  - `medical_access_grants (case_id, actor_id, expires_at) where expires_at > now()`
  - `assistance_applications (citizen_id, created_at desc)`
  - `facility_status (er_expires_at) where er_status is not null`
  - `facility_verifications (facility_id, verified_at desc)`
  - `facility_issues (status, created_at) where status = 'open'`
  - `facility_hours (facility_id, day_of_week)`
  - `facilities (latitude, longitude)`
  - `cases (latitude, longitude)`
- `unit_positions` is range-partitioned by month; a retention job drops old
  partitions. `unit_current_position` is unpartitioned and small.
- Lists use keyset pagination. The client passes `(created_at, id)`.
- Every mutable table has `updated_at` maintained by trigger.
- `updated_at`, `status`, `lgu_id`, and `citizen_id` are never trusted from the
  client on insert/update; triggers or RPCs set them.
- Full-text search indexes on facility name/services, advisory title/body, and
  programme name/summary. Trigram indexes for fuzzy facility search.

---

## 15. Phasing

**Phase 0 — Foundation.** `lgus`, `barangays` (with boundaries loaded), `offices`,
`staff_memberships`, `citizen_profiles`, `citizen_verifications`,
`medical_profiles`, `household_members`; auth hooks and guest conversion; RLS
helpers; `pg_cron`; policy test harness (pgTAP).

**Phase 1 — Information.** Facilities, facility verification records, operators,
hours and exceptions, contacts, accreditations, public information, services,
live status with freshness, advisories, guides, directory, content revisions,
facility issues, the four facility views, storage, Postgres Changes on published
content, transactional in-app notifications, outbox basics. At the end of this
phase the citizen app can be fed by a real backend with an honest freshness
contract.

**Phase 2 — Coordination.** Cases, offers, assignments, units, crew,
`unit_current_position`, position history, updates, events, attachments, medical
snapshots, medical access grants, SLA policies, the case-creation and dispatch
RPCs, escalation sweep, case realtime. This is the heart of the product.

**Phase 3 — Assistance.** Programmes, requirements, applications (with
beneficiary), documents, events, verification review workflow, assistance
gating.

**Phase 4 — Hardening.** Audit and access-log views, after-action views,
retention and partition jobs, analytics, push worker, load tests.

The order is deliberate: identity and content make the app useful on day one;
coordination is the core; assistance depends on verification and content; audit
hardening comes after the workflows are stable.

---

## 16. Left to the builder

- Exact enum/check value lists and copy for each status.
- SLA durations per service type and severity; the 90-second offer timeout is a
  starting point.
- Push provider (FCM vs OneSignal).
- SMS gateway and the Philippine sender ID registration; this is a procurement
  dependency, not a schema one. The adapter keeps it swappable.
- The exact freshness windows per service type; the values in §9.6 are the
  starting contract.
- Which facilities may publish bed counts, and the opt-in agreement.
- Facility onboarding and evidence collection (field survey form, document
  upload).
- When to add PostGIS generated columns and GiST indexes; Phase 0/1 uses
  portable coordinates and GeoJSON boundaries.
- The platform default LGU for points outside every barangay (Cabadbaran at
  launch).
- Seed data for Cabadbaran and the demo facilities.
- Migration tooling and CI (Supabase CLI, `supabase db diff`, pgTAP in CI).
- Whether a separate responder client is a Flutter app or a restricted web view.
- The exact shape of the after-action report.
- Rate limits and abuse controls for guest case creation.

---

## 17. Approval

This document decides the backend shape. Once approved, the next step is an
implementation plan for Phase 0 and Phase 1 migrations, RLS policies, and the
policy test harness.
