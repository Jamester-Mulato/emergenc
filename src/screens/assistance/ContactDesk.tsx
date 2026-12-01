import { useState } from 'react'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'

const faqs = [
  { q: 'Can I apply for someone else?', a: 'Yes. A relative filer is allowed with the patient’s authorization and a valid government ID.' },
  { q: 'Is there an online application?', a: 'No. Applications are processed at City Hall or the assigned LGU desk. This app is a read-only directory.' },
  { q: 'What if the hospital bill exceeds the ceiling?', a: 'AICS covers up to ₱50,000 per patient. The hospital social worker can combine it with PhilHealth and other lawful subsidies.' },
]

export function ContactDesk() {
  const [open, setOpen] = useState(false)
  return (
    <>
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-t from-primary to-primary-container p-5 text-white shadow-tier2">
        <Icon name="support_agent" size={140} className="pointer-events-none absolute -bottom-6 -right-4 text-white/10" />
        <div className="relative z-10">
          <div className="flex items-center gap-2">
            <span className="h-2.5 w-2.5 animate-pulse rounded-full bg-secondary-container" />
            <p className="text-[9px] font-extrabold uppercase tracking-[.1em] text-secondary-container">Pasig Citizen Care 24/7 Desk</p>
            <span className="ml-auto rounded-full bg-white/20 px-2 py-0.5 text-[8px] font-semibold">Toll-Free LGU</span>
          </div>
          <p className="tnum mt-2 font-display text-[28px] font-extrabold leading-none tracking-tight">8643-1111</p>
          <p className="mt-1 text-[9px] text-on-primary-container">Extension 520 (Health & Medical Grants)</p>
          <div className="mt-3 flex gap-2">
            <a href="tel:86431111" className="flex-1">
              <Button variant="lime" icon="call" full size="md">One-Tap Call Desk</Button>
            </a>
            <Button variant="secondary" icon="help_outline" size="md" onClick={() => setOpen(true)}>FAQs</Button>
          </div>
        </div>
      </section>

      <BottomSheet open={open} onClose={() => setOpen(false)} title="Citizen Care FAQs" eyebrow="Pasig LGU • Health & Medical Grants">
        <div className="space-y-2 pb-2">
          {faqs.map((item) => (
            <details key={item.q} className="group rounded-2xl border border-hairline bg-white p-3">
              <summary className="cursor-pointer list-none text-[12px] font-bold text-on-surface">{item.q}</summary>
              <p className="mt-2 text-[11px] leading-relaxed text-on-surface-variant">{item.a}</p>
            </details>
          ))}
          <a href="tel:86431111">
            <Button full icon="call">Call extension 520</Button>
          </a>
        </div>
      </BottomSheet>
    </>
  )
}
