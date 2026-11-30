# Stage 4 + 5 — Citizen Connection and Navigation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans.

**Goal:** Connect the existing Flutter app to the shared published backend, add offline cache with last-sync state, replace Saved with Assistance in the primary navigation, and move Saved into Profile.

**Architecture:** `SupabaseHealthcareRepository` reads `public_facilities` and `public_assistance`, maps them into the existing care/programme models, and writes a device cache through `CitizenStore`. A failed sync returns the last cache. The assistance screen becomes the third primary tab; Saved is opened from Profile and keeps its existing implementation, with a new Assistance tab for saved programmes.

**Tech Stack:** Flutter, PostgREST, SharedPreferences, `url_launcher`.

**Spec:** `docs/superpowers/specs/2026-11-30-emergenc-complete-implementation-spec.md` (Parts 4–5)
**Design:** `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md` (§12)

## Tasks

1. **Public read path.** Rewrite `SupabaseHealthcareRepository` for the new published views, including sources, entrance notes, verified dates, requirements, and deadlines. Add `usingCache` and `lastSyncedAt`.
2. **Offline cache.** Add `CitizenStore` for facilities/programmes and last-sync timestamps. Successful reads replace the cache; failures return it.
3. **Care mapping.** Map published facilities into `CareFacility`, including entrance note, last verified date, and provenance. Keep sample mode labelled.
4. **Assistance tab.** Make the existing Assistance screen embeddable, show offline/sample state and last sync, and show all official sources, deadline, and last verified date.
5. **Navigation.** Primary tabs become Care / Map / Assistance / You. Saved is removed from the primary nav.
6. **Profile.** Add "Open saved items", saved programme count, last data sync, and refresh published data.
7. **Saved items.** Keep the existing Saved screen and add an Assistance tab for saved programmes.
8. **Verification.** Backend suite, `flutter analyze`, `flutter test`, `flutter build web`.

## Acceptance

- Citizens read only published views.
- Offline launch uses cached published records and shows the last sync date.
- A failed refresh does not destroy the cache.
- Assistance is a primary tab and Saved is reachable from Profile.
- Saved programmes appear inside Saved.
- No new primary tabs or application processing.
