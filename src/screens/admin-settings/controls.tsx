import { motion } from 'framer-motion'
import type { ReactNode } from 'react'
import { Icon } from '../../components/Icon'

export function Switch({ checked, onChange, label }: { checked: boolean; onChange: (checked: boolean) => void; label: string }) {
  return (
    <button type="button" role="switch" aria-checked={checked} aria-label={label} onClick={() => onChange(!checked)} className={`relative h-6 w-11 shrink-0 rounded-full transition-colors ${checked ? 'bg-primary-container' : 'bg-surface-container-highest'}`}>
      <motion.span animate={{ x: checked ? 21 : 3 }} transition={{ type: 'spring', stiffness: 600, damping: 30 }} className="absolute top-1 h-4 w-4 rounded-full bg-white shadow-tier1" />
    </button>
  )
}

export function RuleRow({ icon, title, description, checked, onChange }: { icon: string; title: string; description: string; checked: boolean; onChange: (checked: boolean) => void }) {
  return (
    <div className="flex items-start gap-3 py-3">
      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name={icon} size={17} fill /></span>
      <div className="min-w-0 flex-1">
        <p className="text-[12px] font-bold text-on-surface">{title}</p>
        <p className="mt-0.5 text-[10px] leading-relaxed text-on-surface-variant">{description}</p>
      </div>
      <Switch checked={checked} onChange={onChange} label={title} />
    </div>
  )
}

export function Stepper({ value, onChange, suffix, min = 1, max = 365 }: { value: number; onChange: (value: number) => void; suffix: string; min?: number; max?: number }) {
  return (
    <div className="flex items-center gap-2">
      <button type="button" onClick={() => onChange(Math.max(min, value - 1))} aria-label="Decrease" className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-on-surface"><Icon name="remove" size={14} /></button>
      <span className="tnum min-w-[62px] rounded-lg bg-surface-container-low px-2 py-1 text-center text-[11px] font-bold text-on-surface">{value} {suffix}</span>
      <button type="button" onClick={() => onChange(Math.min(max, value + 1))} aria-label="Increase" className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-on-surface"><Icon name="add" size={14} /></button>
    </div>
  )
}

export function Section({ icon, title, subtitle, tag, children }: { icon: string; title: string; subtitle: string; tag?: string; children: ReactNode }) {
  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name={icon} size={19} fill /></span>
        <div className="min-w-0 flex-1">
          <p className="text-[13px] font-bold text-on-surface">{title}</p>
          <p className="text-[9px] text-muted">{subtitle}</p>
        </div>
        {tag && <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">{tag}</span>}
      </div>
      <div className="mt-2 divide-y divide-hairline">{children}</div>
    </section>
  )
}
