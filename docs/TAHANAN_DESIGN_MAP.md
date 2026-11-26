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

### Home — command center
The home is a `CustomScrollView` with a lightweight scroll-progress rail and
these sections, in order:

1. **Identity bar** — avatar, city, greeting, bell, rotating live ticker.
2. **Emerald hero** — city desk pill, status pill, large headline, active /
   resolved / acknowledged stats, primary lime action, secondary glass action,
   scroll parallax on the full-bleed aurora.
3. **911 panel** — deep red, animated pulse rings, white Call 911, LGU report
   action, police / fire / medical chips.
4. **Active report** — status ring, status rail, routed office, track action.
5. **Recent activity** — 7-day strip, report timeline, community card, rotating
   reporting tip.
6. **Report clusters** — two-column bento in reading order:
   Medical + Fire, Peace + Disaster, Road + Welfare.
7. **City pulse** — Today / Week / Month segmented control, fl_chart reports
   and resolved lines, median-ack metrics, reports-by-cluster bar chart.
8. **Advisories** — `PageView` with full-bleed Lottie cards and a
   `smooth_page_indicator` worm pager.
9. **Nearby radar** — custom map painter with a rotating sweep, pulsing pins,
   filter chips, privacy-safe labels and incident rows.
10. **Preparedness** — animated progress ring and tappable checklist.
11. **Quick tools** — Directory, Evacuation, Welfare, SMS, Alerts, Share
    location.
12. **Trust footer** — data ownership, 911 disclaimer, demo note.

Dependencies used: `fl_chart` for the city pulse charts,
`smooth_page_indicator` for the advisory pager, `lottie` for hero art, and the
existing `shimmer` + `lottie` assets. The previous staggered-grid dependency was
removed after the cluster bento was laid out explicitly for stable reading
order.

### Home
- Top identity row (avatar, city, greeting, bell).
- Emerald hero: eyebrow pill, status pill, large two-line headline, stats,
  full-bleed Lottie.
- SOS card: deep red, white circular pulse, white 911 button.
- Active-report card: ring + status rail + routed office.
- 2-column cluster grid.
- City metrics (three tiles + sparklines).
- Advisory carousel and nearby incidents.
- Quick tools and safety note.
- Bottom padding 110.

### Reports
Only the planned record modules: header, record hero, one insight panel,
search/filter/sort, status chips, grouped report cards, empty state, filter
sheet and privacy footer. Extra dashboards, office loads, archives, milestones,
saved views and shortcut grids were removed.

### Alerts
Only the planned watch modules: header, city-watch hero, official advisory
stream, nearby radar map, notification preferences and one safety card. The
weather strip, stats grid, household checklist, source directory, history and
contact directory were removed.

### Profile
Only the planned account modules: identity hero, safety/privacy defaults,
welfare notice, tool shortcuts, app preferences, local-data controls, about and
the 911 card. Household, contacts, devices, access log, badges, tips and the
completion checklist were removed.

### Report flow
Only the planned four steps: what, where, details, review. Each step keeps its
original fields; extra prompt libraries, routing rehearsals, checklists and
response-expectation panels were removed. The tested three Continue taps and
`Review and send` heading remain.

### Tracking
Only the planned case modules: status hero, progress rail, handling office,
updates, add-update sheet, cancel and disclosure. Metrics, evidence, safety
cards, feedback and resolution checklists were removed.

### Directory, Welfare, SMS
- Directory: 911 hero, search, grouped offices, trusted contact and footer.
  Hotline grid, filters, tips and trust panels were removed.
- Welfare: restricted hero, five paths, three-step explanation, quick-exit
  notice and the restricted report form.
- SMS: offline hero, cluster, place, live message preview, copy/send and the
  three next steps.
### LGU website
- Shared emerald page hero across the admin screens, with the LGU workspace
  eyebrow, large title, description and actions.
- Command Center: operations hero, 46-active ring, escalation actions, four KPI
  cards with sparklines, live incident map and curated side stack.
- Office Inbox: queue hero with New / Ack / In progress / Resolved metrics,
  scrollable tabs, filter row and a larger desk table with ack timers.
- Offices & Contacts: KPI strip, searchable directory table on desktop and
  office cards on narrow screens.
- Settings: workspace KPI strip, two-pane navigation and notification controls.
- Reports & Analytics, Routing, Access, Abuse, After-Action, Barangay and
  Integrations all use the shared hero and panel system.
- Navigation: grouped sidebar on desktop; menu button + drawer on phones.
  Citizen Profile also has a direct "LGU workspace" switch.
- LGU web screens are checked at 1440x900 and 390x844; no horizontal overflow.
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

The Home tab is the type benchmark for every primary and secondary screen.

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
