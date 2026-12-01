import { motion } from 'framer-motion'
import { useEffect, useState } from 'react'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'
import { useSavedStore } from '../../store/saved'

const stats = [
  { icon: 'local_hospital', value: '14', label: 'Clinics' },
  { icon: 'medical_services', value: '8', label: 'Programs' },
  { icon: 'map', value: 'Mesh', label: 'Map Grid' },
  { icon: 'cardiology', value: 'Audio', label: 'First Aid' },
]

export function OfflinePack({ onToast }: { onToast: (message: string) => void }) {
  const progress = useSavedStore((s) => s.packProgress)
  const lastSync = useSavedStore((s) => s.lastSync)
  const setProgress = useSavedStore((s) => s.setPackProgress)
  const syncPack = useSavedStore((s) => s.syncPack)
  const [syncing, setSyncing] = useState(false)

  useEffect(() => {
    if (!syncing) return
    let value = 0
    const timer = window.setInterval(() => {
      value = Math.min(1, value + 0.18)
      setProgress(value)
      if (value >= 1) {
        window.clearInterval(timer)
        setSyncing(false)
        syncPack()
        onToast('Directory synchronised with Pasig LGU.')
      }
    }, 120)
    return () => window.clearInterval(timer)
  }, [syncing, setProgress, syncPack, onToast])

  const ready = progress >= 1

  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-tertiary-fixed/30 text-tertiary">
          <Icon name="offline_pin" size={20} fill />
        </span>
        <h2 className="font-display text-[17px] font-bold text-on-surface">Offline Pack</h2>
        <span className="ml-auto rounded-full bg-secondary px-2.5 py-1 text-[8px] font-extrabold tracking-[.06em] text-white">{ready ? '100% READY' : `${Math.round(progress * 100)}% SYNCING`}</span>
      </div>

      <div className="mt-3 rounded-2xl bg-surface-container-low/60 p-3">
        <div className="flex items-center justify-between text-[10px] font-bold text-on-surface">
          <span className="tnum">4.8 MB Cached</span>
          <span className="text-[9px] font-semibold text-secondary">Mesh #04</span>
        </div>
        <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-surface-high">
          <motion.div
            initial={false}
            animate={{ scaleX: progress }}
            transition={{ type: 'spring', stiffness: 200, damping: 30 }}
            className="h-full origin-left rounded-full bg-secondary"
          />
        </div>
        <div className="mt-1.5 flex items-center justify-between">
          <p className="text-[9px] text-muted">{syncing ? 'Syncing directory…' : lastSync}</p>
          <button
            type="button"
            disabled={syncing}
            onClick={() => setSyncing(true)}
            className="inline-flex h-8 items-center gap-1 rounded-xl bg-primary-container px-3 text-[9px] font-bold text-white transition-opacity disabled:opacity-60"
          >
            <Icon name="sync" size={14} fill className={syncing ? 'animate-spin' : ''} />
            {syncing ? 'Syncing' : 'Sync'}
          </button>
        </div>
      </div>

      <div className="mt-2.5 grid grid-cols-4 gap-1.5">
        {stats.map((item) => (
          <div key={item.label} className="rounded-xl bg-surface-container-low py-2 text-center">
            <Icon name={item.icon} size={18} fill className="text-secondary" />
            <p className="tnum mt-0.5 text-[10px] font-extrabold text-on-surface">{item.value}</p>
            <p className="text-[7px] font-bold uppercase tracking-[.05em] text-muted">{item.label}</p>
          </div>
        ))}
      </div>
    </section>
  )
}

export function PrivacyBanner() {
  return (
    <div className="flex items-center gap-1.5 rounded-2xl bg-white px-3 py-2 shadow-tier1">
      <span className="h-2 w-2 animate-pulse rounded-full bg-secondary" />
      <p className="text-[10px] font-bold text-on-surface">Pasig Civic Grid #7</p>
      <span className="flex-1" />
      {[
        { icon: 'smartphone', label: 'Device-Only' },
        { icon: 'lock', label: 'Encrypted' },
        { icon: 'cloud_off', label: 'Zero Cloud' },
      ].map((item) => (
        <span key={item.label} className="inline-flex items-center gap-0.5 rounded-full bg-surface-container-low px-1.5 py-1 text-[8px] font-bold text-on-surface-variant">
          <Icon name={item.icon} size={11} fill className="text-primary-container" />
          {item.label}
        </span>
      ))}
    </div>
  )
}

