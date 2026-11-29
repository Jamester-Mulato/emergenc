# EmergenC

EmergenC is a verified healthcare facility information, navigation, and
assistance-discovery platform. It has exactly two product ends: an **LGU
verifier/publisher** working in a web console, and a **Citizen navigator** using
a Flutter app. The backend is shared infrastructure between them, not a third
product end. The LGU maintains the credibility and publication of information;
facilities report their own operational status; citizens discover, evaluate,
navigate, save, and contact. Citizens do not file cases, request dispatch, or
track a response.

## Language

### People and organisations

**LGU**:
A city or municipality tenant. One deployment can hold many LGUs.
_Avoid_: tenant, client, agency

**City Health Office**:
The LGU office that verifies and publishes facility and assistance information.
It is the only officer login on the LGU side.
_Avoid_: command center, EOC, operations desk

**Citizen**:
A person using the citizen app to find care and assistance. A phone-verified
account is enough to browse everything the app publishes.
_Avoid_: user, resident, member, guest, patient

**Facility**:
A verified place that provides healthcare or related services.
_Avoid_: clinic, hospital (those are facility kinds), listing

**Facility Operator**:
The person authorized by the LGU to report one facility's operational status,
hours, and temporary exceptions. A restricted account type on the LGU side, not
a third product end.
_Avoid_: hospital admin, owner, responder

**Facility Operator Account**:
The login and facility-scoped grant held by a **Facility Operator**. One active
operator account per facility; it can read and update only that facility's
operational information.
_Avoid_: operator tab, operator portal user

### Facility information

**Verification**:
The **LGU**'s review of a **Facility**'s structural facts, recorded with source,
evidence, verifier, and next review date.
_Avoid_: approval, audit

**Structural Fact**:
A **Facility** attribute the **LGU** verifies and owns: identity, ownership,
address, contacts, regular hours, services, accreditation, public information.
_Avoid_: static data, profile

**Live Status**:
A **Facility** attribute reported by the facility operator and allowed to
expire: ER status, admission acceptance, ambulance availability, temporary
closure, temporary hours, public operational note. Optional bed information, if
published, is treated the same way.
_Avoid_: realtime data, availability, dispatch status

**Derived State**:
A value the system computes rather than verifies: open/closed from hours and
exceptions, distance, road ETA, freshness.
_Avoid_: calculated field

**Freshness**:
The age of a **Live Status** value relative to its fresh window and TTL, shown as
fresh, aging, stale, or unknown. Stale is never shown as live.
_Avoid_: timestamp

**Building Coordinate**:
The latitude and longitude of the facility building. It places the map marker.
_Avoid_: pin, location (too vague on its own)

**Entrance Coordinate**:
The latitude and longitude of the point a citizen should actually arrive at.
It is a separate field from the **Building Coordinate** and is the destination
for routing when present.
_Avoid_: gate, drop-off

**Service-Level Discovery**:
Finding a facility by the structured service or capability a citizen needs
(ER, dialysis, laboratory, imaging, pharmacy, maternity, and so on), not only by
facility name or distance.
_Avoid_: category browse, specialty search

**Service Availability**:
The state of one facility-service relationship: available, limited,
unavailable, or unknown, with an optional note and last-verified date. Unknown
stays unknown; it is never inferred from the facility type.
_Avoid_: open/closed, capacity

**Publication State**:
Where a record sits in the publishing workflow: draft, published, unpublished,
or archived. Only published records reach the citizen app.
_Avoid_: status (too broad), live

**Source Provenance**:
The recorded origin of a fact or record: the source, evidence, who verified it,
when, and the next review. Every published item carries provenance.
_Avoid_: metadata, citation

### Navigation and assistance

**Routing**:
Road-network guidance from a citizen's origin to a facility's **Entrance
Coordinate**, returning provider-sourced geometry, distance, ETA, and
instructions when available. Routing is geographic guidance to a facility. It is
not dispatch, and it never assigns, tracks, or directs a responder or vehicle.
_Avoid_: dispatch, navigation for emergency response

**Manifest**:
The typed, versioned document the backend publishes to the citizen app. It
declares screens, sections, component types, data bindings, ordering, and
visibility. The app renders it with registered native components; the backend
never sends executable UI code.
_Avoid_: config, bundle, app JSON

**Composition**:
The LGU-authored arrangement of screens, sections, slots, ordering, bindings,
and visibility that becomes a **Manifest** when published.
_Avoid_: layout builder, page builder

**Component Registry**:
The closed list of native component types the citizen app can render, each with
a validated payload schema. The LGU may choose only registered types.
_Avoid_: widget list, block library

**Assistance Discovery**:
The backend pipeline that finds public assistance information from official and
trusted sources, extracts and normalizes programme details, deduplicates them,
and presents candidates for LGU review.
_Avoid_: scraping, benefits engine

**Programme**:
An assistance scheme published by an LGU, agency, or organization, with
coverage, eligibility, requirements, and application instructions.
_Avoid_: benefit, assistance (that is the whole surface)

**Requirement**:
A document or eligibility condition attached to a **Programme**.
_Avoid_: document (that is one kind), rule

**Trust State**:
The confidence label on an assistance record: `lgu_verified`, `source_verified`,
`discovered`, `stale`, or `archived`. A discovered item is never presented as
LGU-verified.
_Avoid_: verification status (reserve that for facilities), confidence score
