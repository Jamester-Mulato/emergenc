# EmergenC

EmergenC is a two-sided civic response system: citizens read LGU-verified
information and ask for help; LGU staff publish information and coordinate the
response.

## Language

### The four jobs

**Information**:
The public, verified layer of the app: facilities, advisories, guides, hotlines,
and the office directory. It is what a citizen browses when nothing is wrong.
_Avoid_: content, data, feed

**Assistance**:
The gated part of **Information** covering programmes, eligibility, applications,
and benefits. Only a **Verified Citizen** can see it.
_Avoid_: benefits (that is a subset), welfare (that is one service type), aid

**Routing**:
Choosing the responsible **Office**, **Unit**, and destination for a **Case**.
_Avoid_: navigation, directions

**Coordination**:
The operational job of getting a **Unit** to a **Case** and moving the case
through response to closure. Routing is one step inside it.
_Avoid_: dispatch (as the name of the whole job), transport service

### People and organisations

**LGU**:
A city or municipality tenant. One deployment can hold many LGUs.
_Avoid_: tenant, client, agency

**Office**:
An organisational unit inside an **LGU** that publishes information or handles
**Cases**: command center, BFP, CHO/EMS, CSWDO, PNP, barangay, hospital.
_Avoid_: department, desk

**Staff**:
An authenticated person with a role in an **Office**.
_Avoid_: admin (that is one role), operator (that is one role)

**Citizen**:
An authenticated end user with a phone-verified account.
_Avoid_: user, resident, member

**Guest**:
An anonymous session with public **Information** access and emergency
**Case** creation. A guest is not a **Citizen** until the account is verified by
phone.
_Avoid_: anonymous user, visitor

**Verified Citizen**:
A **Citizen** whose government ID has been approved by an LGU verifier. Only a
Verified Citizen can see **Assistance**.
_Avoid_: verified user, beneficiary

**Responder**:
A **Staff** member assigned to a **Unit** and therefore allowed to see the
**Case** and its **Medical Snapshot**.
_Avoid_: driver, crew (crew is the collection)

**Partner Office**:
An **Office** that is not an LGU department — PNP, BFP, a hospital, or an NGO —
but receives **Cases** or publishes **Facility** content under a service
agreement with the **LGU**.
_Avoid_: agency (that is the organisation, not the queue)

### Coordination

**Case**:
The central record of a request for help, whether it is transport, fire, rescue,
police, or welfare, and whether it came from a citizen, guest, operator, or
partner.
_Avoid_: report, ticket, request, incident

**Offer**:
A time-boxed invitation to an **Office** or **Unit** to take a **Case**. It can be
accepted, declined, or expire.
_Avoid_: dispatch, assignment

**Assignment**:
Accepted responsibility for a **Case** by an **Office** and, usually, a **Unit**.
A case has one primary assignment and any number of supporting ones.
_Avoid_: job, task

**Unit**:
A vehicle or team that can respond: ambulance, fire truck, rescue team, patrol,
boat.
_Avoid_: vehicle, resource

**Position**:
A GPS ping from a **Unit** while it is assigned to a **Case**.
_Avoid_: location (that is a place), ping

**Case Update**:
A structured message about a **Case** that the citizen is allowed to read.
_Avoid_: chat, message, comment

**Case Event**:
An append-only audit record of something that happened to a **Case**.
_Avoid_: log, update

**Medical Snapshot**:
An immutable, consented copy of a citizen's **Medical Profile** attached to one
**Case**.
_Avoid_: medical record, health record

**After-Action**:
The review of a closed **Case** and the response times and outcomes around it.
_Avoid_: report, retrospective

### Information

**Facility**:
An LGU-verified place that provides care or services.
_Avoid_: clinic, hospital (those are facility kinds), listing

**Verification**:
The **LGU**'s review of a **Facility**'s structural facts, recorded with source,
evidence, verifier, and next review date.
_Avoid_: approval, audit

**Structural Fact**:
A **Facility** attribute the **LGU** verifies and owns: identity, ownership,
address, contacts, hours, services, accreditation, public information.
_Avoid_: static data, profile

**Live Status**:
A **Facility** attribute reported by the facility and allowed to expire: ER
status, ambulance availability, optional bed count.
_Avoid_: realtime data, availability

**Derived State**:
A value the system computes rather than verifies: open/closed from hours,
distance and ETA, freshness.
_Avoid_: calculated field

**Freshness**:
The age of a **Live Status** value relative to its fresh window and TTL, shown as
fresh, aging, stale, or unknown.
_Avoid_: timestamp

**Facility Operator**:
A **Staff** member authorized by the **LGU** to update one **Facility**'s live
status and hours.
_Avoid_: hospital admin, owner

**Advisory**:
A time-bound public notice about a hazard or event.
_Avoid_: alert (that is the UI surface), warning (that is one level)

**Guide**:
Static readiness or first-aid content published by an **LGU**.
_Avoid_: article, tip

**Directory Entry**:
A verified hotline or desk contact.
_Avoid_: hotline (that is one kind), contact

**Content Revision**:
An append-only snapshot of a published item at the moment it changed.
_Avoid_: version, history

### Assistance

**Programme**:
An assistance scheme published by an **LGU** or agency, with requirements and an
owning **Office**.
_Avoid_: benefit, assistance (that is the whole surface)

**Requirement**:
A document or eligibility condition attached to a **Programme**.
_Avoid_: document (that is one kind), rule

**Application**:
A **Verified Citizen**'s request under a **Programme**, tracked through review and
decision.
_Avoid_: claim, request

**Household Member**:
A person in a citizen's household whose details are used for eligibility.
_Avoid_: dependent (that is one relationship), family
