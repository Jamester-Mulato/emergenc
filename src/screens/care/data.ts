export type CareFilter = 'All' | 'Emergency 24/7' | 'Public / LGU' | 'Dialysis' | 'Maternity'

export const careFilters: { label: CareFilter; count: number }[] = [
  { label: 'All', count: 14 },
  { label: 'Emergency 24/7', count: 5 },
  { label: 'Public / LGU', count: 6 },
  { label: 'Dialysis', count: 4 },
  { label: 'Maternity', count: 8 },
]

export const sortOptions = ['By Proximity', 'By Wait Time', 'By Name'] as const
export type SortOption = (typeof sortOptions)[number]

export const careStats = [
  { icon: 'verified_user', value: '14', label: 'Verified', detail: 'CHO synced' },
  { icon: 'emergency', value: '5', label: 'ER open', detail: '24/7' },
  { icon: 'timer', value: '4m', label: 'Nearest', detail: 'PCGH' },
]
