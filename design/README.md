# EmergenC screen prototypes

Static HTML/CSS/JS for design review. No build step.

Open [`index.html`](index.html) for the overview, or go straight to:

- [`citizen.html`](citizen.html) — the phone prototype: Care, Map, Saved, You, SOS, Track, Report, Alerts, Facility.
- [`lgu.html`](lgu.html) — the desktop workspace: login, Command Center, Reports and case detail, Crisis Mode, Offices & Routing, Analytics, After-Action, Settings.

## The 911-first model

**911 owns emergency dispatch.** EmergenC is the verified-information and LGU-coordination layer, not a second PSAP.

- The citizen SOS screen makes **Call 911** the primary action. The secondary action is **Ask the LGU for help**: non-emergency transport, barangay rescue, welfare, or a recorded 911 referral.
- The LGU workspace coordinates LGU support and referrals. Cases carry a channel (`911` or `LGU`) and a dispatch owner. LGU SLAs measure LGU acknowledgement and coordination, not 911 dispatch.
- The tracking thread shows both: `911 referral · LGU support`.

## Accounts

The prototype shows the **verified citizen** state. Every account starts with a
phone-verified mobile number. A **guest** is a phone-verified account without ID
verification: it sees the same Care, Map, Saved, You, and coordination surfaces,
but **Assistance is not rendered anywhere**. Verification with a government ID
promotes the account to the verified tier, which unlocks Assistance.

## Design system

- Citizen: warm paper (`#F5F7F4`), white reading cards, emerald signal (`#0A6B3D`), lime for ready/live (`#C7F26A`), red only for SOS/critical.
- LGU: the same tokens with a deep forest rail (`#08251A`) and dense light panels. The contrast is deliberate: paper field guide vs. control room.
- Type: Plus Jakarta Sans for display, Inter for body and controls.
- The repeated motif is the **care thread**: a hairline and node grammar used in tracking, the LGU queue, and after-action.
- Icons are Material Symbols Rounded. Fonts and brand marks are local in `assets/`.

## Notes

- All data is sample content for Cabadbaran City.
- Buttons and tabs switch screens and show small confirmations; they do not call, dispatch, or save anything.
- `prefers-reduced-motion` and `prefers-reduced-transparency` are respected.
- The LGU workspace is desktop-first; below 980px it becomes a compact top-nav layout.
