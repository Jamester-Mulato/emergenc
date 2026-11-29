# EmergenC Citizen UI v2 — Full UX and Visual Redesign

**Status:** Proposed for approval  
**Date:** 2026-11-26  
**Scope:** Flutter citizen app (Android first, iOS/web preview compatible)  
**Out of scope for this document:** LGU web implementation, new backend contracts, and the four-purpose domain refactor

---

## 1. Intent

Redesign the citizen app from the interaction layer up: a calmer, faster, more legible care instrument that feels fluid in the hand and keeps the LGU-verified care story intact.

This is **approach C** from the review: a full UX and visual redesign, not a motion polish and not a skin. The current emerald identity, information architecture and content have real value; the redesign keeps the brand and the core jobs, but rebuilds the structure, hierarchy, components and motion around them.

The app should feel like a **civic instrument**, not a dashboard:

- Calm under stress.
- One obvious next action on every screen.
- Motion that follows the finger and can be reversed.
- Depth from materials and type, not decoration.
- 911 and the right LGU desk always one step away.

The four product purposes remain the internal spine:

- **Information** — what is true and verified.
- **Discovery** — which facility offers the service I need.
- **Navigation** — how to get to its entrance.
- **Assistance** — what help and benefits are available.

They are not exposed as navigation categories. The citizen sees jobs, not the org chart.

---

## 2. Why now

The current app has strong bones:

- A coherent emerald/mint identity and a readable type scale.
- A verified facility record, a real care map and a GPS/puck engine.
- A floating bottom nav, a raised SOS action and a consistent card language.
- 16 passing widget tests and a clean analyzer.

The gaps are systemic:

- Motion is mostly fixed-duration; sheets are standard modals and cannot be grabbed or reversed.
- The chrome is opaque; hierarchy relies on gradients, shadows and ambient decoration.
- The Home map band, Map tab and facility map overlap without a clear division of labour.
- Profile has become a settings dump rather than a personal readiness surface.
- Assistance and saved care have no stable visual home; they appear as ad-hoc cards and flows.
- The presentation layer is screen-first, so every visual change is expensive and inconsistent.

A full redesign is the opportunity to fix the interaction model and the component system together, before the four-purpose domain refactor lands underneath.

---

## 3. Goals

1. **A clear primary loop:** find verified care → understand the service → route to the entrance → get assistance.
2. **A calmer visual system:** paper, ink, emerald as a signal, red only for danger, fewer decorative gradients and orbs.
3. **Fluid interaction:** springs, 1:1 tracking, interruptible sheets and map gestures, velocity handoff, meaningful haptics.
4. **A modern material hierarchy:** translucent chrome only where it floats over content; opaque reading surfaces.
5. **A personal readiness surface:** identity, emergency contacts, saved care, assistance and offline readiness in one legible place.
6. **A stable home for assistance and saved care:** an aid catalogue that can grow without another redesign.
7. **A presentation architecture that can survive the domain refactor:** design tokens, motion primitives, view models and components, with no domain logic in widgets.
8. **Proof on the target device:** 60 fps interactions on the Infinix X6525, no overflow at 360/390 dp, reduced-motion parity.

## 4. Non-goals

- Replacing the emerald/lime brand with a generic neutral Apple clone.
- Implementing the four-purpose domain architecture or new backend contracts.
- Implementing the full assistance programme rules, LGU approvals or disbursement.
- Redesigning the LGU web workspace in this phase.
- A new custom icon family; Material rounded icons remain.
- Dark mode in the first release. Tokens are structured to allow it later.
- Tablet-specific or desktop citizen layouts. The 620 dp max-width frame remains.
- Adding chat, turn-by-turn voice, payments, OCR or predictive triage.

## 5. Anti-goals

The redesign fails if:

