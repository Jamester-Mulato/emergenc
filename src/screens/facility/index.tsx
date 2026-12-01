import { AnimatePresence, motion, useMotionValueEvent, useScroll } from 'framer-motion'
import { useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { Skeleton } from '../../components/Skeleton'
import { StackShell } from '../../components/Shells'
import { facilities } from '../../data/facilities'
import { useMockLoad } from '../../lib/useMockLoad'
import { useSavedStore } from '../../store/saved'
import { AccessCard, ExtensionList, FacilityCapacity, FacilityHero, ServicesGrid } from './sections'

function DetailSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-[190px] w-full rounded-3xl" />
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-40 w-full rounded-3xl" />
      <Skeleton className="h-48 w-full rounded-3xl" />
    </div>
  )
}

export default function FacilityScreen() {
  const { id } = useParams()
  const facility = facilities.find((item) => item.id === id)
  const { loading, error, reload } = useMockLoad(600)
  const [scrolled, setScrolled] = useState(false)
  const [toast, setToast] = useState('')
  const saved = useSavedStore((s) => (facility ? s.facilities.includes(facility.id) : false))
  const toggle = useSavedStore((s) => s.toggleFacility)
  const { scrollY } = useScroll()

  useMotionValueEvent(scrollY, 'change', (value) => setScrolled(value > 90))

  const notify = (message: string) => {
    setToast(message)
    window.setTimeout(() => setToast(''), 1800)
  }

  const save = () => {
    if (!facility) return
    toggle(facility.id)
    if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate(12)
    notify(saved ? 'Removed from saved pack' : 'Saved to device-only pack')
  }

  const share = async () => {
    if (!facility) return
    const text = `${facility.name} — ${facility.address}. ${facility.distance} away. Call ${facility.phone}.`
    try {
      if (navigator.share) await navigator.share({ title: facility.name, text })
      else {
        await navigator.clipboard.writeText(text)
        notify('Facility record copied')
      }
    } catch {
      /* cancelled */
    }
  }

  if (!facility) {
    return (
      <StackShell title="Facility Details" subtitle="Pasig Health Network">
        <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center">
          <span className="flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="location_off" size={30} /></span>
          <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Facility not in the verified registry</h2>
          <p className="mt-1 text-body-sm text-on-surface-variant">This record may have been withdrawn or the link is incomplete.</p>
          <Link to="/" className="mt-4"><Button icon="arrow_back">Back to care feed</Button></Link>
        </div>
      </StackShell>
    )
  }

  if (error) {
    return (
      <StackShell title="Facility Details" subtitle="Pasig Health Network">
        <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
          <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="cloud_off" size={30} /></span>
          <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Facility record unavailable</h2>
          <p className="mt-1 text-body-sm text-on-surface-variant">Cached contact details may be stale. Reconnect before routing.</p>
          <Button className="mt-4" size="md" icon="refresh" onClick={reload}>Retry record</Button>
        </div>
      </StackShell>
    )
  }

  return (
    <StackShell title="Facility Details" subtitle="Pasig Health Network">
      {loading ? (
        <DetailSkeleton />
      ) : (
        <div className="pb-32">
          <FacilityHero facility={facility} />
          <div className="space-y-3 px-4 pt-1">
            <div className="flex items-center gap-2">
              <span className="inline-flex items-center gap-1 rounded-full bg-surface-container-low px-2 py-1 text-[9px] font-semibold text-on-surface-variant">
                <Icon name="near_me" size={12} fill className="text-secondary" />
                {facility.distance} away • Approx. {facility.drive} drive
              </span>
              <span className="flex-1" />
              <button type="button" onClick={share} aria-label="Share facility record" className="flex h-8 w-8 items-center justify-center rounded-full bg-white text-primary-container shadow-tier1"><Icon name="share" size={16} /></button>
              <button type="button" onClick={save} aria-label={saved ? 'Remove from saved' : 'Save facility'} className={`flex h-8 w-8 items-center justify-center rounded-full shadow-tier1 ${saved ? 'bg-tertiary-fixed text-ink' : 'bg-white text-primary-container'}`}>
                <Icon name={saved ? 'bookmark_heart' : 'bookmark'} size={16} fill={saved} />
              </button>
            </div>

            <div className="flex items-start gap-2 rounded-2xl bg-white p-3 shadow-tier1">
              <Icon name="location_on" size={18} fill className="mt-0.5 text-primary-container" />
              <div className="min-w-0 flex-1">
                <p className="text-[10px] font-bold text-on-surface">{facility.address}</p>
                <p className="text-[9px] text-muted">{facility.hours} • {facility.ownership}</p>
              </div>
            </div>

            <FacilityCapacity facility={facility} />
            <AccessCard facility={facility} />
            <ServicesGrid facility={facility} />
            <ExtensionList facility={facility} />
            <p className="text-center text-[8px] leading-relaxed text-outline">Records are immutable snapshots from the Pasig City Health Office. Capacity may change; call ahead for critical transfers.</p>
          </div>
        </div>
      )}

      <AnimatePresence>
        {scrolled && (
          <motion.div
            initial={{ y: 90, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            exit={{ y: 90, opacity: 0 }}
            transition={{ type: 'spring', stiffness: 380, damping: 34 }}
            className="fixed bottom-0 left-1/2 z-50 w-full max-w-[430px] -translate-x-1/2 border-t border-hairline bg-white/95 px-3 pb-[max(env(safe-area-inset-bottom),.75rem)] pt-2.5 shadow-[0_-8px_24px_-12px_rgba(10,107,61,.22)] backdrop-blur-xl lg:max-w-[390px]"
          >
            <div className="flex items-center gap-2">
              <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="flex-1"><Button variant="secondary" icon="call" full>Call</Button></a>
              <Link to={`/facility/${facility.id}/directions`} className="flex-1"><Button icon="directions" full>Directions</Button></Link>
              <button type="button" onClick={save} aria-label={saved ? 'Remove from saved' : 'Save facility'} className={`flex h-[52px] w-[52px] items-center justify-center rounded-2xl ${saved ? 'bg-tertiary-fixed text-ink' : 'bg-surface-container text-primary-container'}`}>
                <Icon name={saved ? 'bookmark_heart' : 'bookmark'} size={21} fill={saved} />
              </button>
            </div>
          </motion.div>
        )}
      </AnimatePresence>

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
