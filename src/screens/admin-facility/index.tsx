import { AnimatePresence, motion } from 'framer-motion'
import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'
import { StatusChip } from '../../components/StatusChip'
import { adminFacilities } from '../../data/admin'
import type { AdminFacility } from '../../data/admin'
import { useMockLoad } from '../../lib/useMockLoad'
import { AuditTab, OverviewTab, RecordTabs, ServicesTab, SourcesTab, type RecordTab } from './sections'

function RecordSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-6 w-64" />
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-10 w-full rounded-xl" />
      <div className="grid gap-3 xl:grid-cols-3"><Skeleton className="h-80 rounded-2xl" /><Skeleton className="h-80 rounded-2xl xl:col-span-2" /></div>
    </div>
  )
}

export default function AdminFacilityScreen() {
  const { id } = useParams()
  const source = adminFacilities.find((row) => row.id === id) ?? adminFacilities[0]
  const { loading, error, reload } = useMockLoad(600)
  const [record, setRecord] = useState<AdminFacility>(source)
  const [tab, setTab] = useState<RecordTab>('Overview')
  const [toast, setToast] = useState('')
  const [publishing, setPublishing] = useState(false)
  const [nextCycle, setNextCycle] = useState(18)
  const [withdrawOpen, setWithdrawOpen] = useState(false)

  useEffect(() => setRecord(source), [source])

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2400) }

  const saveField = (field: string, value: string) => {
    if (field === 'name') setRecord((current) => ({ ...current, name: value }))
    else if (field === 'alias' || field === 'classification' || field === 'uid') setRecord((current) => ({ ...current, audit: `Edited by J. Santos • ${field}` }))
    notify('Field saved to draft • re-verification required')
  }

  const verify = () => {
    setRecord((current) => ({ ...current, verification: 'Verified Clean', verificationTone: 'verified' }))
    setNextCycle(30)
    notify('Verification approved • 30-day TTL renewed')
  }

  const publish = () => {
    setPublishing(true)
    window.setTimeout(() => {
      setPublishing(false)
      setRecord((current) => ({ ...current, published: true, verification: 'Verified Clean', verificationTone: 'verified' }))
      notify('Published to Citizen App • snapshot v4.3')
    }, 1000)
  }

  const withdraw = () => {
    setRecord((current) => ({ ...current, published: false }))
    setWithdrawOpen(false)
    notify('Citizen routing tags withdrawn')
  }

  if (error) {
    return (
      <AdminShell>
        <div className="flex flex-col items-center justify-center rounded-2xl border border-hairline bg-white py-16 text-center" role="alert">
          <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-error"><Icon name="cloud_off" size={30} /></span>
          <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Record unavailable</h2>
          <p className="mt-1 text-body-sm text-on-surface-variant">The verification record could not be loaded from the LGU cluster.</p>
          <Button className="mt-4" icon="refresh" onClick={reload}>Retry record</Button>
        </div>
      </AdminShell>
    )
  }

  return (
    <AdminShell>
      {loading ? <RecordSkeleton /> : (
        <div className="space-y-4">
          <div className="flex items-center gap-1.5 text-[10px] font-semibold text-muted">
            <Link to="/admin/facilities" className="inline-flex items-center gap-1 text-primary"><Icon name="arrow_back" size={14} />Back to Facilities</Link>
            <span>/</span><span>{record.ownership}</span><span>/</span><span className="tnum">{record.id}</span>
            <span className="flex-1" />
            <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified"><Icon name="verified_user" size={11} fill />DOH Lic. #04-00129</span>
          </div>

          <div className="flex flex-col gap-4 xl:flex-row xl:items-start xl:justify-between">
            <div className="min-w-0">
              <p className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">{record.level}</p>
              <h1 className="mt-0.5 text-balance font-display text-[28px] font-extrabold leading-tight tracking-tight text-on-surface">{record.name}</h1>
              <div className="mt-2 flex flex-wrap items-center gap-1.5">
                <StatusChip label={record.verification} tone={record.verificationTone} dot />
                <StatusChip label={record.published ? 'Published to Citizen App' : 'Hidden from citizens'} tone={record.published ? 'verified' : 'neutral'} />
                <span className="text-[9px] text-muted">Live Snapshot v4.2</span>
                <span className="h-1 w-1 rounded-full bg-outline-variant" />
                <span className="text-[9px] text-muted">Next mandatory CHO cycle: {nextCycle} days remaining</span>
              </div>
            </div>
            <div className="flex flex-wrap gap-2">
              <Button variant="secondary" size="sm" icon="save" onClick={() => notify('Draft saved')}>Save Draft</Button>
              <Button variant="secondary" size="sm" icon="update" onClick={() => { setNextCycle(30); notify('30-day re-verification window opened') }}>Re-Verify (30-day TTL)</Button>
              <Button size="sm" icon="verified" onClick={verify}>Approve Verification</Button>
              <Button size="sm" icon={publishing ? 'progress_activity' : 'cell_tower'} disabled={publishing} onClick={publish}>{publishing ? 'Publishing…' : 'Publish'}</Button>
              <Button variant="secondary" size="sm" icon="cloud_off" onClick={() => setWithdrawOpen(true)}>Withdraw</Button>
            </div>
          </div>

          <div className="rounded-2xl border border-hairline bg-white px-2 shadow-tier1">
            <RecordTabs tab={tab} onChange={setTab} />
          </div>

          <AnimatePresence mode="wait">
            <motion.div key={tab} initial={{ opacity: 0, y: 6 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0 }} transition={{ duration: 0.2 }}>
              {tab === 'Overview' && <OverviewTab record={record} onSaveField={saveField} />}
              {tab === 'Services & Capabilities' && <ServicesTab record={record} />}
              {tab === 'Verified Sources' && <SourcesTab />}
              {tab === 'Audit History' && <AuditTab />}
            </motion.div>
          </AnimatePresence>
        </div>
      )}

      <BottomSheet open={withdrawOpen} onClose={() => setWithdrawOpen(false)} title="Withdraw from the citizen app?" eyebrow="Immediate routing impact" tall>
        <div className="space-y-3 pb-2">
          <div className="rounded-xl bg-error-container/50 p-3 text-[10px] leading-relaxed text-on-surface"><strong>This zeroes all active routing tags.</strong> The audit trail remains immutable in PostgreSQL and the last approved snapshot stays available to officers.</div>
          <div className="flex gap-2">
            <Button variant="secondary" className="flex-1" onClick={() => setWithdrawOpen(false)}>Keep published</Button>
            <Button variant="emergency" className="flex-1" icon="cloud_off" onClick={withdraw}>Withdraw record</Button>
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