- A critical action (911, SOS, route, call) takes more taps than before.
- Motion delays input, blocks a transition, or cannot be interrupted.
- The app looks fashionable but the care record becomes harder to scan.
- The emerald/verified language is lost and the product reads like a generic map app.
- Blur, shadows or animation cost frames on the target Android device.
- The UI rewrite forces domain or data changes that the four-purpose refactor will immediately undo.

---

## 6. Constraints

- Flutter, single citizen app; the installed Android app is citizen-only.
- The LGU workspace is a separate web build; it will inherit the system later.
- Current device: Infinix X6525, 720 × 1612 physical, 320 dpi; test at 360 and 390 dp.
- Mapbox and the existing puck engine remain; no map provider change.
- Existing demo data and flows remain usable during the transition.
- Current test suite must stay green or be deliberately updated with the new UI.
- The repository has no Git history today. Revert safety must be created before implementation.
- Full-screen `BackdropFilter` is not allowed; blur is reserved for floating chrome and sheets.
- The redesign must remain usable offline and with reduced motion.

---

## 7. Chosen approach

**C. Full UX + visual redesign.**

The alternatives were:

- **A. Fluid evolution** — keep the current IA and visual language, rebuild motion and materials. Lower risk, but leaves the settings-dump Profile, the overlapping Home/Map maps, and the ad-hoc assistance surfaces in place.
- **B. Apple-inspired visual reset** — neutral surfaces and system type. A strong look change, but it would discard the emerald/verified identity without fixing the flows.

C was chosen because the product’s next step is not just feel; it is clarity. The current screens were built feature by feature. A full pass is the chance to make one coherent instrument, then let the four-purpose modules land beneath a stable presentation layer. The user has explicitly accepted the revert risk.

---

## 8. Experience principles

Translated from Apple’s fluid-interface and design-foundation guidance to Flutter:

1. **Response before decoration.** Press feedback starts on touch-down. No transition blocks input.
2. **Direct manipulation.** Sheets, map camera, carousels and the nav control track the finger 1:1.
3. **Interruptibility.** Every gesture-driven animation can be grabbed and reversed from its current on-screen value.
4. **Momentum and velocity handoff.** Release velocity carries into the spring; flings project to a detent.
5. **Spatial consistency.** A sheet enters and leaves on the same edge; a facility card expands from its card, not from nowhere.
6. **Material hierarchy.** Chrome floats; content reads. Never stack a light translucent surface on another.
7. **Restraint.** Remove ambient orbs, redundant maps and decorative motion. One signal colour per state.
8. **Craft.** Every spacing, radius, tracking and timing value is deliberate and consistent.
9. **Agency and forgiveness.** Destructive or costly actions are reversible or confirmed; SOS has a short cancel window without delaying the call.
10. **Accessibility is the design.** Dynamic Type, reduced motion, reduced transparency, high contrast and 48 dp targets are part of the component contract.

---

## 9. Information architecture

### 9.1 Navigation

Keep **four tabs plus SOS**. The purposes are internal, not tabs.

| Position | Label | Job |
|---|---|---|
| 1 | **Care** | What should I do now? Search, nearby verified care, service discovery, assistance entry |
| 2 | **Map** | Where exactly? Full map, filters, route to the entrance |
| 3 | **SOS** | Call 911 now |
| 4 | **Saved** | My short list: facilities, programmes, contacts |
| 5 | **You** | Identity, preferences, privacy, offline readiness |

Renames:

- **Home → Care.** Direct, specific, and aligned with the product.
- **Profile → You.** Personal, not administrative.
- **Saved** stays. It is already specific and familiar.

**Why not a tab per purpose:** citizens do not think in information/discovery/navigation/assistance. They think “I need care,” “where,” “how do I get there,” “what help can I get.” The nav mirrors those jobs. Assistance lives in Care, Saved, and You.

### 9.2 Screen ownership

