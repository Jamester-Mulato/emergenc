import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function ProgrammeSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-4 w-48" />
      <Skeleton className="h-8 w-full" />
      <Skeleton className="h-52 w-full rounded-3xl" />
      <Skeleton className="h-36 w-full rounded-3xl" />
      <Skeleton className="h-48 w-full rounded-3xl" />
    </div>
  )
}

export function ProgrammeError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="cloud_off" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Programme sheet unavailable</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Reconnect to reload the verified requirements and desk schedule.</p>
      <button type="button" onClick={onRetry} className="mt-4 inline-flex h-12 items-center gap-2 rounded-2xl bg-primary-container px-5 text-label-lg font-bold text-white"><Icon name="refresh" size={18} />Retry sheet</button>
    </div>
  )
}

export function ProgrammeEmpty() {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="volunteer_activism" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Programme not in the registry</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">It may have been archived or the reference is incomplete.</p>
    </div>
  )
}
