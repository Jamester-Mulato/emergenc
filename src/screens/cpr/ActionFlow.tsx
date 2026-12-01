import { motion } from 'framer-motion'
import { useState } from 'react'
import { Icon } from '../../components/Icon'
import { cprSections } from '../../data/emergency'

export function ActionFlow() {
  const [done, setDone] = useState<number[]>([])
  const toggle = (index: number) => setDone((list) => list.includes(index) ? list.filter((value) => value !== index) : [...list, index])

  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="checklist" size={18} fill /></span>
        <div className="flex-1">
          <p className="text-[13px] font-bold text-on-surface">Emergency action flow</p>
          <p className="text-[9px] text-muted">Rapid protocol • {done.length} of {cprSections.length} reviewed</p>
        </div>
        <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">A–F</span>
      </div>

      <div className="mt-3 space-y-2">
        {cprSections.map((section, index) => {
          const complete = done.includes(index)
          return (
            <motion.div key={section.letter} layout className={`overflow-hidden rounded-2xl border ${complete ? 'border-verified/30 bg-verified/5' : 'border-hairline bg-white'}`}>
              <button type="button" onClick={() => toggle(index)} aria-expanded={complete} className="flex w-full items-center gap-2.5 p-3 text-left">
                <span className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-[11px] font-extrabold ${complete ? 'bg-primary-container text-white' : 'bg-surface-container text-primary-container'}`}>
                  {complete ? <Icon name="check" size={14} weight={700} /> : section.letter}
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block text-[8px] font-bold uppercase tracking-[.1em] text-muted">{section.verb}</span>
                  <span className="block truncate text-[12px] font-bold text-on-surface">{section.title}</span>
                </span>
                <Icon name={complete ? 'expand_less' : 'expand_more'} size={17} className="text-outline" />
              </button>
              {complete && (
                <motion.div initial={{ opacity: 0, y: -4 }} animate={{ opacity: 1, y: 0 }} className="grid grid-cols-2 gap-1.5 px-3 pb-3">
                  {section.rows.map((row) => (
                    <div key={row.title} className="rounded-xl bg-surface-container-low p-2">
                      <Icon name={row.icon} size={15} fill className="text-primary-container" />
                      <p className="mt-1 text-[9px] font-bold text-on-surface">{row.title}</p>
                      <p className="text-[8px] text-muted">{row.detail}</p>
                    </div>
                  ))}
                </motion.div>
              )}
            </motion.div>
          )
        })}
      </div>
      <p className="mt-2 text-[8px] leading-relaxed text-outline">Tap a step to mark it reviewed. In a real emergency, call 911 first and follow the dispatcher.</p>
    </section>
  )
}
