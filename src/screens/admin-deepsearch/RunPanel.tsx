import { motion } from 'framer-motion'
import { useEffect, useRef, useState } from 'react'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'

const LOG_LINES = [
  'GET https://doh.gov.ph/nhfr/v2/search?region=NCR&city=Pasig — 200 OK',
  'Parsed 48 facility nodes • 6 mapped inside Pasig + 2km buffer',
  'Normalizing barangay strings against PSA geocode table…',
  'PhilHealth provider DB: 4 accredited dialysis and primary-care matches',
  'Google Places geocode: 2 coordinate deltas above 25m threshold',
  'OpenStreetMap cross-check: polygon intersection valid',
  'Rule 41-B gate: 2 candidates need CHO field verification',
  'Candidate stream committed to ingestion queue — 6 ready',
]

export function RunPanel({ onComplete }: { onComplete: () => void }) {
  const [running, setRunning] = useState(false)
  const [progress, setProgress] = useState(0)
  const [logs, setLogs] = useState<string[]>(['Worker worker-crawl-sea-09 standing by • Rule 41-B active'])
  const [done, setDone] = useState(false)
  const logRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!running) return
    let index = 0
    const timer = window.setInterval(() => {
      setProgress((value) => {
        const next = Math.min(1, value + 0.14)
        if (next >= 1) {
          window.clearInterval(timer)
          setRunning(false)
          setDone(true)
          onComplete()
        }
        return next
      })
      if (index < LOG_LINES.length) {
        setLogs((list) => [...list, LOG_LINES[index]])
        index += 1
      }
    }, 420)
    return () => window.clearInterval(timer)
  }, [running, onComplete])

  useEffect(() => {
    logRef.current?.scrollTo({ top: 9999, behavior: 'smooth' })
  }, [logs])

  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
        <div className="flex items-center gap-2">
          <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary-container text-white"><Icon name="radar" size={20} className={running ? 'animate-spin' : ''} /></span>
          <div>
            <p className="text-[9px] font-bold uppercase tracking-[.1em] text-secondary">CHO ingestion pipeline • Rule 41-B active</p>
            <p className="text-[13px] font-bold text-on-surface">Worker: worker-crawl-sea-09</p>
          </div>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <span className="inline-flex items-center gap-1 rounded-full bg-verified/10 px-2 py-1 text-[9px] font-bold text-verified"><Icon name="verified_user" size={13} fill />Queue integrity 100% gated</span>
          <Button size="sm" icon={running ? 'progress_activity' : 'radar'} disabled={running} onClick={() => { setRunning(true); setProgress(0); setLogs([]); setDone(false) }}>
            {running ? 'Crawling…' : 'Run DeepSearch'}
          </Button>
        </div>
      </div>

      <div className="mt-3 grid gap-2 md:grid-cols-3">
        {[
          { icon: 'saved_search', label: 'Discovery query', value: 'Dialysis + primary care' },
          { icon: 'explore', label: 'Geographic boundary', value: 'Pasig LGU + 2km buffer' },
          { icon: 'history', label: 'Crawl log', value: done ? '6 candidates committed' : 'Ready to crawl' },
        ].map((item) => (
          <div key={item.label} className="rounded-xl bg-surface-container-low px-3 py-2">
            <p className="flex items-center gap-1 text-[8px] font-bold uppercase tracking-[.06em] text-muted"><Icon name={item.icon} size={12} />{item.label}</p>
            <p className="mt-0.5 truncate text-[10px] font-semibold text-on-surface">{item.value}</p>
          </div>
        ))}
      </div>

      <div className="mt-3">
        <div className="flex items-center justify-between text-[9px] font-bold text-on-surface-variant">
          <span className="inline-flex items-center gap-1"><span className={`h-1.5 w-1.5 rounded-full ${running ? 'animate-pulse bg-verified' : 'bg-outline'}`} />Active sources: DOH NHFR v2 · PhilHealth Provider DB · Google Places · OSM</span>
          <span className="tnum">{Math.round(progress * 100)}%</span>
        </div>
        <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-surface-container">
          <motion.div animate={{ scaleX: progress }} transition={{ type: 'spring', stiffness: 200, damping: 30 }} className="h-full origin-left rounded-full bg-primary-container" />
        </div>
        <div ref={logRef} className="mt-2 max-h-32 space-y-1 overflow-y-auto rounded-xl bg-ink p-2.5 font-mono text-[9px] leading-relaxed text-terminal-lime">
          {logs.map((log, index) => <p key={`${log}-${index}`}><span className="text-white/40">›</span> {log}</p>)}
          {running && <p className="animate-pulse">▍streaming</p>}
        </div>
      </div>
    </section>
  )
}
