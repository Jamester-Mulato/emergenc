# ARCHITECTURE — EmergenC

## Stack
Vite 5 · React 18 · TypeScript strict · React Router 6 · Tailwind CSS 3 · Framer Motion · Zustand · vite-plugin-pwa. Fonts and Material Symbols self-hosted.

## Source of truth
`design/stitch_emergenc_citizen_portal/<screen>/code.html` (16 screen HTML files; the brief says 15 but lists 16 routes). Tailwind tokens extracted from the `tailwind-config` script. `code.html` wins over DESIGN.md where they disagree. `DESIGN.md` supplies elevation, radii, accessibility and spacing rules.

## Shells
- `TabShell` — citizen mobile tabs with shared TopBar + BottomNav. Max column 430px (390px desktop), canvas behind.
- `StackShell` — citizen detail flows with back affordance and safe-area action trays.
- `AdminShell` — 280px desktop sidebar, fixed 64px topbar, max 1280px content, mobile horizontal nav + scrollable tables.

## Routes
| Path | Screen | Shell |
|---|---|---|
| `/` | care_emergency_health_triage | Tab |
| `/map` | map_spatial_care_finder | Tab |
| `/assistance` | assistance_civic_health_programmes | Tab |
| `/saved` | you_saved_care_offline_pack | Tab |
| `/sos` | sos_emergency_guided_first_aid | Stack |
| `/sos/cpr` | cpr_first_aid_protocol_guided_lifesaving_steps | Stack |
| `/facility/:id` | facility_details_pasig_city_general_hospital | Stack |
| `/facility/:id/directions` | directions_er_trauma_bay_entrance | Stack |
| `/assistance/:id` | programme_detail_medical_assistance_aics | Stack |
| `/saved/records` | saved_records_emergency_cache | Stack |
| `/admin/facilities` | facilities_verification_publishing_directory | Admin |
| `/admin/facilities/:id` | facility_record_pasig_city_general_hospital | Admin |
| `/admin/deepsearch` | deepsearch_facilities_discovery_ingestion | Admin |
| `/admin/duplicates` | duplicate_review_merge_resolution | Admin |
| `/admin/programmes` | assistance_civic_health_programmes_directory | Admin |
| `/admin/settings` | settings_publication_rules_freshness_routing | Admin |

## Tokens
Colors, radius, spacing and type scale mirror `tailwind.config.ts` (extracted from code.html). Additions: `canvas`, `ink`, `muted`, `hairline`, status colors, tier1–3 forest shadows, motion keyframes. No dark mode.

## Components
`Icon`, `StatusChip`, `Button`/`LinkButton`, `TopBar`, `BottomNav`, `SectionTitle`, `FacilityCard`, `ProgrammeCard`, `BottomSheet`, `StepTimeline`, `CountUp`, `SmartImage`, `Skeleton`, `Toast`, `AdminShell`, `DataTable` patterns, `SearchShell`.

## Data models
`Facility` (id, identity, address, distance, status/tone, capacity, coords, tags, services, contact), `Programme` (agency, category, cycle, ceiling, eligibility, documents, benefits, features), `AdminFacility`, `Candidate`, `EmergencyGuidance`, `CprSection`, `RouteStep`. All fixtures live in `src/data/*.ts` and are marked // MOCK.

## State
`useSavedStore` (Zustand + localStorage): saved facilities/programmes, offline pack progress, last sync. Screen-local state covers filters, sheets, SOS hold, CPR pacer, table selection, toasts.

## Motion
`src/lib/motion.ts`: easeOutExpo/easeInOut, route variants, stagger (40ms, capped), tap and hover presets, sheet spring. Route-level React.lazy + Suspense. Reduced motion honored through `useReducedMotion`.

## Accessibility
Semantic landmarks, labelled icon buttons, 44–52px targets, focus rings, aria-live toasts, Esc/drag sheet dismissal, keyboard-operable admin controls.
