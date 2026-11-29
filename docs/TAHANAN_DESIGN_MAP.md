# Tahanan → EmergenC design map

This is the working translation of Tahanan's design system into EmergenC.
The rule is simple: **borrow Tahanan's material, not its content**. Every value
below is already wired into the citizen app.

## 1. Canvas and color

| Role | Tahanan | EmergenC token |
| --- | --- | --- |
| Page background | `#F3F9F5` | `EcColors.bg` |
| Page top wash | white → mint | `bgTop` / `bgTopMint` |
| Page bottom wash | `#E7F5EC` | `EcColors.bgBottom` |
| Primary green | `#0F7A44` | `EcColors.emerald700` |
| Bright green | `#22C55E` | `EcColors.emerald500` |
| Lime accent | `#C7F26A` | `EcColors.lime` |
| Card surface | `#FFFFFF` | `EcColors.surface` |
| Hairline | `#E4EFE8` | `EcColors.border` |
| Body text | `#08170F` | `EcColors.ink` |
| Secondary text | `#4A6354` | `EcColors.inkSoft` |
| Muted text | `#5B7365` | `EcColors.muted` |
| Shadow tint | green-black | `EcColors.shadow*` |

The SOS red is the one deliberate EmergenC exception: `#D92D20` with a
deep-red gradient for 911 panels. Everything else stays in Tahanan's
emerald/mint family.

## 2. Typography

Tahanan pairs **Plus Jakarta Sans** headings with **Inter** body and controls.
EmergenC now bundles both (Inter as a variable font) and uses the same scale.

| Style | Tahanan | EmergenC |
| --- | --- | --- |
| Display | 42 / 1.04 / 800 / −1.6 | `EcTheme.display` |
| H1 | 30 / 1.10 / 800 / −1.0 | `EcTheme.h1` |
| H2 | 22 / 1.16 / 800 / −0.6 | `EcTheme.h2` |
| H3 | 17 / 1.24 / 800 / −0.3 | `EcTheme.h3` |
| Title | 15 / 1.25 / 700 | `EcTheme.title` |
| Body | 13.5 / 1.50 / 500 | `EcTheme.body` |
| Body strong | 13.5 / 1.45 / 600 | `EcTheme.bodyStrong` |
| Caption | 11.5 / 1.45 / 500 | `EcTheme.caption` |
| Eyebrow | 10.5 / 800 / 1.4 tracking | `EcTheme.eyebrow` |
| Button | 15 / 600 / −0.1 | `EcTheme.button` |
| Label | 12 / 600 | `EcTheme.label` |

Headings are tight and large. Body copy is calm and readable. Eyebrows are
uppercase, wide-tracked, and green.

## 3. Spacing, radius and elevation

- Gutters: **20** left/right.
- Screen top: `MediaQuery.padding.top + 20`, applied **inside** the scroll view.
- Screen bottom: **110** (clears the floating nav).
- Gaps: 2, 4, 8, 12, 16, 20, 24, 32, 40, 56.
- Cards: radius **24**, padding **18**.
- Hero panels: radius **30–36**.
- Sheets: radius **30** top.
- Buttons: pill, height **54**.
- Shadows: layered green-black, no hard borders on cards.
  - `EcShadows.soft` — list cards.
  - `EcShadows.panel` — feature cards.
  - `EcShadows.floating` — sheets / nav.
  - `EcShadows.greenGlow` — emerald heroes.

## 4. Motion

| Token | Value |
| --- | --- |
| instant | 80 ms |
| fast | 150 ms |
| standard | 220 ms |
| page | 260–280 ms |
| entrance | 520 ms |
| ambient | 26–28 s |
| stagger | 45–55 ms |
| press scale | 0.974 (cards 0.986) |

Curves: `easeOutCubic`, emphasized `Cubic(0.2, 0, 0, 1)`, no bounce.
`EcReveal`, `EcPressable`, `EcSheenButton`, `EcStatusRail`, and the ambient
background all use these tokens.

