# EmergenC Citizen App — Scope & Feature Contract

**Purpose:** Define exactly what the citizen app receives from the LGU web
console, how each tab is scoped, and which features belong on each screen.
This is an information and behaviour brief for design (Google Stitch) and
implementation — not a visual style guide.

**Source of truth:** the LGU web console. The citizen app is a read-only
published view. It never creates, edits, approves, merges, or publishes a
record.

---

## 1. Publication contract

The app receives a record only when all of these are true:

- `publication = published`
- `verification = verified`
- not past `application_deadline` (programmes)
- not `withdrawn` / `expired` / `archived`

The app must never receive:

- drafts, `pending_verification`, `needs_review`, `rejected`
- DeepSearch candidates
- duplicate-review candidates
- operator identity, operator phone, operator notes
- internal conflicts, review comments, audit history
- unpublished edits or “last approved snapshot” internals

If a published record is later withdrawn or expires, it is removed from
search, map, saved lists, and offline packs on the next sync. A withdrawn
facility is not shown as “closed”; it is simply no longer published.

### Status vocabulary visible to citizens

| State | Citizen label | Behaviour |
|---|---|---|
| `verification = verified` | `LGU verified` | Can be shown |
| `trust = source_verified` | `Source verified` | Can be shown with source |
| `freshness = fresh` | `Fresh` / date | Normal |
| `freshness = due_soon` | `Review due soon` | Show, soften claims |
| `freshness = overdue` | `Possibly outdated` | Show “Call ahead” |
| `er_status` live < 1 hour | `Open`, `Limited`, `Divert`, `Closed` | Operational |
| `er_status` older than 1 hour | `Call ahead` | Never present as live |
| `publication = expired/withdrawn` | — | Remove |

---

## 2. Data contract

### 2.1 Facility (published)

**Identity**

- `id`, `name`, `common_name`, `type`, `ownership`
- `description`, `address`, `barangay`, `landmark`
- `latitude`, `longitude`
- `entrance_latitude`, `entrance_longitude`, `entrance_note`
- `hours_summary`

**Verification**

- `publication = published`
- `verification = verified`
- `verified_at`, `next_review_at`
- `freshness`
- `provenance` (short source label only)

**Operational**

- `er_status`, `er_updated_at`
- `admission`, `ambulance`
- `operational_note` (only the citizen-safe note)
- `operational_updated_at`

**Services**

- `name`, `availability` (`available`, `limited`, `unavailable`, `unknown`),
  `note`, `last_verified_at`

**Contacts**

- `purpose`, `number`, `hours`, `verified_at`

**Accreditations**

- `kind`, `value`, `source` (citizen-safe)

**Sources**

- `source title`, `source url`, `retrieved_at`

### 2.2 Assistance programme (published)

- `id`, `name`, `agency`, `category`
- `description`, `benefit`, `eligibility`, `requirements[]`
- `coverage`, `application_at`, `contact`
- `application_deadline` or `null`
- `source_url`, `sources[]`
- `verified_at`, `publication = published`, `verification = verified`
- `freshness`

### 2.3 Guidance / emergency content

- `title`, `summary`, `category`
- `review_status` (`reviewed`), `version`, `reviewed_at`
- age groups and steps where applicable
- `sources[]`
- `media` only when approved for offline use
- `is_offline_ready`

### 2.4 Alerts / activity

Only citizen-safe events:

- `published`, `verified`, `withdrawn`, `expired`, `deadline_changed`
- `record name`, `short detail`, `timestamp`
- Never review comments, operator names, or internal notes.

---

## 3. Tabs

### 3.1 Care tab

**Job:** the fastest path from “I need care” to a verified facility.

**Content blocks, in order**

1. City and screen title.
2. Search field: name, service, barangay, address.
3. Filter rail: All, Emergency, Open 24/7, Verified; full filter sheet for
   facility type, ownership, service, distance, and sort.
4. Nearest published emergency facility:
   - name, distance, drive time, ER status, freshness
   - Directions and Details actions
   - only when a published ER record exists
5. Verified facility list:
   - name, type, distance, open/hours, ER availability, verification
   - address only on detail
   - saved indicator
