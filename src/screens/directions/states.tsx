import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function DirectionsSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-10 w-full rounded-full" />
      <Skeleton className="h-16 w-full rounded-2xl" />
      <Skeleton className="h-[250px] w-full rounded-3xl" />
      <Skeleton className="h-48 w-full rounded-3xl" />
      <Skeleton className="h-24 w-full rounded-2xl" />
    </div>
  )
}

export function DirectionsEmpty() {
  return (
    <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-6 text-center">
      <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="route" size={26} /></span>
      <p className="mt-2 text-[14px] font-bold text-on-surface">Route vector not cached</p>
      <p className="mt-1 text-[10px] text-muted">Reconnect to download the West Gate approach.</p>
    </div>
  )
}

export function DirectionsError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="wrong_location" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Route unavailable</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Call the ER desk and ask for the West Gate trauma bay approach.</p>
      <a href="tel:0286430000" className="mt-4 inline-flex h-12 items-center gap-2 rounded-2xl bg-primary-container px-5 text-label-lg font-bold text-white"><Icon name="call" size={19} fill />Call ER triage</a>
      <button type="button" onClick={onRetry} className="mt-3 text-[10px] font-bold text-secondary">Retry route</button>
    </div>
  )
}
