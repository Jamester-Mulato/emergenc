import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Icon } from '../../components/Icon'
import { StackShell } from '../../components/Shells'
import { StatusChip } from '../../components/StatusChip'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { ActionFlow } from './ActionFlow'
import { CprPacer } from './CprPacer'
import { CprError, CprSkeleton } from './states'

export default function CprScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()

  if (error) {
    return <StackShell title="CPR First Aid Protocol"><CprError onRetry={reload} /></StackShell>
  }

  return (
    <StackShell title="CPR First Aid Protocol">
      {loading ? (
        <CprSkeleton />
      ) : (
        <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="space-y-3 p-4">
          {(!online || demo === 'offline') && (
            <div className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
              <Icon name="offline_bolt" size={16} className="text-caution" />
              <p className="text-[10px] font-semibold text-on-surface">Offline protocol ready • v4.2 cached on device.</p>
            </div>
          )}

          <div className="flex gap-2">
            <a href="tel:911" className="flex flex-1 items-center gap-2 rounded-2xl bg-emergency px-3 py-2.5 text-white shadow-tier2">
              <Icon name="e911_emergency" size={20} fill />
              <span className="min-w-0 flex-1"><span className="block text-[10px] font-bold uppercase tracking-[.06em] text-white/75">Call 911 now</span><span className="block text-[12px] font-extrabold">Direct dispatch</span></span>
            </a>
            <a href="tel:0286430000" className="flex flex-1 items-center gap-2 rounded-2xl border border-hairline bg-white px-3 py-2.5 shadow-tier1">
              <Icon name="local_hospital" size={20} fill className="text-primary-container" />
              <span className="min-w-0 flex-1"><span className="block text-[9px] font-semibold text-muted">Pasig Rescue</span><span className="tnum block text-[11px] font-bold text-on-surface">8643-0000</span></span>
            </a>
          </div>

          <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
            <div className="flex items-center gap-2">
              <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-secondary"><span className="h-1.5 w-1.5 rounded-full bg-verified" />Offline protocol ready</span>
              <span className="ml-auto text-[8px] font-bold uppercase tracking-[.08em] text-primary-container">LGU-verified</span>
            </div>
            <h1 className="mt-2 text-balance font-display text-[25px] font-extrabold leading-tight tracking-[-.03em] text-on-surface">Cardiopulmonary Resuscitation</h1>
            <div className="mt-1.5 flex items-center gap-1.5">
              <StatusChip label="Medical board reviewed v4.2" tone="verified" icon="verified" />
              <span className="text-[8px] text-muted">Verified Oct 2024</span>
            </div>
            <p className="mt-2 text-[11px] leading-relaxed text-on-surface-variant">Call 911 first. Push hard and fast in the center of the chest at 100–120 compressions per minute. Use an AED as soon as it arrives.</p>
          </section>

          <CprPacer />

          {demo === 'empty' ? (
            <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-6 text-center">
              <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="checklist" size={26} /></span>
              <p className="mt-2 text-[14px] font-bold text-on-surface">Action flow not cached</p>
              <p className="text-[10px] text-muted">Reconnect to download the verified A–F protocol.</p>
            </div>
          ) : (
            <ActionFlow />
          )}

          <div className="flex items-center justify-center gap-1.5 rounded-2xl bg-surface-container-low px-3 py-2 text-[9px] font-semibold text-on-surface-variant">
            <Icon name="health_and_safety" size={15} fill className="text-secondary" />
            Guidance only. Call 911 in an emergency.
          </div>

          <Link to={`/facility/pcgh/directions`} className="flex items-center justify-center gap-1.5 rounded-2xl bg-white px-3 py-3 text-[10px] font-bold text-primary-container shadow-tier1">
            <Icon name="directions" size={16} fill />
            Route to nearest trauma bay
            <Icon name="arrow_forward" size={13} />
          </Link>
        </motion.div>
      )}
    </StackShell>
  )
}
