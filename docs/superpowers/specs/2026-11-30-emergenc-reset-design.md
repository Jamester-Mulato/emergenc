# EmergenC reset — design

**Date:** 2026-11-30
**Status:** awaiting approval
**Binding requirement:** *EmergenC — Complete Implementation Specification* (Parts 1–9, Steps 1–45), supplied 2026-11-30.
**Supersedes:** the 2026-11-29 product-reset direction wherever it conflicts.

## 1. Intent

Rebuild the LGU verification/publishing system and the shared backend from a clean
slate, then connect the existing Flutter citizen app to it. The product has exactly
two ends:

1. **LGU web dashboard** — discovery, verification, publication, and maintenance of
   facilities and assistance programmes.
2. **Flutter citizen app** — discovery and navigation to published facilities,
   published assistance information, saved items, emergency calling, and offline
   emergency guidance.

The backend is shared infrastructure, not a third product end.

### Why

The current implementation carries a 27-migration history, a demo-only LGU console,
sample data with invented contact numbers, an SOS surface that is call-plus-nearest-ER
rather than guidance, and a Saved primary tab. The new specification replaces those
parts. Starting clean is cheaper and safer than layering another reset migration on a
history that no longer describes the product.

## 2. Goals

- One PostgreSQL/Supabase database shared by both ends.
- Exact LGU navigation: **Facilities**, **Assistance**, **Settings** — nothing else.
- Separate verification and publication states, with an audit trail.
- Source provenance and duplicate detection for every discovered record.
- Citizens see only verified + published + non-expired, non-withdrawn records.
- Flutter offline cache for facilities and assistance, with an honest last-sync date.
- SOS 911 keeps a visible call action and adds offline emergency guidance plus an
  approved-video registry/player.
- Role-based access: LGU administrator, facility operator, citizen/anon.

## 3. Non-goals / anti-goals

- No incident reporting, case management, dispatch, responder tracking, or patient
  tracking.
- No assistance application processing.
- No separate citizen app, no second database, no extra LGU sections.
- No invented coordinates, contacts, amounts, deadlines, eligibility, or verification
  metadata. Unknown stays unknown.
- No scraping or illegal download of YouTube media. No embedded YouTube player treated
  as an offline asset.
- No AI-generated medical instruction published directly to citizens.
- No automatic publication by DeepSearch.

## 4. Constraints found in the project

- Flutter app already exists; reuse its theme, widget kit, facility/map screens, and
  saved implementation.
- LGU console is currently Flutter web under `lib/emergenc/lgu/web`; the rebuild keeps
  Flutter web so there is one codebase, one theme, one build.
- Local backend is **PostgreSQL 18 on port 55432** with SQL tests. Docker is not
  installed; no hosted Supabase project, URL, or keys exist in the repo. Supabase Auth,
  PostgREST, Storage, Realtime, and Edge Functions therefore cannot run locally.
- No DeepSearch provider credentials and no approved emergency video files exist.

## 5. Approaches considered

### LGU console

- **A. Flutter web in the existing app (chosen).** Reuses theme, widgets, models,
  routing, and the existing web build. Cost: Flutter web payload and a less conventional
  admin console.
- **B. Static HTML/CSS/JS console.** Prototypes already exist in `design/`. Cost: a
  second frontend stack, duplicate models, and a second auth/data layer to maintain.
- **C. Separate Next.js/React app.** Best conventional admin tooling. Cost: a third
  stack and a full rebuild of the design system. Rejected as unnecessary.

### Runtime backend

- **A. Supabase adapter + SQL/RLS tests locally (chosen).** Production path uses real
  Supabase Auth/PostgREST/Storage. Local verification uses PostgreSQL 18 and SQL policy
  tests. The dashboard labels a local demo session clearly.
- **B. Local Node API.** Would make local end-to-end possible without Docker, but adds a
  non-Supabase server whose behavior can drift from production. Rejected.
- **C. Hosted Supabase only.** No credentials exist, so nothing could be verified now.
  Rejected until credentials are supplied.

### DeepSearch

