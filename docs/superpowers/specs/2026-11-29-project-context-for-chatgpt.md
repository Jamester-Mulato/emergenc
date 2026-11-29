# EmergenC — master project context

**Authority:** this document is the corrected, whole-system context. It supersedes the narrower LGU-only brief and the current `design/lgu.html` information architecture.

**Use:** hand this file to ChatGPT or another orchestrator. Ask it to preserve the architecture, not to reintroduce the removed tabs.

**Scope of this pass:** information architecture, system design, data contracts, screen design, and diagrams. No integration code.

---

## 1. What EmergenC is

EmergenC is a city emergency-care system with two user surfaces and one backend:

1. **Citizen app — Flutter.**
   A calm, phone-first field guide for finding verified care, viewing facilities on a map, getting a route, browsing assistance, calling 911, asking for LGU support, and tracking a request.

2. **LGU web — web-native, not Flutter web.**
   The authoring and publishing surface. It controls facility records, facility coordinates, assistance data, and the composition of the citizen app.

3. **Backend — Supabase/Postgres plus services.**
   The bridge and source of truth. It stores content, publishes the client manifest, runs routing/coordination, runs the assistance discovery engine, enforces freshness, and enforces access with RLS.

**911 owns emergency dispatch.** EmergenC is the verified-information and LGU-coordination layer. It is not a second PSAP, an EOC, an incident-report inbox, or a response-progress tracker.

---

## 2. Non-negotiables

1. **911 is the primary dispatch owner.**
2. **Phone OTP is the only required citizen identity.** No PhilHealth login, government ID, or LGU verification gate.
3. **Assistance is available to every phone-verified citizen.**
4. **The LGU web has exactly two login types:**
   - City Health Office officer.
   - Facility operator, one per hospital.
5. **The City Health Office dashboard has exactly three tabs:**
   - Facilities
   - Assistance
   - Settings
6. **Facility operators are managed inside a facility record, not from a top-level operator tab.**
7. **The LGU web is the authoring surface; the backend is the bridge; the Flutter app is the renderer.**
8. **Facilities are data-driven.** The LGU plots coordinates; the app discovers them and places markers automatically.
9. **Client UI is data-driven.** The LGU can add/remove/reorder sections without an app release; the app lays them out responsively for different phone sizes.
10. **The backend never sends executable UI code.** It sends a typed, versioned manifest.
11. **The app never invents facility data, assistance data, ETA, or freshness.**
12. **No integration in this pass.** Design the flows and contracts first.

---

## 3. Actors and login boundaries

### Citizen

- Flutter app.
- Phone OTP only.
- Can browse published information and assistance.
- Can call 911.
- Can ask the LGU for support and track the request.
- Sees only their own case, medical snapshot, and applications.
- No PhilHealth or ID gate.

### City Health Office officer

- LGU web login.
- Owns the city care record.
- Manages facilities, coordinates, public information, verification, and facility operators.
- Manages assistance data and the assistance discovery review queue.
- Controls what the citizen app shows through Settings → Client app.
- Does not run incident reports, an EOC, or 911 dispatch.

### Facility operator

- Separate LGU web login.
- One operator per hospital.
- Sees only their hospital.
- Updates ER status, accepting admissions, ambulance availability, optional beds, hours, temporary exceptions, and a public note.
- Cannot edit identity, ownership, services, accreditation, verification, or another hospital.
- Is invited and replaced from inside the facility record.

### Backend services

Not a login. The backend owns:

- Facility content and views.
- Client manifest compilation and publication.
- Freshness and TTL rules.
- Route requests and route caching.
- Coordination state machine and assignment.
- Assistance discovery, extraction, deduplication, indexing, and publication.
- RLS, audit, notifications, and cached contracts.

---

## 4. Exact LGU web information architecture

### Login

Two doors only:

```text
LGU web
├── Sign in as City Health Office officer
└── Sign in as facility operator
```

The facility operator is not a tab inside the City Health Office dashboard.

### City Health Office dashboard

Exactly three tabs:

```text
City Health Office
├── Facilities
├── Assistance
└── Settings
```

No Overview.
No Advisories.
No Guides & directory.
No Support requests.
No Facility operators tab.

### Facilities tab

