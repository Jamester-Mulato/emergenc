import { motion } from 'framer-motion'
import { useState } from 'react'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import { Button } from '../../components/Button'
import type { AdminFacility } from '../../data/admin'

export type RecordTab = 'Overview' | 'Services & Capabilities' | 'Verified Sources' | 'Audit History'

export function RecordTabs({ tab, onChange }: { tab: RecordTab; onChange: (tab: RecordTab) => void }) {
  const tabs: RecordTab[] = ['Overview', 'Services & Capabilities', 'Verified Sources', 'Audit History']
  const counts: Record<RecordTab, string> = { Overview: '', 'Services & Capabilities': '8', 'Verified Sources': '4', 'Audit History': '12' }
  return (
    <div className="flex gap-1 overflow-x-auto border-b border-hairline" role="tablist" aria-label="Facility record tabs">
      {tabs.map((item) => (
        <button
          key={item}
          type="button"
          role="tab"
          aria-selected={tab === item}
          onClick={() => onChange(item)}
          className={`relative flex shrink-0 items-center gap-1.5 px-3 py-2.5 text-[11px] font-semibold transition-colors ${tab === item ? 'text-primary' : 'text-on-surface-variant hover:text-on-surface'}`}
        >
          <Icon name={item === 'Overview' ? 'dashboard' : item === 'Services & Capabilities' ? 'medical_services' : item === 'Verified Sources' ? 'policy' : 'history'} size={16} fill={tab === item} />
          {item}
          {counts[item] && <span className="rounded-full bg-surface-container px-1.5 py-0.5 text-[8px] font-bold">{counts[item]}</span>}
          {tab === item && <motion.span layoutId="record-tab-underline" className="absolute inset-x-1 -bottom-px h-0.5 rounded-full bg-primary" />}
        </button>
      ))}
    </div>
  )
}

export function EditableField({ label, value, onSave }: { label: string; value: string; onSave: (value: string) => void }) {
  const [editing, setEditing] = useState(false)
  const [draft, setDraft] = useState(value)
  return (
    <div className="rounded-xl border border-hairline p-3">
      <div className="flex items-center gap-2">
        <p className="flex-1 text-[9px] font-bold uppercase tracking-[.08em] text-muted">{label}</p>
        <button type="button" onClick={() => { setEditing((v) => !v); setDraft(value) }} aria-label={`Edit ${label}`} className="text-primary"><Icon name={editing ? 'close' : 'edit'} size={14} /></button>
      </div>
      {editing ? (
        <div className="mt-1 flex gap-1.5">
          <input value={draft} onChange={(event) => setDraft(event.target.value)} className="h-8 min-w-0 flex-1 rounded-lg border border-hairline px-2 text-[11px] focus:border-primary-container focus:outline-none" />
          <button type="button" onClick={() => { onSave(draft); setEditing(false) }} className="rounded-lg bg-primary-container px-2 text-[9px] font-bold text-white">Save</button>
        </div>
      ) : (
        <p className="mt-1 text-[11px] font-semibold text-on-surface">{value}</p>
      )}
    </div>
  )
}

