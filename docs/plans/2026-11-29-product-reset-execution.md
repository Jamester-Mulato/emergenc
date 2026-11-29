# Execution plan — EmergenC product reset

**Spec:** `C:\Users\caloy\Downloads\EmergenC_DeepSeek_Product_Reset_Brief.md` (binding authority)
**Branch:** `ui-v2` (checkpoint commit `df25090`)
**Ledger:** `.superpowers/sdd/2026-11-29-product-reset-execution/progress.md`

## Global constraints

- Two product ends only: LGU verifier (web) and Citizen navigator (Flutter). Backend is shared infrastructure.
- LGU: exactly two login types; exactly three CHO tabs (Facilities, Assistance, Settings).
- Citizen: four tabs (Care, Map, Saved, You) + facility detail, contacts/Call 911, assistance.
- Nothing may imply EmergenC receives, assigns, dispatches, or tracks an emergency response.
- Never fabricate verification metadata, freshness, ETA, route geometry, or availability.
- Unknown stays unknown.

## Tasks

| # | Task | Done when |
|---|---|---|
| 1 | Correct authority docs (GLOSSARY, README, specs, pitch, canvas, diagrams) | No doc describes cases/dispatch/tracking as current scope |
| 2 | Remove citizen case pipeline (report, tracking, welfare, reports, sms) | `flutter analyze` clean, no imports of removed modules |
| 3 | Rewrite citizen emergency surface (SOS → call-only, alerts, profile, state/models) | No path from citizen UI to a case/form |
| 4 | Rebuild LGU shell and login (3 tabs, 2 logins), delete command centre modules | Shell exposes only Facilities/Assistance/Settings |
| 5 | Build LGU Facilities tab (directory, record, verification, operator) | Facility records readable/editable in UI |
| 6 | Build LGU Assistance tab and Settings (composition, freshness, routing) | Tabs functional against data layer |
| 7 | Remove coordination backend (forward drop migration, seed, tests) | Schema has no case/dispatch/unit objects |
| 8 | Add facility/assistance data layer and replace sample catalogue | Citizen reads published facility records, honest freshness |
| 9 | Routing integrity (entrance destination, honest failure, no fake steps) | No fabricated route text or ETA |
| 10 | Assistance discovery schema + workspace | Source registry, candidates, trust states exist |
| 11 | Manifest composition schema + renderer | Published manifest drives sections |
| 12 | Verification: analyze, tests, acceptance checklist | All checks pass or are reported as gaps |

## Status at hand-off

All 12 tasks are implemented. Verification evidence:

- `flutter analyze` — No issues found.
- `flutter test` — 19 tests passed (citizen screens, facility record honesty, profile, manifest parser, UI v2, boot).
- `flutter build web` — built `build/web`.
- `powershell -File tools/pg/run-tests.ps1` — All backend tests passed (migrations 00100–02600, seed, all test files).

Known gaps, deliberately left visible rather than faked:

- LGU writes persist through the in-memory sample repository unless Supabase auth/session is configured; the console labels this state.
- The directory keeps explicit `[set by LGU]` placeholders instead of invented numbers.
- A provider token for Mapbox is still supplied by the app build; moving the call behind the `route_cache` edge function is a follow-up, not a product-scope change.

## Rulings

- **R1** Coordination backend removed with a forward migration rather than deleting `01100`–`01900` — works for both fresh and already-migrated databases; history files are not live architecture. Cost if wrong: a fresh `db reset` briefly creates then drops the old objects.
- **R2** Checkpoint commit `df25090` made before starting so pre-existing WIP on `ui-v2` is recoverable. Cost if wrong: an extra local commit.