| Surface | Owns | Does not own |
|---|---|---|
| Care | Nearby care, search, service filters, assistance entry | Full map exploration, settings |
| Map | Full map, categories, entrance route preview | Identity, saved library |
| Saved | Facilities, programmes, contacts | Discover new care |
| You | Identity, preferences, privacy, offline status | LGU tools, clinical records |
| SOS | Call 911, nearest facility | Forms and request states |
| Assistance | Programme catalogue, eligibility, requirements, how to apply | Application review or status |
| Facility record | One verified facility, services, provenance, actions | Directory |
| Route | Entrance, road distance, ETA, instructions | Vehicle or response positions |

### 9.3 Navigation behaviour

- Tab switches use a short spring fade/slide; each tab preserves scroll position.
- Re-tapping the active tab scrolls to top.
- The SOS action is always central, raised, and reachable with one thumb.
- Deep links to a facility or programme open the owning screen with a back stack
  to its tab.
- The back gesture never exits a flow mid-edit; it returns one step, with a
  confirm only for discarding a draft.

---

## 10. Core journeys

### 10.1 Emergency

1. Citizen opens the app; **SOS** is visible without navigation.
2. SOS shows a plain **Call 911** action and the nearest verified ER.
3. `tel:911` opens the device dialler with a short confirmation only.
4. The screen may also show saved emergency contacts.
5. There is no form after the call, no request received state, no assignment, no
   ETA, and no response timeline.

### 10.2 Find care now

1. **Care** shows the map around the citizen and a spring sheet with ranked care.
2. Search by facility, service or need; filters for open now, ER, 24/7, service.
3. The ranking explains itself: “Best for chest pain,” “ER now,” “Closest open,” “Verified entrance.”
4. Selecting a facility expands a card into the **Facility record** with a shared-element transition.
5. **Route** opens a sheet with distance, ETA, entrance, route preview and a single **Start** action.
6. If routing fails, the app says so; it never draws a fake path or labels a
   straight line as road distance.

### 10.3 Get assistance

1. **Care** and **You** expose **Help & benefits**.
2. The catalogue lists LGU, City Health, CSWDO, DSWD/AICS, PhilHealth, PCSO and barangay programmes with eligibility, requirements, office, coverage, and last-checked date.
3. Filters cover category, agency, location, eligibility, requirements, and trust state.
4. Each programme detail explains who may qualify, what to bring, where to go, and whom to contact.
5. The citizen applies through the responsible agency using its official process.
   EmergenC does not receive, review, approve, or track the application.
6. **Saved → Assistance** holds programmes the citizen wants to revisit.

### 10.4 Personal readiness

1. **You** opens with the identity summary and a clear “what to do next.”
2. Preferences, privacy, offline pack, and account controls are grouped by job, not by data type.
3. “Share card” produces a consented, redacted contact card for family or an
   emergency contact.
4. Offline readiness is visible and one tap from the home of the app.

---

## 11. Visual system — “Civic Calm”

A new system built from the existing brand, not a replacement of it. Emerald remains the signal of verified care; it is no longer the wallpaper.

### 11.1 Colour

| Token | Value | Use |
|---|---|---|
| `canvas` | `#F5F7F4` | Page base, warm paper |
| `surface` | `#FFFFFF` | Reading cards, sheets |
| `surfaceMuted` | `#EFF4F0` | Inset groups, inactive chips |
| `ink` | `#0B1F16` | Primary text |
| `inkSecondary` | `#34483C` | Strong secondary |
| `muted` | `#5F7268` | Supporting copy |
| `line` | `#E1E9E3` | Hairlines |
| `emerald` | `#0A6B3D` | Verified, primary care signal |
| `emeraldSoft` | `#E7F4EC` | Selected and verified surfaces |
| `lime` | `#C7F26A` | Ready, action highlight; sparing |
| `red` | `#D92D20` | SOS, critical only |
| `amber` | `#B45309` | Pending, caution |
| `blue` | `#1D4ED8` | En route / responding |

Rules:

