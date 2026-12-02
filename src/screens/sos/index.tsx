import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import { BottomSheet } from '../../components/BottomSheet'
import { Button, LinkButton } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StackShell } from '../../components/Shells'
import { StatusChip } from '../../components/StatusChip'
import { facilities } from '../../data/facilities'
import { emergencyGuidance } from '../../data/emergency'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { SosHoldButton } from './SosHoldButton'
import { GuidanceEmpty, SosError, SosOffline, SosSkeleton } from './states'

export default function SosScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const [success, setSuccess] = useState(false)
  const [guide, setGuide] = useState<(typeof emergencyGuidance)[number] | null>(null)
  const [toast, setToast] = useState('')

  const facility = facilities[0]

  const share = async () => {
    const text = `${facility.name}, ${facility.address}. ${facility.distance} away. Call ${facility.phone}.`
    try {
      if (navigator.share) await navigator.share({ title: 'Nearest ER', text })
      else {
        await navigator.clipboard.writeText(text)
        setToast('ER location copied')
        window.setTimeout(() => setToast(''), 1800)
      }
    } catch {
      setToast('Sharing cancelled')
      window.setTimeout(() => setToast(''), 1800)
    }
  }

  if (error) {
    return <StackShell title="SOS Dispatch"><SosError onRetry={reload} /></StackShell>
  }

  return (
    <StackShell title="SOS Dispatch">
      {loading ? (
        <SosSkeleton />
      ) : (
        <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="space-y-3 p-4">
          {(!online || demo === 'offline') && <SosOffline />}

          <div className="flex items-center gap-1.5 rounded-2xl bg-surface-container-low px-3 py-2">
            <Icon name="warning" size={15} className="text-caution" />
            <p className="text-[9px] font-semibold text-on-surface-variant">Direct dial only • not GPS tracked</p>
            <span className="ml-auto inline-flex items-center gap-1 text-[9px] font-bold text-secondary">
              <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-verified" />
              Live
            </span>
          </div>

          <section className="relative overflow-hidden rounded-3xl bg-gradient-to-b from-emergency-bright to-emergency-deep p-5 text-white shadow-tier3">
            <Icon name="emergency" size={150} className="pointer-events-none absolute -right-5 -top-7 text-white/10" />
            <p className="text-[9px] font-extrabold uppercase tracking-[.14em] text-white/75">Emergency voice line • 24/7 free</p>
            <div className="mt-1 flex items-end gap-3">
              <p className="tnum font-display text-[54px] font-extrabold leading-none tracking-[-.04em]">911</p>
              <span className="mb-1 rounded-full bg-white/20 px-2 py-0.5 text-[8px] font-bold">National</span>
            </div>
            <p className="mt-1 text-[10px] font-medium text-white/80">Tap for immediate rescue. Works without data.</p>
            <div className="mt-4 flex justify-center">
              <SosHoldButton onDispatch={() => setSuccess(true)} />
            </div>
            <div className="mt-4 grid grid-cols-2 gap-2">
              <a href="tel:911"><Button variant="lime" icon="call" full>Call 911</Button></a>
              <a href="tel:0286430000"><Button variant="secondary" icon="local_hospital" full>Pasig Rescue</Button></a>
            </div>
          </section>

          <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
            <div className="flex items-center gap-2">
              <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="contact_phone" size={18} fill /></span>
              <p className="text-[13px] font-bold text-on-surface">Direct emergency dialers</p>
              <span className="ml-auto text-[8px] font-semibold text-muted">GSM / no data</span>
            </div>
            <div className="mt-2 divide-y divide-hairline">
              <a href="tel:0286430000" className="flex items-center gap-2 py-2.5">
                <span className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-primary-container"><Icon name="e911_emergency" size={17} fill /></span>
                <span className="flex-1"><span className="block text-[11px] font-bold text-on-surface">Pasig Rescue</span><span className="tnum block text-[9px] text-muted">(02) 8643-0000</span></span>
                <Icon name="call" size={16} fill className="text-secondary" />
              </a>
              <a href="tel:+639175550192" className="flex items-center gap-2 py-2.5">
                <span className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-primary-container"><Icon name="family_restroom" size={17} fill /></span>
                <span className="flex-1"><span className="block text-[11px] font-bold text-on-surface">ICE Mom</span><span className="tnum block text-[9px] text-muted">+63 917 555 0192</span></span>
                <Icon name="call" size={16} fill className="text-secondary" />
              </a>
            </div>
          </section>

          <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
            <div className="flex items-center gap-2">
              <StatusChip label="Open • Ready" tone="verified" dot />
              <span className="ml-auto text-[9px] font-semibold text-muted">Nearest ER beacon</span>
            </div>
            <div className="mt-2 flex items-center gap-3">
              <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-surface-container-low text-primary-container"><Icon name="local_hospital" size={23} fill /></span>
              <div className="min-w-0 flex-1">
                <p className="text-[15px] font-bold text-on-surface">Pasig City General</p>
                <p className="tnum text-[10px] text-muted">{facility.distance} • {facility.drive} • Trauma Bay direct entrance</p>
              </div>
              <button type="button" onClick={share} aria-label="Share nearest ER" className="flex h-8 w-8 items-center justify-center rounded-full bg-surface-container text-primary-container"><Icon name="share" size={16} /></button>
            </div>
            <div className="mt-3 flex gap-2">
              <Link to={`/facility/${facility.id}/directions`} className="flex-1"><Button icon="directions" full>Route ER</Button></Link>
              <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="flex-1"><Button variant="secondary" icon="call" full>Call Triage</Button></a>
            </div>
          </section>

          <Link to="/sos/cpr" className="flex items-center gap-3 rounded-3xl border border-hairline bg-white p-4 shadow-tier1 transition-transform active:scale-[.99]">
            <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-error-container/60 text-emergency"><Icon name="cardiology" size={24} fill /></span>
            <span className="min-w-0 flex-1">
              <span className="flex items-center gap-1.5"><span className="text-[14px] font-bold text-on-surface">CPR Pacer</span><span className="rounded-full bg-surface-container px-1.5 py-0.5 text-[8px] font-bold text-on-surface-variant">Offline</span></span>
              <span className="block text-[9px] text-muted">100–120 BPM beat • guided lifesaving steps</span>
            </span>
            <span className="flex flex-col items-end"><span className="tnum text-[12px] font-extrabold text-emergency">110</span><span className="text-[7px] font-bold text-muted">BPM</span></span>
            <Icon name="chevron_right" size={18} className="text-outline" />
          </Link>

          {demo === 'empty' ? <GuidanceEmpty /> : (
            <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
              <div className="flex items-center gap-1.5">
                <Icon name="offline_bolt" size={16} fill className="text-secondary" />
                <p className="text-[9px] font-bold uppercase tracking-[.08em] text-on-surface-variant">Offline emergency guidance • Medical board reviewed v4.2</p>
              </div>
              <div className="mt-2.5 grid grid-cols-2 gap-1.5">
                {emergencyGuidance.map((item) => (
                  <button key={item.title} type="button" onClick={() => setGuide(item)} className="flex items-center gap-2 rounded-2xl bg-surface-container-low px-2.5 py-2 text-left transition-colors hover:bg-surface-container">
                    <Icon name={item.icon} size={19} fill className={item.tone === 'Critical' ? 'text-emergency' : 'text-primary-container'} />
                    <span className="min-w-0 flex-1"><span className="block text-[9px] font-extrabold uppercase tracking-[.05em] text-muted">{item.tone}</span><span className="block truncate text-[11px] font-bold text-on-surface">{item.title}</span></span>
                    <span className="text-[8px] font-bold text-secondary">{item.action}</span>
                  </button>
                ))}
              </div>
            </section>
          )}

          <div className="flex items-center justify-center gap-1.5 py-1 text-[9px] font-semibold text-muted">
            <Icon name="health_and_safety" size={14} fill />
            Pasig Health & Philippine Red Cross approved • v4.2
          </div>
          <p className="pb-1 text-center text-[8px] text-outline">Guidance only. Call 911 in an emergency.</p>
        </motion.div>
      )}

      <BottomSheet open={success} onClose={() => setSuccess(false)} title="Dispatch request queued" eyebrow="SOS • Pasig Civic Grid" tall>
        <div className="space-y-3 pb-2">
          <div className="flex items-center gap-3 rounded-2xl bg-error-container/50 p-4">
            <span className="flex h-12 w-12 items-center justify-center rounded-full bg-emergency text-white"><Icon name="emergency" size={24} fill /></span>
            <div>
              <p className="text-[14px] font-bold text-on-surface">Pasig Rescue notified</p>
              <p className="text-[10px] text-on-surface-variant">PCGH Trauma Bay • {facility.distance} • {facility.drive}</p>
            </div>
          </div>
          <div className="rounded-2xl border border-caution/20 bg-caution/10 p-3 text-[10px] leading-relaxed text-on-surface">
            <strong>Prototype dispatch.</strong> This demo does not contact responders. Call 911 now if this is a real emergency.
          </div>
          <div className="grid grid-cols-2 gap-2">
            <a href="tel:911"><Button variant="emergency" icon="call" full>Call 911</Button></a>
            <Button variant="secondary" onClick={() => setSuccess(false)}>Cancel dispatch</Button>
          </div>
          <Link to={`/facility/${facility.id}/directions`}><Button variant="ghost" full icon="directions">Route to trauma bay</Button></Link>
        </div>
      </BottomSheet>

      <BottomSheet open={Boolean(guide)} onClose={() => setGuide(null)} title={guide?.title} eyebrow={`${guide?.tone ?? ''} • first aid`}>
        {guide && (
          <div className="space-y-3 pb-2">
            <div className="flex items-center gap-3 rounded-2xl bg-surface-container-low p-4">
              <Icon name={guide.icon} size={30} fill className="text-emergency" />
              <div><p className="text-[12px] font-bold text-on-surface">{guide.action}</p><p className="text-[10px] text-on-surface-variant">Follow the verified protocol and call 911.</p></div>
            </div>
            <ol className="space-y-2 text-[11px] text-on-surface-variant">
              <li>1. Ensure the scene is safe for you and the patient.</li>
              <li>2. Call 911 and put the phone on speaker.</li>
              <li>3. Follow the dispatcher’s instructions until help arrives.</li>
            </ol>
            <a href="tel:911"><Button variant="emergency" icon="call" full>Call 911</Button></a>
            <Link to="/sos/cpr"><Button variant="secondary" full icon="cardiology">Open CPR protocol</Button></Link>
          </div>
        )}
      </BottomSheet>

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-[86px] left-1/2 z-[70] -translate-x-1/2 rounded-full bg-ink px-4 py-2 text-[10px] font-semibold text-white shadow-tier2" role="status" aria-live="polite">
            {toast}
          </motion.div>
        )}
      </AnimatePresence>
    </StackShell>
  )
}
