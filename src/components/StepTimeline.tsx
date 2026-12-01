import clsx from 'clsx'
import { motion } from 'framer-motion'
import { Icon } from './Icon'

export type Step = {
  icon: string
  distance: string
  title: string
  detail?: string
  note?: string
}

export function StepTimeline({
  steps,
  done,
  onToggle,
}: {
  steps: Step[]
  done: number
  onToggle: (index: number) => void
}) {
  return (
    <ol className="relative space-y-0">
      <span className="absolute bottom-5 left-[13px] top-5 w-0.5 bg-hairline" aria-hidden />
      <motion.span
        className="absolute left-[13px] top-5 w-0.5 origin-top bg-primary-container"
        initial={false}
        animate={{ height: `${Math.max(0, done - 1) * 76}px` }}
        transition={{ type: 'spring', stiffness: 220, damping: 30 }}
        aria-hidden
      />
      {steps.map((step, index) => {
        const complete = index < done
        return (
          <li key={`${step.title}-${index}`} className="relative flex gap-3 pb-5 last:pb-0">
            <button
              type="button"
              onClick={() => onToggle(index)}
              aria-label={`Mark step ${index + 1} ${complete ? 'incomplete' : 'complete'}`}
              className={clsx(
                'relative z-10 flex h-7 w-7 shrink-0 items-center justify-center rounded-full border-2 text-[11px] font-extrabold transition-colors',
                complete
                  ? 'border-primary-container bg-primary-container text-white'
                  : 'border-hairline bg-white text-on-surface-variant',
              )}
            >
              {complete ? <Icon name="check" size={14} weight={700} /> : index + 1}
            </button>
            <div className="min-w-0 flex-1">
              <div className="flex items-baseline gap-2">
                <p className="tnum text-[10px] font-extrabold text-primary-container">{step.distance}</p>
                <p className="text-[9px] font-semibold uppercase tracking-[.08em] text-muted">{step.icon.replaceAll('_', ' ')}</p>
              </div>
              <p className="mt-0.5 text-[13px] font-semibold text-on-surface">{step.title}</p>
              {step.note && <p className="text-[9px] text-muted">{step.note}</p>}
            </div>
          </li>
        )
      })}
    </ol>
  )
}
