import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function CprSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-20 w-full rounded-3xl" />
      <Skeleton className="h-28 w-full rounded-3xl" />
      <Skeleton className="h-72 w-full rounded-3xl" />
      <Skeleton className="h-48 w-full rounded-3xl" />
    </div>
  )
}

export function CprError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="medical_information" size={30} /></span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">CPR protocol unavailable</h2>
      <p className="mt-1 max-w-[280px] text-body-sm text-on-surface-variant">Call 911 now. Do not delay compressions while the app reconnects.</p>
      <a href="tel:911" className="mt-4 inline-flex h-12 items-center gap-2 rounded-2xl bg-emergency px-5 text-label-lg font-bold text-white"><Icon name="call" size={19} fill />Call 911</a>
      <button type="button" onClick={onRetry} className="mt-3 text-[10px] font-bold text-secondary">Retry protocol pack</button>
    </div>
  )
}
