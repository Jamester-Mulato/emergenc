import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function CareSkeleton() {
  return (
    <div className="space-y-4 p-4" aria-busy="true" aria-label="Loading care feed">
      <Skeleton className="h-12 w-full rounded-2xl" />
      <Skeleton className="h-12 w-full rounded-2xl" />
      <div className="flex gap-2 overflow-hidden">
        {[0, 1, 2, 3].map((i) => <Skeleton key={i} className="h-8 w-24 shrink-0 rounded-full" />)}
      </div>
      <Skeleton className="h-[330px] w-full rounded-3xl" />
      <div className="flex items-center justify-between">
        <Skeleton className="h-4 w-40" />
        <Skeleton className="h-3 w-20" />
      </div>
      {[0, 1, 2].map((i) => <Skeleton key={i} className="h-[150px] w-full rounded-2xl" />)}
    </div>
  )
}

export function CareEmpty({ onClear }: { onClear: () => void }) {
  return (
    <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} className="rounded-3xl border border-hairline bg-white p-7 text-center shadow-tier1">
      <span className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline">
        <Icon name="search_off" size={30} />
      </span>
      <h3 className="mt-4 font-display text-[18px] font-bold text-on-surface">No verified facility matches</h3>
      <p className="mt-1 text-body-sm text-on-surface-variant">Try another service, barangay, or remove a filter.</p>
      <Button size="md" className="mt-4" onClick={onClear}>Clear search</Button>
    </motion.div>
  )
}

export function CareError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency">
        <Icon name="cloud_off" size={30} />
      </span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">Care feed unavailable</h2>
      <p className="mt-1 max-w-[280px] text-body-sm text-on-surface-variant">The LGU directory did not respond. Cached facilities remain readable offline.</p>
      <div className="mt-5 flex gap-2">
        <Button size="md" icon="refresh" onClick={onRetry}>Retry</Button>
        <Link to="/saved" className="inline-flex h-12 items-center rounded-2xl border border-hairline bg-white px-4 text-label-lg font-semibold text-on-surface">
          Open saved pack
        </Link>
      </div>
    </div>
  )
}

export function OfflineBanner({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="mx-4 mt-3 flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
      <Icon name="offline_bolt" size={18} className="text-caution" />
      <p className="min-w-0 flex-1 text-[10px] font-semibold text-on-surface">Offline — showing the last verified civic cache.</p>
      <button type="button" onClick={onRetry} className="text-[10px] font-bold text-caution">Retry</button>
    </div>
  )
}
