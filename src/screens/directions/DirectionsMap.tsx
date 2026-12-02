import { Icon } from '../../components/Icon'

export function DirectionsMap() {
  return (
    <section className="overflow-hidden rounded-3xl border border-hairline bg-white shadow-tier1">
      <div className="relative h-[250px]">
        <svg viewBox="0 0 390 260" className="h-full w-full" aria-hidden>
          <rect width="390" height="260" className="fill-surface-container-low" />
          <circle cx="330" cy="42" r="72" className="fill-surface-container" />
          <circle cx="40" cy="220" r="52" className="fill-surface-container" />
          <path d="M-20 78c72-22 124 8 196 2s116-26 234-6" fill="none" className="stroke-white" strokeWidth="28" strokeLinecap="round" />
          <path d="M78 -20c6 84 36 130 18 300" fill="none" className="stroke-white" strokeWidth="18" strokeLinecap="round" />
          <path d="M312 -20c-20 74-8 132 8 300" fill="none" className="stroke-white" strokeWidth="14" strokeLinecap="round" />
          <path d="M-10 40c72-8 110 6 168-2s106 6 230 2" fill="none" className="stroke-map-water" strokeWidth="9" strokeLinecap="round" opacity=".65" />
          <path d="M48 220c46-40 74-52 122-86 22-16 44-34 66-64" fill="none" className="stroke-primary-container" strokeWidth="4" strokeDasharray="8 7" strokeLinecap="round" />
          <circle cx="48" cy="220" r="8" className="fill-primary" />
          <circle cx="48" cy="220" r="8" fill="none" className="stroke-white" strokeWidth="3" />
          <circle cx="236" cy="70" r="12" className="fill-primary-container" />
          <circle cx="236" cy="70" r="12" fill="none" className="stroke-white" strokeWidth="3" />
          <text x="236" y="75" textAnchor="middle" className="fill-white text-[11px] font-bold">H</text>
        </svg>

        <span className="absolute left-3 top-3 inline-flex items-center gap-1.5 rounded-full bg-white/95 px-2.5 py-1 text-[8px] font-bold text-secondary shadow-tier1">
          <span className="h-1.5 w-1.5 rounded-full bg-verified" />
          LIVE ROUTE CACHE
        </span>
        <span className="absolute right-3 top-3 flex h-8 w-8 items-center justify-center rounded-full bg-white/95 text-[10px] font-extrabold text-primary-container shadow-tier1">N</span>

        <span className="absolute left-1/2 top-[48px] -translate-x-1/2 rounded-2xl bg-primary-container px-3 py-2 text-center text-white shadow-tier2">
          <span className="flex items-center gap-1.5"><Icon name="medical_services" size={15} fill className="text-secondary-container" /><span className="text-[10px] font-extrabold tracking-[.06em]">ER TRAUMA BAY</span></span>
          <span className="mt-0.5 block text-[8px] font-semibold text-on-primary-container">Gate 2 • Bay 2 Priority Lane</span>
        </span>

        <div className="absolute inset-x-3 bottom-3 flex items-center gap-2 rounded-2xl bg-ink/80 px-3 py-2 text-white backdrop-blur">
          <Icon name="sensor_door" size={18} fill className="text-tertiary-fixed" />
          <div className="min-w-0 flex-1">
            <p className="text-[10px] font-bold">Trauma & ER West Gate</p>
            <p className="truncate text-[8px] text-white/70">Eusebio Ave • next to Maybunga Fire Substation</p>
          </div>
          <span className="rounded-full bg-error-container/90 px-2 py-0.5 text-[7px] font-extrabold text-on-error-container">Main lobby locked</span>
        </div>
      </div>
    </section>
  )
}
