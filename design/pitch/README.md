# EmergenC — Ignite Venture Milestone pitch

A 14-slide, 16:9 redesign built from
`EmergenC Ignite Venture Milestone, Modules 8–11.pdf`.

The study is the source of truth: Caraga, the ₱10k/₱20k LGU plans, the ₱450k
non-dilutive bridge, and the study's own open items. It deliberately replaces
the older Pasig / ₱2.5M assumptions in `design/deck/`.

## Files

| File | Use |
| --- | --- |
| `EmergenC_Ignite_Venture_Milestone.pptx` | Editable deck. Native PowerPoint shapes and text. |
| `EmergenC_Ignite_Venture_Milestone.pdf` | Print / presentation copy. |
| `preview.png` | Contact sheet of all 14 slides. |
| `SCRIPT.md` | 8–10 minute speaker script with delivery notes. |
| `build-pptx.mjs` | Rebuilds the deck with `node design/pitch/build-pptx.mjs`. |

The same PPTX and PDF have been copied to `design/deck/` so the canonical
milestone deck is the redesign. The previous deck is preserved as
`design/deck/EmergenC_Ignite_Venture_Milestone_OLD.pptx`.

## Structure

1. Cover
2. The problem
3. The answer
4. The system
5. The pilot
6. The market
7. The model
8. The numbers
9. The bridge
10. The next 12 months
11. The team
12. The ask
13. Appendix A — milestone coverage
14. Appendix B — financial build

## Design

- **Palette:** clinical paper `#F2F5EE`, forest `#072B1D`, emerald `#0A6B3D`,
  lime `#C7F26A`, signal red `#D9432F`.
- **Type:** Plus Jakarta Sans for display and numbers; Inter for body and
  tables; Georgia italic for the human pull quotes.
- **Language:** official field guide / registry. Sharp rules, tabular numbers,
  a dashed route to an entrance pin, and a verification loop instead of generic
  SaaS cards.
- **Contrast:** the cover, market and ask are deep forest; the working slides
  are paper. The problem slide carries the only large red timestamp.
- **Product:** native UI mockups using the real app language, labeled as design
  / demo data. No invented traction.

## Rebuilding the PDF

The PDF is exported from PowerPoint (not a browser print), so the 16:9 page
matches the PPTX exactly. Rebuild the PPTX, then export with PowerPoint:
`File > Export > PDF`, or use the same COM export used to produce this copy.