```text
Facilities
├── facility list / search / map
├── add facility
├── plot coordinates
├── set entrance coordinate
├── edit facility record
├── add/edit public-information sections
├── assign or replace facility operator
├── verify and publish
├── preview the citizen facility page
└── see freshness and stale-status exceptions
```

Inside a facility record:

- Identity: official name, common name, type, ownership, operator, level.
- Location: barangay, address, map pin, entrance pin, landmark, parking, accessibility, transport.
- Contacts: main, ER, admin, ambulance, official page.
- Hours: ER, OPD, laboratory, pharmacy, imaging, holiday exceptions.
- Services: available / limited / unavailable / unknown, with notes.
- Accreditation: DOH license, PhilHealth, HMO.
- Referral and assistance: referral policy, Malasakit, social worker, what to bring.
- Public information: arbitrary label/body sections added by the LGU.
- Live status: read-only for the officer; reported by the facility operator.
- Verification: source, evidence, verifier, verified date, next review.
- Operator: assigned operator, invite, replace, revoke.
- Publication: draft, publish, unpublish, archive, rollback.

### Assistance tab

```text
Assistance
├── Published programmes
├── Discovered programmes / review queue
├── Sources and search runs
├── Programme detail
│   ├── agency and source
│   ├── category and summary
│   ├── coverage and eligibility
│   ├── requirements
│   ├── locations and contact
│   ├── application or enquiry instructions
│   ├── freshness and last checked
│   └── verification state
├── verify / publish / archive / merge duplicate
└── source health and failed runs
```

The LGU does not gate assistance by identity. Every phone-verified citizen sees the Assistance tab.

### Settings tab

```text
Settings
├── Client app composition
│   ├── tabs and screens
│   ├── sections per screen
│   ├── section order
│   ├── component type
│   ├── data binding
│   ├── visibility rules
│   ├── responsive hints
│   ├── phone preview (360 / 390 / 430 / tablet)
│   └── publish / rollback / version history
├── Publication rules
├── Freshness TTLs
├── Assistance sources and search cadence
├── Map defaults and routing provider
└── Workspace identity
```

This is where the LGU exercises full control over what appears in the client app.

### Facility operator view

```text
Facility operator
├── Status
│   ├── ER open / divert / limited / closed / unknown
│   ├── accepting admissions
│   ├── ambulance availability
│   ├── optional bed count
│   ├── public note
│   └── confirm status / freshness
├── Hours & exceptions
│   ├── today’s hours
│   ├── temporary closure
│   ├── holiday exception
│   └── service disruption
└── Account
    ├── operator identity
    ├── facility record (read-only)
    ├── scope
    └── sign out
```

---

## 5. Citizen app surfaces

The core app surfaces are:

```text
Citizen app
├── Care
├── Map
├── Saved
├── You
├── SOS
├── Tracking
├── Facility detail
└── Assistance
```

The client must support sections that the LGU adds from the dashboard. The four main tabs can remain Care, Map, Saved, and You, but their contents are manifest-driven.

### Care

- Verified facility cards.
- Search and filters.
- Fresh ER status and “call to confirm” when stale.
- Assistance preview if the LGU composes it.
- Support strip for an active request.
- Section order and presence controlled by the manifest.

### Map

- Facility markers from published coordinates.
- Marker color/type from the facility record.
- Tap a marker or facility card to select it.
- Show the entrance pin and route.
- Route uses the road network; show distance and ETA.
- If routing is unavailable, show “route unavailable” and a straight-line estimate. Never fake a path.
- The selected card and map marker stay synchronized.

### Facility detail

- Full verified record.
- Live status with age and source.
- Services and capability states.
- Hours and exceptions.
- Contacts.
- Accreditation.
- Public-information sections.
- Call, route, save, share.
- Report outdated information.

### Assistance

- Displays the full retrieved assistance catalogue from the backend.
- Default ranking: verified first, then eligibility match, proximity, freshness.
- Filters: category, agency, location, eligibility, requirements, open/closed, verified/discovered.
- Each card shows source, last checked, verification label, and coverage.
- Detail shows requirements, who can apply, where, how, contact, and source link.
- No identity gate beyond phone verification.

### SOS / Tracking

