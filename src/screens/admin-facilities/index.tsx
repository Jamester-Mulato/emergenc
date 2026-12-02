import { AnimatePresence, motion } from 'framer-motion'
import { useEffect, useMemo, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { adminFacilities } from '../../data/admin'
import type { AdminFacility } from '../../data/admin'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { FacilityTable } from './FacilityTable'
import { MetricStrip } from './Metrics'
import { AdminFacilitiesEmpty, AdminFacilitiesError, AdminFacilitiesSkeleton } from './states'

const TYPES = ['All Facilities (48)', 'Tertiary Public Hospital (2)', 'Private Medical Center (5)', 'LGU Super Health Center (8)', 'Barangay Health Center (33)']

export default function AdminFacilitiesScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const [rows, setRows] = useState<AdminFacility[]>(adminFacilities)
  const [selected, setSelected] = useState<string[]>([])
  const [params] = useSearchParams()
  const [query, setQuery] = useState(params.get('q') ?? '')
  const [page, setPage] = useState(1)
  const [type, setType] = useState(TYPES[0])
  const [verification, setVerification] = useState('All Status')
  const [visibility, setVisibility] = useState('All States')
  const [toast, setToast] = useState('')
  const [addOpen, setAddOpen] = useState(false)
  const [form, setForm] = useState({ name: '', area: '', level: 'Level 2 • LGU', ownership: 'LGU Primary Care' })
  const [formError, setFormError] = useState('')
  const [publishing, setPublishing] = useState(false)

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2600) }

  const filtered = useMemo(() => rows.filter((row) => {
    const q = query.trim().toLowerCase()
    if (q && ![row.name, row.area, row.id, row.ownership, row.level].join(' ').toLowerCase().includes(q)) return false
    if (verification === 'Needs Review (9)' && row.verification !== 'Needs Review') return false
    if (verification === 'Stale Heartbeat' && row.verification !== 'Stale Heartbeat') return false
    if (verification === 'Verified Clean' && row.verification !== 'Verified Clean') return false
    if (visibility === 'Published (34)' && !row.published) return false
    if (visibility === 'Draft / Hidden (14)' && row.published) return false
    if (type === 'Tertiary Public Hospital (2)' && !row.ownership.includes('Tertiary')) return false
    if (type === 'Private Medical Center (5)' && !row.ownership.includes('Private')) return false
    if (type === 'LGU Super Health Center (8)' && !row.ownership.includes('Super Health')) return false
    if (type === 'Barangay Health Center (33)' && !row.ownership.includes('Barangay')) return false
    return true
  }), [query, rows, type, verification, visibility])

  useEffect(() => setPage(1), [query, type, verification, visibility])

  const pageSize = 6
  const totalPages = Math.max(1, Math.ceil(filtered.length / pageSize))
  const currentPage = Math.min(page, totalPages)
  const pageRows = filtered.slice((currentPage - 1) * pageSize, currentPage * pageSize)

  const togglePublish = (id: string) => {
    setRows((list) => list.map((row) => row.id === id ? { ...row, published: !row.published } : row))
    notify('Citizen visibility updated')
  }

  const archive = (id: string) => {
    setRows((list) => list.filter((row) => row.id !== id))
    setSelected((list) => list.filter((value) => value !== id))
    notify('Record archived with audit trail')
  }

  const publishSelected = () => {
    if (!selected.length) return
    setPublishing(true)
    window.setTimeout(() => {
      setRows((list) => list.map((row) => selected.includes(row.id) ? { ...row, published: true, verification: 'Verified Clean', verificationTone: 'verified' } : row))
      setPublishing(false)
      setSelected([])
      notify(`${selected.length} facilities published to Citizen App`)
    }, 900)
  }

  const batchResolve = () => {
    setRows((list) => list.map((row) => row.verification === 'Needs Review' ? { ...row, verification: 'Verified Clean', verificationTone: 'verified' } : row))
    notify('Review queue resolved')
  }

  const addFacility = () => {
    if (!form.name.trim() || !form.area.trim()) { setFormError('Facility name and barangay are required.'); return }
    setRows((list) => [{ id: `REC-NEW-${Math.floor(Math.random() * 900 + 100)}`, name: form.name.trim(), area: form.area.trim(), ownership: form.ownership, level: form.level, beacon: 'Telemetry pending', beds: '—', ambulances: '0 Active', updated: 'just now', verification: 'Needs Review', verificationTone: 'caution', published: false, audit: 'CHO / J. Santos' }, ...list])
    setForm({ name: '', area: '', level: 'Level 2 • LGU', ownership: 'LGU Primary Care' })
    setFormError('')
    setAddOpen(false)
    notify('Draft facility added for review')
  }

  return (
    <AdminShell>
      <div className="mb-6 flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-full bg-primary-container px-2.5 py-1 text-[9px] font-bold text-on-primary-container">CHO VERIFICATION HUB</span>
            <span className="h-1.5 w-1.5 rounded-full bg-secondary" />
            <span className="text-[10px] font-semibold text-on-surface-variant">NCR Health Cluster II • Pasig Command</span>
          </div>
          <h1 className="mt-1 font-display text-[30px] font-extrabold tracking-tight text-on-surface">Facilities Workspace</h1>
          <p className="text-body-sm text-on-surface-variant">Validated telemetry stream and civic health dispatch authority for 30 Barangays.</p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <Link to="/admin/deepsearch" className="flex items-center gap-1.5 rounded-xl bg-white px-3 py-2 text-[11px] font-semibold text-on-surface shadow-tier1 transition-colors hover:bg-surface-container-high">
            <Icon name="radar" size={17} className="animate-spin text-primary" />
            DeepSearch Web Discovery
            <span className="rounded-full bg-tertiary-fixed px-1.5 py-0.5 text-[8px] font-bold text-ink">New</span>
          </Link>
          <Link to="/admin/duplicates" className="flex items-center gap-1.5 rounded-xl bg-white px-3 py-2 text-[11px] font-semibold text-on-surface shadow-tier1 transition-colors hover:bg-surface-container-high">
            <Icon name="call_merge" size={17} className="text-outline" />
            Duplicate Review
            <span className="rounded-full bg-error-container px-1.5 py-0.5 text-[8px] font-bold text-on-error-container">2 Pending</span>
          </Link>
          <Button size="sm" icon="add_circle" onClick={() => setAddOpen(true)}>Add New Facility</Button>
        </div>
      </div>

      {(!online || demo === 'offline') && (
        <div className="mb-4 flex items-center gap-2 rounded-xl border border-caution/20 bg-caution/10 px-3 py-2 text-[10px] font-semibold text-on-surface">
          <Icon name="cloud_off" size={16} className="text-caution" />
          Console is offline. Showing the last verified Supabase snapshot.
          <button type="button" onClick={reload} className="ml-auto font-bold text-caution">Retry</button>
        </div>
      )}

      {error ? <AdminFacilitiesError onRetry={reload} /> : loading ? <AdminFacilitiesSkeleton /> : (
        <div className="space-y-4">
          <MetricStrip />

          <div className="flex flex-col gap-3 rounded-2xl bg-surface-container-high p-4 shadow-tier1 md:flex-row md:items-center md:justify-between">
            <div className="flex items-start gap-2.5 md:items-center">
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-primary text-white shadow-tier1"><Icon name="notification_important" size={20} /></span>
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <p className="text-[16px] font-bold text-on-surface">Urgent triage & record drifts detected</p>
                  <span className="rounded-full bg-tertiary-fixed px-2 py-0.5 text-[9px] font-bold text-ink">2 Actions</span>
                </div>
                <p className="text-[11px] text-on-surface-variant"><strong className="text-on-surface">The Medical City</strong>: ER capacity heartbeat silent &gt;68m • <strong className="text-on-surface">Rosario HC</strong>: address divergence from DOH 2024 Masterfile.</p>
              </div>
            </div>
            <div className="flex shrink-0 gap-2">
              <button type="button" onClick={batchResolve} className="rounded-xl bg-white px-3 py-2 text-[10px] font-bold text-on-surface">Batch Resolve</button>
              <button type="button" onClick={() => setVerification('Needs Review (9)')} className="rounded-xl bg-primary px-3 py-2 text-[10px] font-bold text-white shadow-tier1">Inspect Records</button>
            </div>
          </div>

          <div className="flex flex-col gap-3 rounded-2xl bg-white p-2.5 shadow-tier1 lg:flex-row lg:items-center">
            <div className="flex flex-1 items-center gap-2 rounded-xl bg-surface-container px-3 py-2">
              <Icon name="search" size={19} className="text-outline" />
              <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search facility name, barangay, or clinical capability..." aria-label="Search facilities" className="w-full bg-transparent text-[11px] text-on-surface focus:outline-none" />
              <kbd className="hidden rounded bg-white px-1.5 py-0.5 text-[9px] font-bold text-on-surface-variant shadow-tier1 sm:block">Esc</kbd>
            </div>
            <div className="flex flex-wrap items-center gap-1.5">
              {[
                { value: type, set: setType, options: TYPES },
                { value: verification, set: setVerification, options: ['All Status', 'Verified Clean', 'Needs Review (9)', 'Stale Heartbeat'] },
                { value: visibility, set: setVisibility, options: ['All States', 'Published (34)', 'Draft / Hidden (14)'] },
              ].map((select) => (
                <label key={select.value} className="relative">
                  <span className="sr-only">Filter</span>
                  <select value={select.value} onChange={(event) => select.set(event.target.value)} className="h-9 appearance-none rounded-xl bg-surface-container-low pl-3 pr-8 text-[10px] font-semibold text-on-surface focus:outline-none">
                    {select.options.map((option) => <option key={option}>{option}</option>)}
                  </select>
                  <Icon name="arrow_drop_down" size={17} className="pointer-events-none absolute right-2 top-1/2 -translate-y-1/2 text-outline" />
                </label>
              ))}
              <button type="button" onClick={() => notify('GeoJSON / CSV export prepared')} aria-label="Export records" className="flex h-9 w-9 items-center justify-center rounded-xl bg-surface-container-low text-on-surface-variant"><Icon name="download" size={17} /></button>
            </div>
          </div>

          <AnimatePresence>
            {selected.length > 0 && (
              <motion.div initial={{ opacity: 0, y: -6 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -6 }} className="flex flex-wrap items-center gap-2 rounded-2xl border border-primary-container/20 bg-primary-container/5 px-3 py-2">
                <p className="text-[11px] font-bold text-primary-container">{selected.length} selected</p>
                <span className="flex-1" />
                <button type="button" onClick={() => { setSelected([]); setVerification('Verified Clean') }} className="rounded-lg bg-white px-2.5 py-1.5 text-[9px] font-bold text-on-surface shadow-tier1">Verify selected</button>
                <Button size="sm" icon={publishing ? 'progress_activity' : 'publish'} disabled={publishing} onClick={publishSelected}>{publishing ? 'Publishing…' : 'Publish selected'}</Button>
                <button type="button" onClick={() => setSelected([])} className="text-[9px] font-bold text-outline">Clear</button>
              </motion.div>
            )}
          </AnimatePresence>

          {filtered.length === 0 ? (
            <AdminFacilitiesEmpty onReset={() => { setQuery(''); setType(TYPES[0]); setVerification('All Status'); setVisibility('All States') }} />
          ) : (
            <>
              <FacilityTable
                rows={pageRows}
                selected={selected}
                onSelect={(id) => setSelected((list) => list.includes(id) ? list.filter((value) => value !== id) : [...list, id])}
                onSelectAll={() => setSelected((list) => list.length === pageRows.length ? [] : pageRows.map((row) => row.id))}
                onTogglePublish={togglePublish}
                onArchive={archive}
              />
              <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-white px-3 py-2.5 shadow-tier1">
                <p className="text-[9px] text-muted">Showing {filtered.length === 0 ? 0 : (currentPage - 1) * pageSize + 1}–{Math.min(currentPage * pageSize, filtered.length)} of {filtered.length} records in Pasig City</p>
                <div className="flex items-center gap-1">
                  <button type="button" onClick={() => setPage(Math.max(1, currentPage - 1))} disabled={currentPage === 1} aria-label="Previous page" className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container text-on-surface disabled:opacity-40"><Icon name="chevron_left" size={16} /></button>
                  {Array.from({ length: totalPages }).map((_, index) => (
                    <button key={index} type="button" onClick={() => setPage(index + 1)} aria-label={`Page ${index + 1}`} aria-current={currentPage === index + 1 ? 'page' : undefined} className={`tnum flex h-8 min-w-8 items-center justify-center rounded-lg px-2 text-[10px] font-bold ${currentPage === index + 1 ? 'bg-primary-container text-white' : 'bg-surface-container text-on-surface'}`}>{index + 1}</button>
                  ))}
                  <button type="button" onClick={() => setPage(Math.min(totalPages, currentPage + 1))} disabled={currentPage === totalPages} aria-label="Next page" className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container text-on-surface disabled:opacity-40"><Icon name="chevron_right" size={16} /></button>
                </div>
              </div>
            </>
          )}
          <p className="text-center text-[9px] text-outline">Records cryptographically stamped to the CHO immutable health ledger • DOH NHFR compliant • Protocol v4.8</p>
        </div>
      )}

      <BottomSheet open={addOpen} onClose={() => setAddOpen(false)} title="Add a facility" eyebrow="Creates a draft • requires CHO verification" tall>
        <div className="space-y-3 pb-2">
          {[
            { key: 'name', label: 'Official facility name', placeholder: 'e.g. Maybunga Community Health Annex' },
            { key: 'area', label: 'Barangay / address', placeholder: 'Brgy. Maybunga, Pasig City' },
          ].map((field) => (
            <label key={field.key} className="block">
              <span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">{field.label}</span>
              <input value={form[field.key as 'name' | 'area']} onChange={(event) => setForm({ ...form, [field.key]: event.target.value })} placeholder={field.placeholder} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:border-primary-container focus:outline-none" />
            </label>
          ))}
          <div className="grid grid-cols-2 gap-2">
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Ownership</span>
              <select value={form.ownership} onChange={(event) => setForm({ ...form, ownership: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-2 text-[11px] focus:outline-none">
                <option>LGU Primary Care</option><option>LGU Tertiary Public</option><option>Private Partner</option><option>Barangay LGU</option>
              </select>
            </label>
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Tier</span>
              <select value={form.level} onChange={(event) => setForm({ ...form, level: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-2 text-[11px] focus:outline-none">
                <option>Level 2 • LGU</option><option>Level 3 • Trauma</option><option>Primary Care • BHS</option>
              </select>
            </label>
          </div>
          {formError && <p className="text-[10px] font-semibold text-error" role="alert">{formError}</p>}
          <div className="rounded-xl bg-surface-container-low p-3 text-[10px] leading-relaxed text-on-surface-variant">New records enter <strong>Needs Review</strong> and stay hidden from the citizen app until a CHO officer publishes them.</div>
          <Button full icon="add_circle" onClick={addFacility}>Create draft facility</Button>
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
