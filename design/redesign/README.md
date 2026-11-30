# EmergenC — Redesign Studio

An interactive whole-app redesign for the two EmergenC surfaces: the citizen app
and the LGU console. It is a **design prototype**, not production code, and it
does not touch the Flutter app or the database.

## Open it

Serve the `design/` folder (the fonts and brand mark are shared), then open:

```powershell
npx http-server design -p 8082 -c-1
# http://localhost:8082/redesign/
```

Opening `index.html` directly works for layout, but browsers may block local
fonts; a local server is the intended path.

## What is here

- **One stage** with a citizen phone and an LGU browser.
- **Every screen** reachable from the rail, the gallery, or the in-app navigation:
  - Citizen: Care, Map, Assistance, You, Saved, Alerts, SOS, CPR guidance,
    Facility detail, Directions, Programme detail.
  - LGU: Login, Facilities, Facility record, DeepSearch, Assistance, Programme
    record, Assistance DeepSearch, Settings, Duplicate review.
- **A virtual cursor** that assembles the interface and walks through the story:
  search, facility, directions, map, assistance, SOS, CPR, LGU login, DeepSearch,
  import, publish, and the citizen update.
- **A screen gallery** showing every surface as a card.
- **Live interactions** without a backend: filters, navigation, search, DeepSearch
  states, publish states, gallery, and mode switching.

## Controls

- **Play the story** runs the choreography. Click anywhere on the stage to take
  over; the cursor stops and the interface stays where it is.
- **Both / Citizen / LGU** changes the visible surface.
- **All screens** opens the gallery.
- The bottom rail jumps to the primary screens.
- `prefers-reduced-motion: reduce` skips the cursor and opens the final state.

## Architecture

The prototype is deliberately split into deep modules with small interfaces:

| Module | Interface | Responsibility |
|---|---|---|
| `spring.js` | `animate`, `wait`, `reduced` | Stable, interruptible spring physics |
| `cursor.js` | `moveTo`, `click`, `dragTo`, `type`, `scrollTo` | The virtual pointer |
| `data.js` | `EC.data` | Illustrative fixtures and labels |
| `screens.js` | `EC.screens.citizen.*`, `EC.screens.lgu.*` | Pure state-to-markup renderers |
| `story.js` | `EC.story({ app, cursor, signal })` | The choreography |
| `app.js` | `EC.app` | State, navigation, events, gallery, story control |

The story knows only semantic targets (`data-cursor="facility-cdh"`,
`data-cursor="lgu-publish"`), not layout coordinates. Screens do not know the
story exists. That keeps the choreography replaceable and the screens testable.

## Design principles applied

- **Response:** press feedback is instant; the story starts on the press.
- **Direct manipulation:** the cursor drags the floating cards into the phone.
- **Interruptibility:** clicking the stage stops the story immediately; the
  interface stays in its current state.
- **Springs, not fixed durations:** the cursor and drag use the spring module;
  UI transitions are short cross-fades.
- **Spatial consistency:** screens enter from the same direction they leave; the
  LGU rail and citizen nav stay anchored.
- **Materials:** the top bar, nav, HUD, and floating cards use translucent
  surfaces with content underneath.
- **Typography:** Plus Jakarta Sans for display, Inter for body, size-specific
  tracking and leading.
- **Reduced motion:** the story is skipped and animations collapse to near-zero.

## Data

All records are illustrative. The citizen surface only shows `Published`
records; the LGU surface shows review states. The DeepSearch result is candidate
data and never auto-publishes. Unknown fields stay empty or `null`.

## Not included

- No real LGU login, database, maps, video, or provider calls.
- No production build step; local fonts and icons are checked in.
- No incident reporting, dispatch, tracking, or case management.
