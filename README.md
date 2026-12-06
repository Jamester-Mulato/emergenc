<div align="center">

# EmergenC

**Verified healthcare facilities, road directions, and civic assistance — in one calm app.**

A Flutter citizen app and a Flutter web LGU console backed by Supabase. The
City Health Office verifies and publishes facility records; citizens discover
care, navigate to the entrance, and find assistance programmes. 911 remains the
emergency channel.

[![Flutter](https://img.shields.io/badge/Flutter-3.29+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%2B%20Auth-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![CI](https://github.com/Jamester-Mulato/emergenc/actions/workflows/ci.yml/badge.svg)](https://github.com/Jamester-Mulato/emergenc/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-2F6F4E.svg)](LICENSE)

</div>

| Citizen assistance | Facility record | LGU facilities |
| --- | --- | --- |
| ![Citizen assistance](design/stitch_emergenc_citizen_portal/assistance_civic_health_programmes/screen.png) | ![Facility record](design/stitch_emergenc_citizen_portal/facility_record_pasig_city_general_hospital/screen.png) | ![LGU facilities](design/stitch_emergenc_citizen_portal/facilities_verification_publishing_directory/screen.png) |

## Why it exists

Emergency and civic-health information is scattered across posts, spreadsheets,
and word of mouth. EmergenC gives one verified directory with a clear owner for
every fact: the LGU verifies and publishes, facilities report their own status,
and citizens see when a record was last confirmed.

The product has exactly two ends:

- **Citizen navigator** — discover facilities by name and service, read verified
  information, navigate to the entrance, call verified contacts, browse
  assistance, and keep an offline pack.
- **LGU verifier/publisher** — verify facilities, manage assistance programmes,
  review duplicate candidates, run DeepSearch ingestion, and control the
  citizen app composition.

The backend is shared infrastructure, not a third product.

## Core features

- **Verified facility directory.** Services, hours, contacts, entrance
  coordinates, verification state, and freshness.
- **Map and directions.** Mapbox markers, building/entrance pins, and road
  routes. An offline pack keeps the map usable when the network is not.
- **Civic assistance.** Programme directory, eligibility, requirements, and
  office contacts.
- **Saved and offline.** Facilities, programmes, and contacts stay available
  with a visible last-sync state.
- **SOS guidance.** CPR and first-aid protocols with clinical approval metadata.
  It is guidance only; 911 is the emergency channel.
- **LGU console.** Facilities workspace, record review, DeepSearch ingestion,
  duplicate merge, programme registry, and governance settings.
- **Freshness.** Every published record carries a verification date and a
  publication rule; stale information is marked instead of silently trusted.

## Architecture

```text
Flutter citizen app (Android / iOS / web)
Flutter LGU console (web)
        │ Supabase client + RLS
        ▼
Supabase
  Postgres + Auth + Storage + RLS views
  Edge Function: deepsearch
        │
        ▼
Mapbox (style, tiles, directions)
```

One Flutter codebase boots into the citizen app on mobile and the LGU console
on web. The database enforces tenancy and publication with RLS; the client only
sees what the policy allows.

## Quick start

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<LEGACY_ANON_KEY> \
  --dart-define=MAPBOX_TOKEN=pk.your-public-token
```

- Web build → LGU console.
- Mobile build → citizen app.
- No secrets live in the repository; pass Supabase and Mapbox values at build
  time.

Full hosted setup, migrations, the first LGU administrator, and the DeepSearch
Edge Function: [`docs/SETUP.md`](docs/SETUP.md).

### Database

```bash
supabase start
supabase db reset
supabase test db
```

Migrations live in [`supabase/migrations/`](supabase/migrations/), seed data in
[`supabase/seed.sql`](supabase/seed.sql), and SQL tests in
[`supabase/tests/`](supabase/tests/).

## Testing

```bash
flutter analyze
flutter test
```

The test suite covers the design tokens, shared components, emergency content
and approval metadata, citizen navigation, the saved pack, and LGU flows.

## Project structure

```text
lib/
  emergenc/
    citizen/        Care, Map, Assistance, Saved, SOS, facilities
    lgu/            Facilities, DeepSearch, duplicates, programmes, settings
    data/           repositories and Supabase clients
    models/         domain models
    state/          app state
    theme/          tokens and theme
    widgets/        shared UI
  main.dart
assets/             brand, fonts, Lottie
design/             HTML prototypes, screen references, pitch deck
docs/               setup, glossary, ADRs, product notes, pitch
supabase/           migrations, seed, tests, Edge Functions
test/               Flutter tests
```

## Documentation

- [Setup](docs/SETUP.md)
- [Glossary](docs/GLOSSARY.md)
- [Architecture decisions](docs/adr/)
- [Design references](design/README.md)
- [Pitch deck](docs/pitch/)

## Safety

CPR and first-aid copy follows standard guidance and is labelled "Guidance
only. Call 911 in an emergency." The 911 action is a plain call shortcut; it
does not dispatch or track responders.

## License

MIT — see [LICENSE](LICENSE).
