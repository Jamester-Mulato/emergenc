# Citizen Redesign App — Separate Flutter Application

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans.

**Goal:** Create a separate Flutter application inside `citizen_app/` that applies the Civic Calm 2.0 citizen design from `design/redesign/` as a fresh, native mobile app. The root EmergenC Flutter project is untouched.

**Package:** Android/iOS application ID `ph.emergenc.app`. Dart package name `emergenc_citizen`.

**Architecture:** A small design system (tokens, type, materials, motion) deep module; pure screen widgets; a typed fixture data module; a shell that owns navigation and the SOS action. Screens do not know about routing or data loading. Motion uses spring simulations and `AnimatedSwitcher`; reduced motion is respected.

## Tasks

1. **Scaffold and identity.** Create `citizen_app/` with Android/iOS/web. Set `applicationId`/`namespace` and iOS bundle ID to `ph.emergenc.app`. Copy local fonts and brand assets. Test: project builds and package identity is correct.
2. **Design system.** Colors, type scale, spacing, card/pill/button primitives, materials, spring motion helpers. Test: token contrast and type roles.
3. **Data and models.** Facilities, programmes, guidance, CPR, alerts. Test: published-only filtering, unknown values, CPR adult/child/infant branches.
4. **Shell.** Care/Map/Assistance/You nav, SOS floating action, detail routing. Test: all four tabs and SOS are reachable.
5. **Care.** Search, filters, nearest-ER hero, verified cards, assistance entry. Test: search filters and verified cards.
6. **Facility and Directions.** Detail, services, contact, source, disclaimer, route steps. Test: facility detail and route render.
7. **Map.** Illustrated map, pins, selected card, filters, route shortcut. Test: pins select a facility.
8. **Assistance.** List, detail, benefit/eligibility/requirements/source/deadline. Test: no-deadline and non-approval language.
9. **SOS and guidance.** Direct 911 action, ten categories + CPR, A–F sections, age cards, sources, pending/review status. Test: SOS content and CPR distinctions.
10. **You, Saved, Alerts.** Local profile, saved items, verified updates, offline privacy. Test: saved and alerts screens.
11. **Polish and verify.** Reduced motion, semantic labels, responsive phone/tablet layout. `flutter analyze`, `flutter test`, `flutter build web`.

## Gates

- No backend, dispatch, tracking, case management, or application processing.
- Sample data is labelled as sample; unknown stays unknown.
- 911 is a call shortcut, not a report.
- Root `pubspec.yaml` and `lib/` are not modified.
