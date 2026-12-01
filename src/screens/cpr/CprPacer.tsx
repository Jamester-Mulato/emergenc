import { AnimatePresence, motion } from 'framer-motion'
import { useEffect, useRef, useState } from 'react'
import { Button } from '../../components/Button'
import { Icon } from '../../components/Icon'

const ages = {
  Adult: { label: 'Adult (Puberty & older)', method: 'Use 2 interlocked hands in center of breastbone.', depth: '2.0 in / 5 cm deep' },
  Child: { label: 'Child (1 yr to Puberty)', method: 'Use 1 or 2 hands depending on child size.', depth: '2.0 in / About 5 cm' },
  Infant: { label: 'Infant (Under 1 year)', method: 'Use 2 fingers or 2 thumbs just below nipple line.', depth: '1.5 in / 4 cm deep' },
}

export function CprPacer() {
  const [running, setRunning] = useState(false)
  const [sound, setSound] = useState(false)
  const [beat, setBeat] = useState(0)
  const [age, setAge] = useState<keyof typeof ages>('Adult')
  const [compressions, setCompressions] = useState(0)
  const [breaths, setBreaths] = useState(0)
  const [cycles, setCycles] = useState(0)
  const audio = useRef<AudioContext | null>(null)

  useEffect(() => {
    if (!running) return
    const tick = () => {
      setBeat((value) => value + 1)
      if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate(8)
      if (sound) {
        const context = audio.current ?? new AudioContext()
        audio.current = context
        const osc = context.createOscillator()
        const gain = context.createGain()
        osc.frequency.value = 880
        gain.gain.setValueAtTime(0.06, context.currentTime)
        gain.gain.exponentialRampToValueAtTime(0.0001, context.currentTime + 0.06)
        osc.connect(gain).connect(context.destination)
        osc.start()
        osc.stop(context.currentTime + 0.07)
      }
    }
    tick()
    const timer = window.setInterval(tick, 545)
    return () => window.clearInterval(timer)
  }, [running, sound])

  const push = () => {
    if (compressions >= 30) return
    const next = compressions + 1
    setCompressions(next)
    if (next === 30) setBreaths(0)
  }

  const breath = () => {
    if (compressions < 30) return
    const next = breaths + 1
    setBreaths(next)
    if (next >= 2) {
      setCycles((value) => value + 1)
      setCompressions(0)
      setBreaths(0)
    }
  }

  const resetCycle = () => { setCompressions(0); setBreaths(0); setCycles(0) }
  const phase = compressions >= 30 ? 'breaths' : 'compressions'

  return (
    <section className="rounded-3xl border border-hairline bg-white p-4 shadow-tier2">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary-container"><Icon name="speed" size={18} fill /></span>
        <div className="min-w-0 flex-1">
          <p className="text-[13px] font-bold text-on-surface">Pacing cadence visualizer</p>
          <p className="text-[9px] text-muted">Stayin’ Alive • 100–120 BPM</p>
        </div>
        <StatusDot running={running} />
      </div>

      <div className="mt-3 flex items-center gap-4">
        <motion.div
          key={beat}
          initial={{ scale: 0.88, opacity: 0.6 }}
          animate={{ scale: 1, opacity: 1 }}
          transition={{ type: 'spring', stiffness: 600, damping: 20 }}
          className="relative flex h-[128px] w-[128px] shrink-0 items-center justify-center rounded-full border-[6px] border-surface-container bg-surface-container-low"
        >
          <div className="flex flex-col items-center">
            <span className="tnum font-display text-[38px] font-extrabold leading-none text-emergency">110</span>
            <span className="text-[9px] font-extrabold tracking-[.1em] text-muted">BPM</span>
            <span className="mt-0.5 text-[8px] font-semibold text-secondary">Target rate</span>
          </div>
          <span className="absolute -right-1 top-1/2 h-3 w-3 -translate-y-1/2 rounded-full bg-tertiary-fixed" />
        </motion.div>
        <div className="min-w-0 flex-1 space-y-2">
          <div className="flex items-center gap-1.5 rounded-xl bg-surface-container-low px-2.5 py-2">
            <Icon name="favorite" size={15} fill className="text-emergency" />
            <span className="text-[9px] font-bold text-on-surface">PUSH 2.0&quot; (5 cm)</span>
            <span className="flex-1" />
            <Icon name="vertical_align_bottom" size={14} className="text-secondary" />
          </div>
          <div className="flex items-center gap-1.5 rounded-xl bg-surface-container-low px-2.5 py-2">
            <Icon name="replay" size={15} fill className="text-secondary" />
            <span className="text-[9px] font-bold text-on-surface">FULL RECOIL</span>
            <span className="flex-1" />
            <Icon name="vertical_align_top" size={14} className="text-secondary" />
          </div>
          <div className="flex gap-1.5">
            <Button size="sm" variant={running ? 'dark' : 'primary'} icon={running ? 'pause' : 'play_arrow'} onClick={() => setRunning((value) => !value)}>
              {running ? 'Pause' : 'Start Pacer'}
            </Button>
            <button type="button" onClick={() => setSound((value) => !value)} aria-pressed={sound} aria-label="Toggle metronome audio" className={`flex h-9 w-9 items-center justify-center rounded-xl ${sound ? 'bg-tertiary-fixed text-ink' : 'bg-surface-container text-on-surface-variant'}`}>
              <Icon name={sound ? 'volume_up' : 'volume_off'} size={17} fill={sound} />
            </button>
          </div>
        </div>
      </div>

      <p className="mt-2 flex items-center gap-1 rounded-xl bg-emergency/10 px-2.5 py-1.5 text-[9px] font-semibold text-emergency"><Icon name="emergency" size={13} fill />Zero pauses • Lock elbows & keep cadence</p>

      <div className="mt-3 flex items-center gap-1.5">
        {Object.keys(ages).map((key) => (
          <button key={key} type="button" onClick={() => setAge(key as keyof typeof ages)} className={`flex-1 rounded-xl px-2 py-1.5 text-[9px] font-bold ${age === key ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}`}>
            {key}
          </button>
        ))}
      </div>
      <AnimatePresence mode="wait">
        <motion.div key={age} initial={{ opacity: 0, y: 4 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -4 }} className="mt-2 rounded-xl border border-hairline bg-surface-container-low/60 p-2.5">
          <p className="text-[10px] font-bold text-on-surface">{ages[age].label}</p>
          <p className="mt-0.5 text-[9px] text-on-surface-variant">{ages[age].method}</p>
          <p className="mt-1 inline-flex rounded-full bg-white px-2 py-0.5 text-[8px] font-bold text-primary-container">{ages[age].depth}</p>
        </motion.div>
      </AnimatePresence>

      <div className="mt-3 rounded-2xl border border-hairline p-3">
        <div className="flex items-center justify-between">
          <p className="text-[9px] font-bold uppercase tracking-[.08em] text-muted">30 : 2 cycle tracker</p>
          <span className="tnum text-[9px] font-bold text-secondary">{cycles} cycles</span>
        </div>
        <div className="mt-2 grid grid-cols-2 gap-2">
          <button type="button" onClick={phase === 'compressions' ? push : undefined} className={`rounded-2xl p-3 text-left transition-colors ${phase === 'compressions' ? 'bg-emergency text-white' : 'bg-surface-container-low text-on-surface-variant'}`}>
            <span className="flex items-center gap-1 text-[8px] font-bold uppercase tracking-[.08em] opacity-80"><Icon name="favorite" size={12} fill />Compressions</span>
            <span className="tnum mt-1 block font-display text-[30px] font-extrabold leading-none">{compressions}<span className="text-[12px] font-bold opacity-60">/30</span></span>
          </button>
          <button type="button" onClick={phase === 'breaths' ? breath : undefined} className={`rounded-2xl p-3 text-left transition-colors ${phase === 'breaths' ? 'bg-primary-container text-white' : 'bg-surface-container-low text-on-surface-variant'}`}>
            <span className="flex items-center gap-1 text-[8px] font-bold uppercase tracking-[.08em] opacity-80"><Icon name="air" size={12} fill />Breaths</span>
            <span className="tnum mt-1 block font-display text-[30px] font-extrabold leading-none">{breaths}<span className="text-[12px] font-bold opacity-60">/2</span></span>
          </button>
        </div>
        <div className="mt-2 flex items-center gap-2">
          <p className="flex-1 text-[8px] leading-relaxed text-muted">Tap the active counter to log each compression or breath. Certified rescuers use 30:2; untrained bystanders use continuous hands-only CPR.</p>
          <button type="button" onClick={resetCycle} className="rounded-lg bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface">Reset</button>
        </div>
      </div>
    </section>
  )
}

function StatusDot({ running }: { running: boolean }) {
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-surface-container-low px-2 py-1 text-[8px] font-bold text-secondary">
      <span className={`h-1.5 w-1.5 rounded-full ${running ? 'animate-pulse bg-verified' : 'bg-outline'}`} />
      {running ? 'Pacing' : 'Ready'}
    </span>
  )
}