- Call 911 is the primary action.
- Ask the LGU for help is secondary.
- The request becomes a case.
- The tracking thread shows `911 referral · LGU support` when relevant.
- Citizen sees status, assigned unit, ETA, and updates.
- The app never claims an offline request reached the LGU; it shows “queued, not sent” until the backend confirms.

---

## 6. Backend as the bridge

The backend has four jobs.

### 6.1 Content

Authoritative data for:

- Facilities and coordinates.
- Facility public information and status.
- Assistance programmes and discovered assistance records.
- Advisories/guides when used as client sections.
- Images and documents.

### 6.2 Composition

Compiles the LGU-authored screens, sections, slots, bindings, visibility, and layout hints into a versioned manifest.

### 6.3 Routing and coordination

- Route requests to a facility entrance.
- Case creation and assignment.
- 911 referral recording.
- LGU support coordination.
- Unit availability and position.
- Status transitions, notifications, and audit.

### 6.4 Assistance discovery

Runs the automated deep-search pipeline, normalizes results, deduplicates them, indexes them, and serves them to the Assistance tab. The LGU reviews and publishes.

---

## 7. Dynamic client composition

### 7.1 Three planes

```text
CONTENT PLANE
facilities, coordinates, services, hours, public info,
assistance, advisories, media
        │
        ▼
COMPOSITION PLANE
screens, sections, slots, order, bindings, visibility, layout
        │
        ▼
RENDERING PLANE
native Flutter components, responsive layout,
motion, accessibility, offline cache
```

- The backend owns content and composition.
- The Flutter app owns rendering.
- The LGU authors through forms, not raw JSON or code.

### 7.2 What the LGU can do without an app release

- Add a facility.
- Plot its coordinates.
- Add a public-information section.
- Add a section to a client screen.
- Remove a section.
- Reorder sections.
- Change a section title, copy, image, or data binding.
- Change visibility.
- Preview at phone sizes.
- Publish or roll back.

### 7.3 What still needs an app release

- A new native component type.
- A new permission or hardware capability.
- A new deep interaction that does not exist in the registry.

### 7.4 Manifest shape

Conceptual example:

```json
{
  "manifest_version": 12,
  "lgu": "cabadbaran",
  "generated_at": "2026-11-29T14:32:00+08:00",
  "screens": [
    {
      "key": "care",
      "title": "Care",
      "sections": [
        {
          "key": "care_map",
          "component": "map_band",
          "slot": "hero",
          "priority": 10,
          "payload": {
            "title": "Care near you",
            "search_hint": "Search hospital, ER or EMS"
          },
          "data": {
            "pins": [
              {
                "id": "cabadbaran-district",
                "name": "Cabadbaran District Hospital",
                "lat": 9.1142,
                "lng": 125.5278,
                "kind": "hospital",
                "verification": "lgu_verified",
                "er_status": "open"
              }
            ]
          }
        },
        {
          "key": "dialysis_near_you",
          "component": "facility_list",
          "slot": "after_primary",
          "priority": 30,
          "payload": {
            "title": "Dialysis units near you",
            "show_distance": true,
            "empty_behavior": "hide"
          },
          "layout": {
            "phone": { "columns": 1, "max_items": 3 },
            "tablet": { "columns": 2, "max_items": 4 }
          },
          "data": {
            "items": [
              {
                "id": "cabadbaran-dialysis",
                "name": "Cabadbaran Dialysis Center",
                "distance_km": 1.1,
                "open_now": true,
                "verified": true
              }
            ]
          }
        }
      ]
    }
  ]
}
```

### 7.5 Component registry

Allowed component types include:

- `map_band`
- `facility_map`
- `facility_card`
- `facility_list`
- `search_bar`
- `advisory_feed`
- `advisory_banner`
- `support_strip`
- `assistance_cards`
- `info_sections`
- `contact_list`
- `text_block`
- `image_banner`
- `quick_actions`
- `stat_row`

Rules:

- The LGU chooses only registered types.
- Payloads are validated against a JSON schema before publish.
- The app skips unknown types and keeps the rest of the screen.
- The app ignores unknown payload fields.
- No HTML, JavaScript, or arbitrary Flutter code is accepted.

### 7.6 Responsive behaviour

The server sends slots and constraints, not pixel positions.

