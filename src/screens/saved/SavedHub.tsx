import { AnimatePresence, motion } from 'framer-motion'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { facilities } from '../../data/facilities'
import { programmes } from '../../data/programmes'
import { iceContacts } from '../../data/emergency'
import { useSavedStore } from '../../store/saved'
import { AccessibilityCard, CitizenProfile, TextSizeControl } from './Sections'

type Contact = { name: string; relation: string; number: string; icon: string }

export function SavedHub({ size, setSize }: { size: 'A' | 'A+'; setSize: (size: 'A' | 'A+') => void }) {
  const savedFacilities = useSavedStore((s) => s.facilities)
  const savedProgrammes = useSavedStore((s) => s.programmes)
  const [alertsCleared, setAlertsCleared] = useState(false)
  const [contacts, setContacts] = useState<Contact[]>(iceContacts)
  const [addOpen, setAddOpen] = useState(false)
  const [name, setName] = useState('')
  const [number, setNumber] = useState('')
  const [error, setError] = useState('')

  const facilityNames = facilities.filter((f) => savedFacilities.includes(f.id)).map((f) => f.short).slice(0, 3).join(', ')
  const programmeNames = programmes.filter((p) => savedProgrammes.includes(p.id)).map((p) => p.short).slice(0, 2).join(' & ')
  const activeCards = Number(savedFacilities.length > 0) + Number(savedProgrammes.length > 0) + Number(!alertsCleared) + 1

  const addContact = () => {
    if (!name.trim() || number.replace(/\D/g, '').length < 10) {
      setError('Enter a name and a valid mobile number.')
      return
    }
    setContacts((list) => [...list, { name: name.trim(), relation: 'ICE', number, icon: 'contact_emergency' }])
    setName('')
    setNumber('')
    setError('')
    setAddOpen(false)
  }

  return (
    <div className="space-y-3.5">
      <div className="flex items-center gap-2">
        <h1 className="font-display text-[22px] font-extrabold tracking-[-.02em] text-on-surface">Saved & Offline</h1>
        <span className="ml-auto inline-flex items-center gap-1 rounded-full bg-surface-container-low px-2 py-1 text-[9px] font-bold text-secondary">
          <Icon name="person" size={12} fill />
          Guest Mode
        </span>
      </div>

      <CitizenProfile />

      <div className="flex items-center justify-between">
        <p className="text-[9px] font-extrabold uppercase tracking-[.1em] text-on-surface-variant">Saved Locally & Emergency Hub</p>
        <span className="text-[9px] font-bold text-secondary">{activeCards} Active Cards</span>
      </div>

      {savedFacilities.length === 0 && savedProgrammes.length === 0 ? (
        <div className="rounded-3xl border border-dashed border-outline-variant bg-white p-5 text-center">
          <span className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-surface-container-low text-outline"><Icon name="bookmark" size={24} /></span>
          <p className="mt-2 text-[14px] font-bold text-on-surface">Your local pack is empty</p>
          <p className="text-[10px] text-muted">Save a facility or programme to keep it offline.</p>
          <Link to="/"><Button size="sm" className="mt-2" icon="local_hospital">Browse care</Button></Link>
        </div>
      ) : (
        <div className="space-y-2">
          <Link to="/saved/records" className="flex items-center gap-2.5 rounded-2xl border border-hairline bg-white p-3.5 shadow-tier1 transition-transform active:scale-[.99]">
            <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-surface-container-low text-primary-container"><Icon name="bookmark_heart" size={23} fill /></span>
            <span className="min-w-0 flex-1">
              <span className="flex items-center gap-1.5">
                <span className="text-[14px] font-bold text-on-surface">Saved Care Facilities</span>
                <span className="rounded-full bg-surface-container px-1.5 py-0.5 text-[8px] font-bold">{savedFacilities.length}</span>
              </span>
              <span className="block truncate text-[9px] text-muted">{facilityNames || 'No facilities cached'}</span>
            </span>
            <Icon name="chevron_right" size={18} className="text-outline" />
          </Link>
          <Link to="/saved/records" className="flex items-center gap-2.5 rounded-2xl border border-hairline bg-white p-3.5 shadow-tier1 transition-transform active:scale-[.99]">
            <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-tertiary-fixed/30 text-tertiary"><Icon name="volunteer_activism" size={23} fill /></span>
            <span className="min-w-0 flex-1">
              <span className="flex items-center gap-1.5">
                <span className="text-[14px] font-bold text-on-surface">Saved Assistance Programmes</span>
                <span className="rounded-full bg-surface-container px-1.5 py-0.5 text-[8px] font-bold">{savedProgrammes.length}</span>
              </span>
              <span className="block truncate text-[9px] text-muted">{programmeNames || 'No programmes cached'}</span>
            </span>
            <Icon name="chevron_right" size={18} className="text-outline" />
          </Link>
        </div>
      )}

      <motion.div layout className="flex items-center gap-2.5 rounded-2xl border border-hairline bg-white p-3.5 shadow-tier1">
        <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-surface-container-low text-secondary"><Icon name="notification_important" size={22} fill /></span>
        <div className="min-w-0 flex-1">
          <p className="text-[14px] font-bold text-on-surface">Verified LGU Updates & Alerts</p>
          <p className="truncate text-[9px] text-secondary">{alertsCleared ? 'Alerts muted for this session' : 'No active public health warnings in Pasig City'}</p>
        </div>
        <button type="button" onClick={() => setAlertsCleared((value) => !value)} className="rounded-full bg-verified/10 px-2.5 py-1 text-[9px] font-bold text-secondary">
          {alertsCleared ? 'Restore' : 'Clear'}
        </button>
      </motion.div>

      <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
        <div className="flex items-center gap-2">
          <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-error-container/60 text-emergency"><Icon name="emergency_home" size={18} fill /></span>
          <h2 className="text-[15px] font-bold text-on-surface">Emergency (ICE)</h2>
          <span className="rounded-full bg-error-container/60 px-2 py-0.5 text-[8px] font-bold text-emergency">SOS Dialers</span>
          <button type="button" onClick={() => setAddOpen(true)} aria-label="Add emergency contact" className="ml-auto flex h-7 w-7 items-center justify-center rounded-full bg-surface-container text-on-surface-variant">
            <Icon name="add" size={17} />
          </button>
        </div>
        <div className="mt-2.5 grid grid-cols-2 gap-2">
          <AnimatePresence initial={false}>
            {contacts.map((contact, index) => (
              <motion.div key={`${contact.name}-${contact.number}`} layout initial={{ opacity: 0, scale: 0.96 }} animate={{ opacity: 1, scale: 1 }} className="flex items-center gap-2 rounded-2xl border border-secondary/15 bg-secondary-container/30 p-2">
                <span className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-full ${index === 0 ? 'bg-emergency' : 'bg-secondary'} text-white`}>
                  <Icon name={contact.icon} size={16} fill />
                </span>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-[10px] font-bold text-on-surface">{contact.name}</p>
                  <p className="truncate text-[8px] text-secondary">{contact.number}</p>
                </div>
                <a href={`tel:${contact.number.replace(/[^0-9+]/g, '')}`} aria-label={`Call ${contact.name}`} className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full ${index === 0 ? 'bg-emergency' : 'bg-secondary'} text-white`}>
                  <Icon name="call" size={14} fill />
                </a>
              </motion.div>
            ))}
          </AnimatePresence>
        </div>
      </section>

      <AccessibilityCard size={size} setSize={setSize} />

      <BottomSheet open={addOpen} onClose={() => setAddOpen(false)} title="Add an ICE contact" eyebrow="Device-only • never uploaded">
        <div className="space-y-3 pb-2">
          <label className="block">
            <span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Name</span>
            <input value={name} onChange={(e) => setName(e.target.value)} placeholder="e.g. Mom" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:border-primary-container focus:outline-none" />
          </label>
          <label className="block">
            <span className="text-[10px] font-bold uppercase tracking-[.08em] text-muted">Mobile number</span>
            <input value={number} onChange={(e) => setNumber(e.target.value)} inputMode="tel" placeholder="+63 9XX XXX XXXX" className="mt-1 h-11 w-full rounded-xl border border-hairline bg-white px-3 text-body-sm focus:border-primary-container focus:outline-none" />
          </label>
          {error && <p className="text-[10px] font-semibold text-emergency" role="alert">{error}</p>}
          <Button full icon="add" onClick={addContact}>Save contact</Button>
        </div>
      </BottomSheet>
    </div>
  )
}
