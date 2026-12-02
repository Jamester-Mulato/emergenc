import { motion } from 'framer-motion'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { Candidate } from '../../data/admin'

export function CandidateCard({
  candidate,
  index,
  imported,
  onImport,
  onInspect,
  onDiscard,
}: {
  candidate: Candidate
  index: number
  imported: boolean
  onImport: () => void
  onInspect: () => void
  onDiscard: () => void
}) {
  const conflict = Boolean(candidate.conflict)
  return (
    <motion.article
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, scale: 0.97 }}
      transition={{ delay: Math.min(index * 0.06, 0.3) }}
      className={`rounded-2xl border bg-white p-4 shadow-tier1 ${conflict ? 'border-error/20' : 'border-hairline'}`}
    >
      <div className="flex flex-wrap items-center gap-2">
        <StatusChip label={candidate.match} tone={conflict ? 'emergency' : 'verified'} dot />
        <span className="tnum rounded-full bg-surface-container px-2 py-0.5 text-[8px] font-bold text-on-surface-variant">ID: {candidate.id}</span>
        <span className="ml-auto text-[9px] text-muted">{candidate.source}</span>
        <button type="button" onClick={onInspect} aria-label={`Inspect ${candidate.id}`} className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-primary"><Icon name="open_in_new" size={14} /></button>
      </div>
      <h3 className="mt-2 text-[15px] font-bold text-on-surface">{candidate.name}</h3>
      <p className="text-[10px] text-on-surface-variant">{candidate.type}</p>
      <div className="mt-2 grid gap-1.5 text-[9px] text-on-surface-variant sm:grid-cols-2">
        <p className="flex items-start gap-1"><Icon name="location_on" size={13} className="mt-0.5 text-outline" />{candidate.address}</p>
        <p className="flex items-start gap-1"><Icon name="call" size={13} className="mt-0.5 text-outline" />{candidate.phone}</p>
        <p className="flex items-start gap-1"><Icon name="schedule" size={13} className="mt-0.5 text-outline" />{candidate.hours}</p>
        <p className="flex items-start gap-1"><Icon name={conflict ? 'rule_folder' : 'link'} size={13} className="mt-0.5 text-outline" />{conflict ? 'Conflict review required' : 'Registry citation linked'}</p>
      </div>
      {candidate.warning && (
        <div className="mt-2 flex items-center gap-1.5 rounded-xl bg-caution/10 px-2.5 py-2">
          <Icon name="warning" size={15} className="text-caution" />
          <p className="text-[9px] font-semibold text-on-surface">{candidate.warning}</p>
        </div>
      )}
      {candidate.conflict && (
        <div className="mt-2 flex items-start gap-1.5 rounded-xl bg-error-container/50 px-2.5 py-2">
          <Icon name="error_med" size={15} className="mt-0.5 text-error" />
          <p className="text-[9px] leading-relaxed text-on-surface">{candidate.conflict}</p>
        </div>
      )}
      <div className="mt-3 flex flex-wrap gap-1.5">
        <Button size="sm" variant={imported ? 'secondary' : 'primary'} icon={imported ? 'check' : 'file_download'} onClick={onImport} disabled={imported}>
          {imported ? 'Draft imported' : 'Import as Draft'}
        </Button>
        <Button size="sm" variant="secondary" icon="open_in_new" onClick={onInspect}>Inspect Source Record</Button>
        <Button size="sm" variant="ghost" icon="delete" onClick={onDiscard}>Discard</Button>
      </div>
    </motion.article>
  )
}