- 360/390 dp: one column, max items, collapsible sections.
- 430/600 dp: two columns where the component allows it.
- Text scale 1.3: cards grow; no fixed text heights.
- Empty data: hide, show empty state, or show a call to action based on configuration.
- The app decides final placement inside the slot; the server decides which sections exist and their priority.

### 7.7 Publication and fallback

- Draft, published, archived.
- Versioned manifest snapshots.
- Publish and rollback are audited.
- The app caches the last good manifest.
- On a bad manifest, use the cached version and show a stale notice.
- On reconnect, refetch the manifest and active screen.

---

## 8. Facilities, coordinates, map, and routing

### 8.1 Facility data flow

```text
LGU officer plots facility
        ↓
latitude / longitude / entrance coordinate saved
        ↓
backend publishes facility + manifest
        ↓
Flutter app fetches published facilities
        ↓
app places markers from coordinates automatically
        ↓
citizen taps a facility card or marker
        ↓
app requests route to entrance
        ↓
backend calls routing provider, caches route
        ↓
app draws polyline, aligns facility card, shows distance + ETA
```

### 8.2 Facility rules

- The LGU supplies the coordinate; the app does not hardcode it.
- The entrance pin is separate from the building pin.
- A new facility appears on the map without an app release.
- A facility edit changes the card and map marker through invalidation or realtime.
- A facility can be unpublished or archived.
- Stale live status becomes “call to confirm,” never a false “open.”
- The app can show the nearest verified alternative when a facility is on divert.

### 8.3 Routing contract

- Request: origin, destination entrance coordinate, travel mode.
- Response: polyline, distance, ETA, steps if available, provider timestamp.
- The backend caches route results.
- The app draws the route and keeps the facility card aligned.
- If routing fails, show a straight-line estimate and “route unavailable.”
- Shortest path must use the road network, not a straight line.
- Design the contract now; no live integration in this phase.

---

## 9. Routing and coordination

Routing and coordination are one backend feature. The LGU City Health Office dashboard does not get a separate coordination tab.

### 9.1 Case model

A case is a request for help, not an incident report.

- Origin: citizen, guest, operator, partner, system.
- Service: medical transport, fire, rescue, police, welfare, other.
- Severity: critical, major, minor, unknown.
- Dispatch owner: `911`, `lgu`, or `partner`.
- Handoff channel and external reference.
- Location, barangay, landmark, description.
- Requester phone and consent.
- Primary assignment and supporting assignments.
- Events, updates, attachments, and medical snapshot if consented.

### 9.2 911-first

- SOS primary action is `tel:911`.
- The secondary action is “Ask the LGU for help.”
- The LGU records a 911 referral when applicable.
- The LGU does not dispatch emergency medical transport.
- The citizen thread shows both `911 referral` and `LGU support`.

### 9.3 Coordination lifecycle

```text
submitted → triaged → dispatching → assigned → en_route
→ on_scene → transporting → handed_over → resolved → closed
```

Exception states: cancelled, failed, escalated.

### 9.4 Routing engine

The backend chooses the responsible office or unit from:

- Service type and severity.
- Barangay and coordinates.
- Office service area.
- Unit availability.
- Current assignment.
- SLA policy.
- Partner eligibility.

A time-boxed offer can be accepted or declined; timeout escalates. A case can have one primary assignment and supporting assignments.

### 9.5 Citizen tracking

- Citizen sees status, assigned unit, ETA, and updates.
- Live unit position is visible for the active case only.
- Full position history is LGU-audit only.
- On reconnect, refetch the active case; do not trust missed events.
- Offline request is queued and clearly marked “not sent” until confirmed.

### 9.6 What the LGU dashboard does not do

- No incident report queue.
- No EOC.
- No progress analytics.
- No 911 call receiving.
- No response-time dashboard.
- The City Health Office has Facilities, Assistance, and Settings only.

If a separate LGU command-center surface is required later, it is a separate privileged login, not a fourth tab in the City Health Office dashboard.

---

## 10. Assistance discovery engine

This is not a static programme list. The backend runs an automated deep-search and retrieval system behind the scenes, then displays retrieved assistance data in the app’s Assistance tab.

### 10.1 Goal

Continuously discover assistance programmes from official and trusted sources, normalize them into one catalogue, and make them searchable and readable in the citizen app.