- **A. Provider contract + fixture provider + Edge Function source (chosen).** The full
  discovery/review pipeline is testable end-to-end offline. A hosted
  `deepsearch` Edge Function implements live search/extraction when configured.
- **B. Hardcode discoveries.** Fast but dishonest and not a discovery system. Rejected.
- **C. Live provider only.** Nothing can be demonstrated or tested here without a key.
  Rejected.

### Emergency video

- **A. Registry + downloader + offline player, empty until approved media is supplied
  (chosen).** No fake or scraped videos. All written guidance ships offline.
- **B. Bundle unverified public videos.** Violates Step 34 and licensing. Rejected.
- **C. Source links only.** Fails Step 30/31. Rejected.

## 6. Architecture

```
Flutter (one codebase)
├─ Citizen app (Android-first; web preview)
│  ├─ Care, Map, Assistance, You
│  ├─ Profile → Saved
│  ├─ SOS 911 → call + 10 guidance categories + CPR + video player
│  └─ Offline cache (facilities, assistance, guidance, media)
└─ LGU web (Flutter web)
   ├─ Facilities (list, form, detail, Facility DeepSearch, Assistance DeepSearch)
   ├─ Assistance (list, filters, review overlay, maintenance)
   └─ Settings (officer account + dashboard personalisation only)

Shared PostgreSQL / Supabase
├─ public tables (facilities, assistance, sources, profiles, history, searches, media)
├─ public views (published-only projections)
├─ RLS policies + security-definer RPCs
└─ Edge Function `deepsearch` (hosted live discovery; fixture provider locally)
```

### Runtime modes

| Mode | Trigger | Behaviour |
|---|---|---|
| Hosted | `SUPABASE_URL` + `SUPABASE_ANON_KEY` defined | Real Auth, REST, RLS, Storage, Edge Function. |
| Local demo | Missing defines | In-memory repositories and a **labelled demo session**; UI never claims persistence or live verification. |
| Offline | Citizen has cache and no network | Cached published records + bundled guidance; last-sync date shown. |

## 7. Data model

All tables live in `public`; helper functions live in `private`. IDs are UUIDs unless
stated. Timestamps are `timestamptz`. RLS is enabled and forced on every table.

### `profiles`

`user_id` (PK, FK `auth.users`), `full_name`, `email`, `account_role`
(`lgu_admin` | `facility_operator`), `assigned_facility_id` (nullable FK, required for
operators), `account_status` (`active` | `suspended` | `disabled`), `created_at`,
`updated_at`, `avatar_url`, `notification_preferences jsonb`.

Only provisioned LGU accounts have rows in `profiles`. There are **no citizen accounts**
in this product: the citizen app is anonymous and stores profile/saved data on the
device. An `lgu_admin` creates operator accounts and assigns exactly one facility.
Self-registration and self-elevation are not provided. A hosted deployment may add an
invite-only trigger that reads the role from `app_metadata`; it must never default an
unknown signup to `lgu_admin` or to an unassigned operator.

### `facilities`

`facility_id` (PK), `official_name` (required), `common_name`, `facility_type`,
`ownership`, `address`, `latitude`, `longitude`, `entrance_latitude`,
`entrance_longitude`, `entrance_access_note`, `hours_summary`, `main_contact_number`,
`facility_description`, `facility_image`, `available_services jsonb`,
`emergency_availability`, `verification_status`, `verified_by`, `verified_at`,
`last_updated_at`, `publication_status`, plus `created_by`, `created_at`, `updated_by`,
`published_by`, `published_at`, `withdrawn_at`, `rejection_reason`, `duplicate_of`,
`last_source_retrieved_at`, `next_review_at`.

Constraints:

- Coordinates are either both null or both valid (`-90..90`, `-180..180`).
- Entrance coordinates are either both null or both valid.
- Phone format is validated loosely (`^[0-9+() .-]{7,24}$`) and never generated.
- `available_services` is an array of `{name, availability, note}` where availability is
  `available | limited | unavailable | unknown`.
