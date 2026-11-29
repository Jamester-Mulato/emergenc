# EmergenC screen prototypes

Static HTML/CSS/JS for design review. Citizen and operator screens need no build; the LGU console’s Tailwind CSS is compiled and checked in.

Open [`index.html`](index.html) for the overview, or go straight to:

- [`citizen.html`](citizen.html) — the phone prototype: Care, Map, Saved, You, SOS, Track, Report, Alerts, Facility.
- [`lgu.html`](lgu.html) — the single-officer information console, built as an HTML/Tailwind web app: staff login, Overview, Facilities, facility record editor, plot a new facility, Advisories, Guides & directory, Assistance, Support requests, Facility operators, Settings.
- [`lgu-classic.html`](lgu-classic.html) — the previous custom-CSS console, kept for comparison.
- [`facility-operator.html`](facility-operator.html) — the per-hospital operator desk: mobile sign-in, Status, Hours & exceptions, History, Account.

## The 911-first model

**911 owns emergency dispatch.** EmergenC is the verified-information and LGU-coordination layer, not a second PSAP.

- The citizen SOS screen makes **Call 911** the primary action. The secondary action is **Ask the LGU for help**: non-emergency transport, barangay rescue, welfare, or a recorded 911 referral.
- The LGU workspace publishes and updates verified information and coordinates LGU support after 911. It does not triage incident reports, run an EOC, or review response progress; the citizen thread does that.
- The tracking thread shows both: `911 referral · LGU support`.

## Accounts

Every citizen account starts with a phone-verified mobile number. **Assistance
is available to every phone-verified user.** There is no PhilHealth login,
government ID, or LGU verification gate. The prototype shows the standard
phone-verified state.

The LGU console uses one City Health Office officer account. Each hospital gets
its own facility operator, who signs in separately with the mobile number the
LGU registered. The operator can update only that hospital’s ER status,
admissions, ambulance availability, hours, temporary exceptions, and public
note. Identity, services, accreditation, and verification stay with the LGU.

## Design system

- Citizen: warm paper (`#F5F7F4`), white reading cards, emerald signal (`#0A6B3D`), lime for ready/live (`#C7F26A`), red only for SOS/critical.
- LGU: the same tokens with a deep forest rail (`#08251A`) and dense light panels. The contrast is deliberate: paper field guide vs. information desk.
- Type: Plus Jakarta Sans for display, Inter for body and controls.
- The repeated motif is the **care thread**: a hairline and node grammar used in tracking, the support board, and the facility record.
- Icons are Material Symbols Rounded. Fonts and brand marks are local in `assets/`.
- The LGU console is web-native: HTML + Tailwind, not Flutter web. Tokens live in `tailwind.config.js`; component recipes live in `lgu-web.src.css`.

## Build the LGU CSS

Tailwind is compiled locally so the prototype has no CDN dependency:

```powershell
npx --yes tailwindcss@3.4.17 -c design/tailwind.config.js -i design/lgu-web.src.css -o design/lgu-web.css --minify
```

Run it from the repository root after editing `lgu.html`, `lgu-web.src.css`, or `tailwind.config.js`.

## Notes

- All data is sample content for Cabadbaran City.
- Buttons and tabs switch screens and show small confirmations; they do not call, dispatch, or save anything.
- `prefers-reduced-motion` and `prefers-reduced-transparency` are respected.
- The LGU workspace is desktop-first; below 980px it becomes a compact top-nav layout.
- The facility operator portal is phone-first; below 720px the sections become a fixed bottom tab bar.
