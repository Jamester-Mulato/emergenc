# EmergenC — Complete Implementation Specification

**Supplied:** 2026-11-30
**Status:** binding authority for the 2026-11-30 reset.
**Companion design:** `2026-11-30-emergenc-reset-design.md`

This file records the requirements supplied for the reset. Where the design document
adds technical detail, this file wins on product requirements.

## General instruction

Modify the existing EmergenC project; do not start a second product. Inspect the
existing Flutter app, LGU dashboard, Supabase database/migrations, authentication and
permissions, and the facilities/assistance/saved/profile/SOS implementations. Reuse
what works. Do not rebuild working components unnecessarily. Follow the parts
sequentially; do not implement everything in one uncontrolled operation.

---

## Part 1 — Shared database

One Supabase/PostgreSQL database shared by the LGU website and the Flutter app. No
separate databases per application.

### 1.1 Facilities

Every facility has: `facility_id`, `official_name`, `common_name`, `facility_type`,
`ownership`, `address`, `latitude`, `longitude`, `entrance_latitude`,
`entrance_longitude`, `entrance_access_note`, `hours_summary`, `main_contact_number`,
`facility_description`, `facility_image`, `available_services`,
`emergency_availability`, `verification_status`, `verified_by`, `verified_at`,
`last_updated_at`, `publication_status`.

Unique identifier per facility. Building coordinates stay separate from entrance
coordinates. Do not automatically use building coordinates as the navigation
destination when entrance coordinates are available.

### 1.2 Assistance

Every programme has: `assistance_id`, `program_name`, `issuing_agency`,
`assistance_category`, `description`, `eligible_beneficiaries`,
`eligibility_conditions`, `required_documents`, `application_procedure`,
`benefit_coverage`, `benefit_amount` (only if officially available),
`geographic_coverage`, `application_deadline`, `official_contact`, `retrieval_date`,
`publication_date`, `verification_status`, `verified_by`, `verified_at`,
`last_updated_at`, `publication_status`.

Never invent missing amounts, deadlines, or eligibility conditions.

### 1.3 Sources

Separate source-recording mechanism. Every discovered facility and assistance artifact
retains its references: `source_id`, `related_record_id`, `record_type`,
`source_title`, `source_url`, `issuing_organization`, `source_type`, `publication_date`,
`retrieval_date`, `source_reliability_notes`. Multiple sources per record. Do not
discard original document links.

### 1.4 User accounts

1. LGU Administrator / City Health Officer
2. Facility Operator

Fields: `user_id`, `full_name`, `email`, `account_role`, `assigned_facility_id`,
`account_status`, `created_at`. Operators are restricted and do not automatically
receive authority to approve or publish.

### 1.5 Verification history

`record_id`, `record_type`, `action`, `previous_values`, `updated_values`,
`responsible_user`, `remarks`, `timestamp`. Record every approval, rejection,
modification, publication, and withdrawal.

### 1.6 DeepSearch history

`search_id`, `search_type`, `search_query`, `search_location`, `search_date`,
`search_status`, `number_of_results`, `search_errors`. Officers can distinguish
results from different sessions.

### 1.7 Media resources

`media_id`, `title`, `emergency_category`, `description`, `media_type`,
`original_source`, `licensing_permission`, `file_location`, `duration`, `language`,
`review_status`, `reviewer`, `reviewed_at`, `content_version`, `last_checked_at`.
Flutter retrieves authorized instructional videos and supporting media.

### 1.8 Security

RLS must ensure: citizens read published public information; citizens cannot modify
records; LGU officers manage authorized records; only authorized officers approve and
publish; operators access only their permitted facility; unpublished information is
inaccessible to citizens; private administrative information is never exposed.

---

## Part 2 — LGU web dashboard

Exactly three primary sections: **FACILITIES**, **ASSISTANCE**, **SETTINGS**.

### Section A — Facilities

