import { AnimatePresence, motion } from 'framer-motion'
import type { Map as LeafletMap } from 'leaflet'
import { useMemo, useState } from 'react'
import { Icon } from '../../components/Icon'
import { TabShell } from '../../components/Shells'
import { facilities } from '../../data/facilities'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { MapCanvas } from './MapCanvas'
import { MapSheet, type Snap } from './MapSheet'
import { MapEmpty, MapError, MapOffline, MapSkeleton } from './states'

const chips = [
  { label: 'All', icon: 'apps' },
  { label: '24/7 ER', icon: 'emergency' },
  { label: 'Maternity', icon: 'pregnant_woman' },
  { label: 'Pharmacy', icon: 'medication' },
]

export default function MapScreen() {
  const [query, setQuery] = useState('')
  const [chip, setChip] = useState('All')
  const [selectedId, setSelectedId] = useState(facilities[0].id)
  const [snap, setSnap] = useState<Snap>(0)
  const [trayOpen, setTrayOpen] = useState(false)
  const [satellite, setSatellite] = useState(false)
  const [map, setMap] = useState<LeafletMap | null>(null)
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase()
    return facilities.filter((facility) => {
      const text = [facility.name, facility.area, facility.type, ...facility.tags.map((tag) => tag.label), ...facility.services.map((service) => service.name)].join(' ').toLowerCase()
      if (q && !text.includes(q)) return false
      if (chip === '24/7 ER') return facility.status.includes('24/7') || text.includes('trauma') || facility.id === 'pcgh'
      if (chip === 'Maternity') return text.includes('maternal') || text.includes('pregnant') || text.includes('birthing') || text.includes('nicu')
      if (chip === 'Pharmacy') return text.includes('pharmacy') || text.includes('medication')
      return true
    })
  }, [chip, query])

  const selected = filtered.find((facility) => facility.id === selectedId) ?? filtered[0] ?? null

  if (error) {
    return <TabShell title="Health Map" flush><MapError onRetry={reload} /></TabShell>
  }
  if (loading) {
    return <TabShell title="Health Map" flush><MapSkeleton /></TabShell>
  }

  return (
    <TabShell title="Health Map" flush>
      <div className="relative h-[calc(100dvh-64px-66px)] overflow-hidden">
        <MapCanvas facilities={filtered} selected={selected} onSelect={(facility) => { setSelectedId(facility.id); setSnap(0) }} onMapReady={setMap} satellite={satellite} />

        {(demo === 'offline' || !online) && <MapOffline />}

        <div className="pointer-events-none absolute inset-x-0 top-0 z-30 p-4">
          <div className="pointer-events-auto">
            <div className="flex h-12 items-center gap-2 rounded-2xl border border-white bg-white/95 px-3 shadow-tier2 backdrop-blur-xl">
              <Icon name="search" size={19} className="text-outline" />
              <input
                type="search"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder="Search facility, barangay, service..."
                aria-label="Search map facilities"
                className="min-w-0 flex-1 bg-transparent text-body-sm text-on-surface focus:outline-none"
              />
              {query && (
                <button type="button" onClick={() => setQuery('')} aria-label="Clear search" className="flex h-7 w-7 items-center justify-center rounded-full text-outline">
                  <Icon name="close" size={16} />
                </button>
              )}
              <button type="button" onClick={() => setTrayOpen((value) => !value)} aria-label="Map tools" className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container text-primary-container">
                <Icon name="tune" size={17} />
              </button>
            </div>

            <div className="mt-2 flex items-center gap-2">
              <div className="inline-flex items-center gap-1.5 rounded-full bg-white/95 px-2.5 py-1.5 shadow-tier1 backdrop-blur">
                <span className="relative flex h-1.5 w-1.5">
                  <span className="absolute h-full w-full animate-ping rounded-full bg-verified opacity-50" />
                  <span className="relative h-1.5 w-1.5 rounded-full bg-verified" />
                </span>
                <span className="tnum text-[10px] font-bold text-on-surface">{filtered.length} Nearby</span>
              </div>
              <div className="no-scrollbar flex flex-1 gap-1.5 overflow-x-auto">
                {chips.map((item) => (
                  <motion.button
                    layout
                    key={item.label}
                    type="button"
                    onClick={() => setChip(item.label)}
                    className={`flex h-8 shrink-0 items-center gap-1 rounded-full px-2.5 text-[9px] font-bold shadow-tier1 ${chip === item.label ? 'bg-primary-container text-white' : 'bg-white/95 text-on-surface-variant'}`}
                  >
                    <Icon name={item.icon} size={13} fill={chip === item.label} />
                    {item.label}
                  </motion.button>
                ))}
              </div>
              <button type="button" onClick={() => setSatellite((value) => !value)} aria-label="Toggle map layer" className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/95 text-primary-container shadow-tier1">
                <Icon name="layers" size={16} fill={satellite} />
              </button>
              <button
                type="button"
                onClick={() => {
                  if (!map) return
                  if (navigator.geolocation) {
                    navigator.geolocation.getCurrentPosition(
                      (position) => map.flyTo([position.coords.latitude, position.coords.longitude], 16),
                      () => map.flyTo([14.568, 121.08], 14),
                      { timeout: 5000 },
                    )
                  } else {
                    map.flyTo([14.568, 121.08], 14)
                  }
                }}
                aria-label="Center on my location"
                className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/95 text-primary-container shadow-tier1"
              >
                <Icon name="my_location" size={16} />
              </button>
            </div>

            <AnimatePresence>
              {trayOpen && (
                <motion.div initial={{ opacity: 0, y: -6 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -6 }} className="mt-2 rounded-2xl border border-hairline bg-white/95 p-3 shadow-tier2 backdrop-blur-xl">
                  <div className="flex items-center justify-between">
                    <p className="text-[9px] font-bold uppercase tracking-[.1em] text-muted">Map layer</p>
                    <button type="button" onClick={() => setTrayOpen(false)} aria-label="Close map tools" className="text-outline"><Icon name="close" size={16} /></button>
                  </div>
                  <div className="mt-2 grid grid-cols-2 gap-2">
                    <button type="button" onClick={() => setSatellite(false)} className={`rounded-xl px-3 py-2 text-[10px] font-bold ${!satellite ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface'}`}>Civic light</button>
                    <button type="button" onClick={() => setSatellite(true)} className={`rounded-xl px-3 py-2 text-[10px] font-bold ${satellite ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface'}`}>Street mesh</button>
                  </div>
                  <p className="mt-2 text-[9px] leading-relaxed text-muted">Leaflet + OpenStreetMap civic mesh. Pins are verified LGU records; tap any pin to preview the live record.</p>
                </motion.div>
              )}
            </AnimatePresence>
          </div>
        </div>

        <div className="absolute bottom-[46%] right-4 z-20 flex flex-col overflow-hidden rounded-xl border border-hairline bg-white shadow-tier2">
          <button type="button" onClick={() => map?.zoomIn()} aria-label="Zoom in" className="flex h-9 w-9 items-center justify-center text-on-surface active:bg-surface-container"><Icon name="add" size={18} /></button>
          <span className="h-px bg-hairline" />
          <button type="button" onClick={() => map?.zoomOut()} aria-label="Zoom out" className="flex h-9 w-9 items-center justify-center text-on-surface active:bg-surface-container"><Icon name="remove" size={18} /></button>
        </div>

        {filtered.length === 0 && <MapEmpty onReset={() => { setQuery(''); setChip('All') }} />}

        {selected && <MapSheet facility={selected} snap={snap} onSnap={setSnap} onClose={() => setSnap(0)} />}
      </div>
    </TabShell>
  )
}
