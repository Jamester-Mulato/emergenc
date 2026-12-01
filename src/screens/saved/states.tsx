import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function SavedSkeleton() {
  return (
    <div className="space-y-3.5 p-4" aria-busy="true">
      <Skeleton className="h-8 w-52" />
      <Skeleton className="h-20 w-full rounded-3xl" />
      <Skeleton className="h-64 w-full rounded-3xl" />
      <Skeleton className="h-16 w-full rounded-2xl" />
      <Skeleton className="h-16 w-full rounded-2xl" />
      <Skeleton className="h-28 w-full rounded-3xl" />
    </div>
  )
}

export function SavedError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="sd_card_alert" size={30} /></span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">Local pack unreadable</h2>
      <p className="mt-1 max-w-[280px] text-body-sm text-on-surface-variant">The device cache could not be opened. Your saved records were not uploaded anywhere.</p>
      <Button className="mt-4" size="md" icon="refresh" onClick={onRetry}>Retry storage</Button>
    </div>
  )
}

export function SavedEmpty({ onBrowse }: { onBrowse: () => void }) {
  return (
    <div className="p-4">
      <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-7 text-center shadow-tier1">
        <span className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="offline_pin" size={30} /></span>
        <h2 className="mt-4 font-display text-[19px] font-bold text-on-surface">No offline pack yet</h2>
        <p className="mt-1 text-body-sm text-on-surface-variant">Save a facility or aid programme and it will live here, encrypted on this device.</p>
        <Button className="mt-4" size="md" icon="explore" onClick={onBrowse}>Browse verified care</Button>
      </div>
    </div>
  )
}