- Red is never decoration.
- Lime is never body text.
- Gradients are limited to one soft ambient wash and the SOS panel; cards are mostly solid.
- Verified state always pairs an icon with the word “verified” or a provenance line.
- Contrast target: WCAG AA 4.5:1 for body, 3:1 for large text and controls.

### 11.2 Typography

Keep **Plus Jakarta Sans** for display/headings and **Inter** for body and controls. Increase the base reading size and tighten the large sizes.

| Role | Family | Size / line | Weight | Tracking |
|---|---|---|---|---|
| Display | PJS | 34 / 38 | 800 | −1.4 |
| H1 | PJS | 28 / 32 | 800 | −1.0 |
| H2 | PJS | 22 / 27 | 800 | −0.6 |
| H3 | PJS | 17 / 23 | 800 | −0.3 |
| Title | PJS | 15 / 20 | 700 | −0.1 |
| Body | Inter | 15 / 22 | 500 | 0 |
| Body strong | Inter | 15 / 21 | 600 | 0 |
| Caption | Inter | 12 / 17 | 500 | +0.1 |
| Label | Inter | 11 / 14 | 700 | +0.2 |
| Eyebrow | Inter | 10.5 / 13 | 800 | +1.4 |

Rules:

- Minimum meaningful text: 11.5 dp; 12 dp for captions where space allows.
- Use weight, not size alone, for hierarchy.
- Support Dynamic Type; layouts use `MediaQuery.textScaler` and flexible rows, not fixed heights around text.
- Never set a single global `letterSpacing`; tracking changes with size.

### 11.3 Spacing, radius, elevation

- Spacing scale: 4, 8, 12, 16, 20, 24, 32, 40.
- Gutters: 20; section gaps: 24–28.
- Cards: radius 20, padding 16–18; hero: radius 26–28; sheets: radius 28 top.
- Pills: fully rounded.
- Hairlines: 1 px `line`; use borders instead of heavy shadows on reading cards.
- Elevation: `soft` for cards, `panel` for floating controls, `float` for nav/sheets only.
- Shadows are green-black, low opacity; no black drop shadows.

### 11.4 Materials

- Floating nav, sheets and the map overlay header use a translucent surface: `rgba(255,255,255,0.72)` + blur 20 + saturation 1.2, with a 1 px bright top edge.
- Reading cards remain opaque white. Never put a translucent card over a translucent background.
- The collapsing facility header materializes with blur and scale together, not just opacity.
- On Android, blur is limited to nav, sheet, and one header. Test frame time; fall back to opaque if the device drops frames.
- Scroll edge effects replace hard header dividers: a short gradient/blur mask only where floating chrome overlaps content.

### 11.5 Iconography and imagery

- Material Icons Rounded remains the icon family; 24 dp grid, 2 dp stroke equivalence, filled for active states.
- One icon per action; no icon-only buttons without a semantic label.
- Map is content, not wallpaper. Reduce map labels and control clutter; pins carry facility type and verified state.
- Lottie is reserved for empty, success and the splash; no decorative loops inside working screens.
- Photography is not introduced in this phase.

---

## 12. Motion and interaction system

### 12.1 Spring tokens

Use Flutter `SpringSimulation`/`AnimationController.animateWith`, not fixed durations, for anything a finger touches.

| Token | Behaviour | Typical use |
|---|---|---|
| `settle` | Critically damped, ~0.35 s response | Sheets, page content, nav indicator |
| `momentum` | Slightly under-damped, ~0.35 s | Fling release, carousel snap |
| `snap` | Critically damped, ~0.22 s | Segment selection, chip selection |
| `press` | 0.97 scale on down, spring back | Cards, buttons, nav |

Rules:

- Interrupt from the presentation value, never the target.
- Carry release velocity into the spring.
- Project fling landing with the exponential-decay model, then snap to the nearest detent.
- Page transitions: 280 ms spring/fade with a 0.99 → 1 scale; no bounce.
- Tab switches: 220–260 ms fade/slide; the outgoing tab keeps its scroll.
- No animation on critical status text, ETA numbers, or the SOS countdown beyond a simple fade.