Examples of assistance categories:

- Medical and hospital bills.
- Medicines.
- Dialysis.
- Cancer treatment.
- Maternity.
- Burial.
- Transportation.
- Financial aid.
- PhilHealth enrolment and contributions.
- DSWD / AICS.
- PCSO.
- Malasakit.
- NGO and foundation programmes.
- Barangay and city programmes.

### 10.2 Sources

The source registry can include:

- LGU and barangay official pages.
- City Health Office pages.
- DSWD, PCSO, PhilHealth, DOH pages.
- Hospital and NGO assistance pages.
- Public PDFs, forms, and programme pages.
- Official APIs or feeds where available.
- Curated LGU submissions.

Each source has:

- Agency and source URL.
- Source type.
- Crawl/search cadence.
- Terms/robots constraints.
- Reliability score.
- Last run, last success, error state.
- Owner.

### 10.3 Pipeline

```text
source registry
      ↓
scheduled discovery / web search / crawl
      ↓
fetch page or PDF
      ↓
extract text, tables, links, dates
      ↓
structured extraction
  agency, programme, category, coverage,
  eligibility, requirements, location, contact,
  application method, deadlines, source
      ↓
normalize into one schema
      ↓
deduplicate / merge
      ↓
confidence + freshness + verification score
      ↓
search index
      ↓
Assistance API
      ↓
app Assistance tab
      ↓
LGU review / verify / publish
```

### 10.4 What is extracted

- Programme name.
- Agency or sponsor.
- Category.
- Summary.
- Who is eligible.
- Coverage or benefit.
- Requirements.
- Documents.
- Geographic coverage.
- Offices or facilities.
- Contact details.
- Application method.
- Deadline or availability window.
- Source URL and source document.
- Last checked date.
- Confidence and verification state.

### 10.5 Trust labels

Every retrieved item carries a trust label:

- `lgu_verified`
- `source_verified`
- `discovered`
- `stale`
- `archived`

The Assistance tab shows all retrieved records, but the default order prioritises verified and fresh entries. Every card states where it came from and when it was last checked. A discovered item never looks like an LGU-verified programme.

### 10.6 Deduplication

- Same agency + programme name + coverage → merge.
- Same programme on multiple pages → one canonical record with multiple source links.
- Conflicting eligibility or requirements → mark “needs review,” show the source.
- LGU can merge, split, pin, verify, archive, or correct.

### 10.7 Search and ranking

The app’s Assistance tab provides:

- Full-text search.
- Category filters.
- Agency filters.
- Location coverage.
- Eligibility filters.
- Requirement filters.
- Verified / discovered filter.
- Freshness filter.
- Sort by relevance, nearest, newest, or verified first.

Ranking signals:

1. LGU verified.
2. Freshness.
3. Eligibility match.
4. Geographic coverage.
5. Source reliability.
6. Keyword relevance.

### 10.8 LGU Assistance tab

Shows:

- Published programmes.
- Discovered items awaiting review.
- Sources and last run status.
- Failed crawls or extraction errors.
- Duplicate clusters.
- Programme detail with provenance.
- Actions: verify, publish, edit, merge, archive, rerun source.

The LGU does not have to manually find every programme; it supervises the discovery engine.

### 10.9 Application / enquiry

For this pass, each programme can provide:

- Instructions.
- Requirements.
- Office or online link.
- Contact.
- “Apply at source” or “Ask the LGU” action.

A full application workflow can be added later. Discovery and display come first.

### 10.10 No fake data

- The engine never invents a programme.
- Every item has a source.
- Every item has a last-checked timestamp.
- A stale item says it is stale.
- A failed source is visible in the LGU Assistance tab.
- The app never shows an unverified item as LGU-verified.

---

## 11. Information freshness

Verify what changes slowly. Let the facility report what changes fast. Derive the rest.

### Slow facts, LGU-owned

- Identity, ownership, type, level.
- Address, coordinates, entrance.
- Contacts, hours, services, accreditation.
- Public information.
- Verification provenance.
- Assigned operator.

### Fast facts, facility-operator-owned

- ER status.
- Accepting admissions.
- Ambulance availability.
- Optional bed count.
- Temporary closure.
- Service disruption.
- Public note.

### Derived

