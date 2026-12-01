---
name: Civic Health & Triage
colors:
  surface: '#e8ffee'
  surface-dim: '#c9e0cf'
  surface-bright: '#e8ffee'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#e2f9e8'
  surface-container: '#dcf4e3'
  surface-container-high: '#d7eedd'
  surface-container-highest: '#d1e8d8'
  on-surface: '#0c1f15'
  on-surface-variant: '#3f4941'
  inverse-surface: '#213529'
  inverse-on-surface: '#dff7e6'
  outline: '#6f7a70'
  outline-variant: '#bec9be'
  surface-tint: '#0d6c3e'
  primary: '#00512c'
  on-primary: '#ffffff'
  primary-container: '#0a6b3d'
  on-primary-container: '#93e9af'
  inverse-primary: '#84d8a0'
  secondary: '#006d36'
  on-secondary: '#ffffff'
  secondary-container: '#7ffba3'
  on-secondary-container: '#00743a'
  tertiary: '#374c00'
  on-tertiary: '#ffffff'
  tertiary-container: '#4a6600'
  on-tertiary-container: '#bbe55f'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#9ff5ba'
  primary-fixed-dim: '#84d8a0'
  on-primary-fixed: '#00210f'
  on-primary-fixed-variant: '#00522d'
  secondary-fixed: '#7ffba3'
  secondary-fixed-dim: '#62de8a'
  on-secondary-fixed: '#00210c'
  on-secondary-fixed-variant: '#005227'
  tertiary-fixed: '#c7f16a'
  tertiary-fixed-dim: '#abd550'
  on-tertiary-fixed: '#141f00'
  on-tertiary-fixed-variant: '#384e00'
  background: '#e8ffee'
  on-background: '#0c1f15'
  surface-variant: '#d1e8d8'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 40px
    fontWeight: '800'
    lineHeight: 48px
    letterSpacing: -0.03em
  headline-xl-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '800'
    lineHeight: 40px
    letterSpacing: -0.025em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0em
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0em
  body-sm:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
    letterSpacing: 0.005em
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.04em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-tablet: 1.25rem
  gutter-desktop: 1.5rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1.25rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes a clinical, reassuring, and authoritative civic public health interface designed strictly for citizen utility. The aesthetic balances civic reliability with urgent triage clarity, presenting verified Local Government Unit (LGU) data without friction, decoration, or sensory overload.

### Design Principles
- **Clinical Calm:** Palettes and structural densities favor stability over stimulation. High-stress emergency contexts demand soothing, clean surfaces that reduce cognitive load.
- **Strictly Functional & Factual:** The interface operates as an immutable, verified record. Visual-first cards, direct status tags, and tactile routing information replace filler copy, marketing embellishments, decorative gradients, and emojis.
- **Uncompromised Legibility:** Every typography choice, border tint, and status pill is tuned to exceed WCAG AAA readability standards under outdoor ambient light and high-stress scenarios.
- **Organic Precision:** Generous curvatures paired with rigorous grid alignment ensure components feel approachable, human, and modern without sacrificing systematic authority.

## Colors

The system uses an exclusive light mode palette engineered around deep forest undertones and high-contrast accessibility. Dark mode is intentionally omitted to maintain consistent clinical verification across environmental conditions.

### Palette Architecture
- **Primary Canvas (`#F4F8F4`):** Soft, warm off-white canvas with an organic green tint that softens eye fatigue across extended viewing sessions.
- **Elevated Surfaces (`#FFFFFF`):** Pure clinical paper white for cards, panels, bottom sheets, and focal interactive containers.
- **Primary Ink (`#08170F`):** Deep forest-black offering maximum optical contrast for titles, primary data points, and critical notices.
- **Secondary Ink (`#34483C`):** Subdued slate-green for labels, metadata, supporting copy, and structural secondary icons.
- **Muted Ink (`#5F7268`):** Low-hierarchy tertiary tone reserved for timestamps, field labels, and non-actionable helper text.
- **Hairline Strokes (`#E1E9E3`):** Delicate, non-intrusive container borders separating pure white cards from the canvas.

### Functional Status System
- **Primary Action (`#0A6B3D`):** Institutional deep forest green applied to primary navigation states, active operational cards, and call-to-action triggers.
- **Verified / Open (`#16A356`):** Vibrant civic green designating live verified feeds, 24/7 facility access, and operational statuses.
- **Highlight Accent (`#C7F26A`):** High-visibility lime chip surface paired with `#08170F` ink for immediate visual triage, urgent service notices, or active route flags.
- **Caution / Limited (`#D97706`):** Amber designation for service capacity limitations, call-ahead warnings, and review notices.
- **Emergency / Urgent (`#DC2626`):** Critical clinical red strictly reserved for severe triage levels, immediate 911/emergency triggers, and critical hazards.

## Typography

Typography prioritizes direct scanning efficiency through a dual-type architecture:

- **Display & Headlines (Plus Jakarta Sans):** Deployed for all page headers, facility names, and prominent numerical indicators. Rendered in bold (`700`) and extrabold (`800`) weights with tight negative tracking (`-0.01em` to `-0.03em`) to deliver immediate visual weight.
- **Civic Body & Status Micro-copy (Inter):** Deployed for situational reports, address details, triage instructions, and metadata. Inter provides neutral, unskewed horizontal proportions, open apertures, and distinct numeral forms essential for vital contact and routing data.

### Hierarchy & Scaling Rules
- Mobile contexts clamp `headline-xl` to `32px` to prevent awkward line breaks in dense municipal facility titles.
- All badge metrics and chip text utilize `label-md` or `label-sm` with slight positive tracking (`0.02em` to `0.04em`) to ensure legibility when surrounded by solid or tinted pill backgrounds.
- Tabular figures (`tnum`) should be enabled for waiting times, bed occupancy counters, and distances.

