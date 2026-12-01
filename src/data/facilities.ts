export type ChipTone = 'verified' | 'urgent' | 'caution' | 'emergency' | 'neutral'

export type Service = {
  icon: string
  name: string
  detail: string
  state?: 'ready' | 'busy' | 'limited'
}

export type Facility = {
  id: string
  name: string
  short: string
  type: string
  ownership: string
  level: string
  area: string
  address: string
  distance: string
  drive: string
  status: string
  tone: ChipTone
  capacity: number
  bedCount: string
  phone: string
  hours: string
  access: string
  coords: [number, number]
  tags: { label: string; icon: string }[]
  services: Service[]
  verified: string
}

export const facilities: Facility[] = [
  {
    id: 'pcgh',
    name: 'Pasig City General Hospital',
    short: 'PCGH',
    type: 'Level 3 Tertiary Center',
    ownership: 'LGU Tertiary Public',
    level: 'Level 3 • Level 1 Trauma',
    area: 'Maybunga',
    address: 'M. Eusebio Avenue, Barangay Maybunga, Pasig City',
    distance: '1.2 km',
    drive: '4m',
    status: 'OPEN 24/7',
    tone: 'verified',
    capacity: 82,
    bedCount: '2 Free ICU',
    phone: '(02) 8643-0000',
    hours: 'Open 24 hours',
    access: 'West Gate • Eusebio cor. C. Raymundo',
    coords: [14.5782, 121.0874],
    tags: [
      { label: 'Blood', icon: 'bloodtype' },
      { label: 'Trauma III', icon: 'emergency' },
    ],
    services: [
      { icon: 'medical_services', name: 'Trauma', detail: 'Level 1 bay', state: 'ready' },
      { icon: 'child_care', name: 'Pedia ICU', detail: '2 beds', state: 'limited' },
      { icon: 'water_drop', name: 'Dialysis', detail: '6 chairs', state: 'ready' },
      { icon: 'radiology', name: 'CT / X-Ray', detail: '24/7', state: 'ready' },
      { icon: 'biotech', name: 'Blood Bank', detail: 'O+ stock', state: 'ready' },
      { icon: 'pregnant_woman', name: 'OB-GYN', detail: 'On call', state: 'ready' },
    ],
    verified: 'City Health Office Sync • Today, 08:30 AM',
  },
  {
    id: 'rizal',
    name: 'Rizal Medical Center',
    short: 'Rizal Med',
    type: 'Public hospital',
    ownership: 'DOH Retained Hospital',
    level: 'Level III • Trauma Center',
    area: 'Pasig',
    address: 'Pasig Blvd, Brgy. Pineda, Pasig City',
    distance: '2.1 km',
    drive: '7m',
    status: 'High Flow',
    tone: 'emergency',
    capacity: 94,
    bedCount: '14 Beds Free',
    phone: '(02) 8671-9740',
    hours: 'Open 24 hours',
    access: 'Trauma Bay East Ramp',
    coords: [14.5684, 121.0667],
    tags: [
      { label: 'Blood', icon: 'bloodtype' },
      { label: 'Trauma III', icon: 'emergency' },
    ],
    services: [
      { icon: 'emergency', name: 'Trauma', detail: 'Level III', state: 'busy' },
      { icon: 'local_fire_department', name: 'Burn Unit', detail: 'Sub-specialty', state: 'ready' },
      { icon: 'child_care', name: 'NICU', detail: '4 beds', state: 'limited' },
      { icon: 'cardiology', name: 'Hemodialysis', detail: '12 chairs', state: 'busy' },
    ],
    verified: 'DOH-NCR Licensing • Verified Nov 2024',
  },
  {
    id: 'pcch',
    name: "Pasig City Children's Hospital",
    short: "Children's",
    type: 'Pediatric hospital',
    ownership: 'LGU Specialized',
    level: 'Level 2 • Pediatric',
    area: 'Pasig',
    address: 'Caruncho Avenue, Brgy. San Nicolas, Pasig City',
    distance: '3.0 km',
    drive: '9m',
    status: 'Pediatric ER',
    tone: 'verified',
    capacity: 61,
    bedCount: '8 Beds Free',
    phone: '(02) 8643-2222',
    hours: 'Open 24 hours',
    access: 'Main Pediatric ER • Gate 1',
    coords: [14.5629, 121.0789],
    tags: [
      { label: 'ICU', icon: 'child_care' },
      { label: 'NICU', icon: 'crib' },
    ],
    services: [
      { icon: 'child_care', name: 'Pedia ICU', detail: '4 free', state: 'ready' },
      { icon: 'crib', name: 'NICU', detail: '6 beds', state: 'ready' },
      { icon: 'vaccines', name: 'Immunization', detail: 'Walk-in', state: 'ready' },
      { icon: 'psychology', name: 'Pedia Neuro', detail: 'On call', state: 'limited' },
    ],
    verified: 'City Health Office Sync • 2h ago',
  },
  {
    id: 'san-nicolas',
    name: 'San Nicolas Health Center',
    short: 'San Nicolas',
    type: 'Health center',
    ownership: 'Barangay LGU',
    level: 'Primary Care • BHS',
    area: 'San Nicolas',
    address: 'Eusebio Avenue, Brgy. San Nicolas, Pasig City',
    distance: '0.8 km',
    drive: '10m',
    status: 'Walk-In',
    tone: 'neutral',
    capacity: 34,
    bedCount: 'No ER',
    phone: '(02) 8643-3310',
    hours: 'Open until 5 PM',
    access: 'Main entrance • Ground floor',
    coords: [14.5598, 121.0859],
    tags: [
      { label: 'Maternal', icon: 'pregnant_woman' },
      { label: 'Till 5 PM', icon: 'schedule' },
    ],
    services: [
      { icon: 'pregnant_woman', name: 'Maternal', detail: 'Prenatal', state: 'ready' },
      { icon: 'vaccines', name: 'Vaccines', detail: 'Adult & pedia', state: 'ready' },
      { icon: 'medication', name: 'Pharmacy', detail: 'Libreng Gamot', state: 'ready' },
      { icon: 'stethoscope', name: 'Consult', detail: 'Walk-in', state: 'limited' },
    ],
    verified: 'Barangay Health Office • 3h ago',
  },
  {
    id: 'pinagbuhatan',
    name: 'Pinagbuhatan Super Health Center',
    short: 'Pinagbuhatan',
    type: 'Super health center',
    ownership: 'LGU Super Health',
    level: 'Primary Care Plus',
    area: 'Pinagbuhatan',
    address: 'A. Mabini St, Brgy. Pinagbuhatan, Pasig City',
    distance: '4.6 km',
    drive: '13m',
    status: 'Open',
    tone: 'verified',
    capacity: 46,
    bedCount: 'Observation only',
    phone: '(02) 8643-4420',
    hours: 'Open 24 hours',
    access: 'Main entrance • Ambulance bay',
    coords: [14.5537, 121.0946],
    tags: [
      { label: '24/7', icon: 'schedule' },
      { label: 'Vaccines', icon: 'vaccines' },
    ],
    services: [
      { icon: 'vaccines', name: 'Vaccines', detail: 'All ages', state: 'ready' },
      { icon: 'pregnant_woman', name: 'Birthing', detail: '2 rooms', state: 'ready' },
      { icon: 'medication', name: 'Pharmacy', detail: 'Stocked', state: 'ready' },
    ],
    verified: 'City Health Office Sync • 1h ago',
  },
  {
    id: 'rosario',
    name: 'Rosario Barangay Health Station',
    short: 'Rosario HC',
    type: 'Barangay health station',
    ownership: 'LGU Primary Care',
    level: 'Primary Care • BHS',
    area: 'Rosario',
    address: 'Ortigas Ave ext, Brgy. Rosario, Pasig',
    distance: '5.2 km',
    drive: '16m',
    status: 'Open',
    tone: 'verified',
    capacity: 29,
    bedCount: 'No ER',
    phone: '(02) 8643-7712',
    hours: 'Mon–Sat • 8 AM–5 PM',
    access: 'Main entrance',
    coords: [14.5762, 121.0861],
    tags: [
      { label: 'Maternal', icon: 'pregnant_woman' },
      { label: 'Pharmacy', icon: 'medication' },
    ],
    services: [
      { icon: 'pregnant_woman', name: 'Birthing', detail: 'On call', state: 'limited' },
      { icon: 'medication', name: 'Pharmacy', detail: 'Regular stocks', state: 'ready' },
    ],
    verified: 'CHO Field Audit • Oct 2024',
  },
  {
    id: 'taguig-dialysis',
    name: 'Pasig Dialysis Center (St. Jude Partner)',
    short: 'Dialysis Center',
    type: 'Ambulatory dialysis clinic',
    ownership: 'Private • PhilHealth accredited',
    level: 'Ambulatory • Partner',
    area: 'Malinao',
    address: 'Caruncho Ave, Brgy. Malinao, Pasig City',
    distance: '2.8 km',
    drive: '8m',
    status: 'Open',
    tone: 'verified',
    capacity: 55,
    bedCount: '6 chairs free',
    phone: '(02) 8642-9110',
    hours: 'Mon–Sat • 6 AM–10 PM',
    access: 'Main lobby',
    coords: [14.5611, 121.0733],
    tags: [
      { label: 'Dialysis', icon: 'water_drop' },
      { label: 'PhilHealth', icon: 'verified' },
    ],
    services: [
      { icon: 'water_drop', name: 'Hemodialysis', detail: '18 chairs', state: 'ready' },
      { icon: 'biotech', name: 'Renal Labs', detail: 'Same day', state: 'ready' },
    ],
    verified: 'PhilHealth Registry 2024',
  },
]

export const facilityById = (id?: string) => facilities.find((f) => f.id === id) ?? facilities[0]