- Open/closed from hours and exceptions.
- “Call to confirm” when live status is stale.
- Distance and ETA from routing.
- Nearest alternative when on divert.
- Facility map marker from coordinates.

### TTL examples

| Field | Fresh | TTL | On stale |
|---|---|---|---|
| ER status | 15 min | 45 min | “Not confirmed for X · Call to confirm” |
| Ambulance | 5 min | 15 min | “Availability not confirmed” |
| Bed count | 30 min | 60 min | Hide count; “Call ER” |
| Service state | 30 days | 90 days | Show last confirmed date |
| Contacts | 90 days | 180 days | “May be outdated” |
| Structural verification | — | 180 days; 90 for high-acuity | “Verification due” in LGU queue |

The app never presents stale data as live.

---

## 12. Backend data model overview

### Identity and tenancy

- `lgus`
- `barangays`
- `offices`
- `staff_memberships`
- `citizen_profiles`
- `medical_profiles`
- `emergency_contacts`
- `saved_facilities`

### Facilities

- `facilities`
- `facility_services`
- `facility_status`
- `facility_status_events`
- `facility_verifications`
- `facility_operators`
- `facility_hours`
- `facility_hour_exceptions`
- `facility_contacts`
- `facility_accreditations`
- `facility_public_info`
- `facility_issues`
- `service_catalog`

### Composition

- `app_screens`
- `app_sections`
- `app_component_registry`
- `section_bindings`
- `app_manifest_versions`

### Assistance discovery

- `assistance_sources`
- `assistance_crawl_runs`
- `assistance_documents`
- `assistance_candidates`
- `assistance_programmes`
- `assistance_requirements`
- `assistance_locations`
- `assistance_source_links`
- `assistance_search_index`
- optional later: `assistance_applications`, `application_documents`, `application_events`

### Coordination

- `cases`
- `case_offers`
- `case_assignments`
- `units`
- `unit_crew`
- `unit_current_position`
- `unit_positions`
- `case_updates`
- `case_events`
- `case_links`
- `case_attachments`
- `case_medical_snapshots`
- `medical_access_grants`
- `sla_policies`

### Operations

- `device_tokens`
- `notifications`
- `notification_outbox`
- `audit_events`
- `data_access_log`
- `content_revisions`

---

## 13. Security and privacy

- Postgres RLS is the authority.
- Multi-LGU from day one.
- Citizens read only published content and their own records.
- Facility operators see only their facility.
- LGU officers are office-scoped.
- Every state transition is a Postgres function with validation, audit, and notification.
- No PII in logs, analytics, or push titles.
- Medical data is consent-based, expiring, and access-logged.
- Break-glass access is time-boxed and audited.
- Deep links validate the case id and re-check RLS.
- Assistance sources are public/trusted; private data is never scraped.

---

## 14. Diagrams

### 14.1 Whole system

```mermaid
flowchart LR
    CHOO["City Health Office officer<br/>LGU web"]
    OP["Facility operator<br/>per hospital"]
    API["Backend / Postgres<br/>content + composition + routing + assistance"]
    APP["Flutter citizen app"]
    ROUTE["Routing provider<br/>road network"]
    SEARCH["Assistance discovery<br/>sources + extraction + index"]
    MANIFEST["Versioned client manifest"]

    CHOO -->|"facilities, coordinates,<br/>assistance, client composition"| API
    OP -->|"ER status, hours,<br/>exceptions"| API
    SEARCH -->|"discovered assistance"| API
    API --> MANIFEST
    MANIFEST -->|"fetch + cache"| APP
    API -->|"facility coordinates"| APP
    APP -->|"route request"| API
    API -->|"route request"| ROUTE
    ROUTE -->|"polyline + ETA"| API
    API -->|"route + ETA"| APP
```

### 14.2 Exact LGU information architecture

```text
LGU web
├── Login
│   ├── City Health Office officer
│   └── Facility operator
├── City Health Office dashboard
│   ├── Facilities
│   ├── Assistance
│   └── Settings
│       └── Client app composition
└── Facility operator
    ├── Status
    ├── Hours & exceptions
    └── Account
```

### 14.3 Dynamic composition

