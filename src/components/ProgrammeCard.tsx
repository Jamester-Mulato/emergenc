import clsx from 'clsx'
import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import type { Programme } from '../data/programmes'
import { Icon } from './Icon'
import { StatusChip } from './StatusChip'

const toneClass: Record<string, string> = {
  green: 'text-verified',
  red: 'text-emergency',
  primary: 'text-primary-container',
  muted: 'text-muted',
}

export function ProgrammeCard({ programme, index = 0, compact = false }: { programme: Programme; index?: number; compact?: boolean }) {
  return (
    <motion.article
      layout
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, scale: 0.98 }}
      transition={{ delay: Math.min(index * 0.045, 0.25), duration: 0.3 }}
      whileTap={{ scale: 0.985 }}
      className="overflow-hidden rounded-[22px] border border-hairline bg-white p-4 shadow-tier1"
    >
      <div className="flex items-start justify-between gap-2">
        <div className="min-w-0">
          <StatusChip label={programme.tag} tone={programme.tagTone} uppercase className="!px-2.5 !text-[9px]" />
          <h3 className="mt-2 font-display text-[18px] font-bold leading-tight tracking-[-.01em] text-on-surface">{programme.title}</h3>
          <p className="mt-0.5 text-[10px] font-semibold text-secondary">{programme.agency}</p>
        </div>
        <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-2xl bg-tertiary-fixed/40 text-primary-container shadow-tier1">
          <Icon name={programme.icon} size={22} fill />
        </span>
      </div>

      {!compact && (
        <div className={clsx('mt-3 grid gap-1.5', programme.features.length > 3 ? 'grid-cols-2' : 'grid-cols-3')}>
          {programme.features.slice(0, 4).map((feature) => (
            <div key={feature.title} className="flex min-h-[52px] flex-col items-center justify-center rounded-xl bg-surface-container-low px-1.5 py-2 text-center">
              <Icon name={feature.icon} size={18} fill className={toneClass[feature.tone ?? 'primary']} />
              <span className="mt-0.5 line-clamp-1 text-[8px] font-bold text-on-surface">{feature.title}</span>
              {feature.detail && <span className="line-clamp-1 text-[7px] font-medium text-muted">{feature.detail}</span>}
            </div>
          ))}
        </div>
      )}

      <div className="mt-3 flex items-center gap-1.5 border-t border-hairline pt-2.5">
        <Icon name={programme.category === 'Maternal Subsidy' ? 'pin_drop' : 'verified'} size={15} fill className="text-secondary" />
        <p className="min-w-0 flex-1 truncate text-[9px] font-semibold text-on-surface">{programme.footer}</p>
        <Link
          to={`/assistance/${programme.id}`}
          className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2.5 py-1 text-[8px] font-bold text-primary-container"
        >
          {programme.action}
          <Icon name="arrow_forward" size={12} />
        </Link>
      </div>
    </motion.article>
  )
}
