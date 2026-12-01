import { AnimatePresence, motion } from 'framer-motion'
import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { BottomSheet } from '../../components/BottomSheet'
import { Button } from '../../components/Button'
import { FacilityCard } from '../../components/FacilityCard'
import { Icon } from '../../components/Icon'
import { SectionTitle } from '../../components/SectionTitle'
import { Skeleton } from '../../components/Skeleton'
import { StatusChip } from '../../components/StatusChip'
import { StackShell, TabShell } from '../../components/Shells'
import { facilities } from '../../data/facilities'
import { programmes } from '../../data/programmes'
import { fadeUp, stagger } from '../../lib/motion'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { CareHero } from './CareHero'
import { careFilters, sortOptions, type CareFilter, type SortOption } from './data'
import { CareEmpty, CareError, CareSkeleton, OfflineBanner } from './states'

function includesAny(facility: (typeof facilities)[number], terms: string[]) {
  const haystack = [facility.name, facility.type, facility.status, facility.ownership, facility.area, ...facility.tags.map((t) => t.label), ...facility.services.map((s) => s.name)].join(' ').toLowerCase()
  return terms.some((term) => haystack.includes(term))
}

export default function CareScreen() {
  const [query, setQuery] = useState('')
  const [filter, setFilter] = useState<CareFilter>('All')
  const [sort, setSort] = useState<SortOption>('By Proximity')
  const [sortOpen, setSortOpen] = useState(false)
  const [toolsOpen, setToolsOpen] = useState(false)
  const [focused, setFocused] = useState(false)
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()

  const list = useMemo(() => {
    const q = query.trim().toLowerCase()
    let items = facilities.filter((facility) => facility.id !== 'pcgh')
    if (q) {
      items = items.filter((facility) =>
        [facility.name, facility.type, facility.status, facility.area, ...facility.tags.map((tag) => tag.label)]
          .join(' ')
          .toLowerCase()
          .includes(q),
      )
    }
    if (filter === 'Emergency 24/7') items = items.filter((f) => f.status.includes('24/7') || includesAny(f, ['trauma', 'emergency', 'er']))
    if (filter === 'Public / LGU') items = items.filter((f) => includesAny(f, ['lgu', 'barangay', 'public', 'doh']))
    if (filter === 'Dialysis') items = items.filter((f) => includesAny(f, ['dialysis', 'renal']))
    if (filter === 'Maternity') items = items.filter((f) => includesAny(f, ['maternal', 'pregnant', 'ob-gyn', 'birthing', 'nicu']))
    if (sort === 'By Name') items = [...items].sort((a, b) => a.name.localeCompare(b.name))
    if (sort === 'By Wait Time') items = [...items].sort((a, b) => Number.parseInt(a.drive) - Number.parseInt(b.drive))
    return items
  }, [filter, query, sort])

  const isEmpty = demo === 'empty' || (!loading && list.length === 0)
  const offline = demo === 'offline' || !online
  const hero = facilities[0]
  const aid = programmes[0]

  if (error) {
    return (
      <StackShell title="Care Feed" onBack={() => window.history.back()}>
        <CareError onRetry={reload} />
      </StackShell>
    )
  }

  return (
    <TabShell title="Care Feed">
      {offline && <OfflineBanner onRetry={reload} />}
      {loading ? (
        <CareSkeleton />
      ) : (
        <motion.div variants={stagger} initial="initial" animate="animate" className="space-y-4 p-4">
          <motion.div variants={fadeUp} className="flex items-center gap-2 rounded-2xl bg-surface-container-low px-3.5 py-3 shadow-tier1">
            <span className="relative flex h-2.5 w-2.5">
              <span className="absolute h-full w-full animate-ping rounded-full bg-verified opacity-40" />
              <span className="relative h-2.5 w-2.5 rounded-full bg-verified" />
            </span>
            <p className="min-w-0 flex-1 text-[13px] font-bold text-on-surface">14 Units Synced</p>
            <StatusChip label="Live" tone="urgent" icon="bolt" />
          </motion.div>

          <motion.div variants={fadeUp} className="relative">
            <div className={`flex h-12 items-center gap-2.5 rounded-2xl border bg-white px-3.5 shadow-tier1 transition-all ${focused ? 'border-primary-container ring-4 ring-primary-container/15' : 'border-hairline'}`}>
              <Icon name="search" size={20} className="text-outline" />
              <input
                type="search"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                onFocus={() => setFocused(true)}
                onBlur={() => setFocused(false)}
                placeholder="Search facility, service, or barangay..."
                aria-label="Search facilities"
                className="min-w-0 flex-1 bg-transparent text-body-md text-on-surface focus:outline-none"
              />
              {query && (
                <button type="button" onClick={() => setQuery('')} aria-label="Clear search" className="flex h-8 w-8 items-center justify-center rounded-full text-outline transition-colors hover:bg-surface-container">
                  <Icon name="close" size={17} />
                </button>
              )}
              <button type="button" onClick={() => setToolsOpen(true)} aria-label="Open filter and sort options" className="relative flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container text-primary-container">
                <Icon name="tune" size={18} />
                {(filter !== 'All' || sort !== 'By Proximity') && <span className="absolute -right-0.5 -top-0.5 h-2.5 w-2.5 rounded-full border-2 border-white bg-tertiary-fixed" />}
              </button>
            </div>
          </motion.div>

          <motion.div variants={fadeUp} className="no-scrollbar -mx-4 flex gap-1.5 overflow-x-auto px-4 pb-0.5" role="tablist" aria-label="Facility filters">
            {careFilters.map((item) => {
              const active = filter === item.label
              return (
                <motion.button
                  layout
                  key={item.label}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  whileTap={{ scale: 0.96 }}
                  onClick={() => setFilter(item.label)}
                  className={`flex h-8 shrink-0 items-center gap-1.5 rounded-full px-3.5 text-[11px] font-semibold transition-colors ${active ? 'bg-primary-container text-white shadow-tier1' : 'bg-white text-on-surface-variant shadow-tier1'}`}
                >
                  {item.label === 'Emergency 24/7' && <span className={`h-1.5 w-1.5 rounded-full ${active ? 'bg-white' : 'bg-emergency'}`} />}
                  {item.label}
                  <span className={`tnum rounded-full px-1.5 py-0.5 text-[9px] ${active ? 'bg-primary text-white' : 'bg-surface-container text-on-surface'}`}>{item.count}</span>
                </motion.button>
              )
            })}
          </motion.div>

          <motion.div variants={fadeUp}><CareHero facility={hero} /></motion.div>

          <motion.div variants={fadeUp} className="relative flex items-center gap-2 pt-1">
            <h2 className="min-w-0 flex-1 font-display text-[17px] font-bold tracking-[-.01em] text-on-surface">Verified Facilities Near You</h2>
            <span className="tnum text-[10px] font-semibold text-muted">14 total</span>
            <button type="button" onClick={() => setSortOpen((value) => !value)} aria-expanded={sortOpen} aria-haspopup="listbox" className="flex items-center gap-0.5 text-[10px] font-bold text-secondary">
              {sort}
              <Icon name="expand_more" size={15} />
            </button>
            <AnimatePresence>
              {sortOpen && (
                <>
                  <button type="button" aria-label="Close sort menu" className="fixed inset-0 z-20 cursor-default" onClick={() => setSortOpen(false)} />
                  <motion.ul
                    initial={{ opacity: 0, y: -4, scale: 0.97 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: -4, scale: 0.97 }}
                    transition={{ type: 'spring', stiffness: 380, damping: 32 }}
                    role="listbox"
                    className="absolute right-0 top-7 z-30 w-40 overflow-hidden rounded-2xl border border-hairline bg-white p-1 shadow-tier3"
                  >
                    {sortOptions.map((option) => (
                      <li key={option}>
                        <button
                          type="button"
                          role="option"
                          aria-selected={sort === option}
                          onClick={() => { setSort(option); setSortOpen(false) }}
                          className={`flex w-full items-center justify-between rounded-xl px-3 py-2 text-left text-[11px] font-semibold ${sort === option ? 'bg-surface-container text-primary-container' : 'text-on-surface hover:bg-surface-container-low'}`}
                        >
                          {option}
                          {sort === option && <Icon name="check" size={15} />}
                        </button>
                      </li>
                    ))}
                  </motion.ul>
                </>
              )}
            </AnimatePresence>
          </motion.div>

          <motion.div variants={fadeUp} className="space-y-2.5">
            {isEmpty ? (
              <CareEmpty onClear={() => { setQuery(''); setFilter('All') }} />
            ) : (
              <AnimatePresence mode="popLayout">
                {list.map((facility, index) => <FacilityCard key={facility.id} facility={facility} index={index} />)}
              </AnimatePresence>
            )}
          </motion.div>

          <motion.div variants={fadeUp}>
            <Link to={`/assistance/${aid.id}`} className="flex items-center gap-3 rounded-3xl bg-surface-container-low p-4 shadow-tier1 transition-transform active:scale-[.99]">
              <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-2xl bg-white text-primary shadow-tier1">
                <Icon name="account_balance_wallet" size={22} fill />
              </span>
              <span className="min-w-0 flex-1">
                <span className="block text-[9px] font-bold uppercase tracking-[.08em] text-outline">Pasig Hospital Aid</span>
                <span className="flex items-baseline gap-1.5">
                  <span className="font-display text-[20px] font-extrabold leading-tight text-primary">₱50,000</span>
                  <span className="h-1.5 w-1.5 rounded-full bg-verified" />
                  <span className="text-[10px] font-bold text-secondary">Active</span>
                </span>
              </span>
              <span className="inline-flex h-9 items-center gap-1 rounded-xl bg-primary-container px-3 text-[10px] font-bold text-white">
                <Icon name="checklist" size={15} />
                Grant
              </span>
            </Link>
          </motion.div>
        </motion.div>
      )}

      <BottomSheet open={toolsOpen} onClose={() => setToolsOpen(false)} title="Refine care search" eyebrow="LGU verified directory">
        <div className="space-y-4 pb-2">
          <div>
            <p className="mb-2 text-[10px] font-bold uppercase tracking-[.1em] text-muted">Service filter</p>
            <div className="flex flex-wrap gap-1.5">
              {careFilters.map((item) => (
                <button
                  key={item.label}
                  type="button"
                  onClick={() => setFilter(item.label)}
                  className={`rounded-full px-3 py-2 text-[10px] font-bold ${filter === item.label ? 'bg-primary-container text-white' : 'bg-white text-on-surface-variant shadow-tier1'}`}
                >
                  {item.label} ({item.count})
                </button>
              ))}
            </div>
          </div>
          <div>
            <p className="mb-2 text-[10px] font-bold uppercase tracking-[.1em] text-muted">Sort results</p>
            <div className="grid grid-cols-3 gap-1.5">
              {sortOptions.map((option) => (
                <button
                  key={option}
                  type="button"
                  onClick={() => setSort(option)}
                  className={`rounded-xl px-2 py-2.5 text-[9px] font-bold ${sort === option ? 'bg-primary-container text-white' : 'bg-white text-on-surface-variant shadow-tier1'}`}
                >
                  {option.replace('By ', '')}
                </button>
              ))}
            </div>
          </div>
          <div className="flex gap-2">
            <Button variant="secondary" className="flex-1" onClick={() => { setFilter('All'); setSort('By Proximity'); setQuery('') }}>Reset</Button>
            <Button className="flex-1" icon="check" onClick={() => setToolsOpen(false)}>Show results</Button>
          </div>
        </div>
      </BottomSheet>
    </TabShell>
  )
}
