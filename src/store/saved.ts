import { create } from 'zustand'
import { persist } from 'zustand/middleware'

type SavedState = {
  facilities: string[]
  programmes: string[]
  packProgress: number
  lastSync: string
  toggleFacility: (id: string) => void
  toggleProgramme: (id: string) => void
  clearAll: () => void
  syncPack: () => void
  setPackProgress: (value: number) => void
}

export const useSavedStore = create<SavedState>()(
  persist(
    (set) => ({
      facilities: ['pcgh', 'rizal', 'san-nicolas'],
      programmes: ['aics', 'libreng-gamot'],
      packProgress: 1,
      lastSync: 'Today 08:30 AM • LGU Direct',
      toggleFacility: (id) =>
        set((state) => ({
          facilities: state.facilities.includes(id)
            ? state.facilities.filter((item) => item !== id)
            : [...state.facilities, id],
        })),
      toggleProgramme: (id) =>
        set((state) => ({
          programmes: state.programmes.includes(id)
            ? state.programmes.filter((item) => item !== id)
            : [...state.programmes, id],
        })),
      clearAll: () => set({ facilities: [], programmes: [] }),
      syncPack: () => set({ packProgress: 1, lastSync: 'Today 08:30 AM • LGU Direct' }),
      setPackProgress: (value) => set({ packProgress: Math.min(1, Math.max(0, value)) }),
    }),
    { name: 'emergenc-saved-v1' },
  ),
)
