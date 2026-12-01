export type ProgrammeFeature = { icon: string; title: string; detail: string; tone?: 'green' | 'red' | 'primary' | 'muted' }

export type Programme = {
  id: string
  title: string
  short: string
  agency: string
  category: string
  tag: string
  tagTone: 'verified' | 'urgent' | 'caution' | 'neutral'
  status: 'Active' | 'Review' | 'Draft'
  ceiling: string
  cycle: string
  summary: string
  eligibility: string[]
  documents: { icon: string; title: string; detail: string }[]
  benefits: { icon: string; title: string; detail: string }[]
  features: ProgrammeFeature[]
  footer: string
  action: string
  ref: string
  verified: string
  icon: string
}

export const programmes: Programme[] = [
  {
    id: 'aics',
    title: 'Medical Financial Assistance (AICS Health Fund)',
    short: 'AICS Medical Subsidy',
    agency: 'City Social Welfare and Development Office (CSWDO)',
    category: 'Hospitalization Grants',
    tag: 'FEATURED CITY PROGRAMME • ACTIVE',
    tagTone: 'urgent',
    status: 'Active',
    ceiling: '₱50,000',
    cycle: 'Rolling open',
    summary:
      'Provides direct payment assistance up to ₱50,000 for emergency hospitalization, diagnostic procedures, hemodialysis cycles, and essential prescription medications.',
    eligibility: [
      "Registered Pasig resident (Voter's ID or Barangay Certificate of Indigency required).",
      'Patient must be admitted in a public LGU partner hospital.',
      'A relative filer is allowed with a valid government ID.',
    ],
    documents: [
      { icon: 'verified_user', title: 'Barangay Indigency', detail: '3 Mos Validity' },
      { icon: 'clinical_notes', title: 'Clinical Abstract', detail: "Doctor's Rx & Seal" },
      { icon: 'receipt_long', title: 'Hospital Bill', detail: 'PhilHealth Deducted' },
      { icon: 'badge', title: 'Gov / Voter ID', detail: 'Original + Copy' },
    ],
    benefits: [
      { icon: 'cardiology', title: 'Inpatient & Surgery', detail: 'ICU, OR, Recovery' },
      { icon: 'radiology', title: 'Diagnostics', detail: 'CT, MRI, 2D Echo' },
      { icon: 'bloodtype', title: 'Hemodialysis', detail: 'Kits & EPO Injections' },
      { icon: 'medication', title: 'Prescription Meds', detail: 'Chemo & Maintenance' },
    ],
    features: [
      { icon: 'bloodtype', title: 'Dialysis Cycles', detail: 'Full copay aid' },
      { icon: 'vital_signs', title: 'Chemotherapy', detail: 'Infusion grants', tone: 'red' },
      { icon: 'orthopedics', title: 'Ortho Implants', detail: 'Plates & screws', tone: 'green' },
      { icon: 'monitor_heart', title: 'Pacemaker Units', detail: 'Hardware subsidy' },
    ],
    footer: 'Pasig Indigency / CSWDO Endorsed',
    action: "Apply at Mayor's Desk",
    ref: 'LGU-CSW-042',
    verified: 'Verified by CHO • Oct 14, 2024',
    icon: 'account_balance',
  },
  {
    id: 'libreng-gamot',
    title: 'Free Maintenance Medicine (Libreng Gamot)',
    short: 'Libreng Gamot',
    agency: 'Pasig City Health Office (CHO)',
    category: 'Maintenance Meds',
    tag: '100% FREE • MONTHLY REFILL',
    tagTone: 'verified',
    status: 'Active',
    ceiling: '100% Free',
    cycle: 'Monthly refill',
    summary:
      'Prescription-based distribution of Losartan, Amlodipine, and Metformin supplies fulfilled by local barangay health stations.',
    eligibility: [
      'Registered Pasig resident with a current maintenance prescription.',
      'Hypertension, diabetes, or asthma diagnosis from a licensed physician.',
      'Pick-up at the assigned barangay health center.',
    ],
    documents: [
      { icon: 'description', title: 'Original Rx', detail: 'Within 6 months' },
      { icon: 'badge', title: 'Pasig Resident ID', detail: 'Original + Copy' },
      { icon: 'clinical_notes', title: 'Clinical Record', detail: 'CHO or RHU' },
    ],
    benefits: [
      { icon: 'cardiology', title: 'Hypertension', detail: 'Amlodipine / Losartan' },
      { icon: 'water_drop', title: 'Diabetes', detail: 'Metformin 500mg' },
      { icon: 'air', title: 'Asthma Care', detail: 'Salbutamol Inhaler' },
    ],
    features: [
      { icon: 'cardiology', title: 'Hypertension', detail: 'Amlodipine / Losartan' },
      { icon: 'water_drop', title: 'Diabetes', detail: 'Metformin 500mg', tone: 'green' },
      { icon: 'air', title: 'Asthma Care', detail: 'Salbutamol Inhaler', tone: 'primary' },
    ],
    footer: '30 Barangay Health Centers',
    action: 'Pick-up Guide',
    ref: 'LGU-CHO-118',
    verified: 'Verified by CHO • Nov 26, 2024',
    icon: 'medication',
  },
  {
    id: 'mayors-grant',
    title: "Mayor's Special Medical Calamity Assistance",
    short: "Mayor's Medical Aid",
    agency: 'Office of the Mayor • Direct Subsidy',
    category: 'Hospitalization Grants',
    tag: 'SPECIAL GRANTS • YEAR-ROUND',
    tagTone: 'urgent',
    status: 'Active',
    ceiling: 'Case-based',
    cycle: 'Year-round',
    summary:
      'Special medical calamity support for dialysis cycles, chemotherapy infusion grants, orthopedic implants, and pacemaker hardware.',
    eligibility: [
      'Pasig resident with a CSWDO endorsement.',
      'Certificate of indigency from the barangay.',
      'Hospital abstract and itemized quotation for hardware or treatment.',
    ],
    documents: [
      { icon: 'verified_user', title: 'Barangay Indigency', detail: 'Current year' },
      { icon: 'clinical_notes', title: 'Medical Abstract', detail: 'Signed by specialist' },
      { icon: 'request_quote', title: 'Itemized Quote', detail: 'Hospital or supplier' },
    ],
    benefits: [
      { icon: 'bloodtype', title: 'Dialysis Cycles', detail: 'Full copay aid' },
      { icon: 'vital_signs', title: 'Chemotherapy', detail: 'Infusion grants' },
      { icon: 'orthopedics', title: 'Ortho Implants', detail: 'Plates & screws' },
      { icon: 'monitor_heart', title: 'Pacemaker Units', detail: 'Hardware subsidy' },
    ],
    features: [
      { icon: 'bloodtype', title: 'Dialysis Cycles', detail: 'Full copay aid' },
      { icon: 'vital_signs', title: 'Chemotherapy', detail: 'Infusion grants', tone: 'red' },
      { icon: 'orthopedics', title: 'Ortho Implants', detail: 'Plates & screws', tone: 'green' },
      { icon: 'monitor_heart', title: 'Pacemaker Units', detail: 'Hardware subsidy' },
    ],
    footer: 'Pasig Indigency / CSWDO Endorsed',
    action: "Apply at Mayor's Desk",
    ref: 'LGU-MAY-2024',
    verified: 'Verified by Mayor’s Office • Oct 2024',
    icon: 'emergency_share',
  },
  {
    id: 'newborn',
    title: 'Newborn Screening & Maternal Care',
    short: 'Newborn & Maternal',
    agency: 'Pasig Lying-In Network & PCGH',
    category: 'Maternal Subsidy',
    tag: '100% COVERED • CITY BIRTHING CENTERS',
    tagTone: 'verified',
    status: 'Active',
    ceiling: '100% Covered',
    cycle: 'Per delivery',
    summary:
      'Expanded newborn screening, prenatal laboratories, maternal vitamins, and a complete safe delivery pack across certified city birthing clinics.',
    eligibility: [
      'Pregnant Pasig resident enrolled in a city birthing clinic.',
      'At least one prenatal consultation before admission.',
      'Valid Pasig residency document.',
    ],
    documents: [
      { icon: 'badge', title: 'Pasig Resident ID', detail: 'Original + Copy' },
      { icon: 'pregnant_woman', title: 'Prenatal Record', detail: 'Clinic booklet' },
    ],
    benefits: [
      { icon: 'colorize', title: 'ENBS Blood Spot', detail: 'Metabolic Panel' },
      { icon: 'pregnant_woman', title: 'Prenatal Care', detail: 'Labs & Ultrasound' },
      { icon: 'medication', title: 'Maternal Vitamins', detail: 'Iron & Folic Acid' },
      { icon: 'child_friendly', title: 'Safe Delivery', detail: 'Complete Pack' },
    ],
    features: [
      { icon: 'colorize', title: 'ENBS Blood Spot', detail: 'Metabolic Panel' },
      { icon: 'pregnant_woman', title: 'Prenatal Care', detail: 'Labs & Ultrasound', tone: 'green' },
      { icon: 'medication', title: 'Maternal Vitamins', detail: 'Iron & Folic Acid' },
      { icon: 'child_friendly', title: 'Safe Delivery', detail: 'Complete Pack' },
    ],
    footer: '4 Certified Birthing Clinics',
    action: 'View Clinics (4)',
    ref: 'LGU-CHO-MAT',
    verified: 'Verified by CHO • Nov 2024',
    icon: 'child_friendly',
  },
  {
    id: 'senior-pwd',
    title: 'Senior & PWD Wellness & Mobility Aid',
    short: 'Senior & PWD Aid',
    agency: 'OSCA & Pasig PDAO Office',
    category: 'Senior & PWD Aid',
    tag: 'SENIOR & PWD WELFARE • QUARTERLY',
    tagTone: 'neutral',
    status: 'Active',
    ceiling: 'Device-based',
    cycle: 'Quarterly',
    summary:
      'Wheelchair grants, hearing aid screening, flu and pneumococcal vaccination, spectacles, and vision support for OSCA and PWD ID holders.',
    eligibility: [
      'Pasig OSCA or PWD ID holder.',
      'Device request endorsed by a licensed physician or therapist.',
      'Quarterly schedule confirmation at the OSCA desk.',
    ],
    documents: [
      { icon: 'badge', title: 'OSCA / PWD ID', detail: 'Original + Copy' },
      { icon: 'medical_information', title: 'Medical Certificate', detail: 'Recent issuance' },
    ],
    benefits: [
      { icon: 'accessible_forward', title: 'Wheelchair Grants', detail: 'Assessment-based' },
      { icon: 'hearing', title: 'Hearing Aid Screening', detail: 'Quarterly' },
      { icon: 'vaccines', title: 'Flu & Pneumococcal', detail: 'Free' },
      { icon: 'medical_information', title: 'Spectacles & Vision', detail: 'Voucher' },
    ],
    features: [
      { icon: 'accessible_forward', title: 'Wheelchair Grants', detail: '' },
      { icon: 'hearing', title: 'Hearing Aid Screening', detail: '', tone: 'green' },
      { icon: 'vaccines', title: 'Flu & Pneumococcal', detail: '' },
      { icon: 'medical_information', title: 'Spectacles & Vision', detail: '', tone: 'red' },
    ],
    footer: 'OSCA / PWD ID Holders',
    action: 'Check Schedule',
    ref: 'LGU-OSCA-204',
    verified: 'Verified by OSCA • Oct 2024',
    icon: 'elderly',
  },
  {
    id: 'dialysis',
    title: 'Pasig Dialysis Subsidy Assistance',
    short: 'Dialysis Subsidy',
    agency: "Mayor's Special Medical Assistance Fund",
    category: 'Renal Care',
    tag: 'RENAL CARE • ANNUAL QUOTA',
    tagTone: 'caution',
    status: 'Review',
    ceiling: '₱3,000 / session',
    cycle: 'Up to 90 sessions / yr',
    summary:
      'Per-session copay support for hemodialysis patients, including kits and erythropoietin injections, while the annual quota remains open.',
    eligibility: [
      'Pasig resident with end-stage renal disease.',
      'PhilHealth dialysis coverage on record.',
      'Enrolled partner dialysis center.',
    ],
    documents: [
      { icon: 'water_drop', title: 'Nephrology Abstract', detail: 'Current' },
      { icon: 'receipt_long', title: 'Session Ledger', detail: 'Center issued' },
      { icon: 'badge', title: 'Pasig Resident ID', detail: 'Original + Copy' },
    ],
    benefits: [
      { icon: 'water_drop', title: 'Dialysis Sessions', detail: '₱3,000 / session' },
      { icon: 'biotech', title: 'Renal Labs', detail: 'Quarterly panel' },
      { icon: 'medication', title: 'EPO Injections', detail: 'Per protocol' },
    ],
    features: [
      { icon: 'water_drop', title: 'Sessions', detail: '90 / year' },
      { icon: 'biotech', title: 'Renal Labs', detail: 'Covered', tone: 'green' },
    ],
    footer: 'Annual Quota Close • Dec 31',
    action: 'Check quota',
    ref: 'LGU-REN-088',
    verified: 'Review • Fiscal ceiling re-allocation',
    icon: 'water_drop',
  },
  {
    id: 'konsulta',
    title: 'PhilHealth Konsulta CHO Co-Pay Shield',
    short: 'Konsulta Co-Pay',
    agency: 'PhilHealth & Pasig LGU',
    category: 'Primary Care',
    tag: 'PRIMARY CARE • FIRST CONTACT',
    tagTone: 'verified',
    status: 'Active',
    ceiling: 'Co-pay',
    cycle: 'Per consultation',
    summary:
      'Covers primary care consultations, select laboratories, and essential medicines for PhilHealth Konsulta registrants enrolled with a Pasig CHO facility.',
    eligibility: [
      'PhilHealth Konsulta registrant assigned to a Pasig CHO provider.',
      'Valid Pasig residency record.',
      'Consultation at a participating city health center.',
    ],
    documents: [
      { icon: 'badge', title: 'PhilHealth ID', detail: 'Konsulta registered' },
      { icon: 'badge', title: 'Pasig Resident ID', detail: 'Original + Copy' },
    ],
    benefits: [
      { icon: 'stethoscope', title: 'Consultations', detail: 'Primary care' },
      { icon: 'science', title: 'Basic Labs', detail: 'CBC, urinalysis' },
      { icon: 'medication', title: 'Essential Meds', detail: 'Formulary' },
    ],
    features: [
      { icon: 'stethoscope', title: 'Consult', detail: 'Co-pay' },
      { icon: 'science', title: 'Labs', detail: 'Covered', tone: 'green' },
    ],
    footer: 'All 30 Barangay Health Centers',
    action: 'Find clinic',
    ref: 'LGU-PHIC-024',
    verified: 'Verified by CHO • Nov 12, 2024',
    icon: 'health_and_safety',
  },
  {
    id: 'cancer',
    title: 'Cancer Treatment Access & Infusion Grant',
    short: 'Cancer Access',
    agency: 'Pasig City Health Office • Oncology Desk',
    category: 'Hospitalization Grants',
    tag: 'ONCOLOGY • CASE REVIEW',
    tagTone: 'verified',
    status: 'Active',
    ceiling: 'Case-based',
    cycle: 'Per treatment cycle',
    summary:
      'Infusion grants and chemotherapy copay support for indigent Pasig residents referred by a public oncology service.',
    eligibility: [
      'Pasig resident with an oncology referral.',
      'CSWDO indigency certificate.',
      'Treatment plan from a public or partner hospital.',
    ],
    documents: [
      { icon: 'clinical_notes', title: 'Oncology Plan', detail: 'Signed' },
      { icon: 'verified_user', title: 'Indigency', detail: 'Current year' },
    ],
    benefits: [
      { icon: 'vital_signs', title: 'Chemotherapy', detail: 'Infusion grant' },
      { icon: 'medication', title: 'Supportive Meds', detail: 'Per protocol' },
    ],
    features: [
      { icon: 'vital_signs', title: 'Chemo', detail: 'Infusion' },
      { icon: 'medication', title: 'Support', detail: 'Meds', tone: 'green' },
    ],
    footer: 'Passig CHO Oncology Desk',
    action: 'Request review',
    ref: 'LGU-ONC-301',
    verified: 'Verified by CHO • Oct 2024',
    icon: 'vital_signs',
  },
]

export const programmeById = (id?: string) => programmes.find((p) => p.id === id) ?? programmes[0]
