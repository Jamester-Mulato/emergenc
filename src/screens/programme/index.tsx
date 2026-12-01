import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import { useParams } from 'react-router-dom'
import { Icon } from '../../components/Icon'
import { StackShell } from '../../components/Shells'
import { StatusChip } from '../../components/StatusChip'
import { programmes } from '../../data/programmes'
import { useMockLoad } from '../../lib/useMockLoad'
import { useSavedStore } from '../../store/saved'
import { BenefitHero, CoveredBenefits, DocumentChecklist, IntakeDesk, WhoCanApply } from './sections'
import { ProgrammeEmpty, ProgrammeError, ProgrammeSkeleton } from './states'

export default function ProgrammeScreen() {
  const { id } = useParams()
  const programme = programmes.find((item) => item.id === id)
  const { loading, error, reload } = useMockLoad(600)
  const [checked, setChecked] = useState<number[]>([])
  const [toast, setToast] = useState('')
  const saved = useSavedStore((s) => (programme ? s.programmes.includes(programme.id) : false))
  const toggle = useSavedStore((s) => s.toggleProgramme)

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 1800) }

  const save = () => {
    if (!programme) return
    toggle(programme.id)
    if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate(12)
    notify(saved ? 'Removed from saved programmes' : 'Programme saved to device pack')
  }

  const share = async () => {
    if (!programme) return
    const text = `${programme.title} — ${programme.agency}. Ceiling: ${programme.ceiling}. Apply at the LGU desk.`
    try {
      if (navigator.share) await navigator.share({ title: programme.title, text })
      else { await navigator.clipboard.writeText(text); notify('Programme copied') }
    } catch { /* dismissed */ }
  }

  if (!programme) {
    return <StackShell title="Programme Detail" subtitle="Pasig Civic Health Network"><ProgrammeEmpty /></StackShell>
  }
  if (error) {
    return <StackShell title="Programme Detail" subtitle="Pasig Civic Health Network"><ProgrammeError onRetry={reload} /></StackShell>
  }

  return (
    <StackShell title="Programme Detail" subtitle="Pasig Civic Health Network">
      {loading ? (
        <ProgrammeSkeleton />
      ) : (
        <div className="space-y-3 p-4 pb-28">
          <div className="flex items-center gap-1.5">
            <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant"><Icon name="verified" size={12} fill className="text-verified" />CSWDO • Pasig City</span>
            <StatusChip label="Active guarantee" tone="verified" dot />
            <span className="flex-1" />
            <button type="button" onClick={share} aria-label="Share programme" className="flex h-8 w-8 items-center justify-center rounded-full bg-white text-primary-container shadow-tier1"><Icon name="share" size={15} /></button>
          </div>

          <div>
            <p className="text-[9px] font-bold uppercase tracking-[.1em] text-secondary">Medical financial assistance</p>
            <h1 className="text-balance font-display text-[27px] font-extrabold leading-tight tracking-[-.03em] text-on-surface">AICS Health Subsidy & Hospitalization Grant</h1>
            <p className="mt-1 text-[10px] text-on-surface-variant">{programme.agency} • Ref {programme.ref}</p>
          </div>

          <BenefitHero programme={programme} />
          <WhoCanApply programme={programme} />
          <DocumentChecklist
            programme={programme}
            checked={checked}
            onToggle={(index) => setChecked((list) => list.includes(index) ? list.filter((value) => value !== index) : [...list, index])}
          />
          <CoveredBenefits programme={programme} />
          <IntakeDesk programme={programme} onCall={() => { window.location.href = 'tel:0286430000' }} />
          <p className="px-1 text-[8px] leading-relaxed text-outline">The app is a read-only civic directory. Final eligibility and disbursement are determined by CSWDO after document review.</p>
        </div>
      )}

      {!loading && (
        <div className="fixed bottom-0 left-1/2 z-50 w-full max-w-[430px] -translate-x-1/2 border-t border-hairline bg-white/95 px-3 pb-[max(env(safe-area-inset-bottom),.75rem)] pt-2.5 shadow-[0_-8px_24px_-12px_rgba(10,107,61,.22)] backdrop-blur-xl lg:max-w-[390px]">
          <div className="flex items-center gap-2">
            <button type="button" onClick={save} className={`flex h-[52px] items-center gap-2 rounded-2xl px-4 text-[10px] font-bold ${saved ? 'bg-tertiary-fixed text-ink' : 'bg-surface-container text-primary-container'}`}>
              <Icon name={saved ? 'bookmark_heart' : 'bookmark'} size={18} fill={saved} />
              {saved ? 'Saved' : 'Save'}
            </button>
            <a href="tel:0286430000" className="flex-1">
              <button type="button" className="flex h-[52px] w-full items-center justify-center gap-2 rounded-2xl bg-primary-container text-label-lg font-bold text-white">
                <Icon name="call" size={18} fill />
                Apply at CSWDO desk
              </button>
            </a>
          </div>
        </div>
      )}

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-[88px] left-1/2 z-[70] -translate-x-1/2 rounded-full bg-ink px-4 py-2 text-[10px] font-semibold text-white shadow-tier2" role="status" aria-live="polite">
            {toast}
          </motion.div>
        )}
      </AnimatePresence>
    </StackShell>
  )
}
