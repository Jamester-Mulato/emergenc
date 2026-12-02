import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function DuplicatesSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-24 w-full rounded-2xl" />
      <Skeleton className="h-12 w-full rounded-2xl" />
      <div className="grid gap-3 xl:grid-cols-2"><Skeleton className="h-[420px] rounded-2xl" /><Skeleton className="h-[420px] rounded-2xl" /></div>
      <Skeleton className="h-56 w-full rounded-2xl" />
    </div>
  )
}

export function DuplicatesError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="sync_problem" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Conflict workspace unavailable</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">The merge engine could not load. No records were changed.</p>
      <Button className="mt-4" icon="refresh" onClick={onRetry}>Retry conflict</Button>
    </div>
  )
}

export function DuplicatesEmpty() {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-outline-variant bg-white py-16 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="check_circle" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">No duplicates pending</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">The registry is clean. Geo-cluster matching found no new conflicts.</p>
    </div>
  )
}