- List of Cabadbaran City healthcare facilities.
- Search bar; facility type filter; ownership filter; verification status filter.
- Add Facility, Edit Facility, View Details.
- Facility DeepSearch button and Assistance DeepSearch button, both inside Facilities.

#### Add/Edit form

1. Official name
2. Common name
3. Facility type
4. Ownership
5. Address
6. Latitude
7. Longitude
8. Entrance latitude
9. Entrance longitude
10. Entrance access note
11. Hours summary
12. Main contact number
13. Facility description
14. Available services
15. Emergency availability
16. Facility image
17. Supporting source references

Individual field editing; save without recreating; validate coordinates, telephone
numbers, required fields, duplicates.

#### Facility DeepSearch

Search existing facilities in Cabadbaran, official government directories, and credible
healthcare sources. Retrieve information; extract fields; addresses and coordinates;
identify missing and conflicting information; detect duplicates; retain source URL for
every result; display discoveries. Do not auto-register or publish.

#### Discovery review

Show retrieved information, sources, original links, missing fields, conflicts,
potential duplicates, retrieval date. Allow per-field edit, comparison with existing
records, merge/update, save as pending, approve/reject, publish only after approval.
Do not assume a facility is operational because it appeared in a search. Do not invent
entrance coordinates or contact numbers.

### Section B — Assistance

#### Assistance DeepSearch

Button inside Facilities. Discover medical, financial, hospitalization, medicine,
laboratory, diagnostic, government healthcare, PhilHealth, DSWD, DOH, provincial, local,
and other legitimate healthcare benefits. Prioritize official government sources and
issuing organizations. Search national, regional, provincial, and local programmes
relevant to Cabadbaran residents; do not limit to Cabadbaran-based programmes.

#### Extract

Program name, issuing agency, description, category, eligible beneficiaries,
eligibility conditions, required documents, application procedure, benefit coverage,
officially published amount, geographic coverage, deadline, official contact, original
document links, publication date, retrieval date. Mark unavailable information unknown.
Never fabricate.

#### Transfer

Save discoveries as unpublished records; preserve sources; extract available
information; identify duplicates and conflicts; display in Assistance. Facilities
initiates; Assistance evaluates.

#### Assistance screen

Program name, issuing agency, category, discovery date, verification status, last
updated. Search bar, category filters, status filters, artifact details, review action.

#### Verification overlay

Show: program name, issuing agency, category, description, eligible beneficiaries,
eligibility conditions, required documents, application procedure, benefit coverage,
benefit amount if available, geographic coverage, deadline, official contact, source
title, source organization, original source website, direct document links, retrieval
date, publication date, missing/uncertain information. Every source link clickable.
Do not treat an AI summary as proof.

#### Review decisions

- **APPROVE:** verified; authorized officer may publish; available to Flutter.
- **NEEDS REVIEW:** unpublished; preserve information; allow further evaluation.
- **REJECT:** prevent publication; record reason; preserve history.

DeepSearch never approves its own discoveries. Only authorized LGU officers approve and
publish.

#### Maintenance

Edit programmes; update eligibility, documents, procedures, deadlines; withdraw
discontinued programmes; re-verify outdated information; detect expired deadlines; do not
present expired programmes as current; preserve history.

### Section C — Settings

Only LGU-side account and dashboard personalisation: officer profile, display name,
profile image, password management, account security, notification preferences,
dashboard appearance, session management, sign out. No facility or assistance
management.

---

## Part 3 — Verification and publication

### 3.1 States

Discovered; Pending Verification; Verified; Published; Needs Review; Rejected; Expired;
Withdrawn. Verification status stays separate from publication status. Verified does not
automatically mean public.

### 3.2 Source reliability

Priority: official government publications; official government agency websites;
official healthcare facility publications; recognized public healthcare organizations;
other credible sources. For every source retain URL, issuing organization, retrieval
date, publication date when available. Identify conflicting and unavailable information.
Do not fabricate evidence.

### 3.3 Duplicate detection

