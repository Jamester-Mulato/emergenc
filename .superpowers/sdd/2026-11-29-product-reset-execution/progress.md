# SDD ledger — plan: docs/plans/2026-11-29-product-reset-execution.md

Baseline: `df25090` (checkpoint of pre-existing ui-v2 work). All work below is on branch `ui-v2`, local only, not pushed.

## Rulings

- R1: Coordination backend removed with a forward migration (`02200`) rather than deleting `01100`–`01900`. Historical migrations remain as history; the live schema has no case/dispatch/unit object. Cost if wrong: a fresh `db reset` briefly creates then drops the old objects.
- R2: Checkpoint commit `df25090` made before starting so pre-existing WIP was recoverable. Cost if wrong: one extra local commit.
- R3: The command-override path on `facility_status` was removed (`02600`) and `responder_facility_status` renamed to `operator_facility_status`. Facility status is operator-only at the policy level. Cost if wrong: an LGU officer can no longer correct a mis-reported ER status directly; they must contact the operator.
- R4: Citizen `You` was reduced to a basic profile (name, phone, language, contacts, preferences, privacy). Medical-ID and benefits fields were removed rather than renamed, per the "no medical case file" boundary. Cost if wrong: a future emergency-info feature needs a new scope decision.
- R5: The sample directory keeps explicitly-labelled placeholder numbers (`[set by LGU]`) rather than invented ones. Cost if wrong: the demo shows fewer usable phone numbers until LGU data is entered.
- R6: LGU sign-in in the sample build does not check credentials; it is labelled as such on screen. Supabase auth/RLS is the enforcement path when `SUPABASE_URL`/`SUPABASE_ANON_KEY` are provided. Cost if wrong: someone could mistake the demo gate for real authentication.
- R7: Assistance discovery backend (`02300`) and manifest composition backend (`02400`) were added, but the LGU publisher UI writes through the sample repository by default. The screens say "sample data / not connected". Cost if wrong: the console looks more complete than its persistence.

## Task log

| # | Task | Evidence |
|---|---|---|
| 1 | Correct authority docs | commit `341f55b`; GLOSSARY/README/specs/design rewritten; `LGU_DASHBOARD.md`, ADR 0003, `lgu-classic.html`, coordination plan deleted |
| 2 | Remove citizen case pipeline | report/tracking/welfare/reports/sms modules deleted; `flutter analyze` clean |
| 3 | Citizen emergency surface | SOS is call-only; alerts map/report CTA removed; profile rewritten; `test/screens_test.dart`, `test/facility_screen_test.dart` updated |
| 4 | LGU shell + login | 3 tabs + 2 login types; command/inbox/detail/analytics/crisis/desks/after-action/intake and legacy stack deleted |
| 5 | LGU Facilities | directory, record, verification/publication, entrance pin, operator account, citizen preview |
| 6 | LGU Assistance + Settings | published/candidates/sources; freshness, composition, routing rules |
| 7 | Coordination backend removed | `supabase/migrations/20261129002200_remove_coordination.sql`; `tools/pg/run-tests.ps1` → All backend tests passed |
| 8 | Live data path | `data/supabase_healthcare_repository.dart`, `data/repository.dart`; CareData derives from facility records |
| 9 | Routing integrity | entrance destination, provider steps only, honest failure states, no fake ETA |
| 10 | Assistance discovery | `02300`, `tests/89_discovery_composition.sql`; citizen `assistance/assistance_screen.dart` |
| 11 | Manifest composition | `02400`, `citizen/composition/app_manifest.dart`, `test/app_manifest_test.dart`; unknown component types skipped |
| 12 | Verification | `flutter analyze` → No issues; `flutter test` → 19 passed; backend SQL suite → All backend tests passed |
