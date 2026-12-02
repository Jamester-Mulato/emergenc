import { motion } from 'framer-motion'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import { Button } from '../../components/Button'

export function CompareCards({ merged }: { merged: boolean }) {
  return (
    <div className="relative grid gap-3 xl:grid-cols-2">
      <motion.section layout className="rounded-2xl border border-verified/20 bg-white p-4 shadow-tier1">
        <div className="flex items-center gap-2">
          <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-verified/10 text-verified"><Icon name="check_circle" size={20} fill /></span>
          <div className="flex-1">
            <p className="text-[9px] font-bold uppercase tracking-[.08em] text-secondary">Target canonical record</p>
            <p className="text-[11px] font-bold text-on-surface">{merged ? 'Merged canonical record' : 'Live Published (v3.1)'}</p>
          </div>
          <StatusChip label={merged ? 'Merged' : '100% retained'} tone="verified" dot />
        </div>
        <div className="mt-3 flex items-start gap-2">
          <span className="flex h-12 w-12 items-center justify-center rounded-2xl bg-primary-container text-white"><Icon name="local_hospital" size={25} fill /></span>
          <div className="min-w-0 flex-1">
            <p className="text-[8px] font-bold uppercase tracking-[.06em] text-muted">ID: PCGH-004</p>
            <h3 className="text-[19px] font-extrabold text-on-surface">Rizal Medical Center</h3>
            <p className="text-[9px] text-on-surface-variant">DOH Level III Tertiary General</p>
          </div>
        </div>
        <div className="mt-3 grid gap-1.5 sm:grid-cols-2">
          {[
            { icon: 'pin_drop', label: 'Address', value: 'Pasig Blvd, Brgy. Pineda, Pasig City' },
            { icon: 'my_location', label: 'Geographic anchor', value: '14.5684° N, 121.0667° E' },
            { icon: 'sensor_door', label: 'ER access gate', value: 'Trauma Bay East Ramp' },
            { icon: 'call', label: 'Emergency phone', value: '+63 2 8671-9740 (24/7)' },
          ].map((row) => (
            <div key={row.label} className="rounded-xl bg-surface-container-low p-2.5">
              <p className="flex items-center gap-1 text-[8px] font-bold uppercase tracking-[.05em] text-muted"><Icon name={row.icon} size={11} />{row.label}</p>
              <p className="mt-0.5 text-[10px] font-semibold text-on-surface">{row.value}</p>
            </div>
          ))}
        </div>
        <div className="mt-2 grid grid-cols-2 gap-1.5">
          {['Level III Trauma Center', 'Sub-specialty Burn Unit', 'Neonatal ICU (NICU)', 'Acute Hemodialysis'].map((service) => (
            <span key={service} className="inline-flex items-center gap-1 rounded-lg bg-surface-container-low px-2 py-1 text-[8px] font-semibold text-on-surface"><Icon name="check" size={11} className="text-verified" />{service}</span>
          ))}
        </div>
        <div className="mt-2 rounded-xl bg-surface-container-low p-2.5">
          <p className="text-[8px] font-bold uppercase tracking-[.05em] text-muted">Public universal routing node</p>
          <p className="truncate text-[9px] font-semibold text-primary">emergenc.pasig.gov.ph/fac/rmc-004</p>
          <p className="mt-0.5 text-[8px] text-muted">14,290 verified citizen navigations this month • +14 more fully mapped capabilities</p>
        </div>
        <div className="mt-2 flex flex-wrap gap-1.5 text-[8px] text-muted">
          <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 font-bold text-verified"><Icon name="verified" size={10} fill />6 sources</span>
          <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1"><Icon name="person" size={10} />Officer Dra. M. Rivera</span>
        </div>
      </motion.section>

      {!merged && (
        <motion.section layout exit={{ opacity: 0, scale: 0.97 }} className="rounded-2xl border border-error/20 bg-white p-4 shadow-tier1">
          <div className="flex items-center gap-2">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-surface-container text-on-surface-variant"><Icon name="archive" size={20} /></span>
            <div className="flex-1">
              <p className="text-[9px] font-bold uppercase tracking-[.08em] text-error">Secondary candidate</p>
              <p className="text-[11px] font-bold text-on-surface">Flagged for withdrawal</p>
            </div>
            <StatusChip label="Withdrawn on merge" tone="emergency" />
          </div>
          <div className="mt-3 flex items-start gap-2">
            <span className="flex h-12 w-12 items-center justify-center rounded-2xl bg-surface-container text-on-surface-variant"><Icon name="local_hospital" size={25} /></span>
            <div className="min-w-0 flex-1">
              <p className="text-[8px] font-bold uppercase tracking-[.06em] text-muted">ID: DS-8821</p>
              <h3 className="text-[19px] font-extrabold text-on-surface">Rizal Med Center / DOH Outpatient</h3>
              <p className="text-[9px] text-on-surface-variant">Public Hospital / OP Clinic</p>
            </div>
          </div>
          <div className="mt-3 grid gap-1.5 sm:grid-cols-2">
            {[
              { icon: 'pin_drop', label: 'Address', value: 'Pasig Boulevard Cor Shaw, Pineda, Pasig' },
              { icon: 'my_location', label: 'Geographic anchor', value: '14.5682° N, 121.0670° E' },
              { icon: 'sensor_door', label: 'ER access gate', value: 'Unspecified (Main Gate Only)' },
              { icon: 'call', label: 'Emergency phone', value: '+63 917 555 0192 (Unvetted)' },
            ].map((row) => (
              <div key={row.label} className="rounded-xl bg-surface-container-low p-2.5">
                <p className="flex items-center gap-1 text-[8px] font-bold uppercase tracking-[.05em] text-muted"><Icon name={row.icon} size={11} />{row.label}</p>
                <p className="mt-0.5 text-[10px] font-semibold text-on-surface">{row.value}</p>
              </div>
            ))}
          </div>
          <div className="mt-2 grid grid-cols-2 gap-1.5">
            {['General OP Medicine', 'Emergency Room', 'Pediatrics Ward', 'Pharmacy'].map((service) => (
              <span key={service} className="inline-flex items-center gap-1 rounded-lg bg-surface-container-low px-2 py-1 text-[8px] font-semibold text-on-surface"><Icon name="remove" size={11} className="text-outline" />{service}</span>
            ))}
          </div>
          <div className="mt-2 flex items-start gap-1.5 rounded-xl bg-caution/10 p-2.5">
            <Icon name="travel_explore" size={14} className="mt-0.5 text-caution" />
            <div><p className="text-[9px] font-bold text-on-surface">Automated ingestion source</p><p className="text-[8px] text-on-surface-variant">Web DeepSearch Crawler #819 • imported 18 hours ago • zero citizen dispatches • 1 public DTI citation</p></div>
          </div>
          <p className="mt-2 text-[8px] text-muted">No operator claimed this record. Merge will preserve citations and field-level picks.</p>
        </motion.section>
      )}

      {merged && (
        <motion.section initial={{ opacity: 0, scale: 0.98 }} animate={{ opacity: 1, scale: 1 }} className="flex flex-col items-center justify-center rounded-2xl border border-verified/20 bg-verified/5 p-8 text-center">
          <span className="flex h-16 w-16 items-center justify-center rounded-full bg-verified text-white"><Icon name="check" size={32} weight={700} /></span>
          <h3 className="mt-3 font-display text-[20px] font-bold text-on-surface">Records merged</h3>
          <p className="mt-1 text-[10px] text-on-surface-variant">The canonical record retains its public URL, QR routing identifier, and live bed dispatch link. The second record is delisted.</p>
          <Button size="sm" variant="secondary" className="mt-3" icon="undo" onClick={() => window.location.reload()}>Review audit entry</Button>
        </motion.section>
      )}
    </div>
  )
}
