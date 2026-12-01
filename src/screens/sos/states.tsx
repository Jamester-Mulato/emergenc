import { motion } from 'framer-motion'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function SosSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-10 w-full rounded-2xl" />
      <Skeleton className="h-56 w-full rounded-3xl" />
      <Skeleton className="h-16 w-full rounded-2xl" />
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-48 w-full rounded-3xl" />
    </div>
  )
}

export function SosError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="phone_disabled" size={30} /></span>
      <h2 className="mt-4 font-display text-[20px] font-bold text-on-surface">Dispatch channel unavailable</h2>
      <p className="mt-1 max-w-[290px] text-body-sm text-on-surface-variant">Use your phone dialer and call 911 directly. Do not wait for the app.</p>
      <a href="tel:911" className="mt-4 inline-flex h-12 items-center gap-2 rounded-2xl bg-emergency px-5 text-label-lg font-bold text-white"><Icon name="call" size={19} fill />Call 911</a>
      <button type="button" onClick={onRetry} className="mt-3 text-[10px] font-bold text-secondary">Retry connection</button>
    </div>
  )
}

export function SosOffline() {
  return (
    <motion.div initial={{ opacity: 0, y: -4 }} animate={{ opacity: 1, y: 0 }} className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
      <Icon name="offline_bolt" size={16} className="text-caution" />
      <p className="text-[10px] font-semibold text-on-surface">Offline — direct dial and first-aid guidance still work.</p>
    </motion.div>
  )
}

export function GuidanceEmpty() {
  return (
    <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-6 text-center">
      <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="medical_information" size={26} /></span>
      <p className="mt-2 text-[14px] font-bold text-on-surface">Guidance pack not cached</p>
      <p className="mt-1 text-[10px] text-muted">Reconnect to sync the verified first-aid protocols.</p>
    </div>
  )
}
