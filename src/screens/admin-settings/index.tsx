import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import { AdminShell } from '../../components/AdminShell'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { useMockLoad } from '../../lib/useMockLoad'
import { RuleRow, Section, Stepper, Switch } from './controls'
import { SettingsEmpty, SettingsError, SettingsSkeleton } from './states'

const DEFAULTS = {
  dualReview: true,
  preserveSnapshot: true,
  withdrawNotDelete: true,
  facilityTtl: 30,
  statusTtl: 60,
  autoPrune: true,
  calibration: true,
  offlinePack: true,
  publicRouting: true,
}

export default function AdminSettingsScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const [rules, setRules] = useState(DEFAULTS)
  const [saving, setSaving] = useState(false)
  const [savedAt, setSavedAt] = useState('')
  const [confirmReset, setConfirmReset] = useState(false)
  const [toast, setToast] = useState('')

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2400) }
  const set = <K extends keyof typeof DEFAULTS>(key: K, value: (typeof DEFAULTS)[K]) => setRules((current) => ({ ...current, [key]: value }))

  const save = () => {
    setSaving(true)
    window.setTimeout(() => {
      setSaving(false)
      const now = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
      setSavedAt(now)
      notify('Governance rules synchronized • edge nodes updated')
    }, 850)
  }

  const reset = () => {
    setRules(DEFAULTS)
    setConfirmReset(false)
    notify('Defaults restored • review before saving')
  }

  const copyCoords = async () => {
    try { await navigator.clipboard.writeText('14.5582° N, 121.0827° E'); notify('Trauma gate coordinates copied') } catch { notify('Clipboard unavailable') }
  }

  return (
    <AdminShell>
      <div className="mb-5 flex flex-col gap-3 xl:flex-row xl:items-end xl:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">Governance Protocol v4.2</span>
            <span className="rounded-full bg-surface-container px-2 py-0.5 text-[8px] font-bold text-on-surface-variant">LGU Partition: Pasig Metro East</span>
            {savedAt && <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-0.5 text-[8px] font-bold text-verified"><Icon name="check_circle" size={10} fill />Saved {savedAt}</span>}
          </div>
          <h1 className="mt-1 font-display text-[30px] font-extrabold tracking-tight text-on-surface">Settings & Verification Governance</h1>
          <p className="max-w-3xl text-body-sm text-on-surface-variant">Rules governing how clinical data, route vectors, and emergency availability flow from this LGU console into the Citizen App mesh network.</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Button variant="secondary" size="sm" icon="restart_alt" onClick={() => setConfirmReset(true)}>Reset Defaults</Button>
          <Button size="sm" icon={saving ? 'progress_activity' : 'verified'} disabled={saving} onClick={save}>{saving ? 'Saving…' : 'Save Changes'}</Button>
        </div>
      </div>

      {error ? <SettingsError onRetry={reload} /> : loading ? <SettingsSkeleton /> : demo === 'empty' ? <SettingsEmpty /> : (
        <div className="grid gap-4 xl:grid-cols-2">
          <div className="space-y-4">
            <Section icon="policy" title="Publication governance & integrity rules" subtitle="Prevent unverified or conflicting records from propagating" tag="3 active">
              <RuleRow icon="group" title="Dual-reviewer requirement for high-acuity conflicts" description="Requires a second CHO officer sign-off before publishing records with coordinate drift above 25 m or severe trauma-level changes." checked={rules.dualReview} onChange={(value) => set('dualReview', value)} />
              <RuleRow icon="history" title="Preserve last approved public snapshot" description="While edits or hours are re-audited, the Citizen App continues rendering the immutable verified snapshot to prevent dispatch nulls." checked={rules.preserveSnapshot} onChange={(value) => set('preserveSnapshot', value)} />
              <RuleRow icon="archive" title="Withdraw instead of hard-delete" description="Deactivated clinics preserve cryptographic audit trails while immediately zeroing active routing tags in mobile sync packs." checked={rules.withdrawNotDelete} onChange={(value) => set('withdrawNotDelete', value)} />
            </Section>

            <Section icon="timer" title="Freshness TTL & expiration engine" subtitle="Automated invalidation timers keep triage records truthful" tag="Realtime daemon">
              <div className="flex items-center gap-3 py-3">
                <div className="min-w-0 flex-1"><p className="text-[12px] font-bold text-on-surface">Facility verification TTL</p><p className="text-[9px] leading-relaxed text-on-surface-variant">Records unverified past this window trigger an amber warning pill on the dispatch console.</p></div>
                <Stepper value={rules.facilityTtl} onChange={(value) => set('facilityTtl', value)} suffix="days" />
              </div>
              <div className="py-3">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1"><p className="text-[12px] font-bold text-on-surface">Operational status TTL</p><p className="text-[9px] text-on-surface-variant">ICU bed counts and trauma beacons revert to “Call ahead” when stale.</p></div>
                  <span className="tnum rounded-lg bg-surface-container-low px-2 py-1 text-[10px] font-bold text-on-surface">{rules.statusTtl} min</span>
                </div>
                <input type="range" min={15} max={180} step={15} value={rules.statusTtl} onChange={(event) => set('statusTtl', Number(event.target.value))} aria-label="Operational status TTL in minutes" className="mt-2 h-1.5 w-full cursor-pointer appearance-none rounded-full bg-surface-container accent-primary-container" />
                <div className="mt-1 flex justify-between text-[8px] text-muted"><span>15 min</span><span>180 min</span></div>
              </div>
              <RuleRow icon="event_busy" title="Expired assistance auto-pruning" description="Medical financial aid programmes automatically delist from citizen views at 23:59 on closing dates." checked={rules.autoPrune} onChange={(value) => set('autoPrune', value)} />
            </Section>
          </div>

          <div className="space-y-4">
            <Section icon="share_location" title="Map routing & geofencing" subtitle="Sub-meter entrance guidance for civilian navigation" tag="Leaflet civic mesh">
              <div className="flex items-center gap-3 py-3">
                <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name="layers" size={17} fill /></span>
                <div className="min-w-0 flex-1"><p className="text-[12px] font-bold text-on-surface">Tiling & routing engine</p><p className="text-[9px] text-on-surface-variant">OpenStreetMap / Leaflet • Pasig LGU edge cache (Caruncho Ave)</p></div>
                <span className="rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified">Self-hosted</span>
              </div>
              <RuleRow icon="my_location" title="Gate calibration mode" description="Active waypoint: Trauma Bay #2. Routes citizens straight to West Gate triage instead of the public rotunda." checked={rules.calibration} onChange={(value) => set('calibration', value)} />
              <div className="flex items-center gap-3 py-3">
                <div className="min-w-0 flex-1"><p className="text-[12px] font-bold text-on-surface">Trauma West Gate precision</p><p className="tnum text-[9px] text-on-surface-variant">14.5582° N, 121.0827° E • ±0.4 m</p></div>
                <button type="button" onClick={copyCoords} className="inline-flex h-8 items-center gap-1 rounded-lg bg-surface-container px-2.5 text-[8px] font-bold text-primary"><Icon name="content_copy" size={12} />Copy</button>
              </div>
              <RuleRow icon="offline_bolt" title="Offline vector pack" description="4.8 MB mesh 2025.1 cached on device after each verified publication." checked={rules.offlinePack} onChange={(value) => set('offlinePack', value)} />
            </Section>

            <Section icon="admin_panel_settings" title="Workspace & cloud security" subtitle="Immutable data integrity & officer session metadata" tag="RLS active">
              <div className="flex items-center gap-3 py-3">
                <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name="account_balance" size={17} fill /></span>
                <div className="flex-1"><p className="text-[11px] font-bold text-on-surface">LGU jurisdiction</p><p className="text-[9px] text-muted">City Health Office, Pasig City Government</p></div>
              </div>
              <div className="flex items-center gap-3 py-3">
                <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name="database" size={17} fill /></span>
                <div className="flex-1"><p className="text-[11px] font-bold text-on-surface">Supabase dedicated cluster</p><p className="text-[9px] text-muted">PostgreSQL 16.2 / PostGIS / Row-level security</p></div>
              </div>
              <div className="flex items-center gap-3 py-3">
                <span className="flex h-8 w-8 items-center justify-center rounded-full bg-primary text-white"><Icon name="person" size={16} fill /></span>
                <div className="flex-1"><p className="text-[11px] font-bold text-on-surface">Officer J. Santos, R.N.</p><p className="text-[9px] text-muted">Badge #CHO-2024-08 • Lead Verifier • 10.14.88.204</p></div>
                <span className="rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified">Active</span>
              </div>
              <div className="py-3"><Button variant="secondary" size="sm" full icon="logout" onClick={() => notify('Sign-out request requires supervisor confirmation')}>Sign out of console</Button></div>
            </Section>

            <div className="flex items-center gap-2 rounded-2xl bg-surface-container-low px-3 py-2.5 text-[9px] text-muted"><Icon name="lock" size={13} /><span>Changes propagate through the edge mesh immediately after dual-reviewer approval.</span></div>
          </div>
        </div>
      )}

      <BottomSheet open={confirmReset} onClose={() => setConfirmReset(false)} title="Restore governance defaults?" eyebrow="Review before saving">
        <div className="space-y-3 pb-2">
          <p className="text-body-sm text-on-surface-variant">This resets dual-review, TTL, auto-pruning, and routing calibration to the LGU baseline. Nothing is applied until you choose Save Changes.</p>
          <div className="flex gap-2"><Button variant="secondary" className="flex-1" onClick={() => setConfirmReset(false)}>Keep current</Button><Button className="flex-1" icon="restart_alt" onClick={reset}>Reset defaults</Button></div>
        </div>
      </BottomSheet>

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-5 right-5 z-[70] flex items-center gap-2 rounded-xl bg-ink px-3 py-2.5 text-white shadow-tier3" role="status" aria-live="polite"><Icon name="check_circle" size={16} fill className="text-tertiary-fixed" /><p className="text-[10px] font-semibold">{toast}</p></motion.div>
        )}
      </AnimatePresence>
    </AdminShell>
  )
}