6. Assistance entry:
   - one featured published programme
   - “All programmes” link
7. Freshness/sample-data label.

**Actions**

- search, clear search, filter, sort, open facility, open directions,
  open programme, open assistance tab, open saved, refresh, save/unsave.

**States**

- loading skeletons; empty search; no published records; offline cache;
  stale cache; error with retry; sample data labelled.

**Does not**

- show unpublished/needs-review records
- show “nearest” if distance is unknown
- promise admission, treatment, or availability

---

### 3.2 Map tab

**Job:** spatial orientation across published care.

**Content**

- Map with published facility pins, ER pins and facility-type icons.
- Selected-pin card: name, type, distance, drive, ER status, verification,
  Directions action.
- Search this area, filters, recenter, layers.
- “Illustrative map” label where needed.
- Offline state with last sync time.

**Actions**

- select pin, open facility, open directions, filter, recenter, toggle
  layers, request location only on explicit tap.

**Rules**

- No live tracking, no continuous location, no location sharing.
- No pins for unpublished, withdrawn, or conflicting records.
- If coordinates are missing, the record stays off the map and appears in
  the Care list only.

---

### 3.3 Assistance tab

**Job:** find a published programme and understand the official conditions.

**Content**

- Title, description, search.
- Category chips: All, Medical bills, Financial aid, Dialysis, Local
  assistance.
- Programme list: name, agency, category, deadline or “No deadline
  published”, verification.
- Disclaimer: publication is not approval.
- Programme detail:
  - benefit, who can apply, requirements, coverage
  - application contact, deadline
  - official source and last verified
  - “Open official source”; no in-app application.

**States**

- loading, empty, offline, stale, deadline expired (remove from list).

**Does not**

- collect applications, documents, or eligibility answers
- imply approval or amounts
- show unpublished programmes

---

### 3.4 You tab

**Job:** device-local identity, saved care, alerts, offline readiness,
preferences, privacy.

**Content**

- Identity: name, city, “saved on this device”, no account.
- Saved counts: facilities, programmes, alerts, last sync.
- Saved items entry (facilities and programmes).
- Alerts entry.
- Offline & privacy: offline pack status, last sync, storage, clear data.
- Appearance: system / light / dark.
- Help & about: version, sources, emergency disclaimer.
- Emergency contacts (optional): personal ICE contacts, device-only.
- Privacy note: no account, no location sharing without asking.

**Actions**

- edit identity, add/edit/remove ICE contact, open saved, open alerts,
  save/update offline pack, clear cache, change appearance, open help.

**Does not**

- create an account
- upload personal contacts or medical data
- show case files, reports, or incident history

---

## 4. Secondary screens

### 4.1 Facility detail

- Verification and publication pills.
- Name, type, ownership, address, distance, drive.
- Quick actions: Directions, Call, Save.
- Emergency and hours: ER status, freshness, last verified.
- Services with availability.
- Contacts with purpose and hours.
- Entrance note and landmark.
- Sources and retrieved date.
- Disclaimer: publication does not guarantee admission, treatment, or
  service availability; call ahead.
- SOS shortcut.

### 4.2 Directions

- Route to the recorded entrance, not the centroid.
- Distance, drive time, mode.
- Step list: road, turn, parking, entrance.
- “Illustrative route” disclaimer.
- Start route.
- SOS shortcut.

### 4.3 Programme detail

- Agency, category, benefit, eligibility, requirements, coverage.
- Deadline or “No deadline published”.
- Application contact and official source.
- Last verified.
- Non-approval disclaimer.
- Open official source.
- No application form.

### 4.4 Saved

- Tabs: Facilities, Programmes, Contacts.
- Saved facility card: name, type, distance, verification.
- Saved programme card: name, agency, deadline, verification.
- Empty states.
- Offline availability and last sync.
- Remove saved action.

### 4.5 Alerts

- Only verified updates from the City Health Office.
- Timeline: published, re-verified, withdrawn, expired, deadline changed.
- Record name and timestamp.
- No internal review notes.
- Empty state: “No verified updates yet.”

### 4.6 SOS