- `verification_status ∈ {discovered, pending_verification, verified, needs_review,
  rejected}`.
- `publication_status ∈ {unpublished, published, expired, withdrawn}`.
- Verified requires `verified_by` and `verified_at`; published requires `verified`.
- Building and entrance coordinates stay separate; navigation prefers entrance when
  present.

### `assistance`

`assistance_id` (PK), `program_name` (required), `issuing_agency`,
`assistance_category`, `description`, `eligible_beneficiaries`,
`eligibility_conditions`, `required_documents jsonb`, `application_procedure`,
`benefit_coverage`, `benefit_amount` (nullable text — only when officially published),
`geographic_coverage`, `application_deadline` (nullable date), `official_contact`,
`retrieval_date`, `publication_date`, `verification_status`, `verified_by`, `verified_at`,
`last_updated_at`, `publication_status`, plus audit columns and `next_review_at`.

No column is defaulted to a plausible value. Null means unknown.

### `sources`

`source_id` (PK), `related_record_id`, `record_type` (`facility` | `assistance`),
`source_title`, `source_url`, `issuing_organization`, `source_type`, `publication_date`,
`retrieval_date`, `source_reliability_notes`, `created_by`, `created_at`.

Many sources per record. Original URLs are retained verbatim.

### `verification_history`

`history_id`, `record_id`, `record_type`, `action` (`created`, `modified`, `submitted`,
`approved`, `rejected`, `needs_review`, `published`, `withdrawn`, `expired`,
`reverified`), `previous_values jsonb`, `updated_values jsonb`, `responsible_user`,
`remarks`, `created_at`. Append-only; no updates or deletes.

### `deepsearch_searches`

`search_id`, `search_type` (`facility` | `assistance`), `search_query`,
`search_location`, `search_date`, `search_status` (`running` | `completed` | `partial` |
`failed`), `number_of_results`, `search_errors jsonb`, `provider`, `created_by`.

### `media_resources`

`media_id`, `title`, `emergency_category`, `description`, `media_type`,
`original_source`, `licensing_permission`, `file_location`, `duration`, `language`,
`review_status` (`pending` | `approved` | `rejected` | `withdrawn`), `reviewer`,
`reviewed_at`, `content_version`, `last_checked_at`, plus `source_url`, `sha256`,
`offline_allowed`, `created_at`.

### Public views

- `public_facilities` — safe columns only, where verified + published and not expired or
  withdrawn.
- `public_assistance` — same rule, and `application_deadline` not in the past (expired
  records are marked by a scheduled/triggered transition rather than silently hidden
  mutations).
- `public_media_resources` — `review_status = approved` and `offline_allowed` metadata
  only.

Citizens and anon have no direct access to base tables.

## 8. Verification and publication lifecycle

Two independent dimensions:

**Verification:** `discovered → pending_verification → verified`, with side states
`needs_review` and `rejected`.

**Publication:** `unpublished → published → expired | withdrawn`.

Rules enforced in SQL (RPC + trigger), not only in the UI:

- DeepSearch inserts `discovered` + `unpublished` only.
- An `lgu_admin` may move `discovered → pending_verification`, `pending_verification →
  verified | needs_review | rejected`, and `needs_review → pending_verification |
  verified | rejected`.
- Only `lgu_admin` may publish. Publication requires `verified`.
- **Published snapshots.** A published record stores `published_snapshot jsonb`,
  `published_version`, `published_by`, `published_at`. Public views read the snapshot
  while `publication_status = published`. Editing public-facing (material) fields moves
  the working row to `pending_verification` but leaves the snapshot and public listing
  untouched; citizens keep the last approved version. Re-verification followed by
  re-publication replaces the snapshot atomically.
- **Material fields** are all public-facing columns: identity, type/ownership, address,
  coordinates, entrance data, hours, contact, description, services, emergency
  availability, image, and — for assistance — agency, category, description, eligible
  beneficiaries, eligibility, documents, procedure, benefit, amount, coverage, deadline,
  contact, and dates. Non-material changes are sources-only additions, internal remarks,
  and `last_source_retrieved_at`; they do not demote a record but are still audited.
