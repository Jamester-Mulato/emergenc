import { AnimatePresence } from 'framer-motion'
import { useCallback, useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Icon } from '../../components/Icon'
import { TabShell } from '../../components/Shells'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { CitizenProfile, DeviceFooter, OfflinePack, PrivacyBanner, SyncToast, useTextSize } from './Sections'
import { SavedHub } from './SavedHub'
import { SavedEmpty, SavedError, SavedSkeleton } from './states'

export default function SavedScreen() {
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()
  const { size, setSize } = useTextSize()
  const [toast, setToast] = useState('')
  const navigate = useNavigate()

  const notify = useCallback((message: string) => setToast(message), [])

  useEffect(() => {
    if (!toast) return
    const timer = window.setTimeout(() => setToast(''), 3200)
    return () => window.clearTimeout(timer)
  }, [toast])

  if (error) {
    return <TabShell title="You" avatar><SavedError onRetry={reload} /></TabShell>
  }

  return (
    <TabShell title="You" avatar>
      {loading ? (
        <SavedSkeleton />
      ) : demo === 'empty' ? (
        <SavedEmpty onBrowse={() => navigate('/')} />
      ) : (
        <div className="space-y-3.5 p-4">
          {(!online || demo === 'offline') && (
            <div className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
              <span className="material-symbols-outlined text-[16px] text-caution">offline_bolt</span>
              <p className="flex-1 text-[10px] font-semibold text-on-surface">Offline mode — the local pack is the source of truth.</p>
              <button type="button" onClick={reload} className="text-[10px] font-bold text-caution">Retry</button>
            </div>
          )}
          <PrivacyBanner />
          <div className="flex items-center gap-2">
            <h1 className="font-display text-[22px] font-extrabold tracking-[-.02em] text-on-surface">Saved & Offline</h1>
            <span className="ml-auto inline-flex items-center gap-1 rounded-full bg-surface-container-low px-2 py-1 text-[9px] font-bold text-secondary">
              <Icon name="person" size={12} fill />
              Guest Mode
            </span>
          </div>
          <CitizenProfile />
          <OfflinePack onToast={notify} />
          <SavedHub size={size} setSize={setSize} />
          <DeviceFooter />
        </div>
      )}

      <AnimatePresence>{toast && <SyncToast message={toast} onClose={() => setToast('')} />}</AnimatePresence>
    </TabShell>
  )
}
