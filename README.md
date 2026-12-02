# EmergenC

Production port of the Stitch "Civic Health & Triage" citizen app and CHO LGU console. Vite + React 18 + TypeScript + Tailwind 3 + Framer Motion + Zustand, with a self-hosted Material Symbols and variable font stack.

## Run

```bash
npm install
npm run dev
npm run build
npm run preview
```

The production build is emitted to `dist/`. `npm run build` runs strict TypeScript first, then Vite and the PWA service worker.

## Routes

| Citizen | Console |
|---|---|
| `/` Care feed | `/admin/facilities` Facilities workspace |
| `/map` Health map | `/admin/facilities/:id` Facility record |
| `/assistance` Civic aid | `/admin/deepsearch` DeepSearch ingestion |
| `/assistance/:id` Programme detail | `/admin/duplicates` Duplicate merge |
| `/saved` Saved & offline | `/admin/programmes` Assistance registry |
| `/saved/records` Saved items | `/admin/settings` Governance settings |
| `/sos` SOS dispatch | |
| `/sos/cpr` CPR protocol | |
| `/facility/:id` Facility record | |
| `/facility/:id/directions` ER directions | |

Append `?state=loading|empty|error|offline` to any route to review its non-default states.

## Structure

- `design/stitch_emergenc_citizen_portal/` — source HTML, screenshots and DESIGN.md. `code.html` is canonical.
- `src/screens/<screen>/` — page, section components, mock data and state fixtures.
- `src/components/` — shells, navigation, cards, chips, sheets, timeline, skeletons and the icon adapter.
- `src/data/` — typed facility, programme, emergency and admin fixtures (`// MOCK`).
- `src/store/saved.ts` — persisted saved/offline state (`emergenc-saved-v1`).
- `src/lib/` — motion presets and loading/offline hooks.
- `ARCHITECTURE.md`, `DECISIONS.md`, `PROGRESS.md` — build contract and progress.

## Replacing mock data

Keep the exported types in `src/data/*.ts` and swap the arrays for API calls from a query layer (TanStack Query or SWR). Screens consume the typed records through their folder-level data modules, so the UI does not change. The saved store is already localStorage-persisted; replace its defaults with server hydration if accounts are introduced.

## Safety

CPR and first-aid copy follows standard guidance and is labelled "Guidance only. Call 911 in an emergency." SOS demo dispatch does not contact responders.