- `expired` and `withdrawn` records may return to `published` only after re-verification
  and a fresh publication action. The graph therefore has return edges; nothing is
  deleted.
- Withdrawing preserves the record and hides it from public views.
- Deadline expiry sets `publication_status = expired` with a system history entry and
  preserves history.
- Facility operators cannot change verification or publication; they can only submit
  operational updates for their assigned facility through a restricted RPC, which sets
  the record to `pending_verification` and leaves any published snapshot intact.

## 9. Row Level Security

- `anon` / `authenticated` citizen: `SELECT` on `public_facilities`,
  `public_assistance`, `public_media_resources` only.
- `lgu_admin` (active): full `SELECT/INSERT/UPDATE` on facilities, assistance, sources,
  searches, media; append-only insert/select on history. Delete is disallowed; use
  withdrawn/archived state.
- `facility_operator` (active): `SELECT` only their assigned facility row and its
  published-safe data; execute `operator_submit_status(...)` RPC for operational fields.
  No access to other facilities, assistance, sources, history, searches, or media
  management.
- Private administrative columns are excluded from public views and from operator reads.
- Every policy calls a `security definer` helper in `private` with an explicit
  `search_path`.

SQL tests cover each role, each state, and each public view. Tests run inside
transactions with `SET LOCAL role` / JWT claim stubs.

## 10. LGU dashboard

### Facilities

- List with search, type filter, ownership filter, verification filter, publication
  filter.
- Actions: view details, add, edit, publish/withdraw, DeepSearch facility, DeepSearch
  assistance.
- Add/edit form with the 17 required fields plus sources; per-field editing; validation
  for coordinates, phone, required fields, and duplicates; save without recreation.
- Detail panel shows all fields, sources, missing fields, conflicts, retrieval date,
  verification/publication history.
- DeepSearch results open a review surface: edit fields, compare with existing records,
  choose merge/update/ignore, save as pending, approve/reject, publish only after
  approval.

### Assistance

- List with search, category filter, verification filter, publication filter.
- Review overlay shows all Step 11 fields; every source/document link is clickable.
- Decisions: Approve (+ publish), Needs Review, Reject (reason required).
- Maintenance: edit, update requirements/documents/procedure/deadlines, withdraw,
  re-verify, expired detection.
- DeepSearch artifacts arrive here unpublished; the Facilities screen initiates the
  search.

### Settings

Only officer profile, display name, profile image, password management, account
security, notification preferences, dashboard appearance, session management, sign out.
No facility or assistance management.

## 11. DeepSearch contract

```ts
type DiscoveryRequest = {
  type: 'facility' | 'assistance';
  query: string;
  location: string;          // "Cabadbaran City, Agusan del Norte"
};

type DiscoveredRecord = {
  kind: 'facility' | 'assistance';
  fields: Record<string, unknown>;   // unknown fields omitted, never guessed
  sources: Array<{
    title: string; url: string; organization: string;
    sourceType: string; publicationDate?: string; retrievalDate: string;
    reliabilityNotes?: string;
  }>;
  missingFields: string[];
  conflicts: Array<{ field: string; values: string[]; sourceUrls: string[] }>;
  duplicateCandidateIds: string[];
  retrievalDate: string;
};
```

- `FixtureDiscoveryProvider` reads deterministic JSON fixtures and returns the same
  shape for local testing.
- `EdgeDiscoveryProvider` POSTs to `/functions/v1/deepsearch` with the officer JWT.
- The Edge Function performs search + page retrieval + structured extraction, ranks
  official government sources first, records every URL, and never writes to the
  database itself. The app writes discovered records through the normal API so audit and
  RLS apply.
- Without a configured provider the UI says **“No discovery provider configured”** and
  offers the fixture provider only in local demo mode.
