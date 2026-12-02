import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Button, LinkButton } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { Facility } from '../../data/facilities'

function MapArt() {
  return (
    <svg viewBox="0 0 358 144" className="h-full w-full" role="img" aria-label="Map showing the nearest emergency room route">
      <rect width="358" height="144" className="fill-surface-container-low" />
      <circle cx="286" cy="36" r="58" className="fill-surface-container" />
      <circle cx="55" cy="118" r="42" className="fill-surface-container" />
      <path d="M-10 36C50 25 92 58 150 57s94-16 152-5 84 2 84 2" fill="none" className="stroke-white" strokeWidth="24" strokeLinecap="round" />
      <path d="M42 -10c14 46 31 82 24 166" fill="none" className="stroke-white" strokeWidth="17" strokeLinecap="round" />
      <path d="M292 -10c-20 46-13 88 10 166" fill="none" className="stroke-white" strokeWidth="14" strokeLinecap="round" />
      <path d="M-8 20c68-10 96 4 156-2s96 7 218 3" fill="none" className="stroke-map-water" strokeWidth="8" strokeLinecap="round" opacity=".7" />
      <path d="M54 126c38-28 68-48 114-65 24-9 42-16 58-30" fill="none" className="stroke-primary-container" strokeWidth="3.5" strokeDasharray="7 7" strokeLinecap="round" />
      <circle cx="54" cy="126" r="7" className="fill-primary" />
      <circle cx="54" cy="126" r="7" fill="none" className="stroke-white" strokeWidth="2.5" />
      <circle cx="226" cy="61" r="7" className="fill-tertiary-fixed" />
      <circle cx="226" cy="61" r="7" fill="none" className="stroke-white" strokeWidth="2.5" />
    </svg>
  )
}

export function CareHero({ facility }: { facility: Facility }) {
  return (
    <motion.section
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.42, ease: [0.16, 1, 0.3, 1] }}
      className="rounded-3xl border border-hairline bg-white p-4 shadow-tier2"
      aria-labelledby="nearest-er-title"
    >
      <div className="relative h-[144px] overflow-hidden rounded-2xl">
        <MapArt />
        <span className="absolute left-2.5 top-2.5 inline-flex items-center gap-1.5 rounded-xl bg-white/95 px-2 py-1 text-[9px] font-semibold text-on-surface shadow-tier1">
          <span className="relative flex h-1.5 w-1.5">
            <span className="absolute h-full w-full animate-ping rounded-full bg-verified opacity-50" />
            <span className="relative h-1.5 w-1.5 rounded-full bg-verified" />
          </span>
          C-5 Fast
        </span>
        <span className="absolute left-[38px] bottom-4 flex flex-col items-center">
          <span className="flex h-6 w-6 items-center justify-center rounded-full bg-primary/15">
            <span className="h-3.5 w-3.5 rounded-full bg-primary" />
          </span>
          <span className="mt-0.5 text-[9px] font-medium text-on-surface">You</span>
        </span>
        <span className="absolute left-[205px] top-[39px] flex flex-col items-center">
          <span className="inline-flex items-center gap-1 rounded-full bg-primary px-2.5 py-1.5 text-[9px] font-bold text-white shadow-tier2">
            <Icon name="local_hospital" size={13} fill className="text-secondary-container" />
            PCGH ER
          </span>
          <span className="h-2 w-2 rotate-45 bg-primary" />
        </span>
        <span className="absolute bottom-2.5 right-2.5 inline-flex items-center gap-1 rounded-xl bg-white/95 px-2 py-1 text-[9px] shadow-tier1">
          <Icon name="near_me" size={14} fill className="text-secondary" />
          <span className="tnum font-bold text-on-surface">{facility.distance}</span>
          <span className="text-outline-variant">•</span>
          <span className="tnum font-bold text-secondary">{facility.drive}</span>
        </span>
      </div>

      <div className="mt-3.5 flex items-start gap-2">
        <div className="min-w-0 flex-1">
          <h2 id="nearest-er-title" className="text-balance font-display text-[21px] font-bold leading-tight tracking-[-.015em] text-on-surface">{facility.name}</h2>
          <div className="mt-1.5 flex flex-wrap items-center gap-2">
            <StatusChip label="OPEN 24/7" tone="verified" dot />
            <span className="text-[10px] font-medium text-muted">{facility.area}</span>
          </div>
        </div>
        <div className="shrink-0 text-right">
          <p className="tnum font-display text-[20px] font-extrabold leading-none text-secondary">{facility.drive}</p>
          <p className="mt-1 text-[10px] font-medium text-muted">{facility.distance}</p>
        </div>
      </div>

      <div className="mt-3 grid grid-cols-3 gap-2">
        {[
          { icon: 'bed', label: 'Trauma', meta: '82% full', color: 'text-secondary' },
          { icon: 'radiology', label: 'CT / X-Ray', meta: 'Ready', color: 'text-primary' },
          { icon: 'prescriptions', label: 'Rx Stock', meta: 'Available', color: 'text-primary' },
        ].map((item) => (
          <div key={item.label} className="rounded-2xl bg-surface-container px-2 py-2.5 text-center">
            <Icon name={item.icon} size={20} fill className={item.color} />
            <p className="mt-1 truncate text-[9px] font-bold uppercase tracking-[.04em] text-on-surface">{item.label}</p>
            <p className="truncate text-[8px] font-medium text-muted">{item.meta}</p>
          </div>
        ))}
      </div>

      <div className="mt-3 flex gap-2">
        <LinkButton to={`/facility/${facility.id}/directions`} icon="directions" className="flex-1" ariaLabel="Directions to Pasig City General Hospital">
          Directions
        </LinkButton>
        <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="flex-1">
          <Button variant="secondary" icon="call" full>Call ER</Button>
        </a>
      </div>

      <Link to={`/facility/${facility.id}`} className="mt-2 flex items-center justify-center gap-1 text-[9px] font-bold text-secondary">
        Open live facility record
        <Icon name="arrow_forward" size={12} />
      </Link>
    </motion.section>
  )
}
