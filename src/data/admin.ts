import type { ChipTone } from './facilities'

export type AdminFacility = {
  id: string
  name: string
  area: string
  ownership: string
  level: string
  beacon: string
  beds: string
  ambulances: string
  updated: string
  verification: 'Verified Clean' | 'Needs Review' | 'Stale Heartbeat'
  verificationTone: ChipTone
  published: boolean
  audit: string
}

export const adminFacilities: AdminFacility[] = [
  {
    id: 'REC-2024-PCGH-01',
    name: 'Pasig City General Hospital',
    area: 'Brgy. Maybunga, Pasig City',
    ownership: 'LGU Tertiary Public',
    level: 'Level 3 • Level 1 Trauma',
    beacon: 'Trauma: OPEN',
    beds: '14 Beds Free',
    ambulances: '3 Amb. Active',
    updated: '18m ago',
    verification: 'Verified Clean',
    verificationTone: 'verified',
    published: true,
    audit: 'CHO / J. Santos',
  },
  {
    id: 'REC-2024-RMC-04',
    name: 'Rizal Medical Center',
    area: 'Pasig Blvd, Brgy. Pineda',
    ownership: 'DOH Retained',
    level: 'Level III • Trauma Center',
    beacon: 'Trauma: HIGH FLOW',
    beds: '6 Beds Free',
    ambulances: '2 Amb. Active',
    updated: '4m ago',
    verification: 'Needs Review',
    verificationTone: 'caution',
    published: true,
    audit: 'DOH / M. Rivera',
  },
  {
    id: 'REC-2024-PCCH-02',
    name: "Pasig City Children's Hospital",
    area: 'Brgy. San Nicolas, Pasig City',
    ownership: 'LGU Specialized',
    level: 'Level 2 • Pediatric',
    beacon: 'Pedia ER: OPEN',
    beds: '8 Beds Free',
    ambulances: '1 Amb. Active',
    updated: '32m ago',
    verification: 'Verified Clean',
    verificationTone: 'verified',
    published: true,
    audit: 'CHO / E. Rivera',
  },
  {
    id: 'REC-2024-SNHC-11',
    name: 'San Nicolas Health Center',
    area: 'Brgy. San Nicolas, Pasig City',
    ownership: 'Barangay LGU',
    level: 'Primary Care • BHS',
    beacon: 'Walk-in: OPEN',
    beds: 'No ER',
    ambulances: '0 Active',
    updated: '1h ago',
    verification: 'Verified Clean',
    verificationTone: 'verified',
    published: true,
    audit: 'BHO / L. Cruz',
  },
  {
    id: 'REC-2024-PSHC-08',
    name: 'Pinagbuhatan Super Health Center',
    area: 'Brgy. Pinagbuhatan, Pasig',
    ownership: 'LGU Super Health',
    level: 'Primary Care Plus',
    beacon: 'Birthing: OPEN',
    beds: '4 Obs. Beds',
    ambulances: '1 Amb. Active',
    updated: '2h ago',
    verification: 'Stale Heartbeat',
    verificationTone: 'emergency',
    published: true,
    audit: 'CHO / J. Santos',
  },
  {
    id: 'REC-2024-TMC-19',
    name: 'The Medical City Ortigas',
    area: 'Ortigas Center, Pasig',
    ownership: 'Private Tertiary',
    level: 'Level 3 • Private',
    beacon: 'ER Capacity silent',
    beds: '—',
    ambulances: '—',
    updated: '68m ago',
    verification: 'Stale Heartbeat',
    verificationTone: 'emergency',
    published: true,
    audit: 'Telemetry / auto',
  },
  {
    id: 'REC-2024-RHC-23',
    name: 'Rosario Barangay Health Station',
    area: 'Brgy. Rosario, Pasig',
    ownership: 'LGU Primary Care',
    level: 'Primary Care • BHS',
    beacon: 'Walk-in: OPEN',
    beds: 'No ER',
    ambulances: '0 Active',
    updated: '3h ago',
    verification: 'Needs Review',
    verificationTone: 'caution',
    published: false,
    audit: 'BHO / L. Cruz',
  },
  {
    id: 'REC-2024-PDC-31',
    name: 'Pasig Dialysis Center (St. Jude Partner)',
    area: 'Brgy. Malinao, Pasig City',
    ownership: 'Private Partner',
    level: 'Ambulatory Dialysis',
    beacon: '6 chairs free',
    beds: 'No ER',
    ambulances: '0 Active',
    updated: '12m ago',
    verification: 'Needs Review',
    verificationTone: 'caution',
    published: false,
    audit: 'CHO / E. Rivera',
  },
]