- Provider configuration is environment-driven: `DEEPSEARCH_SEARCH_PROVIDER`
  (`tavily` | `brave` | `none`), `DEEPSEARCH_SEARCH_API_KEY`,
  `DEEPSEARCH_EXTRACT_PROVIDER` (`openai` | `none`), `DEEPSEARCH_EXTRACT_API_KEY`,
  `DEEPSEARCH_MODEL`. The default hosted implementation pairs Tavily search with OpenAI
  structured extraction. Missing configuration returns a clear 503, never a fabricated
  result. Partial extraction returns `search_status = partial` plus the failing fields in
  `search_errors`.

## 12. Flutter citizen app

### Navigation

Primary tabs: **Care, Map, Assistance, You**. Saved moves into **You → Saved** and keeps
the existing saved implementation and storage. No other primary tabs. The existing alerts
screen and manifest-driven app composition are removed in this reset; the new backend
does not replace them.

### Data and offline

- `CitizenRepository` fetches only published views.
- Cache facilities, assistance, and last-sync timestamp in `SharedPreferences`.
- Launch order: cached data immediately → background refresh → replace on success →
  keep cache on failure.
- UI always shows “Last synced …”; offline state is explicit.
- Demo mode is labelled as demo; it is never presented as LGU-verified live data.
- Facility detail keeps the existing design and adds entrance note, directions to the
  entrance, hours, contact shortcut, services, and last verified date.

### SOS 911

- Always-visible **Call 911** action.
- Ten categories: difficulty breathing, unconscious/unresponsive, not breathing normally,
  severe bleeding, choking, seizures, chest pain, stroke signs, severe burns, suspected
  poisoning.
- Each page has: recognize, what to do (numbered), what not to do, what to tell
  responders, visual/diagram or approved video, call shortcut.
- Dedicated CPR page: scene safety, responsiveness, breathing check, call 911/AED,
  adult/child/infant guidance, trained vs untrained, continue until help.
- All written guidance is bundled and available offline. Each item carries its source
  and review date. Content is derived from Philippine Red Cross / DOH / recognized
  resuscitation guidance, not generated at runtime.
- Video registry with title/category/organization/source/language/duration/review
  date/offline availability. Downloader stores to app documents, verifies SHA-256,
  reports storage state, plays offline, and never depends on YouTube streaming.
- Until approved files are supplied, the video section shows “No approved offline video
  published” with an explanation; no placeholder video is shipped.

### Medical safeguards

A `MedicalContentReview` record accompanies each guidance item (source, reviewer,
review date, version). The UI shows the review date and a training disclaimer. A build
test fails if any of the ten categories or the CPR page lacks the required sections,
source, or review date.

## 13. Security and audit

- Role checks in SQL, not just UI.
- History written by triggers for every insert/update/delete and by review RPCs with
  remarks.
- Sessions: Supabase JWT in memory + secure-ish storage appropriate to target; sign-out
  clears it. Local demo session is memory-only.
- Password management delegates to Supabase Auth when configured; local demo has no
  password store.
- No service-role key in the Flutter app or web build.

## 14. Testing

### Backend

- Migration apply from empty database.
- Constraint tests (coordinate pairs, phone, state transitions).
- RLS tests for anon, administrator, operator, and suspended/disabled accounts. There
  are no citizen accounts to test.
- Public-view visibility for all eight states.
- Source multiplicity, history append-only, duplicate detection.
- Expiry transition hides expired assistance.
- Seed is minimal and contains no invented contact data.

### Flutter

- Unit: state machine mapping, cache merge/fallback, dedupe comparison, media integrity
  verification, emergency content completeness.
- Widget: LGU has exactly three sections; citizen nav has Assistance and no Saved tab;
  Saved reachable from profile; SOS lists ten categories; CPR page; review overlay shows
  sources and decisions.
- `flutter analyze`, `flutter test`, `flutter build web`.

### Not verifiable here

Hosted Supabase Auth/PostgREST/Storage, live DeepSearch extraction, and approved offline
video playback cannot be verified without credentials/assets. They are implemented
behind adapters and reported as unverified, never claimed as working.

## 15. Clean-up plan (first implementation step)

