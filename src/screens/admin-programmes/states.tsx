import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function ProgrammesSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-20 w-full rounded-2xl" />
      <div className="grid grid-cols-4 gap-3">{[0, 1, 2, 3].map((i) => <Skeleton key={i} className="h-28 rounded-2xl" />)}</div>
      <Skeleton className="h-12 w-full rounded-2xl" />
      <Skeleton className="h-[420px] w-full rounded-2xl" />
    </div>
  )
}

export function ProgrammesError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="cloud_off" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Registry sync interrupted</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">The LGU assistance registry did not respond. The last published snapshot remains live to citizens.</p>
      <Button className="mt-4" icon="refresh" onClick={onRetry}>Retry registry</Button>
    </div>
  )
}

export function ProgrammesEmpty({ onReset }: { onReset: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-outline-variant bg-white py-16 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="volunteer_activism" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">No programme matches</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Clear the category, status, or search filter.</p>
      <Button className="mt-4" onClick={onReset}>Reset registry filters</Button>
    </div>
  )
}
