import { motion } from 'framer-motion'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function MapSkeleton() {
  return (
    <div className="relative h-[calc(100dvh-64px-66px)] overflow-hidden bg-surface-container" aria-busy="true">
      <div className="absolute inset-0 map-grid opacity-60" />
      <Skeleton className="absolute left-4 right-4 top-4 h-14 rounded-2xl" />
      <Skeleton className="absolute bottom-5 left-4 right-4 h-[220px] rounded-3xl" />
    </div>
  )
}

export function MapEmpty({ onReset }: { onReset: () => void }) {
  return (
    <div className="absolute inset-x-4 top-28 z-30 rounded-2xl border border-hairline bg-white p-4 text-center shadow-tier2">
      <span className="mx-auto flex h-10 w-10 items-center justify-center rounded-full bg-surface-container-low text-outline">
        <Icon name="location_off" size={22} />
      </span>
      <p className="mt-2 text-[13px] font-bold text-on-surface">No pins match this filter</p>
      <p className="text-[10px] text-muted">Showing the verified Pasig civic grid.</p>
      <Button size="sm" className="mt-2" onClick={onReset}>Reset map</Button>
    </div>
  )
}

export function MapError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex h-[calc(100dvh-64px-66px)] flex-col items-center justify-center bg-surface p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency">
        <Icon name="explore_off" size={30} />
      </span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">Map tiles unavailable</h2>
      <p className="mt-1 max-w-[260px] text-body-sm text-on-surface-variant">The spatial mesh could not load. Verified facility cards are still available in Care.</p>
      <Button className="mt-4" size="md" icon="refresh" onClick={onRetry}>Retry map</Button>
    </div>
  )
}

export function MapOffline() {
  return (
    <motion.div initial={{ opacity: 0, y: -6 }} animate={{ opacity: 1, y: 0 }} className="absolute inset-x-4 top-[86px] z-30 flex items-center gap-2 rounded-xl border border-caution/20 bg-caution/10 px-3 py-2">
      <Icon name="offline_pin" size={16} className="text-caution" />
      <p className="text-[9px] font-semibold text-on-surface">Offline vector pack • 4.8 MB • Mesh 2025.1</p>
    </motion.div>
  )
}
