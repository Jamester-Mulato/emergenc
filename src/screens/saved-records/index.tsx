import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import type { ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { StackShell } from '../../components/Shells'
import { Skeleton } from '../../components/Skeleton'
import { facilities } from '../../data/facilities'
import { iceContacts } from '../../data/emergency'
import { programmes } from '../../data/programmes'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { useSavedStore } from '../../store/saved'
import type { Facility } from '../../data/facilities'
import type { Programme } from '../../data/programmes'

function RecordsSkeleton() {
  return (
    <div className="space-y-3 p-4" aria-busy="true">
      <Skeleton className="h-14 w-full rounded-2xl" />
      <Skeleton className="h-20 w-full rounded-2xl" />
      <Skeleton className="h-36 w-full rounded-2xl" />
      <Skeleton className="h-36 w-full rounded-2xl" />
      <Skeleton className="h-48 w-full rounded-2xl" />
    </div>
  )
}

function SwipeCard({ children, onRemove }: { children: ReactNode; onRemove: () => void }) {
  return (
    <div className="relative overflow-hidden rounded-2xl">
      <div className="absolute inset-y-0 right-0 flex w-24 items-center justify-center bg-emergency text-white">
        <Icon name="delete" size={20} fill />
      </div>
      <motion.div
        drag="x"
        dragConstraints={{ left: -96, right: 0 }}
        dragElastic={{ left: 0.35, right: 0 }}
        onDragEnd={(_, info) => { if (info.offset.x < -56 || info.velocity.x < -400) onRemove() }}
        className="relative bg-white"
      >
        {children}
      </motion.div>
    </div>
  )
}

export default function SavedRecordsScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const facilitiesSaved = useSavedStore((s) => s.facilities)
  const programmesSaved = useSavedStore((s) => s.programmes)
  const toggleFacility = useSavedStore((s) => s.toggleFacility)
  const toggleProgramme = useSavedStore((s) => s.toggleProgramme)
  const clearAll = useSavedStore((s) => s.clearAll)
  const [confirm, setConfirm] = useState(false)
  const [toast, setToast] = useState('')
  const [undo, setUndo] = useState<null | { kind: 'facility'; item: Facility } | { kind: 'programme'; item: Programme }>(null)

  const facilityItems = facilities.filter((f) => facilitiesSaved.includes(f.id))
  const programmeItems = programmes.filter((p) => programmesSaved.includes(p.id))
  const empty = facilityItems.length === 0 && programmeItems.length === 0

  const notify = (message: string) => { setToast(message); window.setTimeout(() => setToast(''), 2600) }

  const removeFacility = (facility: Facility) => {
    toggleFacility(facility.id)
    setUndo({ kind: 'facility', item: facility })
    notify(`${facility.short} removed from the pack`)
  }
  const removeProgramme = (programme: Programme) => {
    toggleProgramme(programme.id)
    setUndo({ kind: 'programme', item: programme })
    notify(`${programme.short} removed from the pack`)
  }

  const restore = () => {
    if (!undo) return
    if (undo.kind === 'facility') toggleFacility(undo.item.id)
    else toggleProgramme(undo.item.id)
    setUndo(null)
    setToast('Record restored')
    window.setTimeout(() => setToast(''), 1600)
  }

  if (error) {
    return (
      <StackShell title="Saved Items Hub" subtitle="Pasig Civic Health Network">
        <div className="flex min-h-[60dvh] flex-col items-center justify-center p-6 text-center" role="alert">
          <span className="flex h-16 w-16 items-center justify-center rounded-full bg-error-container/60 text-emergency"><Icon name="sd_card_alert" size={30} /></span>
          <h2 className="mt-3 font-display text-[20px] font-bold text-on-surface">Saved cache unreadable</h2>
          <p className="mt-1 text-body-sm text-on-surface-variant">Nothing was uploaded. Retry the device store before relying on these records.</p>
          <Button className="mt-4" icon="refresh" onClick={reload}>Retry storage</Button>
        </div>
      </StackShell>
    )
  }

  return (
    <StackShell title="Saved Items Hub" subtitle="Pasig Civic Health Network">
      {loading ? (
        <RecordsSkeleton />
      ) : (
        <div className="space-y-3 p-4 pb-24">
          {(!online || demo === 'offline') && (
            <div className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
              <Icon name="offline_pin" size={16} className="text-caution" />
              <p className="flex-1 text-[10px] font-semibold text-on-surface">Reading from the encrypted device cache.</p>
            </div>
          )}

          <div className="flex items-center gap-2 rounded-2xl border border-hairline bg-white p-3 shadow-tier1">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="sd_card" size={19} fill /></span>
            <div className="min-w-0 flex-1">
              <p className="flex items-center gap-1.5 text-[11px] font-bold text-on-surface">4.8 KB <span className="rounded-full bg-surface-container px-1.5 py-0.5 text-[7px] font-bold text-on-surface-variant">Encrypted</span></p>
              <p className="text-[9px] text-muted">Offline civic cache • Mesh: 18m ago</p>
            </div>
            <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[8px] font-bold text-verified"><Icon name="sync" size={11} />Local</span>
          </div>

          <div className="grid grid-cols-3 gap-1.5">
            {[
              { label: 'Facilities', value: facilityItems.length, icon: 'local_hospital' },
              { label: 'Programmes', value: programmeItems.length, icon: 'volunteer_activism' },
              { label: 'ICE Contacts', value: iceContacts.length, icon: 'contact_emergency' },
            ].map((stat) => (
              <div key={stat.label} className="rounded-xl border border-hairline bg-white py-2 text-center shadow-tier1">
                <Icon name={stat.icon} size={16} fill className="text-primary-container" />
                <p className="tnum mt-0.5 text-[15px] font-extrabold text-on-surface">{stat.value}</p>
                <p className="text-[7px] font-bold uppercase tracking-[.06em] text-muted">{stat.label}</p>
              </div>
            ))}
          </div>

          {empty ? (
            <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-7 text-center shadow-tier1">
              <span className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="bookmark_remove" size={30} /></span>
              <h2 className="mt-3 font-display text-[19px] font-bold text-on-surface">No saved records</h2>
              <p className="mt-1 text-body-sm text-on-surface-variant">Swipe a card to remove it. Restore from Care or Assistance anytime.</p>
              <Link to="/"><Button className="mt-4" size="md" icon="local_hospital">Browse verified care</Button></Link>
            </div>
          ) : (
            <>
              {facilityItems.length > 0 && (
                <section className="space-y-2">
                  <div className="flex items-center gap-1.5">
                    <Icon name="bolt" size={15} fill className="text-emergency" />
                    <h2 className="flex-1 text-[13px] font-bold text-on-surface">Priority Triage & Care</h2>
                    <span className="text-[8px] font-bold text-muted">{facilityItems.length} pinned</span>
                  </div>
                  <AnimatePresence mode="popLayout">
                    {facilityItems.map((facility) => (
                      <motion.div key={facility.id} layout initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, scale: 0.97 }}>
                        <SwipeCard onRemove={() => removeFacility(facility)}>
                          <div className="rounded-2xl border border-hairline bg-white p-3.5 shadow-tier1">
                            <div className="flex items-start gap-2">
                              <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="local_hospital" size={19} fill /></span>
                              <div className="min-w-0 flex-1">
                                <div className="flex items-center gap-1.5">
                                  <Link to={`/facility/${facility.id}`} className="min-w-0 flex-1 truncate text-[13px] font-bold text-on-surface">{facility.name}</Link>
                                  <span className="rounded-full bg-verified/10 px-1.5 py-0.5 text-[7px] font-bold text-verified">{facility.status}</span>
                                </div>
                                <p className="text-[9px] text-muted">{facility.type} • {facility.distance}</p>
                              </div>
                              <button type="button" onClick={() => removeFacility(facility)} aria-label={`Remove ${facility.name}`} className="text-outline"><Icon name="bookmark_remove" size={16} /></button>
                            </div>
                            <div className="mt-2 flex gap-1.5">
                              <a href={`tel:${facility.phone.replace(/[^0-9+]/g, '')}`} className="flex h-8 flex-1 items-center justify-center gap-1 rounded-lg bg-surface-container-low text-[9px] font-bold text-primary-container"><Icon name="call" size={13} fill />Call</a>
                              <Link to={`/facility/${facility.id}/directions`} className="flex h-8 flex-1 items-center justify-center gap-1 rounded-lg bg-surface-container-low text-[9px] font-bold text-primary-container"><Icon name="navigation" size={13} fill />Route</Link>
                            </div>
                          </div>
                        </SwipeCard>
                      </motion.div>
                    ))}
                  </AnimatePresence>
                </section>
              )}

              {programmeItems.length > 0 && (
                <section className="space-y-2">
                  <div className="flex items-center gap-1.5">
                    <Icon name="payments" size={15} fill className="text-primary-container" />
                    <h2 className="flex-1 text-[13px] font-bold text-on-surface">LGU Subsidies & Benefits</h2>
                    <span className="text-[8px] font-bold text-muted">{programmeItems.length} pinned</span>
                  </div>
                  <AnimatePresence mode="popLayout">
                    {programmeItems.map((programme) => (
                      <motion.div key={programme.id} layout initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, scale: 0.97 }}>
                        <SwipeCard onRemove={() => removeProgramme(programme)}>
                          <div className="rounded-2xl border border-hairline bg-white p-3.5 shadow-tier1">
                            <div className="flex items-start gap-2">
                              <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-tertiary-fixed/30 text-tertiary"><Icon name={programme.icon} size={19} fill /></span>
                              <div className="min-w-0 flex-1">
                                <p className="text-[8px] font-bold uppercase tracking-[.06em] text-secondary">{programme.agency}</p>
                                <Link to={`/assistance/${programme.id}`} className="mt-0.5 block truncate text-[13px] font-bold text-on-surface">{programme.title}</Link>
                                <p className="text-[9px] text-muted">{programme.cycle} • {programme.ceiling}</p>
                              </div>
                              <button type="button" onClick={() => removeProgramme(programme)} aria-label={`Remove ${programme.title}`} className="text-outline"><Icon name="bookmark_remove" size={16} /></button>
                            </div>
                            <p className="mt-2 line-clamp-2 text-[9px] leading-relaxed text-on-surface-variant">{programme.summary}</p>
                            <div className="mt-2 flex items-center gap-1.5">
                              <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-primary-container"><Icon name="verified" size={11} fill />{programme.verified}</span>
                              <Link to={`/assistance/${programme.id}`} className="ml-auto text-[9px] font-bold text-primary-container">View guide →</Link>
                            </div>
                          </div>
                        </SwipeCard>
                      </motion.div>
                    ))}
                  </AnimatePresence>
                </section>
              )}
            </>
          )}

          <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
            <div className="flex items-center gap-1.5">
              <Icon name="contact_emergency" size={16} fill className="text-emergency" />
              <h2 className="flex-1 text-[13px] font-bold text-on-surface">In case of emergency</h2>
              <span className="text-[8px] font-bold text-muted">Immediate dial</span>
            </div>
            <div className="mt-2 space-y-1.5">
              {iceContacts.map((contact) => (
                <div key={contact.name} className="flex items-center gap-2 rounded-xl bg-surface-container-low p-2">
                  <span className="flex h-8 w-8 items-center justify-center rounded-full bg-emergency text-white"><Icon name={contact.icon} size={15} fill /></span>
                  <div className="min-w-0 flex-1"><p className="text-[10px] font-bold text-on-surface">{contact.name}</p><p className="tnum text-[8px] text-muted">{contact.number}</p></div>
                  <a href={`tel:${contact.number.replace(/[^0-9+]/g, '')}`} aria-label={`Call ${contact.name}`} className="flex h-8 w-8 items-center justify-center rounded-full bg-white text-emergency shadow-tier1"><Icon name="call" size={14} fill /></a>
                </div>
              ))}
            </div>
          </section>

          <div className="flex flex-wrap items-center justify-center gap-2 rounded-2xl bg-surface-container-low px-3 py-2 text-[8px] font-semibold text-muted">
            <span className="inline-flex items-center gap-1"><Icon name="devices" size={12} />Device-local</span>
            <span className="h-1 w-1 rounded-full bg-outline-variant" />
            <span className="inline-flex items-center gap-1"><Icon name="enhanced_encryption" size={12} />Encrypted</span>
            <span className="h-1 w-1 rounded-full bg-outline-variant" />
            <span className="inline-flex items-center gap-1"><Icon name="cloud_off" size={12} />Zero cloud</span>
          </div>

          <button type="button" onClick={() => setConfirm(true)} className="flex w-full items-center justify-center gap-1.5 rounded-2xl bg-error-container/50 px-3 py-3 text-[10px] font-bold text-on-error-container">
            <Icon name="delete_sweep" size={16} fill />
            Clear all device-local records
          </button>
        </div>
      )}

      <BottomSheet open={confirm} onClose={() => setConfirm(false)} title="Clear the device-local pack?" eyebrow="This cannot be undone">
        <div className="space-y-3 pb-2">
          <p className="text-body-sm text-on-surface-variant">This removes saved facilities and programmes from this browser. Nothing is uploaded anywhere.</p>
          <div className="flex gap-2">
            <Button variant="secondary" className="flex-1" onClick={() => setConfirm(false)}>Keep records</Button>
            <Button variant="emergency" className="flex-1" icon="delete_sweep" onClick={() => { clearAll(); setConfirm(false); notify('Device-local pack cleared') }}>Clear all</Button>
          </div>
        </div>
      </BottomSheet>

      <AnimatePresence>
        {toast && (
          <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: 12 }} className="fixed bottom-4 left-1/2 z-[70] flex w-[calc(100%-32px)] max-w-[380px] -translate-x-1/2 items-center gap-2 rounded-2xl bg-ink px-3 py-2.5 text-white shadow-tier2" role="status" aria-live="polite">
            <Icon name="check_circle" size={16} fill className="text-tertiary-fixed" />
            <p className="flex-1 text-[10px] font-semibold">{toast}</p>
            {undo && <button type="button" onClick={restore} className="text-[10px] font-bold text-tertiary-fixed">Undo</button>}
          </motion.div>
        )}
      </AnimatePresence>
    </StackShell>
  )
}