## Layout & Spacing

The layout follows a fluid-column system designed primarily around mobile-first emergency accessibility, scaling upward cleanly for tablet dispatch and desktop administrative viewing.

### Grid & Margins
- **Mobile (<640px):** 4-column fluid layout with `1rem` (16px) margins and gutters. Maximum screen space is allocated to primary card surfaces, positioning vital actionable buttons within thumb reach.
- **Tablet (640px - 1023px):** 8-column layout with `1.5rem` (24px) margins and `1.25rem` (20px) gutters. Splits map view and record feed into balanced side-by-side or stacked views.
- **Desktop (≥1024px):** 12-column layout with `2.5rem` (40px) outer margins, max content width constrained to `1280px` to maintain comfortable line lengths and structured dashboard cards.

### Layout Rules
- **Safe Area Insets:** Fixed bottom action bars, emergency call trays, and bottom sheets must incorporate environmental safe-area padding (`env(safe-area-inset-bottom)` + `1rem`).
- **Rhythm & Vertical Flow:** Section stacks strictly adhere to multiples of 4px. Related micro-elements (chips, labels) use `space-xs` and `space-sm`, inter-card spacing utilizes `space-md` to `space-lg`, and major contextual sections separate via `space-xl`.

## Elevation & Depth

Visual hierarchy uses physical sheet elevations, delicate bounding hairlines, and soft botanical-tinted shadows to convey depth without harsh contrast.

### Elevation Tiers
- **Tier 0 (Base Canvas):** Background `#F4F8F4`. Flat, un-elevated substrate.
- **Tier 1 (Surface Cards & Lists):** Pure white surfaces (`#FFFFFF`) framed with a `1px` solid border in `#E1E9E3`. Elevation is reinforced through an ambient forest-tinted shadow: `0 4px 16px -2px rgba(10, 107, 61, 0.04)`.
- **Tier 2 (Floating Status Trays & Interactive Highlights):** Elevated action triggers, search panels, and hovered cards: `0 8px 24px -4px rgba(10, 107, 61, 0.07)`, framed by `#E1E9E3`.
- **Tier 3 (Modals & Bottom Action Sheets):** Triage sheets, route details, and alert dialogs resting at `0 16px 40px -8px rgba(8, 23, 15, 0.12)`.
- **Emergency Overlay:** Critical full-screen notifications introduce a semi-translucent backdrop (`rgba(8, 23, 15, 0.60)`) paired with Tier 3 elevation to focus attention.

No pure neutral black (`rgba(0, 0, 0, ...)`) shadows are permitted; all shadows must carry the dark forest base hue (`#08170F` or `#0A6B3D`) to preserve environmental warmth.

## Shapes

The design system embraces an organic, non-clinical geometry that removes clinical sterility while avoiding casual or cartoonish forms. Sharp 90-degree corners are strictly prohibited across all visual containers.

### Curvature Hierarchy
- **Cards & Major Content Blocks:** Radii of `20px` to `24px` (`rounded-xl`).
- **Bottom Sheets, Overlays & Drawers:** Radii of `28px` to `32px` on exposed top corners.
- **Primary & Secondary Action Buttons:** Distinct `16px` curvature (`rounded-lg`) to preserve button tactility and thumb anchoring.
- **Status Badges, Chips & Triage Pills:** Full `9999px` circular capsules.
- **Input Fields & Search Bars:** `16px` internal radius matching primary action controls.

## Components

### Buttons & Interactive Triggers
- **Primary Action (Call/Navigate/Dispatch):** Solid `#0A6B3D` fill, pure `#FFFFFF` label, `16px` border-radius, minimum touch target height of `52px`. Active state transitions to `#085430`.
- **Secondary Action:** Pure `#FFFFFF` background with `1px` `#E1E9E3` border, `#08170F` ink.
- **Emergency Trigger (911 / Immediate Triage):** High-alert `#DC2626` background, `#FFFFFF` text, `16px` border-radius. Accompanied by haptic cues where supported.

### Status Chips & Verification Badges
- **Shape & Metric:** Full capsule (`9999px`), vertical padding `4px`, horizontal padding `12px`, typography `label-sm`.
- **Verified / Operational:** `#16A356` at 12% opacity background, solid `#0A6B3D` ink, leading 6px pulsing dot.
- **Urgent Highlight:** Solid `#C7F26A` background, `#08170F` ink.
- **Capacity / Deadline:** `#D97706` at 12% opacity background, `#B45309` ink.
- **Emergency / Out of Service:** `#DC2626` at 12% opacity background, `#DC2626` ink.

### Facility & Triage Cards
- **Construction:** Background `#FFFFFF`, border `1px solid #E1E9E3`, border-radius `24px`, padding `20px`.
- **Header Structure:** Facility name in `headline-sm` with right-aligned status chip.
- **Data Attributes:** Two-column visual layout for operating hours, current capacity, and direct distance (in kilometers).
- **Interactive Footer:** Clear, full-width action tray containing direct contact and routing triggers.

### Form Inputs & Search Fields
- **Search Shell:** `#FFFFFF` background, `1px solid #E1E9E3`, `16px` border-radius, leading search icon in `#5F7268`.
- **Focus State:** Stroke sharpens to `1.5px solid #0A6B3D` with a subtle outline glow `rgba(10, 107, 61, 0.15)`.

### Step Sequences & Civic Progress
- **Route & Triage Steps:** Vertical timeline using a `2px` solid `#E1E9E3` line connecting numbered step badges (`28px` circular nodes). Active or completed steps switch to `#0A6B3D` with white numerical glyphs.