- Stop local Postgres if needed; drop and recreate `emergenc_test`.
- Delete `supabase/migrations/*`, `supabase/seed.sql`, `supabase/tests/*`.
- Delete `lib/emergenc/lgu/web/**` and the old LGU login/state glue that only serves it.
- Remove LGU model/sample data that encodes invented contacts or the old composition.
- Keep `lib/emergenc/citizen/**`, theme, widgets, assets, `design/`, and docs.
- Rebuild in the phase order below.

## 16. Phase order and approval gates

| Stage | Content | Gate |
|---|---|---|
| 1 | Part 1 — clean + schema, sources, accounts, history, DeepSearch history, media, RLS, SQL tests | Report; wait for approval |
| 2 | Part 2 — LGU dashboard: Facilities, Assistance, Settings, both DeepSearch flows, review overlay | Report; wait |
| 3 | Part 3 — lifecycle enforcement, source reliability, duplicates, freshness | Report; wait |
| 4 | Part 4 — Flutter data connection, sync, offline cache | Report; wait |
| 5 | Part 5 — navigation: Saved → Assistance; Saved into Profile | Report; wait |
| 6 | Part 6 — SOS guidance, CPR, video registry/offline player | Report; wait |
| 7 | Part 7 — profile preservation and public clarity | Report; wait |
| 8 | Part 8 — role permissions, audit, safe updates | Report; wait |
| 9 | Part 9 — full test matrix and fixes | Final report |

Each stage is implemented, tested, and reported before the next begins.

## 17. Decisions left to the builder

- Exact visual treatment inside the existing EmergenC theme.
- SQL function names and file split within the ordered migrations.
- Widget decomposition and test naming.
- Fixture content for local DeepSearch demonstrations, clearly labelled as fixtures.
- Whether to add a small local CLI/script for applying migrations and running tests
  (reusing `tools/pg`).

---

## 18. Settled values, validations, and workflows

These close the gaps identified in the design review. They are my calls unless marked as
your decision in §24.

### 18.1 Facility value sets

- `facility_type`: `hospital`, `district_hospital`, `provincial_hospital`,
  `city_health_office`, `rural_health_unit`, `birthing_home`, `diagnostic_laboratory`,
  `pharmacy`, `dialysis_center`, `other`. Stored as text with a check constraint; display
  labels are title-cased.
- `ownership`: `national_government`, `provincial_government`, `city_government`,
  `municipal_government`, `private`, `non_profit`, `unknown`.
- `emergency_availability`: free text limited to 500 characters. Recommended values:
  `24/7 emergency room`, `limited emergency hours`, `no emergency room`, `on-call only`,
  `unknown`. No value is inferred.
- `available_services`: JSON array of
  `{ "name": string, "availability": "available"|"limited"|"unavailable"|"unknown",
  "note": string|null }`.
- `facility_image`: public storage URL or bundled asset path; nullable.
- `main_contact_number`: nullable. If present, must match
  `^[0-9+() .-]{7,24}$`. Never seeded from a guess.
- Required for any saved record: `official_name`, `facility_type`, `ownership`, `address`.
  Latitude/longitude are optional as a pair; entrance coordinates are optional as a pair.
  A record may be saved as `pending_verification` with missing fields; it may not be
  published with missing `official_name`, `facility_type`, `ownership`, `address`,
  building coordinates, or at least one source.

### 18.2 Assistance value sets

- `assistance_category`: `medical_assistance`, `financial_assistance`,
  `hospitalization`, `medicines`, `laboratory`, `diagnostic`, `philhealth`, `dswd`,
  `doh`, `provincial_government`, `local_government`, `other`.
- `required_documents`: JSON array of strings (document names) or
  `{ "document": string, "note": string|null }`.
- `benefit_amount`: nullable text. Only values published by the issuing agency; no
  estimates, ranges invented by EmergenC, or conversions.
- `application_deadline`: nullable date. Null means “not published”, not “no deadline”.
- `retrieval_date` and `publication_date`: nullable dates; retrieval date is required for
  a discovered artifact.
