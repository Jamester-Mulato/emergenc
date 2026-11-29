# Dynamic App Composition — Backend-Driven Client Design

**Status:** Proposed
**Date:** 2026-11-29
**Scope:** How the LGU dashboard authors the citizen app, how the backend publishes
it, and how the Flutter app renders it natively and responsively. No integration
code in this phase.
**Related:** `2026-11-29-emergenc-backend-domain-design.md`,
`2026-11-29-client-architecture-design.md`

---

## 1. The correction

The earlier design treated the citizen app as a fixed set of screens and the LGU
web as an operations console. That is wrong.

The correct shape:

- **LGU dashboard = authoring surface.** It adds facilities, plots coordinates,
  edits details, adds public-information sections, writes advisories, manages
  assistance, and composes what the citizen app shows.
- **Backend = bridge and source of truth.** It stores the content, compiles the
  app composition, resolves data bindings, and publishes a versioned manifest.
- **Citizen app = native renderer.** It fetches the manifest and renders each
  section with a registered native widget. It does not hardcode which sections
  exist.

The LGU is not reporting incidents. It is **publishing verified information and
coordinating LGU support after 911**.

---

## 2. The model: three planes

```
┌──────────────────────────────┐
│ 1. CONTENT PLANE             │
│ facilities, coordinates,     │
│ services, hours, sections,   │
│ advisories, guides, aid      │
└──────────────┬───────────────┘
               │ authored by LGU
┌──────────────▼───────────────┐
│ 2. COMPOSITION PLANE         │
│ screens, sections, slots,    │
│ order, visibility, bindings  │
└──────────────┬───────────────┘
               │ compiled + published
┌──────────────▼───────────────┐
│ 3. RENDERING PLANE           │
│ native Flutter widgets,      │
│ responsive layout, motion,   │
│ offline, accessibility       │
└──────────────────────────────┘
```

The backend owns planes 1 and 2. The app owns plane 3.

**Why this split:** the server can compose new sections without an app release,
while the app keeps native performance, accessibility, gestures, and the design
system. The server never sends executable UI code.

---

## 3. System context

```mermaid
flowchart LR
  A[LGU dashboard\nNext.js] -->|write content + composition| B[Backend\nPostgres · RPC · Storage]
  B -->|versioned manifest + realtime| C[Citizen app\nFlutter]
  C -->|case, location, consent| B
  B -->|route request| D[Mapbox Directions]
  D -->|polyline + ETA| B
  B -->|manifest, facilities, status| C
```

ASCII:

```
LGU dashboard ──write──▶ Backend ──manifest──▶ Flutter app
      ▲                    │  ▲                   │
      │                    │  └──── cases ────────┘
      └──── admin API ─────┘
                           └── Mapbox route service
```

---

## 4. What the LGU can control

### 4.1 Facilities

- Add a facility, plot the pin on a map, set the entrance pin.
- Edit identity, ownership, type, level, operator.
- Add services, hours, contacts, accreditation.
- Add **public-information sections**: visiting hours, parking, accessibility,
  dialysis, payment notes, referral rules, anything the public needs.
- Set ER/ambulance live status with freshness.
- Authorize facility operators.
- Publish, unpublish, archive, review, rollback.

The citizen app never needs a new build for a new facility or a new section on a
facility page.

### 4.2 Client composition

The dashboard has a **Client app** workspace:

- Pick a screen: Care, Map, Saved, You, Facility, Tracking.
- See its slots and sections.
- Add a section from the component registry.
- Choose a data binding: nearest hospitals, open pharmacies, current advisories,
  assistance programmes, support strip, text block, image banner.
- Set visibility: LGU, account tier, platform, app version, time window.
- Set layout hints: phone/tablet columns, max items, collapsible, empty behavior.
- Preview at 360, 390, 430, and tablet widths.
- Save draft, publish, roll back.

---

## 5. Composition schema

```mermaid
erDiagram
  LGU ||--o{ APP_SCREEN : owns
  APP_SCREEN ||--o{ APP_SECTION : contains
  APP_COMPONENT_REGISTRY ||--o{ APP_SECTION : typed_by
  LGU ||--o{ APP_MANIFEST_VERSION : publishes
  APP_SECTION ||--o{ SECTION_BINDING : resolves
  FACILITY ||--o{ FACILITY_PUBLIC_INFO : has

  APP_SCREEN {
    bigint id
    bigint lgu_id
    text key
    text title
    text status
    int version
  }
  APP_SECTION {
    bigint id
    bigint screen_id
    text key
    text component_type
    text slot
    int priority
    jsonb payload
    jsonb layout
    jsonb visibility
    text status
  }
  APP_COMPONENT_REGISTRY {
    text component_type
    text label
    jsonb payload_schema
    text[] platforms
    text status
  }
  APP_MANIFEST_VERSION {
    bigint id
    bigint lgu_id
    int version
    jsonb manifest
    text status
    timestamptz published_at
  }
  SECTION_BINDING {
    bigint section_id
    text source
    jsonb filter
    text sort
    int limit
  }
  FACILITY {
    bigint id
    bigint lgu_id
    double latitude
    double longitude
    text status
  }
  FACILITY_PUBLIC_INFO {
    bigint id
    bigint facility_id
    text section
    text label
    text body
    int position
  }
```

