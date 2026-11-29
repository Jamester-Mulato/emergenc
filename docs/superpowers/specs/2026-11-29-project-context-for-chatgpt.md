# EmergenC — project context

**Authority:** `EmergenC_DeepSeek_Product_Reset_Brief.md`
(`C:\Users\caloy\Downloads\EmergenC_DeepSeek_Product_Reset_Brief.md`). That brief
supersedes any earlier document that describes reporting, support requests,
cases, tracking, dispatch, responders, units, or coordination. This file is a
short orientation, not a competing spec.

**Use:** hand this file to ChatGPT or another orchestrator so it keeps the actual
product shape. If anything here conflicts with the brief, the brief wins.

---

## 1. What EmergenC is

EmergenC is a verified healthcare facility information, navigation, and
assistance-discovery platform.

It helps a citizen answer:

1. What healthcare facilities are available?
2. Which facility offers the service or care I need?
3. Where exactly is that facility, and where is its entrance?
4. How do I get there by road?
5. Which verified phone number or official channel should I contact?
6. What credible medical, financial, or government assistance may be available?
7. What are the eligibility rules, requirements, coverage, application
   instructions, and responsible agency?

There are exactly **two product ends**:

### A. LGU — verifier/publisher (web)

The City Health Office maintains the credibility, accuracy, and publication of
information. It manages facility records, locations and entrance coordinates,
contacts, services, hours, accreditation, verification evidence, publication
state, facility operator accounts, assistance programmes and their sources, and
the composition of the citizen app.

### B. Citizen — navigator (Flutter)

The citizen app helps people discover facilities by name, location, and service;
view verified information; see facilities on a map; navigate to the correct
entrance by road; call verified contacts; browse assistance programmes; and save
useful facilities and programmes.

### C. Backend — shared infrastructure, not a third product end

Supabase/Postgres with Auth, RLS, Storage, and Edge Functions. It stores,
validates, versions, and distributes information; serves manifests; integrates a
routing provider; runs assistance discovery; and enforces freshness.

---

## 2. LGU information architecture

Exactly two login types:

1. City Health Office officer.
2. Facility operator — one authorized account per facility.

Facility operators are a restricted account type inside the LGU end, not a third
product end. They update only their own facility's operational information and
cannot edit identity, ownership, location, services, accreditation, verification,
or another facility.

The City Health Office dashboard has **exactly three tabs**:

```text
City Health Office
├── Facilities
├── Assistance
└── Settings
```

- **Facilities** — directory, record editor, building and entrance coordinates,
  contacts, hours, services, accreditation, public information, verification,
  publication, and the facility's operator account.
- **Assistance** — published programmes, discovered candidates, source
  provenance, review, verification, publication, and archive.
- **Settings** — citizen-app composition (screens, sections, publish, rollback),
  publication rules, freshness TTLs, map/routing configuration, and workspace
  identity.

There is no Overview, Advisories, Guides & directory, Support requests,
Incident reports, Coordination, Dispatch, Tracking, or Facility operators tab.
Facility operator management lives inside the facility record. Client-app
composition lives inside Settings.

## 3. Citizen information architecture

Four primary tabs:

```text
Citizen app
├── Care
├── Map
├── Saved
└── You
```

Supporting surfaces: facility detail, verified contacts, Call 911, assistance
detail.

- **Care** — facility search, service-level discovery, verified cards, trust and
  freshness labels, assistance entry.
- **Map** — facility markers, building and entrance pins, road route to the
  entrance, distance and ETA from the routing provider.
- **Saved** — saved facilities and assistance programmes.
- **You** — profile, preferences, privacy, account, offline status.

## 4. Out of scope

The current product does **not** include:

- citizen incident or support-request submission;
- report or request inboxes;
- cases, case management, or case status lifecycles;
- triage, dispatch, assignment, or escalation;
- responders, units, crews, or responder availability;
- GPS tracking, live unit positions, response ETA tracking, or response
  timelines;
- medical case snapshots or patient case files;
- in-app coordination between citizens, responders, and LGU staff;
- a parallel 911 or emergency-dispatch system;
- assistance application processing or application tracking inside EmergenC.

**911 remains the emergency channel.** A Call 911 action in the app is a plain
call shortcut. It does not create a record, form, case, or tracked request, and
EmergenC does not receive or dispatch the call.

**Routing** means road-network guidance to a facility entrance. It is not
dispatch.

## 5. Build order

1. Freeze the two ends, the three LGU tabs, and the four citizen tabs.
2. Facility information foundation: identity, location, entrance, services,
   hours, contacts, accreditation, verification, publication.
3. Facility operator accounts and freshness.
4. Citizen facility discovery, service-level search, and facility detail.
5. Map and real road routing to the entrance.
6. Assistance discovery, review, and publication.
7. Citizen-app composition, manifest, and rollback.
8. Freshness, offline cache, audit, RLS tests, and accessibility.
