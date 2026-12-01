import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { Facility } from '../../data/facilities'
import { spring } from '../../lib/motion'

export type Snap = 0 | 1 | 2

export function MapSheet({
  facility,
  snap,
  onSnap,
  onClose,
}: {
  facility: Facility
  snap: Snap
  onSnap: (snap: Snap) => void
  onClose: () => void
}) {
  const y = snap === 0 ? '72%' : snap === 1 ? '38%' : '0%'
  return (
    <motion.section
      drag="y"
      dragConstraints={{ top: 0, bottom: 0 }}
      dragElastic={{ top: 0.02, bottom: 0.4 }}
      animate={{ y }}
      transition={spring}
      onDragEnd={(_, info) => {
        if (info.offset.y > 90 || info.velocity.y > 500) onSnap(snap === 2 ? 1 : 0)
        else if (info.offset.y < -90 || info.velocity.y < -500) onSnap(snap === 0 ? 1 : 2)
      }}
      className="absolute inset-x-0 bottom-0 z-30 h-[72dvh] rounded-t-[30px] border-t border-hairline bg-surface px-5 pb-5 shadow-tier3"
      aria-label="Nearest facility"
    >
      <button type="button" onClick={() => onSnap(0)} className="mx-auto mt-3 block h-1.5 w-10 rounded-full bg-outline-variant/60" aria-label="Collapse facility sheet" />
      <div className="mt-4 flex items-start gap-3">
        <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-surface-container-low text-primary-container">
          <Icon name="local_hospital" size={25} fill />
        </span>
        <div className="min-w-0 flex-1">
          <div className="flex items-center gap-2">
            <p className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">Nearest verified ER</p>
            <StatusChip label={facility.status} tone={facility.tone} dot />
          </div>
          <h2 className="mt-0.5 text-balance font-display text-[21px] font-bold leading-tight tracking-[-.02em] text-on-surface">{facility.name}</h2>
          <p className="mt-0.5 text-[10px] text-muted">{facility.type} • {facility.area}</p>
        </div>
        <button type="button" onClick={onClose} aria-label="Clear selected facility" className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-on-surface-variant">
          <Icon name="close" size={17} />
        </button>
      </div>

      <div className="mt-3 flex items-center gap-2 rounded-2xl bg-surface-container-low px-3 py-2">
        <Icon name="near_me" size={16} fill className="text-secondary" />
        <p className="tnum text-[11px] font-bold text-on-surface">{facility.distance} • {facility.drive}</p>
        <span className="flex-1" />
        <span className="text-[9px] font-semibold text-muted">Fast Flow</span>
        <span className="h-1.5 w-1.5 rounded-full bg-verified" />
      </div>

      <div className="mt-3 grid grid-cols-3 gap-2">
        {[
          { label: 'ER Beds', value: facility.bedCount.replace(' Beds Free', ''), icon: 'bed' },
          { label: 'Triage', value: '<8m', icon: 'timer' },
          { label: 'Blood', value: 'Ready', icon: 'bloodtype' },
        ].map((item) => (
          <div key={item.label} className="rounded-2xl bg-white px-2 py-2.5 text-center shadow-tier1">
            <Icon name={item.icon} size={18} fill className="text-primary-container" />
            <p className="tnum mt-1 text-[14px] font-extrabold text-on-surface">{item.value}</p>
            <p className="text-[8px] font-semibold uppercase tracking-[.06em] text-muted">{item.label}</p>
          </div>
        ))}
      </div>

      <div className="mt-3 flex gap-2">
        <Link to={`/facility/${facility.id}/directions`} className="flex-1">
          <Button icon="navigation" full>Route</Button>
        </Link>
        <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="flex-1">
          <Button variant="secondary" icon="call" full>Call</Button>
        </a>
      </div>

      <div className="mt-3 rounded-2xl border border-hairline bg-white p-3">
        <div className="flex items-center gap-1.5">
          <Icon name="verified" size={15} fill className="text-verified" />
          <p className="text-[9px] font-bold uppercase tracking-[.08em] text-secondary">Verified LGU record</p>
          <span className="flex-1" />
          <Link to={`/facility/${facility.id}`} className="text-[9px] font-bold text-primary-container">Open record</Link>
        </div>
        <p className="mt-1 text-[10px] leading-relaxed text-on-surface-variant">{facility.access}. {facility.hours}. {facility.verified}.</p>
      </div>

      <div className="mt-2.5 flex items-center justify-center gap-3 text-[9px] font-semibold text-muted">
        <button type="button" onClick={() => onSnap(2)} className="rounded-full bg-surface-container px-3 py-1.5">Peek / half / full</button>
        <span>{facility.distance} away</span>
        <span className="h-1 w-1 rounded-full bg-outline-variant" />
        <span>{facility.drive} drive</span>
      </div>
    </motion.section>
  )
}
