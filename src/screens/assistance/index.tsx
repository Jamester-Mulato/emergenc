import { AnimatePresence, motion } from 'framer-motion'
import { useMemo, useState } from 'react'
import { Icon } from '../../components/Icon'
import { ProgrammeCard } from '../../components/ProgrammeCard'
import { TabShell } from '../../components/Shells'
import { programmes } from '../../data/programmes'
import { stagger, fadeUp } from '../../lib/motion'
import { useMockLoad, useOnline } from '../../lib/useMockLoad'
import { ContactDesk } from './ContactDesk'
import { FeaturedAid } from './FeaturedAid'
import { AssistanceEmpty, AssistanceError, AssistanceSkeleton } from './states'

const categories = ['All Aid', 'Hospitalization Grants', 'Maintenance Meds', 'Senior & PWD Aid', 'Maternal Subsidy']

export default function AssistanceScreen() {
  const [query, setQuery] = useState('')
  const [category, setCategory] = useState('All Aid')
  const { loading, error, reload, demo } = useMockLoad(600)
  const online = useOnline()

  const catalogue = useMemo(() => programmes.filter((programme) => programme.id !== 'aics'), [])
  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase()
    return catalogue.filter((programme) => {
      const text = [programme.title, programme.agency, programme.category, programme.tag, programme.summary].join(' ').toLowerCase()
      if (q && !text.includes(q)) return false
      if (category === 'All Aid') return true
      return programme.category === category
    })
  }, [catalogue, category, query])

  if (error) {
    return <TabShell title="Civic Aid"><AssistanceError onRetry={reload} /></TabShell>
  }

  return (
    <TabShell title="Civic Aid">
      {loading ? (
        <AssistanceSkeleton />
      ) : (
        <motion.div variants={stagger} initial="initial" animate="animate" className="space-y-3.5 p-4">
          {(demo === 'offline' || !online) && (
            <motion.div variants={fadeUp} className="flex items-center gap-2 rounded-2xl border border-caution/20 bg-caution/10 px-3 py-2" role="status">
              <Icon name="offline_bolt" size={17} className="text-caution" />
              <p className="min-w-0 flex-1 text-[10px] font-semibold text-on-surface">Offline — reading the cached subsidy directory.</p>
              <button type="button" onClick={reload} className="text-[10px] font-bold text-caution">Retry</button>
            </motion.div>
          )}

          <motion.div variants={fadeUp} className="flex items-center gap-2">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-surface-container px-2 py-1">
              <span className="h-1.5 w-1.5 rounded-full bg-verified" />
              <span className="text-[8px] font-bold uppercase tracking-[.08em] text-on-surface-variant">Official LGU directory</span>
            </span>
            <span className="text-[8px] font-bold uppercase tracking-[.08em] text-outline">Pasig Health Portal</span>
          </motion.div>

          <motion.div variants={fadeUp}>
            <h1 className="text-balance font-display text-[26px] font-extrabold leading-tight tracking-[-.025em] text-on-surface">Civic Health Assistance</h1>
            <p className="mt-1 text-body-sm leading-relaxed text-on-surface-variant">Official City Government health subsidies, medicines, and medical financial aid programmes.</p>
          </motion.div>

          <motion.div variants={fadeUp} className="flex items-start gap-2 rounded-2xl bg-surface-container-high px-3 py-2.5 shadow-tier1">
            <Icon name="info" size={18} fill className="mt-0.5 shrink-0 text-primary-container" />
            <p className="text-[10px] leading-snug text-on-surface">Read-only directory • Applications processed directly at City Hall / LGU desks.</p>
          </motion.div>

          <motion.div variants={fadeUp} className="relative">
            <div className="flex h-12 items-center gap-2 rounded-2xl border border-hairline bg-white px-3.5 shadow-tier1 focus-within:border-primary-container focus-within:ring-4 focus-within:ring-primary-container/15">
              <Icon name="search" size={19} className="text-outline" />
              <input
                type="search"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder="Search programmes, benefits, or medicine..."
                aria-label="Search assistance programmes"
                className="min-w-0 flex-1 bg-transparent text-body-md text-on-surface focus:outline-none"
              />
              {query && <button type="button" onClick={() => setQuery('')} aria-label="Clear search" className="text-outline"><Icon name="close" size={17} /></button>}
              <button type="button" onClick={() => setCategory('All Aid')} aria-label="Reset category filter" className="text-outline"><Icon name="tune" size={18} /></button>
            </div>
          </motion.div>

          <motion.div variants={fadeUp} className="no-scrollbar -mx-4 flex gap-1.5 overflow-x-auto px-4" role="tablist" aria-label="Aid categories">
            {categories.map((item) => {
              const active = category === item
              const count = item === 'All Aid' ? programmes.length : programmes.filter((p) => p.category === item).length
              return (
                <motion.button
                  layout
                  key={item}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setCategory(item)}
                  className={`flex h-8 shrink-0 items-center gap-1.5 rounded-full px-3 text-[10px] font-semibold shadow-tier1 ${active ? 'bg-primary-container text-white' : 'bg-white text-on-surface'}`}
                >
                  {item}
                  <span className={`tnum rounded-full px-1.5 py-0.5 text-[8px] ${active ? 'bg-primary text-white' : 'bg-surface-container text-on-surface-variant'}`}>{count}</span>
                </motion.button>
              )
            })}
          </motion.div>

          <motion.div variants={fadeUp}><FeaturedAid programme={programmes[0]} /></motion.div>

          <motion.div variants={fadeUp} className="flex items-center gap-2 pt-1">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary-container text-white">
              <Icon name="dataset" size={19} fill />
            </span>
            <div className="min-w-0 flex-1">
              <div className="flex items-center gap-1.5">
                <h2 className="font-display text-[17px] font-bold text-on-surface">Published Aid Catalog</h2>
                <span className="rounded-full bg-secondary-container/40 px-1.5 py-0.5 text-[8px] font-bold text-on-secondary-container">{programmes.length} Live</span>
              </div>
              <p className="text-[9px] text-on-surface-variant">City Government subsidies accessible at local desks</p>
            </div>
            <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-1.5 py-1 text-[8px] font-semibold text-on-surface-variant">
              <span className="h-1.5 w-1.5 rounded-full bg-verified" />
              Auto-Updated
            </span>
          </motion.div>

          <AnimatePresence mode="popLayout" initial={false}>
            {demo === 'empty' || filtered.length === 0 ? (
              <motion.div key="empty" variants={fadeUp} initial="initial" animate="animate" exit="exit">
                <AssistanceEmpty onReset={() => { setQuery(''); setCategory('All Aid') }} />
              </motion.div>
            ) : (
              filtered.map((programme, index) => (
                <ProgrammeCard key={programme.id} programme={programme} index={index} />
              ))
            )}
          </AnimatePresence>

          <motion.div variants={fadeUp}><ContactDesk /></motion.div>

          <motion.div variants={fadeUp} className="rounded-2xl border border-hairline bg-surface-container-low/70 p-3">
            <div className="grid grid-cols-3 gap-1.5">
              {[
                { icon: 'money_off', title: '100% Free', detail: 'Zero Fees' },
                { icon: 'account_balance', title: 'Direct LGU', detail: 'No Middlemen' },
                { icon: 'lock', title: 'Read-Only', detail: 'Privacy Safe' },
              ].map((item) => (
                <div key={item.title} className="rounded-xl bg-white py-2 text-center shadow-tier1">
                  <Icon name={item.icon} size={17} fill className="text-secondary" />
                  <p className="mt-1 text-[8px] font-bold text-on-surface">{item.title}</p>
                  <p className="text-[7px] text-muted">{item.detail}</p>
                </div>
              ))}
            </div>
            <p className="mt-2 text-center text-[8px] leading-relaxed text-outline">Official Pasig City Civic Service Lookup. File applications directly at Pasig City Hall or local Barangay desks.</p>
          </motion.div>
        </motion.div>
      )}
    </TabShell>
  )
}
