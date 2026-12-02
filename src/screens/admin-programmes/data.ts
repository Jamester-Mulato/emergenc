import { programmes } from '../../data/programmes'

export type AdminProgramme = {
  id: string
  title: string
  agency: string
  category: 'Hospitalization' | 'Pharmacy & Meds' | 'Maternal & Child' | 'Renal Care' | 'Senior & PWD'
  ceiling: string
  cycle: string
  status: 'LIVE' | 'REVIEW' | 'DRAFT' | 'ARCHIVED'
  verified: string
  icon: string
}

// MOCK — LGU assistance registry rows
export const adminProgrammes: AdminProgramme[] = [
  {
    id: 'aics',
    title: 'Medical Assistance to Indigent Patients (AICS)',
    agency: 'Pasig City Social Welfare & DSWD Triage',
    category: 'Hospitalization',
    ceiling: 'Up to ₱50,000',
    cycle: 'Per hospitalization event',
    status: 'LIVE',
    verified: 'Verified Nov 28, 2024 by Officer J. Santos, R.N.',
    icon: 'local_hospital',
  },
  {
    id: 'libreng-gamot',
    title: 'Libreng Gamot Para sa Batang Pasigueño',
    agency: 'Pasig City Health Office (CHO) Pharmacy Section',
    category: 'Pharmacy & Meds',
    ceiling: '100% Free',
    cycle: 'Monthly refill • 30 barangay health centers',
    status: 'LIVE',
    verified: 'Verified Nov 26, 2024 by Dr. E. Rivera, CHO',
    icon: 'medication',
  },
  {
    id: 'dialysis',
    title: 'Pasig Dialysis Subsidy Assistance',
    agency: "Mayor's Special Medical Assistance Fund",
    category: 'Renal Care',
    ceiling: '₱3,000 / session',
    cycle: 'Up to 90 sessions/yr • expiring Dec 31',
    status: 'REVIEW',
    verified: 'Verified Oct 14, 2024 • fiscal ceiling re-allocation',
    icon: 'water_drop',
  },
  {
    id: 'konsulta',
    title: 'PhilHealth Konsulta CHO Co-Pay Shield',
    agency: 'Philippine Health Insurance Corp & Pasig LGU',
    category: 'Pharmacy & Meds',
    ceiling: 'Co-pay',
    cycle: 'Per primary-care consult',
    status: 'LIVE',
    verified: 'Verified Nov 12, 2024 by Lead Officer J. Santos',
    icon: 'health_and_safety',
  },
  {
    id: 'newborn',
    title: 'Newborn Screening & Maternal Care',
    agency: 'Pasig Lying-In Network & PCGH',
    category: 'Maternal & Child',
    ceiling: '100% Covered',
    cycle: 'Per delivery • 4 certified clinics',
    status: 'LIVE',
    verified: 'Verified Nov 2024 by CHO Maternal Desk',
    icon: 'child_friendly',
  },
  {
    id: 'senior-pwd',
    title: 'Senior & PWD Wellness & Mobility Aid',
    agency: 'OSCA & Pasig PDAO Office',
    category: 'Senior & PWD',
    ceiling: 'Device-based',
    cycle: 'Quarterly schedule',
    status: 'LIVE',
    verified: 'Verified Oct 2024 by OSCA',
    icon: 'elderly',
  },
  {
    id: 'mayors-grant',
    title: "Mayor's Special Medical Calamity Assistance",
    agency: 'Office of the Mayor • Direct Subsidy',
    category: 'Hospitalization',
    ceiling: 'Case-based',
    cycle: 'Year-round',
    status: 'LIVE',
    verified: 'Verified Oct 2024 by Mayor’s Office',
    icon: 'emergency_share',
  },
  {
    id: 'cancer',
    title: 'Cancer Treatment Access & Infusion Grant',
    agency: 'Pasig City Health Office • Oncology Desk',
    category: 'Hospitalization',
    ceiling: 'Case-based',
    cycle: 'Per treatment cycle',
    status: 'LIVE',
    verified: 'Verified Oct 2024 by CHO Oncology',
    icon: 'vital_signs',
  },
  {
    id: 'dental',
    title: 'Pasig Dental & Oral Health Subsidy',
    agency: 'City Health Office Dental Division',
    category: 'Pharmacy & Meds',
    ceiling: '₱8,000 / case',
    cycle: 'Q4 quota • expiring Dec 31',
    status: 'REVIEW',
    verified: 'Draft pending CHO dental audit',
    icon: 'dentistry',
  },
  {
    id: 'tb-dots',
    title: 'TB Direct Observed Therapy Allowance',
    agency: 'Pasig CHO Tuberculosis Program',
    category: 'Pharmacy & Meds',
    ceiling: '₱1,500 / month',
    cycle: 'Six-month DOT course',
    status: 'DRAFT',
    verified: 'Draft not yet published',
    icon: 'pulmonology',
  },
  {
    id: 'nutrition',
    title: 'Barangay Nutrition & Feeding Grant',
    agency: 'Pasig Nutrition Office & Barangay Councils',
    category: 'Maternal & Child',
    ceiling: 'Program-based',
    cycle: 'Quarterly feeding cycle',
    status: 'DRAFT',
    verified: 'Draft pending budget confirmation',
    icon: 'nutrition',
  },
  {
    id: 'archive-dialysis',
    title: 'Legacy Dialysis Transport Voucher',
    agency: 'Pasig City Health Office',
    category: 'Renal Care',
    ceiling: '₱500 / trip',
    cycle: 'Archived 2023',
    status: 'ARCHIVED',
    verified: 'Archived • superseded by 2024 renal program',
    icon: 'archive',
  },
]

export const registryMetrics = [
  { icon: 'verified_user', label: 'Active civic programmes', value: '12', detail: 'Published • 100% mobile directory coverage' },
  { icon: 'payments', label: 'Total grant allocation', value: '₱120.4M', detail: 'FY 2025 • ₱81.8M disbursed' },
  { icon: 'schedule', label: 'Expiring / needs review', value: '02', detail: 'Q4 expiry • Pasig Dialysis & Dental' },
  { icon: 'published_with_changes', label: 'Registry freshness', value: '100%', detail: 'Cross-audited with DSWD & CSWD' },
]

export const programmeSeed = programmes.map((programme) => programme.title)
