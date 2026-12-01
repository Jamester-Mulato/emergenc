import { motion, useScroll, useTransform } from 'framer-motion'
import { useRef } from 'react'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { Facility } from '../../data/facilities'

export function FacilityHero({ facility }: { facility: Facility }) {
  const ref = useRef<HTMLDivElement>(null)
  const { scrollY } = useScroll()
  const y = useTransform(scrollY, [0, 220], [0, -34])

  return (
    <div ref={ref} className="relative h-[190px] overflow-hidden">
      <motion.div style={{ y }} className="absolute inset-0">
        <svg viewBox="0 0 390 210" className="h-full w-full" aria-hidden>
          <rect width="390" height="210" className="fill-surface-container-low" />
          <circle cx="310" cy="30" r="70" className="fill-surface-container" />
          <circle cx="40" cy="180" r="50" className="fill-surface-container" />
          <path d="M-20 62c80-18 124 18 198 8s112-20 232-4" fill="none" className="stroke-white" strokeWidth="26" strokeLinecap="round" />
          <path d="M90 -20c10 70 38 110 22 240" fill="none" className="stroke-white" strokeWidth="18" strokeLinecap="round" />
          <path d="M330 -20c-22 64-14 116 6 240" fill="none" className="stroke-white" strokeWidth="14" strokeLinecap="round" />
          <path d="M60 160c60-38 96-44 150-70 30-14 52-28 72-54" fill="none" className="stroke-primary-container" strokeWidth="3" strokeDasharray="7 7" strokeLinecap="round" />
          <circle cx="60" cy="160" r="7" className="fill-primary" />
          <circle cx="282" cy="36" r="7" className="fill-tertiary-fixed" />
          <circle cx="282" cy="36" r="7" fill="none" className="stroke-white" strokeWidth="2.5" />
        </svg>
      </motion.div>
      <div className="absolute inset-0 bg-gradient-to-b from-transparent via-transparent to-surface/80" />
      <div className="absolute left-4 top-4 flex flex-col gap-1.5">
        <span className="inline-flex items-center gap-1.5 rounded-full bg-white/95 px-2.5 py-1 text-[9px] font-bold text-primary-container shadow-tier1">
          <Icon name="verified" size={13} fill className="text-verified" />
          Verified record
        </span>
        <span className="inline-flex items-center gap-1 rounded-full bg-ink/75 px-2 py-1 text-[8px] font-semibold text-white backdrop-blur">
          <Icon name="update" size={12} />
          {facility.verified}
        </span>
      </div>
      <div className="absolute bottom-3 left-4 right-4 flex items-end gap-2">
        <div className="min-w-0 flex-1">
          <p className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">{facility.type}</p>
          <h1 className="text-balance font-display text-[27px] font-extrabold leading-[1.05] tracking-[-.03em] text-on-surface">{facility.name}</h1>
        </div>
        <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-primary-container text-white shadow-tier2">
          <Icon name="local_hospital" size={24} fill />
        </span>
      </div>
    </div>
  )
}

export function FacilityCapacity({ facility }: { facility: Facility }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="sensors" size={18} fill /></span>
        <div className="flex-1">
          <p className="text-[13px] font-bold text-on-surface">Live capacity</p>
          <p className="text-[9px] text-muted">Active • 22m ago</p>
        </div>
        <StatusChip label="Fast Flow" tone="caution" dot />
      </div>
      <div className="mt-3 grid grid-cols-3 gap-2">
        {[
          { icon: 'emergency', label: 'Trauma Bay', value: '82%', tone: 'text-emergency' },
          { icon: 'monitor_heart', label: 'ICU Critical', value: '2 Free', tone: 'text-secondary' },
          { icon: 'radiology', label: 'Diagnostics', value: 'CT Ready', tone: 'text-primary-container' },
        ].map((item) => (
          <div key={item.label} className="rounded-2xl bg-surface-container-low p-2.5 text-center">
            <Icon name={item.icon} size={19} fill className={item.tone} />
            <p className="tnum mt-1 text-[14px] font-extrabold text-on-surface">{item.value}</p>
            <p className="text-[7px] font-bold uppercase tracking-[.06em] text-muted">{item.label}</p>
          </div>
        ))}
      </div>
      <div className="mt-2 flex items-center gap-2 rounded-xl bg-surface-container-low/70 px-2.5 py-1.5">
        <Icon name="directions" size={14} fill className="text-secondary" />
        <p className="min-w-0 flex-1 truncate text-[9px] font-semibold text-on-surface">{facility.access}</p>
        <span className="text-[8px] font-bold text-secondary">{facility.distance} • {facility.drive}</span>
      </div>
    </section>
  )
}

