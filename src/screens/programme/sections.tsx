import { motion } from 'framer-motion'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { Programme } from '../../data/programmes'

export function BenefitHero({ programme }: { programme: Programme }) {
  return (
    <section className="relative overflow-hidden rounded-3xl bg-primary p-5 text-white shadow-tier2">
      <Icon name="volunteer_activism" size={168} className="pointer-events-none absolute -bottom-8 -right-6 text-white/5" />
      <div className="relative z-10">
        <div className="flex items-center gap-2">
          <span className="inline-flex items-center gap-1 text-[9px] font-bold uppercase tracking-[.08em] text-on-primary-container"><Icon name="shield" size={14} fill />Guarantee letter (GL)</span>
          <span className="ml-auto"><StatusChip label="100% subsidized" tone="urgent" /></span>
        </div>
        <div className="mt-2 flex items-baseline gap-2">
          <p className="tnum font-display text-[36px] font-extrabold leading-none tracking-[-.03em]">{programme.ceiling}</p>
          <span className="text-[9px] font-bold uppercase tracking-[.08em] text-on-primary-container">Max / patient</span>
        </div>
        <div className="mt-3 rounded-xl bg-black/20 p-2.5">
          <div className="flex items-center gap-1.5">
            <Icon name="speed" size={14} fill className="text-on-primary-container" />
            <p className="text-[9px] text-on-primary-container">Full subsidy cap</p>
            <span className="ml-auto tnum text-[9px] text-on-primary-container">₱0 → ₱50k</span>
          </div>
          <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-white/20">
            <motion.div initial={{ scaleX: 0 }} animate={{ scaleX: 1 }} transition={{ duration: 0.9, ease: [0.16, 1, 0.3, 1] }} className="h-full origin-left rounded-full bg-secondary-container" />
          </div>
        </div>
        <div className="mt-2.5 grid grid-cols-3 gap-1.5">
          {[
            { icon: 'hotel', label: 'Inpatient & Rx' },
            { icon: 'all_inclusive', label: 'Rolling Open' },
            { icon: 'desk', label: 'On-Desk Only' },
          ].map((item) => (
            <div key={item.label} className="rounded-xl bg-white/10 px-1 py-2 text-center">
              <Icon name={item.icon} size={17} fill className="text-on-primary-container" />
              <p className="mt-1 text-[8px] font-semibold text-white">{item.label}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  )
}

export function WhoCanApply({ programme }: { programme: Programme }) {
  const icons = ['badge', 'local_hospital', 'diversity_1']
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-1.5">
        <Icon name="how_to_reg" size={18} fill className="text-primary-container" />
        <h2 className="text-[14px] font-bold text-on-surface">Who can apply</h2>
      </div>
      <div className="mt-3 grid grid-cols-3 gap-2">
        {programme.eligibility.slice(0, 3).map((item, index) => (
          <div key={item} className="flex min-h-[100px] flex-col items-center rounded-2xl bg-surface-container-low p-2 text-center">
            <span className="flex h-8 w-8 items-center justify-center rounded-full bg-secondary-container text-on-secondary-container"><Icon name={icons[index]} size={17} fill /></span>
            <p className="mt-2 line-clamp-3 text-[9px] font-semibold leading-tight text-on-surface">{item}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function DocumentChecklist({ programme, checked, onToggle }: { programme: Programme; checked: number[]; onToggle: (index: number) => void }) {
  const total = programme.documents.length
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-1.5">
        <Icon name="fact_check" size={18} fill className="text-primary-container" />
        <h2 className="flex-1 text-[14px] font-bold text-on-surface">Required documents</h2>
        <span className="rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified">{checked.length} of {total} ready</span>
      </div>
      <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-surface-container">
        <motion.div animate={{ scaleX: checked.length / total }} initial={false} className="h-full origin-left rounded-full bg-primary-container" />
      </div>
      <div className="mt-2.5 grid grid-cols-2 gap-2">
        {programme.documents.map((document, index) => {
          const on = checked.includes(index)
          return (
            <button key={document.title} type="button" onClick={() => onToggle(index)} className={`rounded-2xl border p-2.5 text-left transition-colors ${on ? 'border-verified bg-verified/5' : 'border-transparent bg-surface-container-low'}`}>
              <div className="flex items-center justify-between">
                <span className="flex h-7 w-7 items-center justify-center rounded-full bg-secondary-container text-on-secondary-container"><Icon name={document.icon} size={15} fill /></span>
                <motion.span animate={on ? { scale: [0.6, 1.15, 1] } : { scale: 1 }} transition={{ type: 'spring', stiffness: 500, damping: 20 }} className={on ? 'text-verified' : 'text-outline-variant'}>
                  <Icon name={on ? 'check_circle' : 'radio_button_unchecked'} size={18} fill={on} />
                </motion.span>
              </div>
              <p className="mt-2 text-[10px] font-bold leading-tight text-on-surface">{document.title}</p>
              <p className="text-[8px] text-muted">{document.detail}</p>
            </button>
          )
        })}
      </div>
    </section>
  )
}

export function CoveredBenefits({ programme }: { programme: Programme }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-1.5">
        <Icon name="health_and_safety" size={18} fill className="text-primary-container" />
        <h2 className="flex-1 text-[14px] font-bold text-on-surface">Covered benefits</h2>
        <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">4 pillars</span>
      </div>
      <div className="mt-2.5 grid grid-cols-2 gap-2">
        {programme.benefits.map((benefit) => (
          <div key={benefit.title} className="rounded-2xl bg-surface-container-low p-2.5">
            <Icon name={benefit.icon} size={19} fill className="text-secondary" />
            <p className="mt-1.5 text-[10px] font-bold text-on-surface">{benefit.title}</p>
            <p className="text-[8px] text-muted">{benefit.detail}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function IntakeDesk({ programme, onCall }: { programme: Programme; onCall: () => void }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-1.5">
        <Icon name="pin_drop" size={18} fill className="text-primary-container" />
        <h2 className="flex-1 text-[13px] font-bold text-on-surface">CSWDO Intake • Caruncho Ave</h2>
        <StatusChip label="Open" tone="verified" dot />
      </div>
      <div className="mt-1.5 flex items-center gap-1.5">
        <Icon name="schedule" size={14} fill className="text-secondary" />
        <p className="text-[10px] text-on-surface-variant">Mon – Fri • 8:00 AM – 5:00 PM</p>
      </div>
      <p className="ml-5 text-[8px] text-muted">Intake cutoff: 3:30 PM</p>
      <div className="mt-2.5 flex gap-2">
        <button type="button" onClick={onCall} className="flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-primary-container px-3 py-3 text-[9px] font-bold text-white">
          <Icon name="call" size={15} fill />
          Call CSWDO Intake (Loc. 520)
        </button>
        <a href="https://pasigcity.gov.ph" target="_blank" rel="noreferrer" className="flex items-center justify-center gap-1 rounded-xl bg-surface-container px-3 text-[9px] font-bold text-on-surface">
          <Icon name="open_in_new" size={14} fill className="text-primary-container" />
          Official portal
        </a>
      </div>
    </section>
  )
}
