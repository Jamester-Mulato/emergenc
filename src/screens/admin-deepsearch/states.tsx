import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function DeepSearchSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-44 w-full rounded-2xl" />
      <div className="grid grid-cols-4 gap-3">{[0, 1, 2, 3].map((i) => <Skeleton key={i} className="h-24 rounded-2xl" />)}</div>
      <Skeleton className="h-48 w-full rounded-2xl" />
    </div>
  )
}

export function DeepSearchError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="cloud_off" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Ingestion worker offline</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">The crawl worker did not respond. Existing candidate drafts remain intact.</p>
      <Button className="mt-4" icon="refresh" onClick={onRetry}>Retry worker</Button>
    </div>
  )
}

export function DeepSearchEmpty({ onRun }: { onRun: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-outline-variant bg-white py-14 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="search_off" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">No candidate matches</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Broaden the confidence filter or run a new discovery pass.</p>
      <Button className="mt-4" icon="radar" onClick={onRun}>Run DeepSearch</Button>
    </div>
  )
}
