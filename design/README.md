# EmergenC screen prototypes

Static HTML/CSS/JS for design review. The citizen and operator screens need no
build; the LGU console's Tailwind CSS is compiled and checked in.

Open [`index.html`](index.html) for the overview, or go straight to:

- [`citizen.html`](citizen.html) — the phone prototype: Care, Map, Saved, You,
  Call 911, facility detail, contacts, and assistance.
- [`lgu.html`](lgu.html) — the City Health Office console, built as an
  HTML/Tailwind web app: staff login and exactly three tabs — Facilities,
  Assistance, Settings.
- [`facility-operator.html`](facility-operator.html) — the per-facility operator
  desk: mobile sign-in, Status, Hours & exceptions, History, Account.

## The two-end model

EmergenC is a verified healthcare facility information, navigation, and
assistance-discovery platform. It has two product ends and a shared backend.

- **LGU — verifier/publisher (web).** The City Health Office verifies and
  publishes facility records, assistance programmes, and the composition of the
  citizen app. Facility operator accounts are managed inside a facility record.
- **Citizen — navigator (Flutter).** Discover facilities by name and service,
  read verified information, navigate to the entrance by road, call verified
  contacts, and browse assistance.
- **Backend — shared infrastructure.** Not a third product end.

**911 remains the emergency channel.** The Call 911 action is a plain call
shortcut, not a report, request, case, or tracked response. EmergenC does not
dispatch or track responders.

### Citizen tabs

1. **Care** — facility search, service-level discovery, verified cards, and
   assistance entry.
2. **Map** — facility markers, building and entrance pins, and road routes to
   the entrance.
3. **Saved** — saved facilities, programmes, and contacts.
4. **You** — profile, preferences, privacy, and account.

Facility detail, verified contacts, Call 911, and assistance detail are
supporting surfaces, not primary tabs.

### LGU tabs

1. **Facilities** — directory, record editor, building and entrance coordinates,
   services, hours, contacts, accreditation, verification, publication, and the
   facility operator account.
2. **Assistance** — published programmes, discovered candidates, source
   provenance, review, verification, publication, and archive.
3. **Settings** — citizen-app composition (screens, sections, publish, rollback),
   publication rules, freshness TTLs, map/routing configuration, and workspace
   identity.

## Accounts

Every citizen account starts with a phone-verified mobile number. Published
information is readable without an account; saving and preferences require a
confirmed phone. **Assistance is available to every phone-verified user.** There
is no PhilHealth login, government ID, or LGU verification gate.

The LGU console uses one City Health Office officer account. Each facility gets
its own facility operator, who signs in separately with the mobile number the
LGU registered. The operator can update only that facility’s ER status,
admissions, ambulance availability, hours, temporary exceptions, and public
note. Identity, services, accreditation, verification, and publication stay with
the LGU.

## Design system

- Citizen: warm paper (`#F5F7F4`), white reading cards, emerald signal (`#0A6B3D`), lime for ready/live (`#C7F26A`), red only for Call 911 and critical states.
- LGU: the same tokens with a deep forest rail (`#08251A`) and dense light panels. The contrast is deliberate: paper field guide vs. information desk.
- Type: Plus Jakarta Sans for display, Inter for body and controls.
- Icons are Material Symbols Rounded. Fonts and brand marks are local in `assets/`.
- The LGU console is web-native: HTML + Tailwind, not Flutter web. Tokens live in `tailwind.config.js`; component recipes live in `lgu-web.src.css`.

## Build the LGU CSS

Tailwind is compiled locally so the prototype has no CDN dependency:

```powershell
npx --yes tailwindcss@3.4.17 -c design/tailwind.config.js -i design/lgu-web.src.css -o design/lgu-web.css --minify
```

Run it from the repository root after editing `lgu.html`, `lgu-web.src.css`, or
`tailwind.config.js`.

## Notes

- All data is sample content for Cabadbaran City.
- Buttons and tabs switch screens and show small confirmations; they do not call,
  save, publish, or route anything.
- `prefers-reduced-motion` and `prefers-reduced-transparency` are respected.
- The LGU workspace is desktop-first; below 980px it becomes a compact top-nav layout.
- The facility operator portal is phone-first; below 720px the sections become a fixed bottom tab bar.
