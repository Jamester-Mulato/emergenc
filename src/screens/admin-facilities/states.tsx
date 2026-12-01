import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function AdminFacilitiesSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-20 w-full rounded-2xl" />
      <div className="grid grid-cols-4 gap-3">{[0, 1, 2, 3].map((i) => <Skeleton key={i} className="h-32 rounded-2xl" />)}</div>
      <Skeleton className="h-14 w-full rounded-2xl" />
      <Skeleton className="h-[420px] w-full rounded-2xl" />
    </div>
  )
}

export function AdminFacilitiesEmpty({ onReset }: { onReset: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-outline-variant bg-white py-16 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="domain_disabled" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">No facility matches</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Clear the filters or search a different barangay.</p>
      <Button className="mt-4" size="md" onClick={onReset}>Reset workspace filters</Button>
    </div>
  )
}

export function AdminFacilitiesError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="cloud_off" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Registry telemetry unavailable</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">The Supabase LGU cluster did not respond. Last verified snapshot remains visible to citizens.</p>
      <Button className="mt-4" size="md" icon="refresh" onClick={onRetry}>Retry registry</Button>
    </div>
  )
}
