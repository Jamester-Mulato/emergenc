import L from 'leaflet'
import { useEffect } from 'react'
import { MapContainer, Marker, TileLayer, useMap } from 'react-leaflet'
import type { Facility } from '../../data/facilities'

function createPin(facility: Facility, selected: boolean) {
  const alert = facility.tone === 'emergency'
  const bg = alert ? 'bg-emergency' : selected ? 'bg-primary-container' : 'bg-white'
  const color = alert || selected ? 'text-white' : 'text-primary-container'
  const ring = selected ? 'ring-4 ring-primary-container/25 scale-110' : 'ring-0'
  return L.divIcon({
    className: '!border-0 !bg-transparent',
    html: `<div class="relative flex h-10 w-10 items-center justify-center rounded-[14px_14px_14px_4px] ${bg} ${color} shadow-[0_8px_20px_-6px_rgba(8,23,15,.45)] ring-2 ring-white transition-all duration-300 ${ring}">
      <span class="material-symbols-outlined text-[19px]" style="font-variation-settings:'FILL' 1">${alert ? 'emergency' : 'local_hospital'}</span>
      <span class="absolute -bottom-1 left-1/2 h-2 w-2 -translate-x-1/2 rotate-45 ${bg}"></span>
    </div>`,
    iconSize: [40, 44],
    iconAnchor: [20, 42],
  })
}

function Controller({ selected, onReady }: { selected: Facility | null; onReady: (map: L.Map) => void }) {
  const map = useMap()
  useEffect(() => { onReady(map) }, [map, onReady])
  useEffect(() => {
    if (!selected) return
    map.flyTo(selected.coords, Math.max(map.getZoom(), 15), { duration: 0.7 })
  }, [map, selected])
  return null
}

export function MapCanvas({
  facilities,
  selected,
  onSelect,
  onMapReady,
  satellite,
}: {
  facilities: Facility[]
  selected: Facility | null
  onSelect: (facility: Facility) => void
  onMapReady: (map: L.Map) => void
  satellite: boolean
}) {
  return (
    <MapContainer center={[14.568, 121.08]} zoom={14} zoomControl={false} attributionControl={false} className="h-full w-full">
      {satellite ? (
        <TileLayer url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" className="map-sat" />
      ) : (
        <TileLayer url="https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png" />
      )}
      <Controller selected={selected} onReady={onMapReady} />
      {facilities.map((facility) => (
        <Marker
          key={facility.id}
          position={facility.coords}
          icon={createPin(facility, selected?.id === facility.id)}
          eventHandlers={{ click: () => onSelect(facility) }}
          title={facility.name}
        />
      ))}
    </MapContainer>
  )
}
