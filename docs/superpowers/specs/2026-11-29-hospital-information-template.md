# Hospital Information Template

**Status:** Proposed template for every hospital in the city
**Date:** 2026-11-29
**Use:** LGU field verification and the LGU dashboard facility editor.
**Related:** `2026-11-29-emergenc-backend-domain-design.md`

---

## 1. What this template is for

One hospital record, repeated for every hospital. It answers the questions a
person actually has before going:

1. Can this hospital handle my need?
2. Is it open, on divert, or accepting patients right now?
3. How do I get in, and who do I call?
4. What will it cost, and what coverage is accepted?
5. What should I bring?
6. Is this information current, and who verified it?

The LGU verifies the slow-changing facts. The facility operator reports the
fast-changing status. The app never pretends a stale status is live.

Legend: **M** = mandatory for every hospital; **O** = optional, but valuable;
**LGU** = LGU verifier; **OP** = facility operator; **SYS** = derived by the app.

---

## 2. Identity and trust

| Field | What the LGU checks | Displays |
|---|---|---|
| **Official name** (M) | DOH license / business registration | Facility title |
| **Common name** (O) | What locals call it | Subtitle, search |
| **Facility type** (M) | Hospital level 1/2/3, specialty, infirmary | Type badge, filters |
| **Ownership** (M) | Public, private, mixed; LGU, national, religious, corporate | Public/private badge |
| **Operator / network** (O) | City, DOH, private group | Facility page |
| **DOH license number + validity** (M) | License certificate | Trust section |
| **PhilHealth accreditation** (M) | Accreditation status and period | Coverage badge |
| **HMO accreditation** (O) | Accepted HMOs | Coverage list |
| **LGU verification status** (M) | `lgu_verified`, `lgu_verified_with_live_status`, `suspended` | Verified badge |
| **Last verified / next review** (M) | Date, verifier, source | Provenance line |
| **Public listing** (M) | Should citizens see it? | Visibility |

## 3. Location and arrival

| Field | What the LGU checks | Displays |
|---|---|---|
| **Address** (M) | Street, barangay, city | Facility page |
| **Map pin** (M) | Latitude/longitude, confirmed on site | Map pin |
| **Entrance pin** (M) | Exact gate/entrance, not just the building | Route destination |
| **Landmark** (O) | “Beside the plaza”, “across the church” | Directions copy |
| **ER entrance** (M) | Which gate after hours | Facility page, route |
| **Parking** (O) | Available, paid/free, drop-off | Public information |
| **Accessibility** (M) | Ramp, elevator, wheelchair, accessible restroom | Accessibility filter |
| **Public transport / road access** (O) | Jeepney, tricycle, flood-prone road | Directions note |

## 4. Contact

| Field | What the LGU checks | Displays |
|---|---|---|
| **Main line** (M) | Answered during office hours | Call action |
| **ER line** (M) | Answered 24/7 | ER call action |
| **Admin / records** (O) | Records, billing, complaints | Facility page |
| **Ambulance service** (O) | Direct line, if any | Ambulance card |
| **Teleconsult / booking** (O) | If the hospital offers it | Public information |
| **Official page** (O) | Official website/Facebook only | Public information |

## 5. Hours and availability

| Field | What the LGU checks | Displays |
|---|---|---|
| **ER hours** (M) | 24/7, scheduled, or closed | “ER open 24h” |
| **OPD schedule** (M) | Per service/day; not one generic line | Today’s OPD |
| **Laboratory hours** (O) | Including last sample cut-off | Service hours |
| **Pharmacy hours** (O) | In-house or nearby | Pharmacy card |
| **Imaging hours** (O) | X-ray, CT, MRI, ultrasound | Service hours |
| **Holiday / temporary exceptions** (M) | Closed dates, half-days, repair | “Closed today” |
| **Accepting admissions** (M) | Open / limited / diverted / closed | Admission status |
| **ER status** (M) | Open / divert / limited / closed / unknown | ER badge + freshness |
| **Ambulance availability** (O) | Available / unavailable / unknown | Ambulance badge |
| **Last confirmed** (M) | Who reported it and when | “Confirmed 5 min ago” |

## 6. Services and capability

Record each service as **available / limited / unavailable / unknown**, with an
optional note.

