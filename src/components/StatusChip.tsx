import clsx from 'clsx'
import type { ChipTone } from '../data/facilities'

const styles: Record<ChipTone, { bg: string; text: string; dot: string }> = {
  verified: { bg: 'bg-verified/10', text: 'text-primary-container', dot: 'bg-verified' },
  urgent: { bg: 'bg-tertiary-fixed', text: 'text-ink', dot: 'bg-ink' },
  caution: { bg: 'bg-caution/10', text: 'text-caution-ink', dot: 'bg-caution' },
  emergency: { bg: 'bg-emergency/10', text: 'text-emergency', dot: 'bg-emergency' },
  neutral: { bg: 'bg-surface-container', text: 'text-on-surface-variant', dot: 'bg-outline' },
}

type Props = {
  label: string
  tone?: ChipTone
  dot?: boolean
  icon?: string
  uppercase?: boolean
  className?: string
}

export function StatusChip({ label, tone = 'verified', dot = false, icon, uppercase = false, className }: Props) {
  const style = styles[tone]
  return (
    <span
      className={clsx(
        'inline-flex min-h-[22px] items-center gap-1.5 rounded-full px-3 py-[3px] text-label-sm font-bold tracking-[.04em]',
        style.bg,
        style.text,
        className,
      )}
    >
      {dot && (
        <span className="relative flex h-1.5 w-1.5">
          <span className={clsx('absolute inline-flex h-full w-full rounded-full opacity-50 animate-ping-soft', style.dot)} />
          <span className={clsx('relative inline-flex h-1.5 w-1.5 rounded-full', style.dot)} />
        </span>
      )}
      {icon && <span className="material-symbols-outlined text-[12px]" style={{ fontVariationSettings: "'FILL' 1" }}>{icon}</span>}
      <span className={uppercase ? 'uppercase tracking-[.08em]' : undefined}>{label}</span>
    </span>
  )
}
