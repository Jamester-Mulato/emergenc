# EmergenC (citizen app)

Flutter mobile app for reporting community emergencies to the right LGU
office. This is the reporting app built in the first remodel attempt, moved
into its own project.

## Structure

- `lib/main.dart` – app entry point.
- `lib/emergenc/` – the reporting app (citizen shell, report flow, tracking,
  alerts, directory, profile) plus the sample LGU operator views that are shown
  on wide screens.
- `lib/emergenc/data/ec_sample.dart` – sample data only. No live backend.
- `assets/fonts/` – Plus Jakarta Sans, Nunito Sans, Poppins.
- `assets/brand/` – EmergenC brand marks and app icon sources.

## Notes

- Package name: `emergenc`. Android application ID: `ph.emergenc`.
- On phones the app opens the citizen shell. Layouts `>= 1080px` wide (web or
  desktop) show the LGU operator surface.
- 911 calling stays the primary action; LGU reporting is an additional channel.
- Statuses and acknowledgements are demo placeholders such as
  `[set by LGU]`.
- The visual system is mapped from Tahanan: Plus Jakarta Sans headings, Inter
  body/controls, mint paper canvas, floating pill nav, 24px cards, soft
  shadow only (no hard card borders), and content that scrolls under the
  status bar. See [`docs/TAHANAN_DESIGN_MAP.md`](docs/TAHANAN_DESIGN_MAP.md).

## Run

```sh
flutter pub get
flutter run
flutter build apk --release
```

## Backend

The Postgres/Supabase backend lives in [`supabase/`](supabase/README.md).
Phases 0–2 (tenancy, identity, facility verification, information, freshness,
notifications, cases, dispatch, units, live positions, medical access) run locally
without Docker:

```powershell
powershell -File tools/pg/local.ps1 -Action init
powershell -File tools/pg/run-tests.ps1
```

## Screen designs

The HTML design prototypes are in [`design/`](design/README.md). Open
`design/index.html` for the overview, `design/citizen.html` for the phone, and
`design/lgu.html` for the desktop workspace. All assets are local; no build step.
