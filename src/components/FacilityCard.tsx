import clsx from 'clsx'
import { motion } from 'framer-motion'
import { useNavigate } from 'react-router-dom'
import type { Facility } from '../data/facilities'
import { press } from '../lib/motion'
import { useSavedStore } from '../store/saved'
import { Icon } from './Icon'
import { StatusChip } from './StatusChip'

export function CapacityBars({ filled, tone = 'verified' }: { filled: number; tone?: 'verified' | 'emergency' | 'caution' }) {
  const color = tone === 'emergency' ? 'bg-emergency' : tone === 'caution' ? 'bg-caution' : 'bg-verified'
  return (
    <div className="flex w-[92px] gap-1" aria-hidden>
      {[0, 1, 2].map((i) => (
        <span key={i} className={clsx('h-1.5 flex-1 rounded-full', i < filled ? color : 'bg-surface-container-high')} />
      ))}
    </div>
  )
}

export function FacilityCard({ facility, index = 0 }: { facility: Facility; index?: number }) {
  const navigate = useNavigate()
  const toggle = useSavedStore((s) => s.toggleFacility)
  const saved = useSavedStore((s) => s.facilities.includes(facility.id))
  const danger = facility.tone === 'emergency'

  return (
    <motion.article
      layout
      variants={{ initial: { opacity: 0, y: 10 }, animate: { opacity: 1, y: 0 } }}
      whileTap={press}
      whileHover={{ y: -2 }}
      transition={{ delay: Math.min(index * 0.045, 0.25), duration: 0.3 }}
      className="group rounded-3xl border border-hairline bg-white p-4 shadow-tier1 transition-shadow hover:shadow-tier2"
    >
      <div className="flex items-start gap-3">
        <button
          type="button"
          onClick={() => navigate(`/facility/${facility.id}`)}
          className="min-w-0 flex-1 text-left"
          aria-label={`Open ${facility.name}`}
        >
          <div className="flex items-start gap-2">
            <div className={clsx('mt-0.5 flex h-10 w-10 shrink-0 items-center justify-center rounded-2xl', danger ? 'bg-error-container/60 text-emergency' : 'bg-surface-container-low text-primary-container')}>
              <Icon name={danger ? 'emergency' : 'local_hospital'} size={22} fill />
            </div>
            <div className="min-w-0 flex-1">
              <div className="flex items-start gap-2">
                <h3 className="min-w-0 flex-1 text-[15px] font-bold leading-tight text-on-surface">{facility.name}</h3>
                <StatusChip label={facility.status} tone={facility.tone} dot={danger} />
              </div>
              <p className="mt-1 text-[10px] font-medium text-muted">{facility.type} • {facility.area}</p>
              <div className="mt-2 flex flex-wrap gap-1.5">
                {facility.tags.map((tag) => (
                  <span key={tag.label} className="inline-flex items-center gap-1 rounded-full bg-surface-container-low px-2 py-1 text-[9px] font-bold text-on-surface-variant">
                    <Icon name={tag.icon} size={11} fill className="text-primary-container" />
                    {tag.label}
                  </span>
                ))}
              </div>
            </div>
          </div>
        </button>
        <div className="shrink-0 text-right">
          <p className="tnum text-[15px] font-extrabold leading-none text-on-surface">{facility.drive}</p>
          <p className="mt-1 text-[9px] font-medium text-muted">{facility.distance}</p>
        </div>
      </div>

      <div className="mt-3 flex items-center gap-2 rounded-xl bg-surface-container-low/70 px-3 py-2">
        <span className="text-[9px] font-semibold text-muted">Service readiness</span>
        <span className="ml-auto" />
        <CapacityBars filled={danger ? 2 : 3} tone={danger ? 'emergency' : 'verified'} />
        <span className={clsx('text-[9px] font-bold', danger ? 'text-emergency' : 'text-verified')}>{danger ? 'High' : 'Good'}</span>
      </div>

      <div className="mt-2.5 flex items-center gap-2">
        <a
          href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`}
          onClick={(e) => e.stopPropagation()}
          className="inline-flex h-9 items-center gap-1.5 rounded-xl bg-surface-container-low px-3 text-[10px] font-semibold text-on-surface transition-colors hover:bg-surface-container"
        >
          <Icon name="call" size={15} fill className="text-primary-container" />
          Call
        </a>
        <button
          type="button"
          onClick={(e) => { e.stopPropagation(); navigate(`/facility/${facility.id}/directions`) }}
          className="inline-flex h-9 items-center gap-1.5 rounded-xl bg-surface-container-low px-3 text-[10px] font-semibold text-on-surface transition-colors hover:bg-surface-container"
        >
          <Icon name="directions" size={15} fill className="text-primary-container" />
          Directions
        </button>
        <span className="flex-1" />
        <motion.button
          whileTap={{ scale: 0.88 }}
          type="button"
          aria-label={saved ? 'Remove from saved' : 'Save facility'}
          onClick={(e) => { e.stopPropagation(); toggle(facility.id) }}
          className={clsx('flex h-9 w-9 items-center justify-center rounded-xl transition-colors', saved ? 'bg-tertiary-fixed text-ink' : 'bg-surface-container-low text-muted')}
        >
          <Icon name={saved ? 'bookmark_heart' : 'bookmark'} size={17} fill={saved} />
        </motion.button>
      </div>
    </motion.article>
  )
}
