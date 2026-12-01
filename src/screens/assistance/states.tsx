import { motion } from 'framer-motion'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function AssistanceSkeleton() {
  return (
    <div className="space-y-4 p-4" aria-busy="true">
      <Skeleton className="h-5 w-52" />
      <Skeleton className="h-10 w-full" />
      <Skeleton className="h-14 w-full rounded-2xl" />
      <Skeleton className="h-10 w-full rounded-2xl" />
      <div className="flex gap-2">{[0, 1, 2].map((i) => <Skeleton key={i} className="h-8 w-28 rounded-full" />)}</div>
      <Skeleton className="h-[420px] w-full rounded-3xl" />
      <Skeleton className="h-[150px] w-full rounded-2xl" />
    </div>
  )
}

export function AssistanceEmpty({ onReset }: { onReset: () => void }) {
  return (
    <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} className="rounded-3xl border border-hairline bg-white p-6 text-center shadow-tier1">
      <span className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="volunteer_activism" size={30} /></span>
      <h3 className="mt-3 font-display text-[18px] font-bold text-on-surface">No aid programme matches</h3>
      <p className="mt-1 text-body-sm text-on-surface-variant">Search a benefit, agency, or medicine name.</p>
      <Button size="md" className="mt-4" onClick={onReset}>Reset filters</Button>
    </motion.div>
  )
}

export function AssistanceError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="cloud_off" size={30} /></span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">Civic aid directory offline</h2>
      <p className="mt-1 max-w-[280px] text-body-sm text-on-surface-variant">The LGU subsidy registry could not be reached. The last cached pack is still available.</p>
      <Button className="mt-4" size="md" icon="refresh" onClick={onRetry}>Retry directory</Button>
    </div>
  )
}
