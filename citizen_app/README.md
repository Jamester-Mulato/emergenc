# EmergenC Citizen — separate Flutter app

A fresh Flutter application for the citizen side of EmergenC, built from the
Civic Calm 2.0 design in [`../design/redesign`](../design/redesign). It is a
separate app; the root EmergenC Flutter project is not modified.

## Identity

| Field | Value |
|---|---|
| App name | EmergenC |
| Android application ID | `ph.emergenc.app` |
| Android namespace | `ph.emergenc.app` |
| iOS bundle ID | `ph.emergenc.app` |
| Dart package | `emergenc_citizen` |
| Directory | `citizen_app/` |

## Screens

- Care: search, filters, nearest-ER card, verified facilities, assistance entry
- Facility detail: services, contact, entrance, sources, non-guarantee note
- Directions: illustrated route to the entrance
- Map: illustrated map, facility pins, selected facility card
- Assistance: published programmes, source and deadline labels
- Programme detail: benefit, eligibility, requirements, source, disclaimer
- SOS: direct 911 call, ten categories, CPR, approved-video empty state
- CPR guidance: A–F sections, adult/child/infant cards, sources
- You: local profile, saved, alerts, offline/privacy
- Saved and Alerts: device-local supporting screens

## Run

```powershell
cd citizen_app
flutter pub get
flutter run
```

Build and install a debug APK:

```powershell
flutter build apk --debug
adb install -r build\app\outputs\flutter-apk\app-debug.apk
adb shell am start -n ph.emergenc.app/.MainActivity
```

Build web:

```powershell
flutter build web --no-wasm-dry-run
```

## Architecture

| Module | Responsibility |
|---|---|
| `lib/core/` | Tone vocabulary and the single 911 call path |
| `lib/data/` | Typed fixtures and published-only accessors |
| `lib/design/` | Tokens, type, spring/page motion, components, icons |
| `lib/screens/` | One renderer per screen; no routing or data loading |
| `lib/citizen_shell.dart` | PageView tabs, floating SOS, navigation, saved state |
| `lib/app.dart` | MaterialApp and theme |

The screens take callbacks and data; they do not know how to navigate or where
records come from. That keeps each screen testable and the shell replaceable.

## Motion and accessibility

- Spring-based `EcSpring` helper for interruptible targets.
- Page transitions fade and rise; detail screens use the same path.
- Press feedback starts on pointer-down (`EcPressable`).
- Reduced motion is respected by `EcMotion` and the SOS pulse.
- The bottom nav is a translucent material over scrolling content.
- Type: Plus Jakarta Sans for display, Inter for body.

## Data

The fixtures are illustrative, not verified records. Only `Published` facilities
and programmes appear in the citizen catalogue. Unknown fields stay empty or
null, deadlines say “No deadline published,” and every assistance surface states
that publication is not approval. The app does not report incidents, dispatch,
track, manage cases, or process applications.

## Verification

```powershell
flutter analyze
flutter test
flutter build web --no-wasm-dry-run
```

The test suite covers published-only data, CPR distinctions, care search
filtering, facility detail and directions, assistance no-deadline language,
SOS/CPR guidance, saved items, and the four-tab shell.