Before adding: search existing records; compare official/common names; compare addresses
and identifying information; identify possible duplicates; display existing records;
allow update of an existing record. Do not create duplicate public listings.

### 3.4 Freshness

Display last verified date, last updated date, last source retrieval date, current
verification status. Flag potentially outdated records. Allow re-verification without a
new record. Expired and withdrawn assistance disappears from active public listings.

---

## Part 4 — Flutter connection

Use the existing Flutter source; do not create a second mobile app. Connect to the shared
Supabase backend. Retrieve only published facilities and assistance. Do not expose
pending, rejected, unpublished, expired, or withdrawn records as active information.

### Facilities sync

On publish: save approved information, make available through the public backend,
synchronize Flutter, display with the existing facilities screen design and ordering. On
update: synchronize updated information. On withdrawal: remove from active listings. No
new app release for ordinary data updates.

### Assistance sync

On publish: make approved information available, synchronize Flutter, display in
Assistance. On update: synchronize. On expiry/withdrawal: remove from active listings.

### Offline sync

Preserve existing offline functionality: cache synchronized facilities and assistance;
make cache available offline; display last successful sync date; refresh when online;
replace outdated cache after successful sync; keep cache on failure. Never display stale
information as freshly verified.

---

## Part 5 — Flutter navigation

### Replace Saved with Assistance

Primary navigation replaces Saved with Assistance. Assistance shows LGU-approved
programmes with search, category filters, descriptions, eligibility conditions, required
documents, application procedure, benefit coverage, official contacts, official document
links. Do not process applications.

### Move Saved into Profile

Preserve existing Saved functionality and implementation inside Profile.

### Preserve Facilities screen

Keep current facilities arrangement and visual structure. Preserve facility details,
available services, operating hours, contact shortcut, entrance access notes, directions
to the actual entrance, last verified information. Use published LGU information.

---

## Part 6 — SOS 911 emergency guidance

SOS has two primary functions: direct emergency calling and emergency safety/instructional
guidance. Not an incident-reporting, dispatch, or tracking system. Keep the call action
visible and accessible.

### Categories

1. Difficulty breathing
2. Unconscious or unresponsive person
3. Person not breathing normally
4. Severe bleeding
5. Choking
6. Seizures
7. Chest pain
8. Stroke warning signs
9. Severe burns
10. Suspected poisoning

Each has its own instructional page.

### Page structure

A. Recognize the emergency (situation + warning signs).
B. What to do (short numbered instructions; life-saving actions first; when to call).
C. What NOT to do (dangerous actions, common mistakes).
D. What to tell emergency responders (condition, location, observations).
E. Visual demonstration (illustration, diagram, animation, or verified video).
F. Emergency call shortcut (accessible 911 action).

Short and readable under stress.

### CPR

Dedicated section for unresponsive and not breathing normally:

1. Check surroundings are safe.
2. Check responsiveness.
3. Recognize abnormal/absent breathing.
4. Call 911 or direct another person to call.
5. Request an AED if available.
6. Age-appropriate CPR guidance.
7. Continue until help arrives or recovery.

Distinguish adult, child, infant. Separate trained and untrained rescuer instructions.
Do not make an untrained citizen perform an unreliable pulse assessment. Use medically
reviewed first-aid guidance.

### Videos

Actual instructional videos, not only text: adult hands-only CPR; adult CPR with rescue
breaths; child CPR; infant CPR; AED use; recovery position; choking first aid; severe
bleeding control. Prioritize Philippine Red Cross, Philippine DOH, recognized Red Cross,
and established first-aid/resuscitation organizations. Evaluate the Philippine Red Cross
Safety Services video "How to do Hands-only CPR?" as a potential adult CPR resource. Do
not trust a video because it appears in search results; verify source, accuracy,
relevance, suitability.

### Pre-downloaded videos

Identify essential videos; verify source/accuracy; obtain permission for local storage
and offline distribution; package with the app or download from an authorized media
host; store locally; provide offline player; show download/storage status; allow optional
downloads; verify integrity; preserve essential videos when temporary caches are
cleared where technically appropriate. Do not depend on YouTube streaming. Do not scrape
or illegally download. An embedded YouTube player is not an offline asset. Prefer
officially downloadable videos with in-app offline distribution permission.