- Required for publish: `program_name`, `issuing_agency`, `assistance_category`,
  `description`, `eligible_beneficiaries`, `application_procedure`,
  `geographic_coverage`, `official_contact`, at least one source, and a non-past deadline
  if a deadline is present.

### 18.3 Assistance review overlay fields (Step 11)

Program name; issuing agency; assistance category; description; eligible beneficiaries;
eligibility conditions; required documents; application procedure; benefit coverage;
benefit amount (or “Not published”); geographic coverage; application deadline (or “Not
published”); official contact; source title; source organization; original source
website; direct document links; retrieval date; publication date; missing or uncertain
information. Each source URL and document URL opens externally. The overlay never claims
an AI summary is proof.

### 18.4 Duplicate detection and merge

- Normalize names by lower-casing, trimming, removing punctuation, and collapsing
  `hospital`, `center`, `centre`, `inc.`, and `city of`.
- Candidate when **any** of: trigram similarity of normalized official/common name
  ≥ 0.55; same normalized address and facility type; building coordinates within 150 m.
  For assistance: normalized program name similarity ≥ 0.60, or same issuing agency +
  normalized program name similarity ≥ 0.40.
- Duplicate warnings are non-blocking while drafting. Publishing is blocked when another
  published record has the same normalized official name and address (facilities) or the
  same normalized program name and issuing agency (assistance).
- **Merge** keeps the chosen surviving record; copies only non-empty fields into empty
  target fields; copies every source; marks the other record
  `duplicate_of = surviving_id`, `publication_status = withdrawn`,
  `verification_status = rejected`, with remarks “merged”; writes history for both. No
  hard delete, so provenance survives.
- “Update existing” uses the existing record id and preserves its history; it does not
  create a second row.

### 18.5 Freshness

- Facility review interval: 180 days. Assistance review interval: 90 days.
- `next_review_at` is set on verification and re-verification.
- A record is flagged “possibly outdated” when `next_review_at` is in the past or when
  the newest source retrieval is older than the interval. Flagging does not change
  verification by itself.
- Assistance with a past `application_deadline` is automatically set to `expired` by a
  scheduled/triggered transition with a system history entry, and disappears from public
  listings. Re-verification and a new deadline are required to publish again.
- `last_source_retrieved_at` is derived from the maximum source `retrieval_date`.

### 18.6 Roles and the operator surface

- `lgu_admin`: full Facilities and Assistance management, review, publication, source and
  media administration, Settings.
- `facility_operator`: sees only a restricted **Facilities** view for the assigned
  facility. The sidebar shows “My facility”; Assistance and Settings are unavailable.
  This is not a fourth primary section — the three section definitions are unchanged for
  the administrator.
- Operator-editable fields through `operator_submit_facility_update(...)`:
  `hours_summary`, `main_contact_number`, `emergency_availability`, `available_services`,
  `entrance_access_note`, `facility_description`. The RPC writes the change and sets
  `verification_status = pending_verification`; the published snapshot is untouched.
  Operators cannot edit identity, ownership, coordinates, sources, verification, or
  publication.
- No citizen accounts. Citizens are anonymous readers of public views. Device-local
  profile and saved items remain.

### 18.7 Media administration and storage

- No fourth LGU section. Approved media is administered through the SQL/seed/CLI path
  under `tools/media/` (list, review, approve, withdraw), with every action recorded in
  `verification_history` (`record_type = 'media'`). This keeps Settings limited to
  account/personalisation as required.
- Storage buckets: `facility-images` (public read, `lgu_admin` write, 5 MiB, JPEG/PNG/WebP)
  and `media` (public read, `lgu_admin` write, 200 MiB, MP4/WebM). `avatars` is per-LGU-user
  (owner write, public read, 2 MiB, JPEG/PNG/WebP). Policies are included in migrations.
- Local demo mode does not upload; it uses bundled paths or data URLs and labels them as
  demo assets.

### 18.8 Demo data and saved items

- No seeded facility or programme contains an invented contact number, coordinate,
  amount, or deadline. Seed data contains LGU test accounts and, at most, records whose
  public facts are cited; unknown fields stay null.