### Tables

| Table | Purpose |
|---|---|
| `app_screens` | One row per LGU screen: `care`, `map`, `saved`, `you`, `facility`, `tracking`. |
| `app_sections` | A section on a screen: component type, slot, priority, payload, layout, visibility. |
| `app_component_registry` | The allowed component types and their payload schemas. The LGU cannot invent a type. |
| `section_bindings` | The query a section uses: source, filter, sort, limit. |
| `app_manifest_versions` | Immutable published manifest snapshots for rollback and audit. |
| `facility_public_info` | The facility-page sections the LGU adds. |

### Section fields

- `component_type`: `facility_list`, `facility_card`, `facility_map`, `map_band`,
  `search_bar`, `advisory_feed`, `advisory_banner`, `support_strip`,
  `assistance_cards`, `info_sections`, `contact_list`, `text_block`,
  `image_banner`, `quick_actions`, `stat_row`.
- `slot`: `top`, `hero`, `over_map`, `primary`, `after_primary`, `secondary`,
  `bottom`, `footer`.
- `priority`: ordering inside a slot.
- `payload`: component-specific copy and options.
- `layout`: `phone`/`tablet` columns, max items, collapsible, dense, empty behavior.
- `visibility`: `account`, `platform`, `lgu_ids`, `min_app_version`, `time_window`.
- `status`: `draft`, `published`, `archived`.

---

## 6. The published manifest

The backend compiles screens + sections + bindings into a resolved manifest. The
LGU does not hand-write JSON; the dashboard writes the rows, and the compiler
validates and resolves them.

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
                "er_label": "Not applicable",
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

**Why resolved data:** the app does not need to know which query produced a
section. The LGU can change the filter, sort, limit, or empty behavior without an
app release. The client validates the item shape against the component schema.
Paginated lists return a `next_cursor` and the section can fetch more from a
typed endpoint.

---

## 7. Client render pipeline

```mermaid
flowchart TD
  A[Fetch manifest\nETag + version] --> B[Validate\ncomponent registry + schema]
  B --> C{Valid?}
  C -- no --> D[Use last good manifest\nshow stale note]
  C -- yes --> E[Screen layout\nmap slots to slivers]
  E --> F[Section renderer\ncomponent registry]
  F --> G[Native widgets\ncards, map, lists]
  G --> H[Responsive layout\nphone / tablet / text scale]
  H --> I[Realtime invalidation\nrefetch on change]
```

ASCII:

```
manifest ─▶ validate ─▶ screen slots ─▶ component registry ─▶ native widgets
                  │                                              │
                  └─ last good cache ◀──────── errors ◀──────────┘
```

### Component registry

The Flutter app has one widget builder per component type:

| Component | Renders |
|---|---|
| `map_band` | Map with facility pins, search, location |
| `facility_map` | Full map with pins and selected card |
| `facility_card` | One facility with verification, ER freshness, actions |
| `facility_list` | Ordered facility cards, optional distance/open filters |
| `search_bar` | Search field + filter button |
| `advisory_feed` | Advisories with severity and source |
| `advisory_banner` | One featured advisory |
| `support_strip` | Active LGU support request / tracking entry |
| `assistance_cards` | Programme cards |
| `info_sections` | Label/body sections from a facility |
| `contact_list` | Verified numbers |
| `text_block` | LGU-authored copy |
| `image_banner` | LGU-uploaded image + caption |
| `quick_actions` | 2–4 actions |
| `stat_row` | Compact stats |

Unknown type: skip the section, log it, keep the rest of the screen. Never crash.

### Responsive layout

The server sends **slots and constraints**, not pixels:

```json
{
  "slot": "after_primary",
  "priority": 30,
  "layout": {
    "phone": { "columns": 1, "max_items": 3 },
    "tablet": { "columns": 2, "max_items": 4 },
    "collapsible": true,
    "dense": false
  }
}
```