- Call 911 first; app does not receive, dispatch, or track.
- Nearest published ER with distance and directions.
- Guided first aid grid: difficulty breathing, unresponsive, not breathing,
  severe bleeding, choking, seizure, chest pain, stroke, burns, poisoning,
  CPR.
- Offline-ready label.
- Approved video only when published; otherwise written guidance.
- No report form, no dispatch, no case creation.

### 4.7 CPR / first aid

- Reviewed status, version, review date.
- Adult, child, infant age blocks.
- A–F sections: recognize, what to do, what not to do, what to tell
  responders, demonstration, call shortcut.
- Call 911 action.
- Sources and training disclaimer.

---

## 5. Feature matrix — LGU action to citizen effect

| LGU web action | Citizen app effect |
|---|---|
| Publish facility | Appears in Care, Map, search, saved if saved |
| Approve / verify facility | Badge changes to LGU verified; freshness updates |
| Withdraw / expire facility | Removed from Care, Map, search, saved, offline pack |
| Edit facility hours/ER | Detail and card status update after sync |
| Update ER/admission/ambulance | Live for 1 hour, then “Call ahead” |
| Merge duplicates | One canonical record remains; old URL/ID redirects or disappears |
| Publish programme | Appears in Assistance and search |
| Withdraw programme | Removed from Assistance and saved |
| Publish alert | Appears in You → Alerts |
| Approve guidance/media | Appears in SOS/CPR; offline flag if approved |
| Change deadline | Programme card/detail updates or expires |
| Re-verify record | Freshness and last verified update |

---

## 6. Cross-cutting requirements

- **Offline:** cache published records, guidance, and sources; show last sync;
  never invent freshness.
- **Accessibility:** 44px touch targets, semantic labels, keyboard/focus,
  reduced motion, text contrast.
- **Privacy:** no account, no location sharing without explicit action, no
  personal data upload, saved items device-local.
- **Honesty:** unknown fields stay unknown; “not published” is not “closed”;
  publication is not approval; illustrative maps/routes are labelled.
- **No scope creep:** no reporting, dispatch, tracking, case management,
  applications, payments, or medical records.
- **Sample data:** any demo/fixture data is labelled `Sample data`.

---

## 7. Per-tab Stitch brief (copy-ready)

### Care

> A citizen care finder for Cabadbaran City. It receives only LGU-published,
> verified facilities. Show search, emergency/open/verified filters, a
> nearest published emergency facility with distance and freshness, a list
> of verified facilities, and one assistance entry. Include loading, empty,
> offline, stale, and error states. No unpublished records, no admission
> promises, no reporting.

### Map

> A map of published facilities and emergency rooms. Selecting a pin opens
> a compact card with name, type, distance, ER status, verification, and
> directions. Include search this area, filters, recenter, layers, offline
> state, and an illustrative-map label. No live tracking or location sharing.

### Assistance

> A directory of published assistance programmes from DOH, DSWD, PCSO,
> PhilHealth, and the city. Show agency, category, deadline or “No deadline
> published”, verification, and official source. Detail shows benefit,
> eligibility, requirements, coverage, and contact. No applications and no
> approval promises.

### You

> A device-local profile: name, city, saved facilities/programmes, alerts,
> offline pack, appearance, help, privacy, and optional ICE contacts. No
> account, no uploads, no location sharing without asking. Saved items live
> on this device.

### Facility detail

> A verified facility record: name, type, ownership, address, distance,
> verification, ER/hours, services, contacts, entrance note, sources, and a
> call-ahead disclaimer. Actions: directions, call, save, SOS.

### Directions

> A route to the recorded entrance with distance, drive time, steps, parking,
> and entrance note. Label the route illustrative. Actions: start route, SOS.

### Saved

> Facilities and programmes saved on this device, with offline availability
> and last sync. Include empty states and remove actions.

### Alerts

> A timeline of verified City Health Office updates: published, re-verified,
> withdrawn, expired, deadline changed. No internal notes.

### SOS

> Call 911 first. Show the nearest published ER, guided first-aid tiles,
> offline-ready labels, and approved media only. No dispatch, no tracking,
> no report form.

### CPR / first aid

> Reviewed guidance with version and date, adult/child/infant blocks, A–F
> sections, call 911, sources, and a training disclaimer.
