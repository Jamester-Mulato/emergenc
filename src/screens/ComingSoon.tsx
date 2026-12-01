import { Icon } from '../components/Icon'

export default function ComingSoon({ label }: { label: string }) {
  return (
    <div className="flex min-h-dvh items-center justify-center bg-surface p-6">
      <div className="w-full max-w-sm rounded-3xl border border-hairline bg-white p-6 text-center shadow-tier2">
        <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-surface-container-low text-primary-container">
          <Icon name="progress_activity" size={28} className="animate-spin" />
        </span>
        <h1 className="mt-4 font-display text-xl font-bold text-on-surface">{label}</h1>
        <p className="mt-1 text-body-sm text-on-surface-variant">Preparing this workspace.</p>
      </div>
    </div>
  )
}
