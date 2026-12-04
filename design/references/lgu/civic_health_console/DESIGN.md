---
name: Civic Health Console
colors:
  surface: '#f9f9ff'
  surface-dim: '#cfdaf2'
  surface-bright: '#f9f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f0f3ff'
  surface-container: '#e7eeff'
  surface-container-high: '#dee8ff'
  surface-container-highest: '#d8e3fb'
  on-surface: '#111c2d'
  on-surface-variant: '#3f4941'
  inverse-surface: '#263143'
  inverse-on-surface: '#ecf1ff'
  outline: '#6f7a70'
  outline-variant: '#bec9be'
  surface-tint: '#0d6c3e'
  primary: '#00512c'
  on-primary: '#ffffff'
  primary-container: '#0a6b3d'
  on-primary-container: '#93e9af'
  inverse-primary: '#84d8a0'
  secondary: '#006c49'
  on-secondary: '#ffffff'
  secondary-container: '#6cf8bb'
  on-secondary-container: '#00714d'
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
  secondary-fixed: '#6ffbbe'
  secondary-fixed-dim: '#4edea3'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#005236'
  tertiary-fixed: '#c7f16a'
  tertiary-fixed-dim: '#abd550'
  on-tertiary-fixed: '#141f00'
  on-tertiary-fixed-variant: '#384e00'
  background: '#f9f9ff'
  on-background: '#111c2d'
  surface-variant: '#d8e3fb'
typography:
  display-hero:
    fontFamily: Plus Jakarta Sans
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.025em
  display-hero-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 30px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: -0.005em
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0em
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
    letterSpacing: 0.005em
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.03em
  code-mono:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: -0.01em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.5rem
  gutter-mobile: 1rem
  margin: 2rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system powers an institutional-grade municipal health management and verification console for Local Government Units (LGU). The interface bridges civic governance and clinical rigor, conveying trust, velocity, and uncompromised precision. 

The aesthetic is grounded in modern enterprise SaaS (Linear-meets-Stripe) tailored for high-stakes public health operations. It balances clean institutional authority with frictionless digital workflow ergonomics:
- **Tone:** Authoritative, luminous, responsive, and clinical yet distinctly human.
- **Visual Movement:** Refined Modern Utility—pairing crisp geometric typography with soft ambient mesh atmospheres, hairline structural boundaries, and tactile micro-surfaces.
- **Key Tenet:** High information density without visual clutter. Data is structured through deliberate hierarchy, status-forward micro-pills, and modular elevated cards rather than monolithic tables and dense text fields.

## Colors

The palette balances municipal stature with crisp clinical feedback:
- **Primary (`#0A6B3D` - Deep Civic Emerald):** Serves as the bedrock color for top-level brand actions, critical municipal authentication, active navigation anchors, and primary CTA buttons.
- **Secondary (`#10B981` - Vivid Emerald):** Drives inline positive feedback, active validation ticks, healthy vital metrics, and interactive hover shifts.
- **Tertiary (`#C7F26A` - Energetic Mint):** Used selectively as a luminous high-visibility accent—for badges, focus highlights, live indicator pings, and secondary interactive calls.
- **Warning Alert (`#F59E0B` - Warm Amber):** Reserved for verification warnings, pending municipal clearances, and triage flags.
- **Error Flag (`#EF4444` - Crimson):** Reserved strictly for revoked records, biometric mismatches, and severe health escalations.
- **Neutrals & Surfaces:** Deep slate typography (`#0F172A` and `#475569`) layered on clean pure white surfaces (`#FFFFFF`) against an ambient tinted canvas gradient running subtly from `#F6FAF7` to `#EEF6F0`. Structural hairline borders utilize `#E5EBE6`.

## Typography

Typography prioritizes rapid clinical parsing, verified data recognition, and operational speed. Plus Jakarta Sans provides crisp tall x-heights, open apertures, and balanced geometric proportion.

- **Numerics & Identification:** Citizen identification numbers, philhealth IDs, lot numbers, and biometric timestamps must render using `code-mono` (JetBrains Mono) or tabular numeric figures (`font-variant-numeric: tabular-nums`) to prevent horizontal misalignment in verification queues.
- **Labels & Microcopy:** Status pills and verification indicators use `label-sm` with tight tracking and uppercase transforms to optimize peripheral recognition by triage officers.
- **Hierarchy Enforcers:** Never use raw bold on large paragraphs. Section headings utilize semi-bold and tight letter-spacing for sharp optical weight.

## Layout & Spacing

The system implements a fluid 12-column grid system bounded inside a maximum viewport container of `1600px` for high-density desktop monitoring, while scaling smoothly down to single-column workflows for mobile field inspection devices.

- **Rhythm Base:** Strict 4px/8px incremental grid. All visual gaps and paddings resolve directly to 4px multiples.
- **Breakpoints:**
  - `Desktop (>= 1280px)`: 12 columns, `gutter: 1.5rem` (24px), `margin: 2rem` (32px). Fixed navigation rail (260px) paired with fluid multi-column inspection desks.
  - `Tablet (768px - 1279px)`: 8 columns, `gutter: 1.25rem` (20px), `margin: 1.5rem` (24px). Sidebar collapses to an icon drawer; split inspection panels collapse to stacked master-detail views.
  - `Mobile (< 768px)`: 4 columns, `gutter: 1rem` (16px), `margin: 1rem` (16px). Cards reflow to full width; verification queues turn into swipeable verification cards with fixed bottom action anchors.
