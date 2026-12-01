import { AnimatePresence, motion } from 'framer-motion'
import { useEffect, useState } from 'react'
import { Icon } from '../../components/Icon'
import { StackShell } from '../../components/Shells'
import { StepTimeline } from '../../components/StepTimeline'
import { StatusChip } from '../../components/StatusChip'
import { routeSteps } from '../../data/emergency'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { DirectionsMap } from './DirectionsMap'
import { DirectionsEmpty, DirectionsError, DirectionsSkeleton } from './states'

export default function DirectionsScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const [done, setDone] = useState(0)
  const [guidance, setGuidance] = useState(false)
  const [toast, setToast] = useState('')

  useEffect(() => {
    if (!guidance) return
    const timer = window.setInterval(() => {
      setDone((value) => {
        if (value >= routeSteps.length) {
          setGuidance(false)
          return value
        }
        return value + 1
      })
    }, 2600)
    return () => window.clearInterval(timer)
  }, [guidance])

  const notify = (message: string) => {
    setToast(message)
    window.setTimeout(() => setToast(''), 1800)
  }

  const share = async () => {
    const text = 'Pasig City General Hospital — Trauma & ER West Gate (Gate 2), Eusebio Ave, Maybunga, Pasig.'
    try {
      if (navigator.share) await navigator.share({ title: 'ER route', text })
      else {
        await navigator.clipboard.writeText(text)
        notify('Route copied')
      }
    } catch { /* dismissed */ }
  }

  if (error) {
    return <StackShell title="Facility Details" subtitle="Pasig Health Network"><DirectionsError onRetry={reload} /></StackShell>
  }

  return (
    <StackShell title="Facility Details" subtitle="Pasig Health Network">
      {loading ? (
        <DirectionsSkeleton />
      ) : (
        <div className="space-y-3 p-4 pb-32">
          {(!online || demo === 'offline') && (
            <div className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2">
              <Icon name="offline_bolt" size={16} className="text-caution" />
              <p className="text-[10px] font-semibold text-on-surface">Offline vector route • cached 4.8 MB mesh.</p>
            </div>
          )}
          <div className="flex flex-wrap items-center gap-1.5">
            <StatusChip label="Verified LGU route" tone="verified" icon="verified" dot />
            <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-semibold text-on-surface-variant"><Icon name="traffic" size={12} fill className="text-secondary" />Live traffic cache</span>
            <span className="flex-1" />
            <button type="button" onClick={share} aria-label="Share route" className="flex h-8 w-8 items-center justify-center rounded-full bg-white text-primary-container shadow-tier1"><Icon name="share" size={15} /></button>
          </div>

          <section className="rounded-3xl border border-hairline bg-white p-3 shadow-tier1">
            <div className="flex items-center gap-2">
              <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container-low text-primary-container"><Icon name="phone_in_talk" size={16} fill /></span>
              <p className="text-[11px] font-bold text-on-surface">One-tap quick dial</p>
              <span className="ml-auto text-[8px] font-semibold text-muted">GSM / no data</span>
            </div>
            <div className="mt-1.5 grid grid-cols-3 gap-1.5">
              {[
                { icon: 'e911_emergency', label: 'Pasig Rescue', number: '8643-0000', href: 'tel:0286430000' },
                { icon: 'local_hospital', label: 'ER Triage', number: 'Loc. 101', href: 'tel:0286430000' },
                { icon: 'contact_emergency', label: 'ICE Mom', number: '0917 555', href: 'tel:+639175550192' },
              ].map((dial) => (
                <a key={dial.label} href={dial.href} className="rounded-xl bg-surface-container-low p-2 text-center transition-colors hover:bg-surface-container">
                  <Icon name={dial.icon} size={17} fill className="text-primary-container" />
                  <p className="mt-1 text-[8px] font-bold text-on-surface">{dial.label}</p>
                  <p className="tnum text-[7px] text-muted">{dial.number}</p>
                </a>
              ))}
            </div>
          </section>

          <DirectionsMap />

          <div className="flex items-center gap-2 rounded-2xl bg-error-container/50 px-3 py-2">
            <Icon name="priority_high" size={16} fill className="text-emergency" />
            <div className="min-w-0 flex-1">
              <p className="text-[10px] font-bold text-on-surface">Enter Eusebio Ave West Gate (Gate 2) only</p>
              <p className="text-[8px] text-on-surface-variant">Main lobby is closed to emergency arrivals 24/7.</p>
            </div>
            <button
              type="button"
              onClick={() => { navigator.clipboard?.writeText('14.5782, 121.0874'); notify('Gate coordinates copied') }}
              className="flex h-7 w-7 items-center justify-center rounded-lg bg-white text-emergency"
              aria-label="Copy gate coordinates"
            >
              <Icon name="content_copy" size={14} />
            </button>
          </div>

          {demo === 'empty' ? (
            <DirectionsEmpty />
          ) : (
            <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
              <div className="flex items-center gap-2">
                <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="alt_route" size={18} fill /></span>
                <div className="flex-1">
                  <p className="text-[13px] font-bold text-on-surface">Approach steps</p>
                  <p className="text-[9px] text-muted">{done} of {routeSteps.length} steps complete</p>
                </div>
                <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">{guidance ? 'Guidance active' : '4 visual steps'}</span>
              </div>
              <div className="mt-3">
                <StepTimeline steps={routeSteps} done={done} onToggle={(index) => setDone(index + 1)} />
              </div>
            </section>
          )}

          <section className="rounded-3xl border border-hairline bg-white p-3 shadow-tier1">
            <div className="flex items-center gap-2">
              <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-surface-container-low text-primary-container"><Icon name="phone_in_talk" size={16} fill /></span>
              <p className="text-[11px] font-bold text-on-surface">One-tap quick dial</p>
              <span className="ml-auto text-[8px] font-semibold text-muted">GSM / no data</span>
            </div>
            <div className="mt-1.5 grid grid-cols-3 gap-1.5">
              {[
                { icon: 'e911_emergency', label: 'Pasig Rescue', number: '8643-0000', href: 'tel:0286430000' },
                { icon: 'local_hospital', label: 'ER Triage', number: 'Loc. 101', href: 'tel:0286430000' },
                { icon: 'contact_emergency', label: 'ICE Mom', number: '0917 555', href: 'tel:+639175550192' },
              ].map((dial) => (
                <a key={dial.label} href={dial.href} className="rounded-xl bg-surface-container-low p-2 text-center">
                  <Icon name={dial.icon} size={17} fill className="text-primary-container" />
                  <p className="mt-1 text-[8px] font-bold text-on-surface">{dial.label}</p>
                  <p className="tnum text-[7px] text-muted">{dial.number}</p>
                </a>
              ))}
            </div>
          </section>

          <a href="tel:911" className="flex items-center gap-2 rounded-2xl bg-error-container/60 px-3 py-2.5">
            <Icon name="e911_emergency" size={18} fill className="text-emergency" />
            <div className="min-w-0 flex-1">
              <p className="text-[10px] font-bold text-on-surface">Condition worsening on the road?</p>
              <p className="text-[8px] text-on-surface-variant">Request a Pasig ambulance (911) now.</p>
            </div>
            <Icon name="arrow_forward" size={15} className="text-emergency" />
          </a>
        </div>
      )}

      {!loading && (
        <div className="fixed bottom-0 left-1/2 z-50 w-full max-w-[430px] -translate-x-1/2 border-t border-hairline bg-white/95 px-3 pb-[max(env(safe-area-inset-bottom),.75rem)] pt-2.5 shadow-[0_-8px_24px_-12px_rgba(10,107,61,.22)] backdrop-blur-xl lg:max-w-[390px]">
          <div className="flex items-center gap-2">
            <a href="https://maps.google.com/?q=Pasig+City+General+Hospital" target="_blank" rel="noreferrer" className="flex-1">
              <button type="button" className="flex h-[52px] w-full items-center justify-center gap-2 rounded-2xl border border-hairline bg-white text-label-lg font-bold text-on-surface">
                <Icon name="open_in_new" size={18} fill className="text-primary-container" />
                Maps / Waze
              </button>
            </a>
            <button
              type="button"
              onClick={() => { setGuidance((value) => !value); setDone(0) }}
              className={`flex flex-[1.2] items-center justify-center gap-2 rounded-2xl py-3.5 text-label-lg font-bold text-white ${guidance ? 'bg-ink' : 'bg-primary-container'}`}
            >
              <Icon name={guidance ? 'stop_circle' : 'navigation'} size={18} fill />
              {guidance ? 'Stop Guidance' : 'Start Guidance'}
            </button>
          </div>
        </div>
      )}

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-[88px] left-1/2 z-[70] -translate-x-1/2 rounded-full bg-ink px-4 py-2 text-[10px] font-semibold text-white shadow-tier2" role="status" aria-live="polite">
            {toast}
          </motion.div>
        )}
      </AnimatePresence>
    </StackShell>
  )
}