export type Candidate = {
  id: string
  confidence: number
  name: string
  type: string
  address: string
  phone: string
  hours: string
  warning?: string
  conflict?: string
  source: string
  match: string
}

export const candidates: Candidate[] = [
  {
    id: 'CAND-8812',
    confidence: 94,
    name: 'Pasig Dialysis Center (St. Jude Partner)',
    type: 'Ambulatory Dialysis Clinic • Private PhilHealth Accredited',
    address: 'Caruncho Ave, Brgy. Malinao, Pasig City',
    phone: '+63 (02) 8642 9110 / +63 917 882 1209',
    hours: 'Mon-Sat: 06:00 - 22:00 • 3 Triage Shifts',
    warning: 'Missing ER Trauma Gate Coords',
    source: 'PhilHealth Registry 2024',
    match: '94% Confidence',
  },
  {
    id: 'CAND-8815',
    confidence: 78,
    name: 'Barangay Rosario Barangay Health Station',
    type: 'Primary Civic Care • LGU Pasig City Managed',
    address: 'Ortigas Ave ext, Brgy. Rosario, Pasig',
    phone: '+63 (02) 8643 7712',
    hours: 'Operating hours inconsistency',
    conflict:
      'DOH registry logs 08:00–17:00 weekdays. LGU FB dispatch announcement lists 24/7 birthing services.',
    source: 'DOH-NHFR: BHS-13740402',
    match: 'Conflict Detected • 78% Match',
  },
  {
    id: 'CAND-8821',
    confidence: 91,
    name: 'Rizal Medical Center / DOH Outpatient',
    type: 'Public Hospital / OP Clinic',
    address: 'Pasig Boulevard Cor Shaw, Pineda, Pasig',
    phone: '+63 917 555 0192',
    hours: 'Mon-Fri 08:00 - 17:00',
    source: 'DOH NHFR v2',
    match: '91% Confidence',
  },
  {
    id: 'CAND-8827',
    confidence: 88,
    name: 'Maybunga Community Health Annex',
    type: 'Barangay Health Station',
    address: 'Eusebio Ave, Brgy. Maybunga, Pasig',
    phone: '+63 (02) 8643 0000',
    hours: 'Mon-Sat 07:00 - 19:00',
    source: 'OpenStreetMap Metro Manila',
    match: '88% Confidence',
  },
]

export const duplicateFields = [
  { field: 'Official facility name', canonical: 'Rizal Medical Center', candidate: 'Rizal Med Center / DOH Outpatient', keep: 'canonical' },
  { field: 'Address', canonical: 'Pasig Blvd, Brgy. Pineda, Pasig City', candidate: 'Pasig Boulevard Cor Shaw, Pineda, Pasig', keep: 'canonical' },
  { field: 'ER access gate', canonical: 'Trauma Bay East Ramp', candidate: 'Unspecified (Main Gate Only)', keep: 'canonical' },
  { field: 'Triage tier', canonical: 'DOH Level III Tertiary General', candidate: 'Public Hospital / OP Clinic', keep: 'canonical' },
  { field: 'Emergency phone', canonical: '+63 2 8671-9740 (Trunk 24/7)', candidate: '+63 917 555 0192 (Mobile/Unvetted)', keep: 'canonical' },
  { field: 'Clinical services', canonical: '18 Validated Capabilities', candidate: '4 Incomplete Services', keep: 'canonical' },
  { field: 'Ingestion source', canonical: '6 Sources (DOH-NCR & CHO)', candidate: 'Web DeepSearch Crawler #819', keep: 'canonical' },
]