- **Density Controls:** Administrative verification tables allow toggleable vertical compactness (40px row height for rapid scanning, 56px standard for review).

## Elevation & Depth

Visual depth avoids generic heavy drop shadows in favor of ambient multi-tiered illumination that replicates elevated white acrylic surfaces over a soft tinted background:

- **Surface Baseline (`Level 0`):** Canvas gradient mesh (`#F6FAF7` to `#EEF6F0`). Completely un-elevated.
- **Card Tier (`Level 1`):** Default card and table container state. Pure white fill (`#FFFFFF`), bounded by a delicate hairline border (`1px solid #E5EBE6`), lifted by a double-compound shadow:
  - Micro-ambient: `0 1px 3px rgba(10, 107, 61, 0.04)`
  - Atmospheric diffusion: `0 10px 25px -5px rgba(0, 0, 0, 0.04)`
- **Interactive Hover / Focus (`Level 2`):** Triggered when table rows or cards enter an active review or inspection state:
  - `0 4px 6px -1px rgba(10, 107, 61, 0.06), 0 14px 30px -4px rgba(0, 0, 0, 0.06)`
  - Hairline border transitions to `#CBE0D1`.
- **Floating Overlays & Drawers (`Level 3`):** Verification flyouts, modal dialogs, and slide-in patient case charts:
  - `0 20px 40px -10px rgba(15, 23, 42, 0.12), 0 1px 3px rgba(10, 107, 61, 0.08)`
  - Paired with a delicate backdrop blur (`backdrop-filter: blur(8px); background-color: rgba(246, 250, 247, 0.75)`).

## Shapes

The geometric architecture pairs precise modern structure with humanized softness:
- **Primary Buttons & Form Inputs:** Set strictly to `12px` (0.75rem) border radius, giving an approachable, modern SaaS feel without looking toy-like.
- **Cards, Containers, & Panels:** Configured with `16px` to `20px` (1rem to 1.25rem) radius (`rounded-lg` to `rounded-xl`). Internal elements maintain a concentric nested radius rule (subtract 4px–8px from container radius).
- **Status Pills & Micro Badges:** Full-pill geometry (`9999px`) to immediately distinguish administrative metadata and live statuses from actionable rectangular buttons.
- **Hairline Outlines:** All borders maintain a consistent `1px` thickness using high-luminosity slate/emerald blends (`#E5EBE6`). No heavy borders allowed.

## Components

### Buttons
- **Primary Action:** Solid Deep Civic Emerald (`#0A6B3D`), text `#FFFFFF`, 12px corner radius, height 40px (padding: `0 18px`). Subtle inner top highlight (`inset 0 1px 0 rgba(255,255,255,0.18)`). On hover, background shifts to `#0D7E48` with ambient emerald bloom.
- **Secondary / Ghost:** Pure white `#FFFFFF` surface, hairline border `#E5EBE6`, text `#1E293B`. Hover shifts surface to `#F6FAF7` and border to `#CBE0D1`.
- **Tertiary Accent (High-Priority Flag):** Solid `#C7F26A` background, text `#0A6B3D` (bold weight), designed for primary verification confirmations.

### Status Pills & Badges
- **Verified / Clear:** Tinted emerald background (`#E8F7ED`), text `#0A6B3D`, border `1px solid rgba(16, 185, 129, 0.2)`. Features a 6px vibrant glowing green circular indicator dot.
- **Pending Review:** Warm amber background (`#FEF3C7`), text `#B45309`, border `1px solid rgba(245, 158, 11, 0.25)`.
- **Escalated / Quarantined:** Crimson wash (`#FEE2E2`), text `#B91C1C`, border `1px solid rgba(239, 68, 68, 0.2)`.

### Form Fields & Inputs
- **Base Style:** Height 42px, radius 12px, background `#FFFFFF`, border `1px solid #E5EBE6`, text `#0F172A`, placeholder `#94A3B8`.
- **Focus State:** Border shifts to `#10B981`, accompanied by a 3px ring glow (`box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.15)`). Zero jarring default browser rings.

### Container Cards & Inspection Panels
- **Standard Card:** Radius 18px, fill `#FFFFFF`, border `1px solid #E5EBE6`, padded with `1.5rem` (24px).
- **Header Structure:** Includes an integrated bottom hairline divider (`#F1F5F2`), separating patient identification metadata from tabular medical data.

### Verification Lists & Audit Queues
- **List Rows:** Minimalist zebra-less layout with hover transition (`#F9FCFA`). Features sticky micro-actions (Verify, Escalate, View Profile) revealed smoothly on cursor presence.

### Health Office Specialized Components
- **Biometric / QR Verification Badge:** High-contrast bordered card showing live verification pulses, cryptographic seal status, and synchronized LGU jurisdiction stamps.
- **Vaccine Lot & Supply Telemetry Pill:** Compact stat-tracker with micro visual progress bars rendered in energetic mint (`#C7F26A`) over slate tracks.