Fluid behaviour:
- Tabs cross-fade with a 22 px directional slide and a 0.988 → 1 micro-scale,
  while every tab keeps its own scroll position.
- Primary tabs support pull-to-refresh with the brand green indicator.
- Cards use a white-to-paper surface gradient, so they sit on the canvas
  instead of reading as flat cut-outs.
- Buttons centre their labels on both axes; compact labels balance the trailing
  icon with an equal invisible spacer.

## 5. Component mapping

| Tahanan | EmergenC | Rules |
| --- | --- | --- |
| `TahananBackground` | `EcAmbient` | Full-screen paper gradient, drifting orbs, fine grain |
| `TCard` | `EcPanel` | White, radius 24, padding 18, soft shadow, no border |
| `TLightHeader` | hero panels | Dark emerald, pale-mint eyebrow, centred or left content |
| `TButton` | `EcSheenButton` | Pill, 54 high, 15/600, icon on the right |
| `TPill` | `EcPill` | Soft tint, 10–11 label, optional dot/icon |
| `TSegmented` | `EcSegmented` | Single mint track, green selected capsule |
| `TEmpty` | `EcEmpty` | Lottie art, title, caption, action |
| `TProgress` | `EcStatusRail` | Four steps, animated fill |
| `TRing` | `EcRing` | Rounded stroke, tinted track |
| `TIconSquare` | `EcIconTile` | Soft colour tile with a 0.34 radius ratio |
| `TSettingRow` | `EcSettingRow` | Icon tile, title/subtitle, switch or chevron |
| `TFactRow` | `EcTimeline` | Dotted/step timeline with timestamps |
| `TahananBottomNav` | `EcBottomNav` | Floating white pill, radius 30, height 66 |
| `LottieArt` | `EcLottie` | Bundled Lottie, full-bleed inside hero cards |

## 6. Navigation and system chrome

This is the part that is easy to get subtly wrong.

- The **only** thing that floats above a screen is the rounded nav pill.
  There is no `bottomNavigationBar` slot, no full-width rectangle, no fade bar.
- The pill is an overlay in the shell `Stack`, positioned at the bottom.
- Nav geometry: `Padding(16, 0, 16, 12 + safeBottom)`, pill height **66**,
  radius **30**, white, hairline border, soft layered shadow.
- The SOS action is a red circular item **inside** the pill, not a second
  floating container.
- Status bar: `immersiveSticky`, transparent bars, cutout-safe.
- The app's ambient canvas is behind the whole shell and the scaffold is
  transparent. The status area is therefore the app's own background, and
  screen content scrolls **under** it. No fixed colour strip may cover content.
- The top inset is part of the scroll padding (`padding.top + 20`), not a
  `SafeArea` wrapper around the whole page.

## 7. Screen mapping

EmergenC has two product ends. The citizen app is a navigator; the LGU console
is a verifier/publisher. Neither is a reporting, record-processing, or command
surface.

### Citizen app — four primary tabs + SOS

The shell is a `StatefulShellRoute.indexedStack` for **Care**, **Map**,
**Saved**, and **You**. **SOS** is a raised action inside the nav pill and opens
a plain Call 911 shortcut. Facility detail, verified contacts, and assistance
detail are supporting routes.

**Care**
- Map band with verified nearby facilities and the current location puck.
- Search by facility name or service; filters for facility type, barangay, and
  distance.
- Verified facility cards showing service availability, hours, freshness, and
  a clear LGU-verified label.
- Assistance discovery entry.
- Empty, stale, and offline states that never imply current data.

**Map**
- Facility markers built from published building coordinates.
- Separate building and entrance pins; the entrance is the route destination.
- Road-network route with provider distance, ETA, and instructions.
- Honest failure state: "route unavailable", never a fabricated path or a
  straight line labelled as road distance.
