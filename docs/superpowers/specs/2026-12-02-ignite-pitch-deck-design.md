# EmergenC — Ignite Venture Milestone Pitch Deck

**Date:** 2026-12-02  
**Audience:** Ignite Venture Milestone panel  
**Source of truth:** `EmergenC Ignite Venture Milestone, Modules 8–11.pdf`  
**Status:** Design proposed — awaiting approval

## Intent

Turn Modules 8–11 into one confident, panel-ready pitch. The deck should read as a
funded civic venture, not an activity report: one story, one visual system, one
clear ask. The panel already knows the programme; the deck must make the venture
legible in two minutes and defensible for ten.

The existing `design/deck/` deck is a module-by-module report with older
assumptions (Pasig City, ₱2.5M raise, ₱900k licence). This deck is a new
narrative built from the attached study (Caraga, ₱10k/₱20k plans, ₱450k bridge).
The existing files are left untouched.

## Goals

- Tell one story: the wrong door → the city's verified answer → the 90-day pilot
  that proves it.
- Make both users visible: the resident in a crisis and the health office that
  must keep the record true.
- Use the study's real numbers, clearly, without pretending they are results.
- Close with a modest, specific ask: one pilot MOA, a ₱450k non-dilutive bridge,
  two stipend teammates and five mentor seats.
- Look like EmergenC: civic, exact, calm, human.

## Non-goals

- Not a module-by-module walkthrough. An appendix maps 8.1–11.4 to slides.
- Not an investor seed deck. No invented TAM, traction, contracts or advisers.
- Not a product demo. Product imagery is labeled design / demo data.
- No stock crisis photography, no dark-mode startup gradients, no clip art.

## Constraints

- 16:9, 13.333 × 7.5 in. Primary output PDF; editable HTML deck for live use;
  native PPTX if the local build supports it.
- Brand fonts: Plus Jakarta Sans (display) and Inter (body), local files.
- Brand mark from `assets/brand/`.
- Every fact and figure comes from the attached PDF. Anything the study marks
  `[ADD DATA]` is either omitted or phrased as "to confirm"; no brackets in the
  deck.
- Print legibility: body text at least 14px at 1440 × 810; no faint gray-on-gray.
- Speaker notes for every slide, plus a standalone 8–10 minute script.

## Approaches considered

1. **Light editorial field guide — chosen.** Warm paper, forest ink, signal red,
   lime verification accents, map linework, verification stamps, oversized
   numbers. It feels like an official registry a health office would trust, and
   it prints beautifully. Distinct from the existing dark deck.
2. **Dark dispatch console.** The existing deck's language. Dramatic and
   product-native, but it reads like a generic startup pitch, is harder to
   print, and is already in the repo.
3. **Cinematic photography.** Emotional, but it risks exploiting crisis imagery,
   needs licensed photos we do not have, and adds no evidentiary value.

## Visual system

- **Palette:** paper `#F4F1E8`; ink `#0B2118`; forest `#0A3B28`; emerald
  `#0A6B3D`; lime `#C7F26A`; signal `#D9432F`; rules at 12–16% ink.
- **Type:** Plus Jakarta Sans for display and numbers; Inter for body, labels
  and tables. Tracked uppercase micro-labels, tight display leading, tabular
  numerals for money.
- **Grid:** 12 columns, 56px margins at 1440 × 810, consistent header rule and
  footer. One idea per slide.
- **Motifs:** dashed route ending at an entrance pin; thin ECG line; circular
  "verified" stamp; status dots; dispatch-style timestamps; map contour lines.
- **Contrast:** one near-black problem slide, then paper for the answer. The
  deck moves from night to daylight.
- **Product imagery:** high-fidelity HTML mockups using the real app language,
  labeled "Design mockup · demo data" where relevant. No fake traction.

## Slide sequence

1. **Cover** — "The right door, verified." Caraga. Ignite Venture Milestone.
2. **The wrong door** — 2:14 AM; stale hours, wrong numbers, unknown entrance.
   "Uncertainty costs time. Time costs lives."
3. **The city's answer** — one verified record, two surfaces; 911 one tap away;
   no diagnosis, no dispatch.
4. **Truth has a maintenance schedule** — LGU verification loop; 30-day
   re-verify; bed status expires after 60 minutes; unverified records never
   publish.
5. **One city. Ninety days. One proof.** — pilot timeline and the five-step
   sales path (lead, qualify, pilot, close, renew).
6. **Caraga is the beachhead** — five provinces, 2.43M residents; buyer is the
   local health office; expansion by referral.
7. **A price a health office can approve** — residents free; municipality
   ₱10k/mo; city ₱20k/mo; onboarding ₱25k; 82% margin; onboarding recovers 80%
   of the ₱31,200 cost to win an LGU.
8. **Lean by design. Break-even in Q3.** — Year 1 revenue ₱485k, costs ₱660k,
   net loss ₱175k; quarterly path; assumptions.
9. **A ₱450,000 bridge buys the proof** — peak need ₱241.7k; 3-month slip case
   ₱405k; bridge covers the slip plus a ₱45k cushion.
10. **Twelve months. Four proofs.** — Q1 readiness, Q2 use, Q3 repeatability,
    Q4 durability; risks and mitigations in a compact band.
11. **One founder. Two hires. Five mentor seats.** — Jamester C. Mulato;
    health/LGU liaison and data/field verification lead to recruit; mentor
    profiles and cadence.
12. **Help us verify the first city.** — one pilot MOA, ₱450k bridge, two
    teammates and five mentors. Close on the resident.

**Appendix A** — milestone coverage (8.1–11.4) and open items.  
**Appendix B** — financial assumptions and revenue build.

## Content decisions

- The deck leads with the resident, not the software.
- "Verified" is the product; "freshness" is the moat; "the pilot" is the proof.
- The study's gaps are named once, calmly, and converted into the ask. No
  invented validation.
- Pricing is framed for small-value procurement, not as SaaS jargon.
- The financial slide shows the loss and the stretch case. A panel trusts a
  plan that names its risk.
- The close is an invitation, not a victory lap.

## What is left to the builder

- Exact layout, image treatment, chart forms and copy length.
- Whether the HTML deck or native PPTX is the primary editable artifact, based
  on what renders faithfully locally.
- The speaker script's phrasing, kept within the study's facts.

## Approval

Approve this direction to begin the build. Corrections welcome before layout.
