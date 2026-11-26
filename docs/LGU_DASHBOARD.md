# LGU dashboard / web app

The LGU dashboard is a website, separate from the citizen phone app. On
Android the app always boots into the citizen shell. The LGU surface is served
by the web build only.

## Open it now

The release web build is served locally:

- Command Center: `http://localhost:8080/?surface=lgu&screen=eoc&role=eoc`
- Reports: `http://localhost:8080/?surface=lgu&screen=inbox&role=bfp`
- LAN (same Wi-Fi): `http://192.168.1.70:8080/?surface=lgu&screen=eoc&role=eoc`

Open it in any browser. The website is responsive from 390 px up; the
installed mobile app never shows it.

## Rebuild and serve

```powershell
flutter build web --release
py -m http.server 8080 --bind 0.0.0.0 --directory build/web
```

## Seven destinations, one job each

The sidebar is curated. Every entry owns a distinct piece of LGU work; nothing
is repeated for the sake of filling a screen.

| Destination | Purpose | Code |
|---|---|---:|
| Command Center | Live city overview: active reports, map, queue, escalation | `lib/emergenc/lgu/web/command/` (5,229) |
| Reports | Office queue, filters and the selected report file | `lib/emergenc/lgu/web/inbox/` (13,160) |
| Crisis Mode | Shelters, advisories, deployment and the activation checklist | `lib/emergenc/lgu/web/sections/lgu_web_disaster.dart` |
| Offices & Routing | Desk directory, duty roster, routing matrix and policy rules | `lib/emergenc/lgu/web/sections/lgu_web_desks.dart` |
| Analytics | Reporting trends, response health and office load | `lib/emergenc/lgu/web/analytics/` (11,455) |
| After-Action | Post-incident review, lessons and follow-up actions | `lib/emergenc/lgu/web/sections/lgu_web_after_action.dart` |
| Settings | Workspace identity, notifications, retention, access and connectors | `lib/emergenc/lgu/web/sections/lgu_web_settings.dart` |

The shared website language lives in `lib/emergenc/lgu/web/lgu_web_kit.dart`
and `lib/emergenc/lgu/web/sections/section_kit.dart`.

Removed from the navigation because they duplicated an existing destination:

- Report Detail → the Reports screen's selected-report panel owns it.
- Operator Intake → the Reports "New report" flow owns it.
- Routing Matrix → merged into Offices & Routing.
- Access & Privacy, Integrations & Data → tabs inside Settings.
- Abuse Log → a filter inside Reports.
- Barangay Lite → the barangay role lands in Reports.

## Navigation

- The LGU website opens on the **Command Center**.
- Groups: Operations (Command Center, Reports, Crisis Mode), Command (Offices &
  Routing), Insights (Analytics, After-Action), Workspace (Settings).
- On phones, the menu button opens the same grouped drawer.
- The final sidebar item returns to the citizen app preview.

## Direct links

- `?surface=lgu` forces the LGU surface.
- `?screen=eoc` opens the Command Center.
- `?screen=inbox` opens Reports.
- `?screen=disaster` opens Crisis Mode.
- `?screen=offices` opens Offices & Routing.
- `?screen=analytics` opens Analytics.
- `?screen=afteraction` opens After-Action.
- `?screen=settings` opens Settings.
- Legacy links such as `?screen=detail`, `?screen=routing`, `?screen=access`
  resolve into the screen that now owns that work.
- `?role=eoc`, `?role=admin`, `?role=cswdo`, `?role=barangay` set the sample role.

## Where the code lives

- `lib/emergenc/lgu/web/lgu_web_shell.dart` - website shell: sidebar, topbar, grouped navigation, mobile drawer
- `lib/emergenc/lgu/web/lgu_web_kit.dart` - shared LGU web design system
- `lib/emergenc/lgu/web/command/` - Command Center
- `lib/emergenc/lgu/web/inbox/` - Reports
- `lib/emergenc/lgu/web/analytics/` - Analytics
- `lib/emergenc/lgu/web/sections/` - Crisis Mode, Offices & Routing, After-Action, Settings, shared section kit
- `lib/emergenc/lgu/lgu_login.dart` - LGU sign-in
- `lib/emergenc/emergenc_app.dart` - picks the citizen app on mobile, the LGU website on web

## Two separate surfaces

The LGU side is a **website only**. The installed Android/iOS app is the
citizen app; it has no LGU entry point and never renders the admin shell, even
on a wide tablet. The web build serves the LGU website at the URLs above;
`?surface=citizen` shows the citizen app preview inside the browser.

## Release APK

The Android APK is the citizen app only: Home, Reports, Alerts, Profile and the
secondary citizen flows. The LGU workspace is not bundled into it.
