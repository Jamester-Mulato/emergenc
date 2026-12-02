import { AnimatePresence, motion } from 'framer-motion'
import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { adminProgrammes, registryMetrics, type AdminProgramme } from './data'
import { ProgrammesEmpty, ProgrammesError, ProgrammesSkeleton } from './states'

const categories: AdminProgramme['category'][] = ['Hospitalization', 'Pharmacy & Meds', 'Maternal & Child', 'Renal Care', 'Senior & PWD']
const statusTone = { LIVE: 'verified', REVIEW: 'caution', DRAFT: 'neutral', ARCHIVED: 'emergency' } as const

export default function AdminProgrammesScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const [rows, setRows] = useState<AdminProgramme[]>(adminProgrammes)
  const [tab, setTab] = useState('All (12)')
  const [query, setQuery] = useState('')
  const [selected, setSelected] = useState<string[]>([])
  const [addOpen, setAddOpen] = useState(false)
  const [editing, setEditing] = useState<AdminProgramme | null>(null)
  const [form, setForm] = useState({ title: '', agency: '', category: 'Hospitalization' as AdminProgramme['category'], ceiling: '', cycle: '' })
  const [formError, setFormError] = useState('')
  const [toast, setToast] = useState('')

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2400) }

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase()
    return rows.filter((row) => {
      if (q && ![row.title, row.agency, row.category, row.id].join(' ').toLowerCase().includes(q)) return false
      if (tab.startsWith('Published')) return row.status === 'LIVE'
      if (tab.startsWith('Drafts')) return row.status === 'DRAFT'
      if (tab.startsWith('Archived')) return row.status === 'ARCHIVED'
      if (categories.includes(tab as AdminProgramme['category'])) return row.category === tab
      return true
    })
  }, [query, rows, tab])

  const tabs = [
    `All (${rows.length})`,
    ...categories,
    `Published (${rows.filter((row) => row.status === 'LIVE').length})`,
    `Drafts (${rows.filter((row) => row.status === 'DRAFT').length})`,
    'Archived',
  ]

  const saveNew = () => {
    if (!form.title.trim() || !form.agency.trim()) { setFormError('Programme title and agency are required.'); return }
    setRows((list) => [{ id: `prog-${Date.now()}`, title: form.title.trim(), agency: form.agency.trim(), category: form.category, ceiling: form.ceiling || 'Case-based', cycle: form.cycle || 'Schedule pending', status: 'DRAFT', verified: 'Draft not yet published', icon: 'volunteer_activism' }, ...list])
    setForm({ title: '', agency: '', category: 'Hospitalization', ceiling: '', cycle: '' })
    setFormError('')
    setAddOpen(false)
    notify('Draft programme created')
  }

  const toggleLive = (id: string) => {
    setRows((list) => list.map((row) => row.id === id ? { ...row, status: row.status === 'LIVE' ? 'REVIEW' : 'LIVE' } : row))
    notify('Citizen app visibility updated')
  }

  const archive = (id: string) => {
    setRows((list) => list.map((row) => row.id === id ? { ...row, status: 'ARCHIVED' } : row))
    notify('Programme archived • citizen card removed')
  }

  const publishSelected = () => {
    if (!selected.length) return
    setRows((list) => list.map((row) => selected.includes(row.id) ? { ...row, status: 'LIVE' } : row))
    setSelected([])
    notify(`${selected.length} programmes published to citizens`)
  }

  const saveEdit = () => {
    if (!editing) return
    setRows((list) => list.map((row) => row.id === editing.id ? editing : row))
    setEditing(null)
    notify('Programme changes saved as draft')
  }

  return (
    <AdminShell>
      <div className="mb-5 flex flex-col gap-3 xl:flex-row xl:items-end xl:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">Assistance workspace • City Health Registry</span>
            <span className="rounded-full bg-surface-container px-2 py-0.5 text-[8px] font-bold text-on-surface-variant">LGU Registry Sync: v2.4-Pasig</span>
          </div>
          <h1 className="mt-1 font-display text-[30px] font-extrabold tracking-tight text-on-surface">Civic Health Assistance & Subsidies</h1>
          <div className="flex flex-wrap items-center gap-2">
            <p className="text-body-sm text-on-surface-variant">Official registry and verified subsidy schedule serving as the single source of truth for the Citizen App.</p>
            <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified"><span className="h-1.5 w-1.5 animate-pulse rounded-full bg-verified" />Citizen sync active</span>
          </div>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link to="/admin/deepsearch"><Button variant="secondary" size="sm" icon="radar">DeepSearch Assistance</Button></Link>
          <Button size="sm" icon="add_box" onClick={() => setAddOpen(true)}>+ Add New Programme</Button>
        </div>
      </div>

      {(!online || demo === 'offline') && (
        <div className="mb-4 flex items-center gap-2 rounded-xl border border-caution/20 bg-caution/10 px-3 py-2 text-[10px] font-semibold text-on-surface"><Icon name="cloud_off" size={16} className="text-caution" />Offline snapshot. Citizen sync will resume automatically.<button type="button" onClick={reload} className="ml-auto font-bold text-caution">Retry</button></div>
      )}

      {error ? <ProgrammesError onRetry={reload} /> : loading ? <ProgrammesSkeleton /> : demo === 'empty' ? <ProgrammesEmpty onReset={() => { setQuery(''); setTab('All (12)') }} /> : (
        <div className="space-y-4">
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
            {registryMetrics.map((metric) => (
              <div key={metric.label} className="rounded-2xl bg-white p-4 shadow-tier1">
                <div className="flex items-center justify-between"><p className="text-[10px] font-semibold text-on-surface-variant">{metric.label}</p><span className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-primary"><Icon name={metric.icon} size={17} /></span></div>
                <p className="mt-2 font-display text-[26px] font-extrabold leading-none text-on-surface">{metric.value}</p>
                <p className="mt-1 text-[9px] text-muted">{metric.detail}</p>
              </div>
            ))}
          </div>

          <div className="flex flex-col gap-2 rounded-2xl bg-surface-container-high p-3 md:flex-row md:items-center">
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-primary text-white"><Icon name="error" size={17} /></span>
            <div className="flex-1"><p className="text-[12px] font-bold text-on-surface">Q4 expiring programme review</p><p className="text-[9px] text-on-surface-variant">Pasig Dialysis & Dental Subsidy are approaching fiscal close. Re-verify ceiling and quota before Dec 31.</p></div>
            <button type="button" onClick={() => setTab('Published (10)')} className="rounded-lg bg-white px-3 py-1.5 text-[9px] font-bold text-on-surface">Review expiring</button>
          </div>

          <div className="rounded-2xl bg-white shadow-tier1">
            <div className="flex flex-col gap-2 border-b border-hairline p-3 lg:flex-row lg:items-center">
              <div className="flex flex-1 items-center gap-2 rounded-xl bg-surface-container px-3 py-2">
                <Icon name="search" size={18} className="text-outline" />
                <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search programmes, agencies, or ID..." aria-label="Search programmes" className="w-full bg-transparent text-[11px] text-on-surface focus:outline-none" />
              </div>
              <div className="flex items-center gap-2 text-[9px] font-semibold text-muted">
                <span>Registry freshness 100%</span>
                <button type="button" onClick={() => notify('Registry CSV exported')} aria-label="Export registry" className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container-low text-on-surface-variant"><Icon name="download" size={15} /></button>
              </div>
            </div>

            <div className="no-scrollbar flex gap-1 overflow-x-auto border-b border-hairline px-3 py-2" role="tablist" aria-label="Programme filters">
              {tabs.map((option) => (
                <button key={option} type="button" role="tab" aria-selected={tab === option} onClick={() => setTab(option)} className={`shrink-0 rounded-full px-2.5 py-1.5 text-[9px] font-bold ${tab === option ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}`}>{option}</button>
              ))}
            </div>

            <AnimatePresence>
              {selected.length > 0 && (
                <motion.div initial={{ opacity: 0, y: -4 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0 }} className="flex items-center gap-2 border-b border-hairline bg-primary-container/5 px-3 py-2">
                  <p className="text-[10px] font-bold text-primary">{selected.length} selected</p><span className="flex-1" />
                  <Button size="sm" icon="publish" onClick={publishSelected}>Publish selected</Button>
                  <button type="button" onClick={() => setSelected([])} className="text-[9px] font-bold text-outline">Clear</button>
                </motion.div>
              )}
            </AnimatePresence>

            {filtered.length === 0 ? <div className="p-4"><ProgrammesEmpty onReset={() => { setQuery(''); setTab('All (12)') }} /></div> : (
              <div className="overflow-x-auto">
                <table className="w-full min-w-[980px] text-left">
                  <thead><tr className="border-b border-hairline bg-surface-container-low text-[8px] font-bold uppercase tracking-wider text-on-surface-variant">
                    <th className="w-9 px-3 py-2.5"><input type="checkbox" aria-label="Select all programmes" checked={selected.length === filtered.length && filtered.length > 0} onChange={() => setSelected(selected.length === filtered.length ? [] : filtered.map((row) => row.id))} className="h-4 w-4 accent-primary-container" /></th>
                    <th className="px-3 py-2.5">Programme & LGU agency</th><th className="px-3 py-2.5">Category</th><th className="px-3 py-2.5">Benefit ceiling</th><th className="px-3 py-2.5">Cycle / deadline</th><th className="px-3 py-2.5">Citizen app live</th><th className="px-3 py-2.5 text-right">Actions</th>
                  </tr></thead>
                  <tbody className="divide-y divide-hairline">
                    {filtered.map((row, index) => (
                      <motion.tr key={row.id} initial={{ opacity: 0, y: 4 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: Math.min(index * 0.03, 0.25) }} className="group text-[11px] hover:bg-surface-container-low/50">
                        <td className="px-3 py-3"><input type="checkbox" aria-label={`Select ${row.title}`} checked={selected.includes(row.id)} onChange={() => setSelected((list) => list.includes(row.id) ? list.filter((id) => id !== row.id) : [...list, row.id])} className="h-4 w-4 accent-primary-container" /></td>
                        <td className="px-3 py-3"><div className="flex items-center gap-2"><span className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary/10 text-primary"><Icon name={row.icon} size={18} /></span><div className="min-w-0"><p className="truncate text-[12px] font-bold text-on-surface">{row.title}</p><p className="truncate text-[9px] text-muted">{row.agency}</p><p className="flex items-center gap-1 text-[8px] text-outline"><Icon name="verified" size={10} fill />{row.verified}</p></div></div></td>
                        <td className="px-3 py-3"><span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">{row.category}</span></td>
                        <td className="px-3 py-3"><p className="tnum font-bold text-on-surface">{row.ceiling}</p><p className="text-[8px] text-outline">Per approved case</p></td>
                        <td className="px-3 py-3"><p className="text-[10px] font-semibold text-on-surface">{row.cycle}</p></td>
                        <td className="px-3 py-3"><StatusChip label={row.status === 'LIVE' ? 'LIVE' : row.status} tone={statusTone[row.status]} dot={row.status === 'LIVE'} /></td>
                        <td className="px-3 py-3"><div className="flex justify-end gap-1">
                          <button type="button" onClick={() => setEditing(row)} aria-label={`Edit ${row.title}`} className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-on-surface-variant"><Icon name="edit" size={14} /></button>
                          <button type="button" onClick={() => toggleLive(row.id)} aria-label={`Toggle visibility for ${row.title}`} className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container text-on-surface-variant"><Icon name={row.status === 'LIVE' ? 'visibility_off' : 'visibility'} size={14} /></button>
                          <button type="button" onClick={() => archive(row.id)} aria-label={`Archive ${row.title}`} className="flex h-7 w-7 items-center justify-center rounded-lg bg-error-container/40 text-error"><Icon name="archive" size={14} /></button>
                        </div></td>
                      </motion.tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
            <p className="px-3 py-2 text-[9px] text-outline">Showing {filtered.length} of {rows.length} registry records • allocation and disbursement figures are FY 2025 mock data.</p>
          </div>
        </div>
      )}

      <BottomSheet open={addOpen} onClose={() => setAddOpen(false)} title="Add a civic programme" eyebrow="Creates a draft • requires CHO/CSWDO review" tall>
        <div className="space-y-3 pb-2">
          <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Programme title</span><input value={form.title} onChange={(event) => setForm({ ...form, title: event.target.value })} placeholder="e.g. Pasig Dental & Oral Health Subsidy" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:border-primary-container focus:outline-none" /></label>
          <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">LGU agency</span><input value={form.agency} onChange={(event) => setForm({ ...form, agency: event.target.value })} placeholder="Office or department" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:border-primary-container focus:outline-none" /></label>
          <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Category</span><select value={form.category} onChange={(event) => setForm({ ...form, category: event.target.value as AdminProgramme['category'] })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-[11px] focus:outline-none">{categories.map((category) => <option key={category}>{category}</option>)}</select></label>
          <div className="grid grid-cols-2 gap-2">
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Benefit ceiling</span><input value={form.ceiling} onChange={(event) => setForm({ ...form, ceiling: event.target.value })} placeholder="₱8,000 / case" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-[11px] focus:outline-none" /></label>
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Cycle</span><input value={form.cycle} onChange={(event) => setForm({ ...form, cycle: event.target.value })} placeholder="Quarterly" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-[11px] focus:outline-none" /></label>
          </div>
          {formError && <p className="text-[10px] font-semibold text-error" role="alert">{formError}</p>}
          <Button full icon="add_box" onClick={saveNew}>Create draft programme</Button>
        </div>
      </BottomSheet>

      <BottomSheet open={Boolean(editing)} onClose={() => setEditing(null)} title="Edit programme" eyebrow={editing?.id} tall>
        {editing && (
          <div className="space-y-3 pb-2">
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Programme title</span><input value={editing.title} onChange={(event) => setEditing({ ...editing, title: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:outline-none" /></label>
            <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Agency</span><input value={editing.agency} onChange={(event) => setEditing({ ...editing, agency: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:outline-none" /></label>
            <div className="grid grid-cols-2 gap-2">
              <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Ceiling</span><input value={editing.ceiling} onChange={(event) => setEditing({ ...editing, ceiling: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-[11px] focus:outline-none" /></label>
              <label className="block"><span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Cycle</span><input value={editing.cycle} onChange={(event) => setEditing({ ...editing, cycle: event.target.value })} className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-[11px] focus:outline-none" /></label>
            </div>
            <div className="flex gap-2"><Button variant="secondary" className="flex-1" onClick={() => setEditing(null)}>Cancel</Button><Button className="flex-1" icon="save" onClick={saveEdit}>Save changes</Button></div>
          </div>
        )}
      </BottomSheet>

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-5 right-5 z-[70] flex items-center gap-2 rounded-xl bg-ink px-3 py-2.5 text-white shadow-tier3" role="status" aria-live="polite"><Icon name="check_circle" size={16} fill className="text-tertiary-fixed" /><p className="text-[10px] font-semibold">{toast}</p></motion.div>
        )}
      </AnimatePresence>
    </AdminShell>
  )
}