### 12.2 Gestures

- **Sheets:** custom detent sheet with peek/medium/expanded; 1:1 drag; drag handle; content scroll takes over at expanded; backdrop dims progressively; dismiss on velocity.
- **Map:** 1:1 pan/zoom with momentum and rubber-band at bounds; route preview fits with a spring; camera follow can be interrupted; map gestures and sheet drag arbitrate by axis.
- **Carousel:** 1:1 horizontal tracking, velocity projection, snap to card.
- **Tabs:** tappable; swipe-between-tabs is not introduced (conflicts with map and horizontal carousels).
- **SOS:** Call 911 opens the dialler immediately; there is no countdown, cancel state, or request state.
- **Press:** feedback on pointer-down; cancel by dragging away and back.

### 12.3 Haptics

- Light: tab change, segment change, chip select, sheet detent.
- Medium: save, route start, copy/share.
- Heavy: Call 911 tapped.
- None on scroll, map pan, or every card press.
- Respect the user’s haptics setting.

### 12.4 Reduced motion and transparency

- `MediaQuery.disableAnimations` / accessible navigation: replace slides, springs and parallax with 120 ms cross-fades; no overshoot.
- Reduced transparency: opaque nav/sheets, no blur.
- High contrast: near-solid surfaces and stronger borders.
- No full-viewport moving background; the ambient wash is static or extremely slow and removed under reduced motion.

---

## 13. Component system

Build a small, deep component kit in `widgets/` and `theme/`:

- `EcScaffold` — canvas, ambient wash, safe area, scroll edge.
- `EcLargeHeader` — collapsing title, eyebrow, actions, material transition.
- `EcBottomNav` — material pill, spring indicator, raised SOS.
- `EcSheet` — detents, drag, backdrop, sticky header, scroll handoff.
- `EcCard` — opaque reading surface, optional press/hero.
- `EcActionDock` — 1–3 primary actions, anchored to the bottom of a detail screen.
- `EcButton` — filled/tonal/ghost/plain, 52 dp, loading, icon alignment.
- `EcSegmented` — sliding selection spring, counts.
- `EcField` — 52 dp, label, helper, error; no floating-label puzzle.
- `EcListGroup` — inset grouped rows, separators, chevrons, switches.
- `EcStatus` — verified, open, en route, pending, critical with consistent icon + word.
- `EcMapChrome` — floating search, filters, accuracy, recenter.
- `EcSosPanel` — critical surface, Call 911.
- `EcMotion` — spring specs, page transition, pressable, reveal.

Every component documents its focus/semantics, tap target, text-scale behaviour and reduced-motion behaviour.

---

## 14. Screen redesigns

### 14.1 Care (Home)

- Map-led, not form-led: a map band showing the citizen and verified nearby care.
- Floating header: location, greeting, search, filter; materialises on scroll.
- Bottom sheet with detents:
  - Peek: nearest option.
  - Medium: ranked care, categories, assistance entry.
  - Expanded: full list with filters.
- “Help & benefits” entry is a single calm card, not a dashboard.
- Remove the fixed ticker, duplicated stat pills and decorative ambient inside the sheet.
- Primary actions: Search, SOS, nearest facility.

### 14.2 Map

- Full-screen map; floating search and filter chips; no header block.
- Detent sheet with categories, results carousel, and route preview.
- “Right care now” toggle explains ranking; nearest/open/ER modes.
- Route preview: origin/destination, ETA, entrance, steps, Start; share ETA.
- Recenter and accuracy controls are minimal; map gestures are never blocked by the sheet.
- Offline: cached last view and a clear “map may be stale” state.

### 14.3 Facility record