export function CitizenProfile() {
  return (
    <div className="flex items-center gap-2.5 rounded-[20px] border border-hairline bg-white p-3.5 shadow-tier1">
      <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-surface-container-low text-primary-container">
        <Icon name="shield_person" size={24} fill />
      </span>
      <div className="min-w-0 flex-1">
        <p className="text-[15px] font-bold text-on-surface">Citizen Profile</p>
        <p className="text-[9px] text-on-surface-variant">Local Device Vault • 0 B Cloud</p>
      </div>
      <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[9px] font-bold text-primary-container">
        <Icon name="verified" size={12} fill />
        Ready
      </span>
    </div>
  )
}

export function DeviceFooter() {
  return (
    <div className="flex items-center justify-center gap-1.5 py-2 text-[9px] font-semibold text-muted">
      <Icon name="account_balance" size={14} fill />
      Pasig City Health Dept
      <span className="rounded-full bg-surface-container px-1.5 py-0.5">v2.4.0</span>
    </div>
  )
}

export function SyncToast({ message, onClose }: { message: string; onClose: () => void }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: 16 }}
      className="fixed bottom-[86px] left-1/2 z-[60] flex w-[calc(100%-32px)] max-w-[360px] -translate-x-1/2 items-center gap-2 rounded-2xl bg-surface-highest px-3 py-2.5 shadow-tier2"
      role="status"
      aria-live="polite"
    >
      <Icon name="check_circle" size={18} fill className="text-secondary" />
      <p className="min-w-0 flex-1 text-[10px] font-semibold text-on-surface">{message}</p>
      <button type="button" onClick={onClose} aria-label="Dismiss notification" className="text-on-surface-variant"><Icon name="close" size={16} /></button>
    </motion.div>
  )
}

export function useTextSize() {
  const [size, setSize] = useState<'A' | 'A+'>('A+')
  return { size, setSize }
}

export function TextSizeControl({ size, setSize }: { size: 'A' | 'A+'; setSize: (size: 'A' | 'A+') => void }) {
  return (
    <div className="flex gap-1">
      {(['A', 'A+'] as const).map((value) => (
        <button key={value} type="button" onClick={() => setSize(value)} aria-pressed={size === value} className={`flex h-7 w-8 items-center justify-center rounded-lg text-[10px] font-bold ${size === value ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface'}`}>
          {value}
        </button>
      ))}
    </div>
  )
}

export function AccessibilityCard({ size, setSize }: { size: 'A' | 'A+'; setSize: (size: 'A' | 'A+') => void }) {
  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-1.5">
        <Icon name="tune" size={18} fill className="text-primary" />
        <h2 className="text-[15px] font-bold text-on-surface">Appearance & Accessibility</h2>
      </div>
      <div className="mt-1 divide-y divide-hairline">
        <div className="flex items-center py-2">
          <p className="flex-1 text-[11px] font-medium text-on-surface">Theme</p>
          <span className="rounded-full bg-surface-container px-2 py-1 text-[9px] font-bold text-on-surface-variant">Light</span>
        </div>
        <div className="flex items-center py-2">
          <p className="flex-1 text-[11px] font-medium text-on-surface">Text Size</p>
          <TextSizeControl size={size} setSize={setSize} />
        </div>
        <div className="flex items-center py-2">
          <p className="flex-1 text-[11px] font-medium text-on-surface">Motion</p>
          <span className="rounded-full bg-surface-container px-2 py-1 text-[9px] font-bold text-on-surface-variant">System</span>
        </div>
      </div>
      <Button variant="ghost" size="sm" className="mt-1 !px-0" icon="link" onClick={() => { window.location.href = '/saved/records' }}>Manage cached records</Button>
    </section>
  )
}
