# DECISIONS

- Source path is `design/stitch_emergenc_citizen_portal/<screen>/`; code.html wins over DESIGN.md prose.
- The brief says 15 screens but enumerates 16 routes; all 16 are implemented.
- `framer-motion` package is used for the motion layer (same library as `motion`).
- Fonts are self-hosted with Fontsource variable packages; family tokens include both Variable and static fallbacks.
- Material Symbols are self-hosted through the `material-symbols` npm package.
- Remote Stitch imagery is kept with `SmartImage` fallback tiles; no layout shift and safe offline behavior.
- Citizen tabs are `/`, `/map`, `/assistance`, `/saved`; the You design is the `/saved` tab per the new route inventory.
- Admin “Assistance” lives at `/admin/programmes`; the sidebar Assistance route preserves that workspace.
- Mock fixtures live in `src/data` and store identifiers are persisted under `emergenc-saved-v1`.
- Loading skeletons use a 600ms first-mount delay; empty/error/offline states are screen-local.
- No dark mode. No pure-black shadows. No emojis. Hard-coded hex values are restricted to config/manifest during the final token pass.
