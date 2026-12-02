import { motion, useReducedMotion } from 'framer-motion'
import { useEffect, useRef, useState } from 'react'
import { Icon } from '../../components/Icon'

export function SosHoldButton({ onDispatch }: { onDispatch: () => void }) {
  const [progress, setProgress] = useState(0)
  const [holding, setHolding] = useState(false)
  const timer = useRef<number | null>(null)
  const reduced = useReducedMotion()

  const stop = () => {
    setHolding(false)
    if (timer.current) window.clearInterval(timer.current)
    timer.current = null
    setProgress(0)
  }

  const start = () => {
    if (holding) return
    setHolding(true)
    if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate(18)
    let value = 0
    setProgress(0.01)
    timer.current = window.setInterval(() => {
      value += 0.035
      if (value >= 1) {
        if (timer.current) window.clearInterval(timer.current)
        timer.current = null
        setHolding(false)
        setProgress(1)
        if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate([60, 50, 90])
        onDispatch()
        window.setTimeout(() => setProgress(0), 600)
      } else {
        setProgress(value)
      }
    }, 50)
  }

  useEffect(() => () => { if (timer.current) window.clearInterval(timer.current) }, [])

  const circumference = 2 * Math.PI * 62
  return (
    <div className="relative flex flex-col items-center">
      <button
        type="button"
        onPointerDown={start}
        onPointerUp={stop}
        onPointerLeave={stop}
        onPointerCancel={stop}
        aria-label="Press and hold for 1.5 seconds to queue an emergency dispatch"
        className={`relative flex h-[168px] w-[168px] items-center justify-center rounded-full bg-emergency text-white shadow-[0_24px_60px_-20px_rgba(220,38,38,.65)] transition-transform ${holding ? 'scale-[.98]' : 'animate-breathe'} ${reduced ? '' : 'active:scale-[.97]'}`}
      >
        <svg viewBox="0 0 140 140" className="absolute inset-0 h-full w-full -rotate-90" aria-hidden>
          <circle cx="70" cy="70" r="62" fill="none" stroke="rgba(255,255,255,.22)" strokeWidth="5" />
          <circle
            cx="70"
            cy="70"
            r="62"
            fill="none"
            className="stroke-tertiary-fixed"
            strokeWidth="5"
            strokeLinecap="round"
            strokeDasharray={circumference}
            strokeDashoffset={circumference * (1 - progress)}
            style={{ transition: holding ? 'stroke-dashoffset .05s linear' : 'stroke-dashoffset .3s ease' }}
          />
        </svg>
        <span className="relative z-10 flex flex-col items-center">
          <Icon name="emergency" size={44} fill />
          <span className="mt-1 font-display text-[13px] font-extrabold tracking-[.12em]">HOLD TO SOS</span>
          <span className="mt-1 text-[8px] font-semibold text-white/80">{holding ? 'Keep holding…' : '1.5 sec to dispatch'}</span>
        </span>
      </button>
      <p className="mt-3 text-center text-[9px] font-semibold uppercase tracking-[.08em] text-emergency">Tap 911 for immediate rescue</p>
    </div>
  )
}