### Video information

Title, emergency category, publishing organization, original source, language,
duration, last review date, offline availability, link to original source. If outdated
or withdrawn, flag for review and replace with an approved alternative.

### Offline instructions

Bundle essential written guidance, what to do, what not to do, CPR, diagrams, essential
approved videos, and the emergency calling shortcut (subject to device network). The
citizen must not need a website for essential instructions.

### Medical safeguards

Review all instructions against authoritative first-aid guidance: Philippine Red Cross,
Philippine DOH, recognized resuscitation councils, International Red Cross, established
first-aid authorities. Store original source and review date. Do not publish AI-generated
medical instructions directly to citizens. Do not present videos as a substitute for
practical training.

---

## Part 7 — Profile and citizen experience

Preserve existing Profile functionality. Move Saved into Profile. Preserve account and
profile features. Show saved facilities and saved assistance in the saved-items area.

For facilities and assistance: meaningful information, contact details, official source
links, last verified date, clear identification of unavailable information. Avoid
claiming a facility is open or a service available unless supported by current
information. Do not imply published information guarantees admission, treatment, or
benefit eligibility.

---

## Part 8 — System maintenance and security

### Roles

LGU administrators manage authorized records. Only authorized officers approve and
publish. Facility operators have restricted facility permissions. Citizens cannot modify
public records. Unpublished information is not publicly accessible.

### Audit

Record who created, modified, approved, rejected, published, and withdrew a record, and
when.

### Safe updates

Preserve the previous version; save the new version; record the responsible officer and
modification date; re-evaluate verification when necessary; synchronize the approved
version to Flutter. Do not silently overwrite verification history.

---

## Part 9 — Testing

1. Facility discovery: DeepSearch → Discovery → Source Inspection → Duplicate Detection
   → Editing → Verification → Approval → Publication → Synchronization → Flutter.
   Unapproved facilities never appear publicly.
2. Assistance discovery: DeepSearch → Artifact Retrieval → Source Inspection → Document
   Links → Officer Evaluation → Approval → Publication → Synchronization → Flutter.
   Unapproved assistance never appears publicly.
3. Publication states: Discovered, Pending Verification, Verified, Published, Needs
   Review, Rejected, Expired, Withdrawn. Each produces correct public visibility.
4. Offline: cached facilities/assistance available; last-sync date shown; emergency
   instructions available; approved videos play offline; calling available when network
   permits.
5. SOS: open categories; read instructions; view CPR demonstrations; play downloaded
   videos offline; open official sources online; use 911 shortcut; access without
   authentication; access essential instructions without internet.
6. Entire app: LGU auth; facilities management; facility DeepSearch; assistance
   DeepSearch; review overlay; approval/rejection; publication; DB sync; Flutter
   facilities; Flutter assistance; Saved inside Profile; SOS 911; offline sync; role
   permissions; audit history. Fix errors before declaring complete.

---

## Final product rules

Two product ends only:

1. **LGU Web Dashboard** — facility discovery, assistance discovery, verification,
   management, publication. Exactly three primary sections: Facilities, Assistance,
   Settings.
2. **Flutter Citizen Application** — facility discovery/navigation, LGU-verified
   assistance information, saved facilities/assistance, emergency calling, emergency
   safety instructions, offline instructional resources.

Do not introduce incident reporting, patient tracking, responder tracking, emergency
dispatch, case management, assistance application processing, unnecessary dashboards, or
unnecessary primary navigation tabs.

## Implementation discipline

For every major step: inspect existing implementation; identify reuse; identify changes;
implement only required changes; run relevant tests; report completed and incomplete
work; wait for approval before the next major stage. Do not claim a feature works because
its interface exists. A feature is complete only when functionality, database behavior,
permissions, and integration are tested.