- Citizen demo fixtures show “Contact not published” where no source exists. The app
  labels demo mode; it never presents fixtures as LGU-verified live records.
- Saved IDs are retained. On load, an ID that no longer maps to a published record stays
  in the saved list as “No longer published” with a remove action. Nothing is silently
  deleted.

### 18.9 Medical content review (your decision: draft, then your approval)

- I draft the ten category pages and the CPR page from cited Philippine Red Cross, DOH,
  and recognized resuscitation guidance. Every item stores:
  `sourceTitle`, `sourceUrl`, `reviewer`, `reviewDate`, `version`, `reviewStatus`.
- Draft items are `reviewStatus = pending`. A release build excludes pending items from
  the citizen SOS surface; `flutter test` fails if any published item lacks a source,
  review date, or the required A–F sections.
- I will present the drafted text and sources to you. Only after your explicit approval
  do items become `reviewStatus = approved` and ship. No runtime AI generates medical
  content.
- Videos remain unpublished until you supply files with distribution permission. The
  player, integrity check, download state, and metadata UI are built and tested with a
  local test fixture that is excluded from release.

### 18.10 Alerts and manifest (your decision: remove)

- Delete the alerts screen, alert models, `AppManifest`, manifest store, and the
  manifest-driven section loading. Remove `public_app_manifest` and related composition
  tables from the fresh backend. No replacement tables.
- Citizen navigation is exactly Care / Map / Assistance / You.

### 18.11 Authentication adapter

- Hosted: Supabase Auth email/password via GoTrue REST. The LGU console obtains a JWT;
  role and assigned facility are read from `profiles` under RLS. Token refresh and sign
  out are implemented.
- Local demo: an in-memory session with fixed demo accounts, always labelled
  “Local demo — no server”. It never writes to Postgres and cannot publish anything that
  a citizen build would read.
- Facility operators are provisioned by an administrator; there is no operator
  self-registration.

## 19. Acceptance criteria by stage

- **Stage 1:** fresh database builds from empty; every Part 1 table/view/RLS test passes;
  anon sees nothing unpublished; operator scoping works; history is append-only.
- **Stage 2:** dashboard has exactly three sections; both DeepSearch buttons exist in
  Facilities; discoveries land unpublished in Assistance; review overlay shows all Step
  11 fields and clickable sources; approve/needs-review/reject/publish work against the
  repository; Settings contains no records management.
- **Stage 3:** state machine and material-edit snapshot behavior enforced in SQL; duplicate
  warnings and publish block work; merge preserves sources/history; expired assistance
  disappears; freshness flags display.
- **Stage 4:** Flutter reads only published views, caches facilities and assistance, shows
  last sync, survives failed refresh, and labels demo/offline states.
- **Stage 5:** primary tabs are Care / Map / Assistance / You; Saved is reachable inside
  You and still works; no Saved tab.
- **Stage 6:** SOS has 911 plus ten categories and CPR; every page has A–F; all text is
  offline; approved videos play offline with integrity/status; no unapproved video ships.
- **Stage 7:** profile and saved surfaces preserved; public cards show contacts, sources,
  last verified date, and clear “not published” values without guaranteeing admission or
  eligibility.
- **Stage 8:** role matrix and audit matrix pass SQL and widget tests; safe updates keep
  prior versions and snapshots.
- **Stage 9:** the Part 9 matrix is executed; failures fixed; unverifiable hosted items
  reported honestly.

## 20. Approved decisions

| Decision | Choice |
|---|---|
| Clean scope | DB + backend + LGU web; keep citizen code, theme, assets, design, docs |
| LGU console stack | Flutter web in the existing app |
| Backend runtime | Supabase adapter in production; PostgreSQL + RLS tests locally; labelled demo session |
| DeepSearch | Provider contract + fixture provider + hosted Edge Function source |
| Emergency videos | Registry/downloader/player; written guidance bundled; no fake media |
| Published edits | Keep last approved snapshot public while edits await re-verification |
| SOS/CPR content | I draft from cited sources; you approve before release |
| Alerts/manifest | Remove both |