- Collapsing hero: facility name, verified stamp, address, open state.
- Map with plotted entrance and route; no separate map card duplication.
- Action dock: Call, Route, Save, Share.
- Sections: live status, services and capability, hours/contact, public information, provenance.
- Provenance is visible, not buried; “why this is verified” is one tap.
- Card → record shared-element transition for continuity.

### 14.4 Saved

- Keep the identity hero but make it a readiness summary, not a vanity metric.
- Sticky segmented control: Facilities / Programmes / Contacts.
- Facility cards show live distance, open state, verified badge and primary marker.
- Programmes expand into assistance detail; no application tracker.
- Contacts: personal and verified hotlines, one tap to call.
- Offline pack and privacy note at the bottom, compact.

### 14.5 You (Profile)

- Identity hero with completeness and the next best action.
- Grouped by job:
  1. **Ready for an emergency** — emergency contacts, share card, Call 911.
  2. **Saved & assistance** — saved facilities, saved programmes, preferences.
  3. **Offline & privacy** — offline pack, what is shared, data controls.
  4. **Preferences** — language, haptics, text size, contrast, motion.
- Remove demo switches and settings that do not affect the citizen experience.
- The page reads as a personal readiness record, not a control panel.

### 14.6 SOS

- Full-screen, high-contrast, minimal.
- One primary action: **Call 911**.
- Nearest verified ER and saved emergency contacts as secondary links.
- No request form, no consent-to-share flow, no response thread.
- 911 is never hidden behind a form.

### 14.7 Help & benefits (assistance)

- Search by need; programme cards with eligibility, requirements, coverage, office, application location, source, and last-checked date.
- Filters for category, agency, location, eligibility, requirements, and trust state.
- Detail explains who may qualify, what to bring, where to go, and whom to contact.
- The citizen applies through the responsible agency using its official process.
- No application submission, review, decision, or processing inside EmergenC.
- LGU management is the web Assistance tab; the citizen UI does not expose LGU tools.

### 14.9 LGU web (later phase)

The LGU web inherits the tokens, type scale, motion rules and component language, but keeps its desktop workspace structure. It is not part of the first implementation slice.

---

## 15. Technical shape (presentation layer)

The redesign is presentation-only. It must not force the domain refactor or new backend contracts.

```text
theme/
  ec_tokens.dart        colour, space, radius, elevation
  ec_theme.dart         text theme, component themes
  ec_motion.dart        spring specs, durations, curves
widgets/
  ec_scaffold.dart
  ec_sheet.dart
  ec_nav.dart
  ec_buttons.dart
  ec_fields.dart
  ec_lists.dart
  ec_status.dart
  ec_map_chrome.dart
  ec_sos_panel.dart
  motion/
    ec_pressable.dart
    ec_reveal.dart
    ec_detent_sheet.dart
    ec_page_transition.dart
citizen/
  care_screen.dart      renamed Home
  map_screen.dart
  saved_screen.dart
  you_screen.dart       renamed Profile
  sos_screen.dart
  facility_screen.dart
  assistance_screen.dart
```

Rules:

- Screen widgets consume immutable view models; no domain calls inside `build`.
- No direct `SharedPreferences` or map HTTP in widgets; keep existing services behind interfaces during the transition.
- Motion lives in shared primitives; screens do not invent durations.
- One `EcTokens` source for colour, type, spacing, radius and motion.
- `BackdropFilter` is isolated in `EcMaterial` and limited to nav/sheet/header.
- Hero transitions and map/sheet gestures need explicit test coverage and a reduce-motion fallback.

---

## 16. Phasing

**Phase 0 — Foundation and revert safety**

- Initialize local Git (no repo today); baseline commit/tag `pre-ui-v2`; branch `ui-v2`; keep the current APK and source zip.
- Land tokens, typography, colour, motion kit and core components behind the new branch.
- Build the component gallery/demo screen.

**Phase 1 — The critical loop**

