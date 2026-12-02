import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'

export function SettingsSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-36 w-full rounded-2xl" />
      <Skeleton className="h-36 w-full rounded-2xl" />
      <Skeleton className="h-40 w-full rounded-2xl" />
      <Skeleton className="h-32 w-full rounded-2xl" />
    </div>
  )
}

export function SettingsError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="settings_alert" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Governance workspace unavailable</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Existing rules remain enforced at the edge even while this console is offline.</p>
      <Button className="mt-4" icon="refresh" onClick={onRetry}>Retry settings</Button>
    </div>
  )
}

export function SettingsEmpty() {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-outline-variant bg-white py-16 text-center">
      <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="policy" size={30} /></span>
      <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">No policy bundle loaded</h2>
      <p className="mt-1 text-body-sm text-on-surface-variant">Reload the governance bundle before publishing changes.</p>
      <Button className="mt-4" icon="refresh" onClick={() => window.location.reload()}>Reload policy bundle</Button>
    </div>
  )
}