| Service group | Specific items | Displays |
|---|---|---|
| **Emergency** (M) | Adult ER, pediatric ER, trauma, stroke, cardiac, burn, OB, mental health | “Best for chest pain” |
| **Critical care** (O) | ICU, NICU, isolation, negative pressure | Capability list |
| **Surgery** (O) | Operating room, emergency/elective, specialties | Capability list |
| **Maternity** (O) | Delivery room, prenatal, newborn, C-section | Maternity filter |
| **Diagnostics** (O) | X-ray, CT, MRI, ultrasound, 2D echo, endoscopy, lab, blood bank, pathology | Diagnostics list |
| **Dialysis** (O) | Available, schedule, referral required | Dialysis filter |
| **Pharmacy** (O) | In-house, 24h, outpatient | Pharmacy badge |
| **Ambulance** (O) | Owned or partner, availability | Ambulance card |
| **Public health** (O) | Immunization, TB DOTS, HIV, mental health, prenatal, nutrition, family planning, rabies | Public health list |
| **Rehab / dental** (O) | PT, OT, speech, dental | Capability list |
| **Referral / transfer** (M) | Accepts referrals? Requires referral? Transfer acceptance? | “Referral needed” |
| **Age limits** (O) | Adult only, pediatric, newborn | Capability note |

## 7. Payment and assistance

| Field | What the LGU checks | Displays |
|---|---|---|
| **PhilHealth** (M) | Accredited; case rates; no-balance-billing status | Coverage |
| **HMO / private insurance** (O) | Accepted providers | Coverage list |
| **Malasakit Center** (O) | On-site or nearby | Assistance card |
| **Medical social worker** (O) | Available, hours | Assistance card |
| **Financial assistance** (O) | CSWDO, PCSO, DSWD/AICS | Assistance card |
| **Payment methods** (O) | Cash, card, e-wallet | Public information |
| **What to bring** (M) | ID, PhilHealth, referral, medicines, test results | Checklist |
| **Estimated cost** (O) | Only if the hospital publishes it; never guess | Public information |

## 8. Patient experience

| Field | What the LGU checks | Displays |
|---|---|---|
| **Visiting hours** (M) | Per ward if different | Public information |
| **Companion policy** (O) | How many, age rules | Public information |
| **Waiting area** (O) | Seating, comfort, shade | Public information |
| **Pharmacy on site** (O) | Yes/no, hours | Facility page |
| **Language support** (O) | English, Filipino, Bisaya | Public information |
| **Isolation protocol** (O) | What a suspected case should do | Public information |
| **Security / after-hours entry** (O) | Guard desk, gate | Entrance note |

## 9. Public health programmes

| Programme | What the LGU checks | Displays |
|---|---|---|
| **Immunization** (O) | Routine, Covid, flu, schedule | Public health card |
| **Prenatal** (O) | Schedule, requirements | Public health card |
| **TB DOTS** (O) | Available, hours | Public health card |
| **HIV testing / treatment** (O) | Available, confidentiality | Public health card |
| **Mental health** (O) | Psychiatry, counselling | Public health card |
| **Nutrition / family planning** (O) | Available | Public health card |
| **Rabies / animal bite** (O) | Vaccine, schedule | Public health card |

## 10. Operational notes

| Field | What the LGU checks | Displays |
|---|---|---|
| **Temporary closure** (M) | Dates, reason, alternative | Closure banner |
| **Service disruption** (M) | CT down, OR closed, no blood | Service state |
| **Diversion reason** (M) | Capacity, staffing, equipment | ER divert note |
| **Construction / renovation** (O) | Access changes | Public note |
| **New facility / new service** (O) | Opening date | “New” badge |
| **Citizen report outdated** (SYS) | Report queue | LGU review task |

## 11. Provenance

| Field | What the LGU checks | Displays |
|---|---|---|
| **Source** (M) | Field survey, phone confirmation, official document | “Verified by…” |
| **Evidence** (M) | Photo, form, license copy | LGU only |
| **Verified by** (M) | Office and staff | Provenance |
| **Verified date** (M) | Date | Provenance |
| **Next review** (M) | 180 days; 90 for high-acuity services | LGU queue |
| **Content version** (M) | Revision number | Audit |
| **Operator** (M) | Who can update status/hours | LGU only |

