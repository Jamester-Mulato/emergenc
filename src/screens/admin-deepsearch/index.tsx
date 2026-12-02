import { AnimatePresence, motion } from 'framer-motion'
import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { candidates } from '../../data/admin'
import type { Candidate } from '../../data/admin'
import { useMockLoad } from '../../lib/useMockLoad'
import { CandidateCard } from './CandidateCard'
import { RunPanel } from './RunPanel'
import { DeepSearchEmpty, DeepSearchError, DeepSearchSkeleton } from './states'

export default function AdminDeepsearchScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const [list, setList] = useState<Candidate[]>(candidates)
  const [filter, setFilter] = useState('All (6)')
  const [imported, setImported] = useState<string[]>([])
  const [inspect, setInspect] = useState<Candidate | null>(null)
  const [toast, setToast] = useState('')
  const [ran, setRan] = useState(false)

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2400) }

  const filtered = useMemo(() => list.filter((candidate) => {
    if (filter.startsWith('> 90')) return candidate.confidence >= 90
    if (filter.startsWith('Conflicts')) return Boolean(candidate.conflict)
    return true
  }), [filter, list])

  const importCandidate = (candidate: Candidate) => {
    setImported((ids) => [...ids, candidate.id])
    notify(`${candidate.id} imported as draft — CHO verification required`)
  }

  const discard = (candidate: Candidate) => {
    setList((items) => items.filter((item) => item.id !== candidate.id))
    notify(`${candidate.id} discarded from the candidate queue`)
  }

  const copy = async (value: string, label: string) => {
    try { await navigator.clipboard.writeText(value); notify(`${label} copied`) } catch { notify('Clipboard unavailable') }
  }

  return (
    <AdminShell>
      <div className="mb-5 flex flex-col gap-3 xl:flex-row xl:items-end xl:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-full bg-primary-container px-2.5 py-1 text-[9px] font-bold text-on-primary-container">CHO INGESTION PIPELINE • RULE 41-B ACTIVE</span>
            <span className="text-[10px] text-on-surface-variant">Worker: worker-crawl-sea-09</span>
          </div>
          <h1 className="mt-1 font-display text-[30px] font-extrabold tracking-tight text-on-surface">DeepSearch Discovery Workspace</h1>
          <p className="max-w-3xl text-body-sm text-on-surface-variant">Continuous cross-indexing of DOH registries, accredited provider catalogs, and geospatial layers for Pasig City LGU health governance.</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link to="/admin/facilities"><Button variant="secondary" size="sm" icon="dashboard">Facilities workspace</Button></Link>
          <Link to="/admin/duplicates"><Button variant="secondary" size="sm" icon="call_merge">Duplicate review</Button></Link>
        </div>
      </div>

      {error ? <DeepSearchError onRetry={reload} /> : loading ? <DeepSearchSkeleton /> : (
        <div className="space-y-4">
          <RunPanel onComplete={() => { setRan(true); notify('Crawl complete • 6 candidates ready') }} />

          <div className="grid grid-cols-2 gap-3 xl:grid-cols-4">
            {[
              { icon: 'inbox', label: 'Candidate inflow', value: ran ? list.length : 6, detail: 'Ready for triage', tone: 'text-primary' },
              { icon: 'verified', label: 'DOH matches', value: 4, detail: 'Verified sources', tone: 'text-secondary' },
              { icon: 'crisis_alert', label: 'Active conflicts', value: list.filter((c) => c.conflict).length, detail: 'Blocked from publish', tone: 'text-error' },
              { icon: 'rule', label: 'Drafts in inspection', value: 11 + imported.length, detail: 'Pending CHO review', tone: 'text-caution' },
            ].map((metric) => (
              <div key={metric.label} className="rounded-2xl bg-white p-4 shadow-tier1">
                <div className="flex items-center justify-between"><p className="text-[10px] font-semibold text-on-surface-variant">{metric.label}</p><Icon name={metric.icon} size={18} className={metric.tone} /></div>
                <p className="mt-2 font-display text-[27px] font-extrabold leading-none text-on-surface">{metric.value}</p>
                <p className="mt-1 text-[9px] text-muted">{metric.detail}</p>
              </div>
            ))}
          </div>

          <div className="flex flex-wrap items-center gap-2 rounded-2xl bg-white p-2.5 shadow-tier1">
            <div className="flex items-center gap-1.5">
              <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-primary"><Icon name="filter_alt" size={15} /></span>
              <p className="text-[11px] font-bold text-on-surface">Candidate stream</p>
              <span className="rounded-full bg-verified/10 px-1.5 py-0.5 text-[8px] font-bold text-verified">Live triage ready</span>
            </div>
            <span className="flex-1" />
            {['All (6)', '> 90% (2)', 'Conflicts (2)'].map((option) => (
              <button key={option} type="button" onClick={() => setFilter(option)} className={`rounded-full px-3 py-1.5 text-[9px] font-bold ${filter === option ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}`}>{option}</button>
            ))}
            <button type="button" onClick={() => notify('Candidate queue exported as JSON')} aria-label="Export candidate queue" className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container-low text-on-surface-variant"><Icon name="download" size={15} /></button>
          </div>

          {demo === 'empty' || filtered.length === 0 ? (
            <DeepSearchEmpty onRun={() => { setFilter('All (6)'); setList(candidates) }} />
          ) : (
            <div className="grid gap-3 xl:grid-cols-2">
              <AnimatePresence mode="popLayout">
                {filtered.map((candidate, index) => (
                  <CandidateCard
                    key={candidate.id}
                    candidate={candidate}
                    index={index}
                    imported={imported.includes(candidate.id)}
                    onImport={() => importCandidate(candidate)}
                    onInspect={() => setInspect(candidate)}
                    onDiscard={() => discard(candidate)}
                  />
                ))}
              </AnimatePresence>
            </div>
          )}

          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-surface-container-low px-3 py-2 text-[9px] text-muted">
            <span className="inline-flex items-center gap-1"><Icon name="security" size={13} />24 sources crawled • Rule 41-B gates every import</span>
            <button type="button" onClick={() => notify('Ingestion log downloaded')} className="font-bold text-primary">Download crawl log</button>
          </div>
        </div>
      )}

      <BottomSheet open={Boolean(inspect)} onClose={() => setInspect(null)} title={inspect?.name} eyebrow={inspect ? `${inspect.id} • ${inspect.match}` : ''} tall>
        {inspect && (
          <div className="space-y-3 pb-2">
            <div className="rounded-xl bg-surface-container-low p-3 text-[10px] leading-relaxed text-on-surface-variant">{inspect.type}</div>
            <div className="grid gap-2">
              {[
                { icon: 'location_on', label: 'Address', value: inspect.address },
                { icon: 'call', label: 'Phone', value: inspect.phone },
                { icon: 'schedule', label: 'Hours', value: inspect.hours },
                { icon: 'source', label: 'Source', value: inspect.source },
              ].map((row) => (
                <div key={row.label} className="flex items-start gap-2 rounded-xl border border-hairline p-2.5">
                  <Icon name={row.icon} size={15} className="mt-0.5 text-primary" />
                  <div className="min-w-0 flex-1"><p className="text-[8px] font-bold uppercase tracking-[.06em] text-muted">{row.label}</p><p className="text-[10px] font-semibold text-on-surface">{row.value}</p></div>
                  <button type="button" onClick={() => copy(row.value, row.label)} aria-label={`Copy ${row.label}`} className="text-outline"><Icon name="content_copy" size={14} /></button>
                </div>
              ))}
            </div>
            {inspect.conflict && <div className="rounded-xl bg-error-container/50 p-3 text-[10px] leading-relaxed text-on-surface">{inspect.conflict}</div>}
            <div className="flex gap-2">
              <Button className="flex-1" icon="file_download" onClick={() => { importCandidate(inspect); setInspect(null) }}>Import draft</Button>
              <Button variant="secondary" className="flex-1" icon="delete" onClick={() => { discard(inspect); setInspect(null) }}>Discard</Button>
            </div>
          </div>
        )}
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