- Selected marker and facility sheet stay synchronized.

**Saved**
- Saved facilities and saved assistance programmes.
- Live status and freshness for saved facilities, with stale values shown as
  "call to confirm".
- One-tap call and route actions.

**You**
- Basic profile, preferences, privacy, permissions, account, and sign-out.
- Offline pack status and the last synchronization time.
- No clinical record, reporting history, or tracked application.

**Facility detail**
- Official name, type, address, building and entrance pins.
- Services with availability states and notes.
- Hours and temporary exceptions.
- ER status only when reported and still fresh; timestamp and source shown.
- Verified contacts with purpose.
- Accreditation and public information.
- Call, directions, save, and share actions.

**Assistance detail**
- Programme name, responsible agency, category, coverage, eligibility,
  requirements, coverage area, application location, instructions, official
  contact, and source link.
- Trust state and last-checked date on every record.
- The matter is handled by the responsible agency, not inside EmergenC.

### LGU web — three tabs

**Facilities**
- Directory, search, filters, add facility, and preview.
- Facility record: identity, location and entrance, contacts, hours, services,
  accreditation, public information, verification, publication, and the
  facility operator account.
- Live status is read-only here and clearly attributed to the facility operator.

**Assistance**
- Published programmes, discovered candidates, source provenance, extraction
  issues, duplicates, review, verify, publish, and archive.
- Source health, last run, and last successful run.
- No application processing or applicant records.

**Settings**
- Citizen app composition: screens, sections, component types, data bindings,
  ordering, visibility, phone preview, publish, and rollback.
- Publication rules, freshness TTLs, map/routing configuration, and workspace
  identity.

**Facility operator**
- Signs in separately, scoped to one facility.
- Updates ER status, admission acceptance, ambulance availability, hours,
  temporary exceptions, and a public operational note.
- Confirms freshness; expired status decays to "call to confirm".
- Cannot edit identity, ownership, location, services, accreditation,
  verification, or another facility.

### Shared LGU page pattern
- Emerald page hero across the three tabs, with the workspace eyebrow, title,
  description, and actions.
- Dense light panels, deep forest rail, and the shared table/form system.
- Navigation: a three-item rail on desktop; compact top nav below 980px.
- Checked at 1440x900 and 390x844; no horizontal overflow.
## 8. Rules to keep the material intact

1. No hard borders on content cards. Use shadow + white surface.
2. One primary action per area; pill shaped.
3. Every section starts with an eyebrow, a 22–30 heading, and a short caption.
4. Icons live in soft colour tiles, never bare on a white card unless small.
5. Use Lottie as full-bleed hero art, never as a floating square sticker.
6. Content scrolls under the status bar and behind the nav pill.
7. The nav is a pill, not a bar. The SOS action is inside it.
8. Sample/demo labels stay visible but quiet.
9. Status colours are semantic: emerald safe, amber pending, blue responding,
   red SOS, violet restricted.
10. Keep the 20 px gutter and 24 px card radius everywhere.

## 9. Readability floor

The Care tab is the type benchmark for every primary and secondary screen.

- Tertiary metadata: **9 px minimum** (never 6-8 px).
- Labels and captions: **10-11 px** with **1.4+ line height**.
- Body copy: **11-13 px**; important notes never below 11 px.
- Primary titles: **2 lines allowed** where space is tight; do not ellipsize the only meaningful label.
- Section eyebrows: 9-10 px with generous letter spacing.
- Cards keep 11-13 px internal padding so larger type still breathes.
- Prefer a shorter sentence over a smaller font, and let the page scroll rather than compress a row.
- Test at **360×800** and **390×844**. The 360 width is the real-device guard.
- A header with a two-line title gets **at most two round actions**; move extra actions into the page.
- A primary button label must never ellipsize. Drop the icon or shorten the label first.
- Do not use a one-line ellipsis for the only instruction in a card; allow two lines.