---

## 12. What makes this app stand out

These are the fields that turn a directory into a decision tool:

1. **Live ER status with freshness** — open, divert, limited, closed, unknown; never a stale “open.”
2. **Accepting admissions** — a simple open/limited/diverted/closed state, not a bed count.
3. **Service capability matrix** — available/limited/unavailable, so “can they do an X-ray at 2 a.m.?” is answerable.
4. **Adult vs pediatric ER** — families with children can choose correctly.
5. **Referral/transfer policy** — “walk-in” vs “referral required” vs “accepts transfers.”
6. **PhilHealth, HMO, Malakasakit, financial assistance** — what the patient will actually pay.
7. **“What to bring” checklist** — ID, PhilHealth, referral, medicines, test results.
8. **Entrance and after-hours ER pin** — the route ends at the right gate, not the building.
9. **Accessibility** — ramp, elevator, wheelchair, accessible restroom.
10. **Ambulance availability** — facility-reported, short TTL, marked unknown when stale.
11. **Public health programmes** — immunization, prenatal, TB DOTS, HIV, mental health.
12. **Provenance** — who verified it, when, from what source, and when it is due again.
13. **Report outdated** — citizens can flag a wrong detail; the LGU resolves it.
14. **Diversion alternatives** — when one ER is on divert, the app can suggest the nearest verified alternative.
15. **Holiday and temporary exceptions** — the record reflects today, not a generic weekly schedule.

---

## 13. What not to collect

- **ER room counts or bed availability** as an LGU-maintained field. If a hospital
  can publish it with a TTL, it is optional and clearly facility-reported;
  otherwise show “Not reported — call the ER.”
- **Live queue length or wait time** unless a hospital integration exists.
- **Clinical advice or triage** — the app routes, it does not diagnose.
- **Prices** unless the hospital publishes them officially.
- **Staff names or personal numbers** — office lines only.
- **Unverified claims** — no “best hospital” language.

---

## 14. Update cadence and ownership

| Group | Owner | Cadence |
|---|---|---|
| Identity, ownership, license, accreditation | LGU verifier | 180 days; 90 for high-acuity |
| Address, pins, entrance, accessibility | LGU verifier | 180 days or on change |
| Contacts, hours, services, referral policy | LGU verifier + office | 90–180 days or on change |
| Public information sections | LGU / office | On change |
| ER status, ambulance, admissions | Facility operator | 15 / 45 minutes TTL |
| Temporary closure / disruption | Facility operator | On event, with expiry |
| Citizen “report outdated” | LGU owning office | 2 working days |
| Public operational note | Facility operator | Time-bound |

---

## 15. Field checklist for LGU staff

At the ER desk:
- Is the ER open 24/7? Any diversion right now?
- Adult and pediatric? Trauma, stroke, cardiac, OB?
- Ambulance available? Direct number?
- Which entrance after hours?

At the admin/records office:
- DOH license and validity.
- PhilHealth and HMO accreditation.
- OPD, lab, pharmacy, imaging schedules.
- Referral and transfer policy.
- Malasakit / social worker / financial assistance.
- Official contacts.

Walk the site:
- Main entrance, ER entrance, parking, drop-off.
- Ramp, elevator, wheelchair, accessible restroom.
- Signage to ER, lab, pharmacy.
- “What to bring” and visiting hours posted.

Attach:
- Photo of the entrance.
- License/accreditation copy.
- Survey form with date and verifier.

---

## 16. Database mapping

| Template group | Backend table |
|---|---|
| Identity, location, trust | `facilities` |
| Services and states | `facility_services` + `service_catalog` |
| Hours and exceptions | `facility_hours`, `facility_hour_exceptions` |
| Contacts | `facility_contacts` |
| Accreditation | `facility_accreditations` |
| Public information sections | `facility_public_info` |
| Live status / freshness | `facility_status`, `facility_status_events` |
| Verification / provenance | `facility_verifications`, `facilities.last_verified_at` |
| Operators | `facility_operators` |
| Citizen reports | `facility_issues` |

The LGU dashboard edits these rows. The citizen app reads the facility views and
never hardcodes the field list for a specific hospital.