- Care (Home), Map, SOS, bottom nav, sheet system, route surface.
- Device review at 360/390 dp; performance and gesture checks.

**Phase 2 — Personal surfaces**

- Facility record, Saved, You (Profile), emergency contacts/preferences/offline/privacy.
- Preserve all existing content and actions.

**Phase 3 — Assistance and saved care**

- Assistance catalogue, eligibility reference, and programme detail (UI shell, demo data); Saved → Programmes.
- Feature rules/backends remain a separate project.

**Phase 4 — LGU web**

- Apply the design system to the LGU workspace; desktop-first, no citizen nav.

Each phase ends with analyze, tests, device screenshots and a decision to continue or revert.

---

## 17. Revert strategy

The repository has no Git history. Before any implementation:

1. `git init` in the workspace.
2. Commit the current tree as `pre-ui-v2` and tag it.
3. Create `ui-v2`.
4. Preserve the current release APK and a source ZIP.
5. Never delete old screens in Phase 0–1; new components can replace them incrementally.
6. If Phase 1 fails review, `git checkout pre-ui-v2` restores the app exactly.

A runtime feature flag for two full UIs is not planned; maintaining two shells is more expensive than reverting a branch.

---

## 18. Quality gates

Before a phase is accepted:

- `flutter analyze` clean.
- All existing tests pass or are deliberately updated for the new UI.
- New widget tests cover the nav, sheet detents, Call 911, route start and the assistance detail.
- No overflow at 360, 390 and 620 dp widths; text scale 1.0 and 1.3.
- Reduced motion: no spring overshoot, no parallax, no auto-playing decorative motion.
- Reduced transparency: opaque chrome, no blur.
- Contrast AA for body and controls; SOS and critical status are unmistakable.
- 60 fps target on the Infinix X6525 for map pan, sheet drag and tab change; blur limited.
- One-tap access to 911/SOS from every primary tab.
- Device screenshots reviewed for Home/Care, Map, SOS, Facility, Saved and You.

---

## 19. Decisions made, and what is left

**Decisions made in this document**

- Approach C: full UX + visual redesign.
- Brand evolution, not replacement: Civic Calm with emerald as signal.
- Four tabs + SOS: Care, Map, Saved, You.
- Map-led Care with a detent sheet; Map is full exploration/routing.
- Assistance lives in Help & benefits and You, with Saved → Programmes.
- Keep Material Rounded icons and the existing LGU-verified language.
- Presentation-layer redesign only; no domain/API changes in this project.
- Citizen app first; LGU web later.
- Git baseline and branch for revert safety.

**Left to the builder**

- Exact spring constants and gesture thresholds, tuned on the device.
- Specific hero/shared-element implementation details.
- Component file splits and test organisation.
- The exact copy for empty, loading, offline and error states within the specified voice.
- Whether scroll-edge blur is one layer or a gradient on low-end devices.
- The final split of the assistance UI shells into routes versus sheets.

---

## 20. Risks

| Risk | Mitigation |
|---|---|
| Blur costs frames on Android | Limit to nav/sheet/header; measure; opaque fallback |
| Map + sheet gesture conflict | Axis-aware gesture arena; test on device; sheet grabber priority |
| Full IA change confuses existing users | Keep SOS, direct labels, search; onboarding hints; familiar card language |
| Scope creep into assistance features | UI shells only; feature rules are a separate design |
| No Git → bad revert | Phase 0 baseline/tag/branch before code |
| Tests become stale | Update tests with each phase; add component tests |
| Brand dilution | Emerald/verified language retained; red reserved; no generic Apple clone |
| Mapbox/token/network failure | Offline entrance cards, stale states, call fallback |

---

## 21. Approval

This document proposes a full citizen UI redesign. It is not an implementation plan. After approval, the next step is a written implementation plan (phase by phase) and then execution on the `ui-v2` branch, with the current app recoverable at `pre-ui-v2`.
