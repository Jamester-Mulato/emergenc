# EmergenC

EmergenC is a verified healthcare facility information, navigation, and
assistance-discovery platform for citizens, maintained by the LGU and supported
by facility-reported operational updates.

There are exactly two product ends:

- **LGU — verifier/publisher (web).** The City Health Office verifies and
  publishes facility records, contacts, services, accreditation, assistance
  programmes, and the composition of the citizen app. Facility operators are a
  restricted account type inside this end, one per facility.
- **Citizen — navigator (Flutter).** A phone-first app for discovering
  facilities by name and service, viewing verified information, navigating to a
  facility entrance by road, calling verified contacts, and browsing assistance
  programmes.

The backend is shared infrastructure, not a third product end. It stores,
validates, versions, and distributes information and serves routes.

EmergenC does not receive incident reports, create cases, dispatch responders,
track units, or replace 911. **Call 911** in the app is a plain call shortcut.

## Product structure

**LGU web — exactly three City Health Office tabs**

1. **Facilities** — the facility directory and record editor: identity,
   location, building and entrance coordinates, contacts, hours, services,
   verification, publication, sources, DeepSearch, and discovery review.
2. **Assistance** — programme discovery artifacts, source provenance, review,
   verification, publication, maintenance, and withdrawal.
3. **Settings** — officer profile, display name, profile image, password and
   account security, notifications, dashboard appearance, sessions, sign out.

**Citizen app — four primary tabs**

1. **Care** — facility search, service-level discovery, verified cards, and
   assistance entry.
2. **Map** — facility markers, building and entrance pins, and road routes to
   the entrance.
3. **Assistance** — LGU-published assistance programmes with sources.
4. **You** — profile, preferences, privacy, account, and **Saved** items.

Facility detail, verified contacts, Call 911, and assistance detail are
supporting surfaces, not additional primary tabs.

## Stack

- **Citizen app:** Flutter (Android first), Mapbox for maps and road routing.
- **LGU web:** Flutter web in the same codebase (`lib/emergenc/lgu/`), with a
  local demo engine and a hosted Supabase adapter. The static files in `design/`
  remain prototypes.
- **Backend:** Supabase/Postgres with Auth, Row Level Security, Storage, and
  Edge Functions. It owns content, verification and publication, freshness,
  assistance discovery, and the routing provider contract.

## Structure

- `lib/` — the Flutter citizen app.
- `design/` — static HTML/CSS/JS prototypes for the LGU console and citizen app.
  See [`design/README.md`](design/README.md).
- `docs/` — product, design, and architecture documents. Start with
  [`docs/LEAN_CANVAS.md`](docs/LEAN_CANVAS.md) and
  [`docs/TAHANAN_DESIGN_MAP.md`](docs/TAHANAN_DESIGN_MAP.md).
- `supabase/` — Postgres schema, policies, seed data, and tests.
- `test/` — Flutter tests.
- `assets/` — fonts and brand marks.

## Run

```sh
flutter pub get
flutter run
flutter build apk --release
```

## Backend

The Postgres/Supabase backend lives in [`supabase/`](supabase/README.md). It runs
locally without Docker:

```powershell
powershell -File tools/pg/local.ps1 -Action init
powershell -File tools/pg/run-tests.ps1
```

## SOS 911

SOS is a call-plus-guidance surface, not a report, dispatch, or tracking system.
It opens the phone dialer for 911 and bundles offline guidance for ten emergency
categories plus CPR. Every page covers recognition, actions, what not to do,
what to tell responders, a visual cue, sources, and a 911 shortcut. Written
guidance is clinically approved and versioned; release builds include only
approved items. Approved instructional videos can be played online or downloaded
to app documents with a SHA-256 integrity check. No video is shown until its
source, accuracy, and offline licence are approved.

## Screen designs

Open `design/index.html` for the overview, `design/citizen.html` for the phone,
`design/lgu.html` for the three-tab LGU console, and
`design/facility-operator.html` for the per-facility operator desk. All assets
are local; no build step is needed for the citizen and operator prototypes.