export function OverviewTab({ record, onSaveField }: { record: AdminFacility; onSaveField: (field: string, value: string) => void }) {
  return (
    <div className="grid gap-4 xl:grid-cols-[1.4fr_.9fr]">
      <div className="space-y-4">
        <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
          <SectionHead icon="domain" title="Civic identification & ownership" tag="Autonomous LGU entity" />
          <div className="mt-3 grid gap-2 sm:grid-cols-2">
            <EditableField label="Official registry name" value={record.name} onSave={(value) => onSaveField('name', value)} />
            <EditableField label="Common / public alias" value={record.id === 'REC-2024-PCGH-01' ? 'PCGH / Pasig General' : record.name.split(' ').slice(0, 2).join(' ')} onSave={(value) => onSaveField('alias', value)} />
            <EditableField label="Administrative classification" value={`${record.ownership} General Hospital`} onSave={(value) => onSaveField('classification', value)} />
            <EditableField label="DOH facility UID" value="DOH-NCR-PSG-0021" onSave={(value) => onSaveField('uid', value)} />
          </div>
        </section>

        <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
          <SectionHead icon="pin_drop" title="Location, geofence & triage routing" tag="GPS high precision" />
          <div className="mt-3 grid gap-3 sm:grid-cols-2">
            <div className="rounded-xl bg-surface-container-low p-3">
              <p className="text-[9px] font-bold uppercase tracking-[.08em] text-muted">Registered physical address</p>
              <p className="mt-1 text-[11px] font-semibold leading-snug text-on-surface">{record.area}, Pasig City, 1600 Metro Manila</p>
              <p className="tnum mt-1 text-[9px] text-muted">14.5612° N, 121.0825° E</p>
            </div>
            <div className="rounded-xl bg-surface-container-low p-3">
              <p className="text-[9px] font-bold uppercase tracking-[.08em] text-muted">Emergency room & trauma bay gate</p>
              <p className="mt-1 text-[11px] font-semibold text-on-surface">West Gate 2 Direct Approach</p>
              <p className="tnum mt-1 text-[9px] text-muted">14.5618° N, 121.0831° E • Clearance 3.80 m</p>
            </div>
          </div>
          <div className="mt-2 flex items-start gap-2 rounded-xl bg-caution/10 p-3">
            <Icon name="nightlight" size={16} className="mt-0.5 shrink-0 text-caution" />
            <p className="text-[10px] leading-relaxed text-on-surface"><strong>Night dispatch (18:00–06:00):</strong> ER Bay 2 direct gate approach. Security buzzer active. Do not use the Main West Atrium Gate. Ambulance direct roll-in via ramp A.</p>
          </div>
          <div className="mt-2 grid gap-2 sm:grid-cols-2">
            <a href="tel:0286430000" className="flex items-center gap-2 rounded-xl border border-hairline p-3">
              <span className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-primary"><Icon name="call" size={16} fill /></span>
              <span><span className="block text-[9px] font-bold uppercase tracking-[.06em] text-muted">24/7 trunkline</span><span className="tnum block text-[11px] font-bold text-on-surface">(02) 8643-0000</span></span>
            </a>
            <a href="tel:0286430000" className="flex items-center gap-2 rounded-xl border border-hairline p-3">
              <span className="flex h-8 w-8 items-center justify-center rounded-full bg-error-container/50 text-error"><Icon name="emergency" size={16} fill /></span>
              <span><span className="block text-[9px] font-bold uppercase tracking-[.06em] text-muted">Direct ER triage desk</span><span className="tnum block text-[11px] font-bold text-on-surface">Loc. 102 • Radio Ch 4</span></span>
            </a>
          </div>
        </section>
      </div>

      <div className="space-y-3">
        <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
          <SectionHead icon="sensors" title="Operational beacon" tag="Live" />
          <div className="mt-3 space-y-2">
            {[
              { label: 'ER capacity heartbeat', value: record.beacon, ok: record.verificationTone !== 'emergency' },
              { label: 'Bed availability', value: record.beds, ok: true },
              { label: 'Ambulance fleet', value: record.ambulances, ok: true },
              { label: 'Last telemetry', value: record.updated, ok: record.updated !== '68m ago' },
            ].map((item) => (
              <div key={item.label} className="flex items-center gap-2 rounded-xl bg-surface-container-low px-2.5 py-2">
                <span className={`h-1.5 w-1.5 rounded-full ${item.ok ? 'bg-verified' : 'bg-error'}`} />
                <p className="flex-1 text-[10px] text-on-surface-variant">{item.label}</p>
                <p className="tnum text-[10px] font-bold text-on-surface">{item.value}</p>
              </div>
            ))}
          </div>
          <div className="mt-3 rounded-xl bg-primary-container/5 p-3">
            <div className="flex items-center gap-1.5"><Icon name="verified" size={14} fill className="text-verified" /><p className="text-[9px] font-bold text-primary-container">CHO field verified geofence</p></div>
            <p className="mt-1 text-[9px] text-muted">Radius 150 m • last field validation 22 days ago.</p>
          </div>
        </section>

        <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
          <SectionHead icon="published_with_changes" title="Publication controls" tag="Citizen app" />
          <div className="mt-3 space-y-2">
            <div className="flex items-center gap-2 rounded-xl bg-surface-container-low p-2.5">
              <Icon name="cell_tower" size={16} fill className="text-secondary" />
              <p className="flex-1 text-[10px] font-semibold text-on-surface">Live snapshot v4.2</p>
              <StatusChip label={record.published ? 'Published' : 'Hidden'} tone={record.published ? 'verified' : 'neutral'} dot={record.published} />
            </div>
            <p className="text-[9px] leading-relaxed text-muted">Edits retain the last approved public snapshot until verification completes. Withdrawing zeroes out active routing tags immediately.</p>
            <Button variant="secondary" size="sm" full icon="history" onClick={() => onSaveField('snapshot', 'Last approved snapshot restored')}>Restore last snapshot</Button>
          </div>
        </section>
      </div>
    </div>
  )
}