The client maps that to:

- 360/390 dp: one column, max 3 cards, section collapses if more.
- 430/600 dp: two columns where the component allows it.
- Text scale 1.3: cards grow; no fixed heights around text.
- Empty data: hide, show a slot-level empty state, or show a call to action,
  depending on `empty_behavior`.

The server cannot guarantee a pixel position; the app cannot decide which
sections exist. That is the contract.

---

## 8. Facility publish flow

```mermaid
sequenceDiagram
  participant L as LGU dashboard
  participant B as Backend
  participant A as Citizen app
  L->>B: create facility + coordinates (draft)
  L->>B: add services, hours, sections, verification
  L->>B: publish facility
  B->>B: validate + content revision + manifest version
  B-->>A: realtime facility/manifest change
  A->>B: fetch facility + manifest (ETag)
  B-->>A: resolved facilities, pins, sections
  A->>A: plot pin, render card, draw route
```

ASCII:

```
plot pin ─▶ draft ─▶ details/sections ─▶ verify ─▶ publish
                                                     │
                             app fetches manifest ◀──┘
                                     │
                         map pin + card + route
```

### Routing

- The app requests a route from the backend: `POST /v1/routes` with origin +
  destination.
- The backend calls Mapbox Directions, caches the polyline, distance, ETA, and
  steps, and returns them.
- The app draws the polyline, aligns the facility card, and shows ETA.
- If the route service is unavailable, the app shows a straight-line estimate and
  “route unavailable,” never a fake path.

---

## 9. Realtime and freshness

- `app_manifest_versions` publish event: app refetches the manifest.
- `facilities`, `facility_status`, `facility_public_info`: a facility edit or
  status change invalidates the facility and any section bound to it.
- `advisories`: invalidates advisory sections.
- `assistance_programmes`: invalidates assistance sections.
- On reconnect: refetch the manifest and the active screen; do not trust missed
  events.
- Cache: last good manifest in SQLCipher; ETag/version on every fetch; a stale
  banner if the app cannot refresh.
- Rollback: publishing a previous `app_manifest_versions` row restores the
  previous composition.

---

## 10. Security and validation

- The dashboard writes rows, not code. It can only choose a registered
  `component_type`.
- Every section payload is validated against the component's JSON schema before
  publish.
- Visibility is resolved by the backend for the requesting user and platform;
  RLS is still the final authority.
- The Flutter app ignores unknown component types and unknown payload fields.
- Images and files go through the storage buckets with size/MIME checks.
- A manifest cannot inject HTML, JavaScript, or arbitrary Flutter code.
- Every publish is a content revision with an actor and a diff; rollback is
  audited.

---

## 11. What the LGU dashboard must have

New navigation under **Client app**:

1. **Screens** — Care, Map, Saved, You, Facility, Tracking.
2. **Section list** — grouped by slot, drag to reorder, priority.
3. **Add section** — component picker, payload form, data binding, visibility.
4. **Preview** — phone 360/390/430 and tablet; uses the same manifest shape.
5. **Publish** — draft/publish/rollback, version history, audit.
6. **Facilities** — the existing facility editor, with a map picker and
   public-information sections.

The dashboard is the only place a new client section is created. The app never
needs a release for a new facility, a new facility section, or a new home screen
section.

---

## 12. What the Flutter app must have

- `ManifestRepository` — fetch, ETag, cache, validate.
- `ManifestScreen` — server-driven screen shell.
- `SectionRendererRegistry` — component type → native widget.
- `DataBindingResolver` — typed items, pagination, empty behavior.
- `LayoutEngine` — slots, priority, phone/tablet columns, text scale.
- `FacilityMapController` — pins from manifest items, selected card sync.
- `RouteRepository` — backend route preview.
- `FallbackRenderer` — last good manifest, unknown component skip, stale banner.
- `CompositionAnalytics` — which sections render, unknown types, empty states.

---

## 13. Non-goals

- Arbitrary HTML/JS in the app.
- LGU-authored Flutter code.
- A page builder with free-form absolute positioning.
- Replacing the design system with server styles.
- Live integration in this phase.

---

## 14. Acceptance criteria

- The LGU can add a facility with coordinates and it appears on the app map
  without an app release.
- The LGU can add a public-information section to a facility and it appears on the
  facility page.
- The LGU can add a new section to Care, choose a component and data binding,
  preview it at 360/390, and publish it.
- The app renders the section in the correct slot, adapts to phone width, hides on
  empty data if configured, and survives an unknown component type.
- A manifest publish is versioned, audited, and reversible.
- A stale manifest never hides the fact that it is stale.