```mermaid
sequenceDiagram
    actor Officer as City Health Officer
    participant Web as LGU web
    participant API as Backend
    participant DB as Postgres
    participant App as Flutter app

    Officer->>Web: Add section, choose component + binding
    Web->>API: Save draft composition
    API->>DB: Store draft sections
    Officer->>Web: Preview at phone sizes
    Officer->>Web: Publish
    API->>DB: Publish manifest version N
    App->>API: GET manifest + content
    API-->>App: Manifest vN
    App->>App: Validate schema
    App->>App: Render known native components
    App->>App: Adapt slots to screen size
    App->>App: Use last good cache on failure
```

### 14.4 Facility coordinates to map route

```mermaid
sequenceDiagram
    actor Officer as City Health Officer
    participant Web as LGU web
    participant API as Backend
    participant App as Flutter app
    participant Route as Routing service

    Officer->>Web: Plot pin + entrance
    Web->>API: Save latitude / longitude
    API-->>App: Published facility coordinates
    App->>App: Place map markers
    actor Citizen
    Citizen->>App: Tap facility card
    App->>API: Request route to entrance
    API->>Route: Request road route
    Route-->>API: Polyline, distance, ETA
    API-->>App: Route response
    App-->>Citizen: Draw route, align card, show ETA
```

### 14.5 Assistance discovery pipeline

```mermaid
flowchart TD
    S["Source registry<br/>LGU, DSWD, PCSO, PhilHealth,<br/>DOH, hospitals, NGOs"] --> D["Scheduled discovery<br/>search + crawl"]
    D --> F["Fetch pages, PDFs, forms"]
    F --> E["Extract text, tables, links"]
    E --> X["Structured extraction<br/>programme, eligibility,<br/>requirements, coverage"]
    X --> N["Normalize"]
    N --> U["Deduplicate + merge"]
    U --> Q["Confidence + freshness<br/>+ verification"]
    Q --> I["Search index"]
    I --> A["Assistance API"]
    A --> APP["Flutter Assistance tab"]
    Q --> L["LGU Assistance review"]
    L -->|"verify / publish / correct"| A
```

### 14.6 Coordination lifecycle

```mermaid
stateDiagram-v2
    [*] --> submitted
    submitted --> triaged
    triaged --> dispatching
    dispatching --> assigned
    assigned --> en_route
    en_route --> on_scene
    on_scene --> transporting
    transporting --> handed_over
    handed_over --> resolved
    resolved --> closed
    dispatching --> failed
    assigned --> failed
    submitted --> cancelled
    triaged --> cancelled
```

### 14.7 Three planes

```text
CONTENT PLANE
facilities, coordinates, services, hours, public info,
assistance, media
        │
        ▼
COMPOSITION PLANE
screens, sections, slots, order, bindings,
visibility, layout hints
        │
        ▼
RENDERING PLANE
native Flutter components, responsive layout,
map, route, motion, accessibility, offline cache
```

---

## 15. Build order

1. Freeze the two LGU logins and the three-tab City Health Office dashboard.
2. Redesign the LGU web around Facilities, Assistance, and Settings only.
3. Put facility operator assignment inside the facility record.
4. Put client-app composition inside Settings.
5. Define the facility coordinate and entrance fields.
6. Define the manifest schema and component registry.
7. Define the assistance discovery schema, source registry, and review states.
8. Define the routing contract and map presentation.
9. Define the coordination contract.
10. Draw the diagrams.
11. Then build the HTML/Tailwind LGU screens and Flutter components.

---

## 16. What not to include

- No Overview tab.
- No Advisories tab.
- No Guides & directory tab.
- No Support requests tab.
- No Facility operators tab.
- No incident report queue.
- No EOC.
- No response-progress analytics.
- No 911 call receiving.
- No LGU-maintained bed-by-bed counts.
- No made-up wait times.
- No clinical triage or diagnosis.
- No unverified assistance shown as LGU-verified.
- No raw HTML or executable UI from the dashboard.
- No fixed pixel positions from the server.

---

## 17. One-line brief

**Build a two-login LGU web where the City Health Office officer manages only Facilities, Assistance, and Settings; facilities own coordinates, public information, verification, and operator assignment; Settings composes a versioned client manifest; the backend runs routing, coordination, and automated assistance discovery; and the Flutter app renders the published data natively and responsively. 911 remains the emergency dispatch owner.**