export function ServicesTab({ record }: { record: AdminFacility }) {
  const services = [
    { icon: 'emergency', name: 'Level III Trauma Center', detail: '24/7 • 14 bays', status: 'Verified' },
    { icon: 'local_fire_department', name: 'Sub-specialty Burn Unit', detail: '6 beds • isolation', status: 'Verified' },
    { icon: 'child_care', name: 'Neonatal ICU (NICU)', detail: '8 incubators', status: 'Verified' },
    { icon: 'cardiology', name: 'Acute Hemodialysis', detail: '12 chairs • 3 shifts', status: 'Verified' },
    { icon: 'radiology', name: 'CT / MRI / 2D Echo', detail: '24/7 radiology', status: 'Verified' },
    { icon: 'biotech', name: 'Blood Bank', detail: 'O+ / A+ stock', status: 'Verified' },
    { icon: 'pregnant_woman', name: 'OB-GYN & Birthing', detail: '4 delivery rooms', status: 'Verified' },
    { icon: 'medication', name: 'Oncology Infusion', detail: 'Partner program', status: 'Review' },
  ]
  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <SectionHead icon="medical_services" title="Verified clinical capabilities" tag={`${record.name}`} />
      <div className="mt-3 grid gap-2 sm:grid-cols-2 xl:grid-cols-4">
        {services.map((service) => (
          <div key={service.name} className="rounded-xl bg-surface-container-low p-3">
            <div className="flex items-center justify-between">
              <span className="flex h-8 w-8 items-center justify-center rounded-full bg-white text-primary shadow-tier1"><Icon name={service.icon} size={16} fill /></span>
              <span className={`rounded-full px-2 py-0.5 text-[8px] font-bold ${service.status === 'Verified' ? 'bg-verified/10 text-verified' : 'bg-caution/10 text-caution'}`}>{service.status}</span>
            </div>
            <p className="mt-2 text-[11px] font-bold text-on-surface">{service.name}</p>
            <p className="text-[9px] text-muted">{service.detail}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function SourcesTab() {
  const sources = [
    { icon: 'policy', title: 'DOH-NCR Facility License', detail: 'Lic. #04-00129 • valid to Dec 2026', verified: 'DOH' },
    { icon: 'verified', title: 'CHO Field Audit', detail: 'Geofence + trauma gate • 22 days ago', verified: 'CHO' },
    { icon: 'health_and_safety', title: 'PhilHealth Accreditation', detail: 'Level 3 • all case rates', verified: 'PhilHealth' },
    { icon: 'local_fire_department', title: 'BFP Fire Safety Certificate', detail: 'Renewed Jan 2026', verified: 'BFP' },
  ]
  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <SectionHead icon="policy" title="Verified sources & citations" tag="4 active" />
      <div className="mt-3 divide-y divide-hairline">
        {sources.map((source) => (
          <div key={source.title} className="flex items-center gap-3 py-3">
            <span className="flex h-9 w-9 items-center justify-center rounded-full bg-surface-container-low text-primary"><Icon name={source.icon} size={18} fill /></span>
            <div className="flex-1"><p className="text-[11px] font-bold text-on-surface">{source.title}</p><p className="text-[9px] text-muted">{source.detail}</p></div>
            <StatusChip label={source.verified} tone="verified" icon="check_circle" />
          </div>
        ))}
      </div>
    </section>
  )
}

export function AuditTab() {
  const events = [
    { date: 'Nov 28, 2024 • 14:22', title: 'Published to Citizen App', detail: 'Officer J. Santos, R.N. • snapshot v4.2', tone: 'verified' as const },
    { date: 'Nov 28, 2024 • 14:10', title: 'Verification approved', detail: 'DOH license cross-check passed', tone: 'verified' as const },
    { date: 'Nov 21, 2024 • 09:02', title: 'Telemetry heartbeat refreshed', detail: 'ER capacity 82% • ICU 2 free', tone: 'neutral' as const },
    { date: 'Oct 30, 2024 • 16:45', title: 'Address drift resolved', detail: 'DOH masterfile aligned', tone: 'caution' as const },
    { date: 'Oct 14, 2024 • 11:18', title: 'CHO field audit', detail: 'Geofence radius 150 m confirmed', tone: 'verified' as const },
    { date: 'Sep 30, 2024 • 08:30', title: 'Record imported', detail: 'DOH NHFR v2 ingestion', tone: 'neutral' as const },
  ]
  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <SectionHead icon="history" title="Immutable audit history" tag="PostgreSQL append-only" />
      <ol className="mt-3 space-y-0">
        {events.map((event, index) => (
          <li key={event.title} className="relative flex gap-3 pb-4 last:pb-0">
            {index < events.length - 1 && <span className="absolute left-[7px] top-4 h-full w-0.5 bg-hairline" />}
            <span className={`relative z-10 mt-1 h-4 w-4 shrink-0 rounded-full border-2 bg-white ${event.tone === 'verified' ? 'border-verified' : event.tone === 'caution' ? 'border-caution' : 'border-outline-variant'}`} />
            <div className="flex-1">
              <div className="flex flex-wrap items-center gap-2">
                <p className="text-[11px] font-bold text-on-surface">{event.title}</p>
                <span className="text-[9px] text-muted">{event.date}</span>
              </div>
              <p className="text-[9px] text-on-surface-variant">{event.detail}</p>
            </div>
          </li>
        ))}
      </ol>
    </section>
  )
}

function SectionHead({ icon, title, tag }: { icon: string; title: string; tag: string }) {
  return (
    <div className="flex items-center gap-2">
      <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name={icon} size={18} fill /></span>
      <p className="flex-1 text-[13px] font-bold text-on-surface">{title}</p>
      <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">{tag}</span>
    </div>
  )
}
