export const emergencyGuidance = [
  { icon: 'cardiology', tone: 'Critical', title: 'No Breath', action: 'CPR 30:2' },
  { icon: 'bloodtype', tone: 'Critical', title: 'Bleeding', action: 'Pressure' },
  { icon: 'air', tone: 'Urgent', title: 'Choking', action: '5 Thrusts' },
  { icon: 'ecg_heart', tone: 'Urgent', title: 'Chest Pain', action: 'Rest 911' },
  { icon: 'psychology', tone: 'FAST', title: 'Stroke', action: 'Face Arms' },
  { icon: 'mode_heat', tone: 'Care', title: 'Burns', action: 'Cool Water' },
]

export const cprSections = [
  {
    letter: 'A',
    verb: 'Check',
    title: 'Recognize Arrest',
    rows: [
      { icon: 'front_hand', title: 'Tap Shoulders', detail: '"Are you OK?"' },
      { icon: 'airwave', title: 'Gasping = Stop', detail: 'Agonal snorts' },
    ],
  },
  {
    letter: 'B',
    verb: 'Call',
    title: 'Call 911 & Prep',
    rows: [
      { icon: 'campaign', title: 'Point & delegate', detail: '"YOU, call 911!"' },
      { icon: 'floor', title: 'Firm hard floor', detail: 'Never bed' },
    ],
  },
  {
    letter: 'C',
    verb: 'Push',
    title: 'High-Quality Compressions',
    rows: [
      { icon: 'health_and_safety', title: 'Sternum Center', detail: 'Interlock 2 hands' },
      { icon: 'straighten', title: '90° Locked Arms', detail: 'Upper body weight' },
      { icon: 'replay', title: 'Full Recoil', detail: 'Complete bounce' },
    ],
  },
  {
    letter: 'D',
    verb: 'Mode',
    title: 'Breaths vs Hands-Only',
    rows: [
      { icon: 'lungs', title: 'Untrained', detail: 'Continuous hands-only' },
      { icon: 'medical_services', title: 'Certified', detail: '30 pushes / 2 breaths' },
    ],
  },
  {
    letter: 'E',
    verb: 'Avoid',
    title: 'Critical "DO NOTs"',
    rows: [
      { icon: 'do_not_disturb', title: 'Never pause', detail: 'Until AED arrives' },
      { icon: 'cancel', title: 'Do not lean', detail: 'Allow full recoil' },
      { icon: 'cancel', title: 'Do not fear ribs', detail: 'Action saves lives' },
    ],
  },
  {
    letter: 'F',
    verb: '911',
    title: 'Dispatcher Briefing',
    rows: [
      { icon: 'headset_mic', title: 'Location', detail: 'Barangay & floor' },
      { icon: 'person', title: 'Victim', detail: 'Age & gasping' },
      { icon: 'ecg_heart', title: 'Status', detail: 'CPR in progress' },
    ],
  },
]

export const routeSteps = [
  { icon: 'straight', distance: '450m', title: 'Middle Lane', detail: '', note: 'Start from Pasig Blvd southbound' },
  { icon: 'fork_right', distance: '600m', title: 'Caruncho Ave toward C-5', detail: '', note: 'Red Pylon Right' },
  { icon: 'turn_left', distance: '150m', title: 'Left onto Eusebio Ave', detail: '', note: 'Flash Hazards' },
  { icon: 'local_hospital', distance: 'Gate 2', title: 'Bay 2 Priority Lane', detail: '< 90s Intake', note: 'West Gate Trauma Bay' },
]

export const iceContacts = [
  { name: 'Mom', relation: 'Home', number: '+63 917 555 0192', icon: 'family_restroom' },
  { name: 'Dr. Reyes', relation: 'Clinic', number: '+63 928 555 4401', icon: 'stethoscope' },
]
