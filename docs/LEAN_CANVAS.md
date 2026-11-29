# EmergenC — Lean Canvas

## 1. Problem
- Facility information is scattered across spreadsheets, Facebook posts, hotline lists, and memory — there is no shared, verified layer.
- Pins are stale or missing and entrances are unplotted, so "nearest" is not the same as "right" or "reachable".
- Citizens lose critical minutes to unanswered hotlines, wrong-facility trips, and services that turn out to be unavailable.
- Assistance programmes exist, but eligibility, requirements, coverage, and who to contact are hard to find and rarely kept current.

**Existing alternatives**
- Google Maps / Waze listings and scraped directories
- Facebook posts, group chats, and printed hotline lists
- 911 / EMS voice dispatch with no verified facility data
- Paper referral slips, personal contacts, walk-ins

## 2. Customer segments
- City and municipal LGUs: City Health Office and administrators
- Facility operators who must keep their own operational status current (RHUs, district hospitals, clinics, pharmacies, laboratories)
- Citizens, patients, and families deciding where to go and how to get there
- People navigating PhilHealth, DSWD/AICS, PCSO, Malasakit, and local assistance programmes

**Early adopters**
- Cabadbaran City LGU and City Health Office as the design anchor
- Cities with a digital health budget and a facility-verification mandate
- One facility network willing to pilot operator-reported status and entrance-level routing

## 3. Unique value proposition
The LGU-verified care map: know which facility can provide the care you need, where its entrance is, how to get there, and what help you may be entitled to.

**High-level concept**
Civic care information infrastructure — the city's single source of truth for local healthcare, owned and verified by the LGU.

## 4. Solution
- Verified facility record: building and entrance coordinates, services and availability, hours, contacts, accreditation, provenance, freshness timestamp
- Service-level discovery: find a facility by the care or capability needed, not just by name or distance
- Navigation: map markers from published coordinates, road-network route to the entrance, distance and ETA from the routing provider, honest failure states
- Assistance discovery: programmes with coverage, eligibility, requirements, application instructions, source, and last-checked date
- Trust and freshness: structural facts are LGU-verified; fast-changing status comes from the facility operator and expires visibly
- One canonical record powers every citizen and LGU surface — no forked versions

## 5. Channels
- Direct LGU sales to the City Health Office (design-partner pilots)
- LGU leagues and associations, DOH regional offices, DILG
- Facility operator onboarding through the LGU
- Citizen onboarding at LGU launch: QR posters at facilities and barangay halls, SMS, app stores
- Assistance source partnerships with agencies, hospitals, and NGOs

## 6. Key metrics
- Verified coverage: % of facilities plotted, entrance-mapped, and field-verified
- Service coverage: % of published facilities with a current structured service catalogue
- Time to route: search to directions started
- Wrong-facility trips avoided (self-reported plus referral audit)
- Freshness: % of facility live status confirmed within its TTL
- Assistance reach: programmes published with source, requirements, and last-checked date
- Weekly active citizens and saved facilities

## 7. Unfair advantage
- LGU-owned, field-verified data with provenance and an audit trail — cannot be scraped or copied
- Local authority and relationships; every field visit compounds into better data, routing, and outcomes
- Offline-first design built for weak networks
- One data contract across citizen, facility, and LGU surfaces
- Working product already shipped, anchored by a design-partner city

## 8. Cost structure
- Product and engineering: Flutter app, LGU web console, routing and map services
- Field data operations: verification visits, facility onboarding, LGU training
- Pilot and go-to-market: LGU sales, implementation, support
- Cloud hosting, SMS, and maps/routing API fees
- Compliance, security, and data privacy (NPC), plus support
- Illustrative 12-month split: 45% product, 25% field data ops, 20% pilot/GTM, 10% compliance

## 9. Revenue streams
- Annual city SaaS: Starter ₱350k, Complete ₱600k, Regional ₱1.2M+ per year (planning hypotheses to validate)
- One-time field-verification package: ₱250k–₱500k
- Expansion modules: assistance discovery, operator-status coverage, impact analytics
- Grants / seed funding for the pilot-to-product phase
- Later: integration and API fees, multi-LGU regional administration

---
Pricing and market figures are illustrative planning assumptions, not a forecast. Validate with three design partners.
