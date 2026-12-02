import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { duplicateFields } from '../../data/admin'
import { useMockLoad } from '../../lib/useMockLoad'
import { CompareCards } from './CompareCards'
import { ReconcileTable, type Pick } from './ReconcileTable'
import { DuplicatesEmpty, DuplicatesError, DuplicatesSkeleton } from './states'

export default function AdminDuplicatesScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const [picks, setPicks] = useState<Record<string, Pick>>({})
  const [confirm, setConfirm] = useState(false)
  const [merging, setMerging] = useState(false)
  const [merged, setMerged] = useState(false)
  const [toast, setToast] = useState('')

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2400) }

  const merge = () => {
    setMerging(true)
    window.setTimeout(() => {
      setMerging(false)
      setMerged(true)
      setConfirm(false)
      notify('Records merged • canonical citizen URL retained')
    }, 1100)
  }

  const reset = () => {
    setPicks({})
    notify('Automated reconciliation rules restored')
  }

  return (
    <AdminShell>
      <div className="mb-4 flex flex-wrap items-center gap-1.5 text-[10px] font-semibold text-muted">
        <Link to="/admin/facilities" className="text-primary">Facilities Registry</Link>
        <span>/</span><span>Conflict Resolution #DUP-2024-884</span>
        <span className="flex-1" />
        <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant"><Icon name="security" size={11} />Triage rule: Civic Geo-Cluster v4</span>
        <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified"><span className="h-1.5 w-1.5 animate-pulse rounded-full bg-verified" />Live audit active</span>
      </div>

      <div className="mb-5 flex flex-col gap-3 xl:flex-row xl:items-start xl:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="flex h-10 w-10 items-center justify-center rounded-2xl bg-error-container/60 text-error"><Icon name="merge" size={22} /></span>
            <div>
              <p className="text-[9px] font-bold uppercase tracking-[.1em] text-secondary">Duplicate detected • 96.4% geo-coordinate & semantic match</p>
              <h1 className="font-display text-[27px] font-extrabold tracking-tight text-on-surface">Two records for “Rizal Medical Center”</h1>
            </div>
          </div>
          <p className="mt-2 max-w-3xl text-body-sm text-on-surface-variant">The surviving record retains the public citizen URL, official QR routing identifier, and real-time hospital bed dispatch link. The withdrawn record is delisted from the citizen app while citations and verified inspection proofs are merged.</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Button variant="secondary" size="sm" icon="restart_alt" onClick={reset}>Reset to Automated Rules</Button>
          <Button size="sm" variant={merged ? 'secondary' : 'primary'} icon={merging ? 'progress_activity' : 'merge'} disabled={merging || merged} onClick={() => setConfirm(true)}>
            {merging ? 'Merging…' : merged ? 'Merged' : 'Merge Records'}
          </Button>
        </div>
      </div>

      {error ? <DuplicatesError onRetry={reload} /> : loading ? <DuplicatesSkeleton /> : demo === 'empty' ? <DuplicatesEmpty /> : (
        <div className="space-y-4">
          <div className="grid gap-3 sm:grid-cols-3">
            {[
              { icon: 'straighten', label: 'Distance delta', value: '35.2 m', detail: 'Within 25m auto-merge threshold? No' },
              { icon: 'fingerprint', label: 'Semantic match', value: '96.4%', detail: 'Name, address, phone, services' },
              { icon: 'verified_user', label: 'Routing safety', value: 'Canonical', detail: 'Public URL + QR retained' },
            ].map((metric) => (
              <div key={metric.label} className="rounded-2xl bg-white p-3.5 shadow-tier1">
                <div className="flex items-center justify-between"><p className="text-[9px] font-semibold text-on-surface-variant">{metric.label}</p><Icon name={metric.icon} size={16} className="text-primary" /></div>
                <p className="tnum mt-1 text-[22px] font-extrabold text-on-surface">{metric.value}</p>
                <p className="text-[8px] text-muted">{metric.detail}</p>
              </div>
            ))}
          </div>

          <CompareCards merged={merged} />

          {!merged && <ReconcileTable picks={picks} onPick={(field, pick) => setPicks((current) => ({ ...current, [field]: pick }))} />}

          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-surface-container-low px-3 py-2.5 text-[9px] text-muted">
            <span className="inline-flex items-center gap-1"><Icon name="lock" size={12} />Immutable audit trail • PostgreSQL append-only</span>
            <span className="inline-flex items-center gap-1"><Icon name="history" size={12} />Conflict opened 2h ago • Officer J. Santos</span>
            <button type="button" onClick={() => notify('Canonical routing URL copied')} className="font-bold text-primary">Copy citizen URL</button>
          </div>
        </div>
      )}

      <BottomSheet open={confirm} onClose={() => setConfirm(false)} title="Merge these records?" eyebrow="DUP-2024-884 • irreversible without audit restore" tall>
        <div className="space-y-3 pb-2">
          <div className="rounded-xl bg-surface-container-low p-3 text-[10px] leading-relaxed text-on-surface-variant">
            The canonical record <strong className="text-on-surface">Rizal Medical Center (PCGH-004)</strong> survives. The second record is delisted from citizen routing. Citations, inspection proofs, and the {duplicateFields.length} field-level choices are merged into the audit trail.
          </div>
          <div className="rounded-xl bg-caution/10 p-3 text-[10px] text-on-surface"><strong>{Object.values(picks).filter((pick) => pick === 'candidate').length}</strong> candidate field picks will override canonical values.</div>
          <div className="flex gap-2">
            <Button variant="secondary" className="flex-1" onClick={() => setConfirm(false)}>Cancel</Button>
            <Button className="flex-1" icon={merging ? 'progress_activity' : 'merge'} disabled={merging} onClick={merge}>{merging ? 'Merging…' : 'Confirm merge'}</Button>
          </div>
        </div>
      </BottomSheet>

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-5 right-5 z-[70] flex items-center gap-2 rounded-xl bg-ink px-3 py-2.5 text-white shadow-tier3" role="status" aria-live="polite">
            <Icon name="check_circle" size={16} fill className="text-tertiary-fixed" />
            <p className="text-[10px] font-semibold">{toast}</p>
          </motion.div>
        )}
      </AnimatePresence>
    </AdminShell>
  )
}