export function AccessCard({ facility }: { facility: Facility }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-error-container/60 text-emergency"><Icon name="alt_route" size={18} fill /></span>
        <div className="flex-1">
          <p className="text-[13px] font-bold text-on-surface">Emergency access point</p>
          <p className="text-[9px] text-muted">Trauma & ER west entrance</p>
        </div>
        <span className="rounded-full bg-error-container/60 px-2 py-1 text-[8px] font-bold text-emergency">Night access</span>
      </div>
      <div className="mt-2.5 rounded-2xl bg-surface-container-low p-3">
        <div className="flex items-start gap-2">
          <Icon name="location_on" size={17} fill className="mt-0.5 text-primary-container" />
          <div className="min-w-0 flex-1">
            <p className="text-[11px] font-bold text-on-surface">{facility.access}</p>
            <p className="tnum text-[9px] text-muted">{facility.coords[0].toFixed(4)}° N, {facility.coords[1].toFixed(4)}° E</p>
          </div>
          <button
            type="button"
            onClick={() => navigator.clipboard?.writeText(`${facility.coords[0]}, ${facility.coords[1]}`)}
            aria-label="Copy coordinates"
            className="flex h-7 w-7 items-center justify-center rounded-lg bg-white text-primary-container shadow-tier1"
          >
            <Icon name="content_copy" size={14} />
          </button>
        </div>
        <div className="mt-2 flex items-center gap-1.5 rounded-lg bg-white px-2 py-1.5">
          <Icon name="lock_clock" size={14} className="text-caution" />
          <p className="text-[9px] font-semibold text-on-surface">Post 6 PM: lobby locked — use West Gate only</p>
        </div>
      </div>
      <div className="mt-2 grid grid-cols-3 gap-1.5">
        {[
          { icon: 'login', title: 'West Gate', detail: 'All arrivals', n: 1 },
          { icon: 'directions_car', title: 'Bay 2 In', detail: 'Priority lane', n: 2 },
          { icon: 'warning', title: 'Flash Hazards', detail: 'Nurse window', n: 3 },
        ].map((step) => (
          <div key={step.title} className="rounded-xl border border-hairline p-2">
            <div className="flex items-center gap-1">
              <span className="flex h-4 w-4 items-center justify-center rounded-full bg-primary-container text-[8px] font-bold text-white">{step.n}</span>
              <Icon name={step.icon} size={14} fill className="text-primary-container" />
            </div>
            <p className="mt-1 text-[9px] font-bold text-on-surface">{step.title}</p>
            <p className="text-[8px] text-muted">{step.detail}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function ServicesGrid({ facility }: { facility: Facility }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="medical_services" size={18} fill /></span>
        <p className="flex-1 text-[13px] font-bold text-on-surface">Verified emergency services</p>
        <span className="rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified">24/7 Active</span>
      </div>
      <div className="mt-2.5 grid grid-cols-3 gap-1.5">
        {facility.services.map((service) => (
          <div key={service.name} className="rounded-xl bg-surface-container-low p-2 text-center">
            <Icon name={service.icon} size={18} fill className="text-primary-container" />
            <p className="mt-1 text-[9px] font-bold text-on-surface">{service.name}</p>
            <p className="text-[7px] text-muted">{service.detail}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function ExtensionList({ facility }: { facility: Facility }) {
  const rows = [
    { icon: 'contact_phone', title: 'Emergency triage hotline', detail: `${facility.phone} loc. 101 • 24 hours` },
    { icon: 'airport_shuttle', title: 'Ambulance dispatch liaison', detail: `${facility.phone} loc. 112` },
    { icon: 'volunteer_activism', title: 'Social service & AICS desk', detail: `${facility.phone} loc. 205 • 8 AM–5 PM` },
  ]
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <Icon name="contact_phone" size={18} fill className="text-primary-container" />
        <p className="text-[13px] font-bold text-on-surface">Official direct extensions</p>
      </div>
      <div className="mt-1 divide-y divide-hairline">
        {rows.map((row) => (
          <div key={row.title} className="flex items-center gap-2 py-2.5">
            <span className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container-low text-primary-container"><Icon name={row.icon} size={16} fill /></span>
            <div className="min-w-0 flex-1">
              <p className="text-[10px] font-bold text-on-surface">{row.title}</p>
              <p className="tnum truncate text-[9px] text-muted">{row.detail}</p>
            </div>
            <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="inline-flex h-8 items-center gap-1 rounded-xl bg-surface-container px-2.5 text-[9px] font-bold text-primary-container">
              <Icon name="call" size={13} fill />Call
            </a>
          </div>
        ))}
      </div>
    </section>
  )
}
