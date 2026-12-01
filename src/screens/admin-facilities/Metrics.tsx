import { CountUp } from '../../components/CountUp'
import { Icon } from '../../components/Icon'

const metrics = [
  { label: 'Tracked Facilities', value: 48, suffix: '', icon: 'domain', detail: 'Units across 30 Brgys', foot: '100% Geographic coverage', footIcon: 'trending_up' },
  { label: 'Published to Citizen App', value: 34, suffix: '', icon: 'cell_tower', detail: 'Live in Pasig', foot: '71% coverage', footIcon: 'verified', percent: 71 },
  { label: 'Needs Officer Review', value: 9, suffix: '', icon: 'assignment_late', detail: '2 data drift / 7 telemetry stale', foot: 'High Priority', footIcon: 'warning', danger: true },
]

export function MetricStrip() {
  return (
    <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
      {metrics.map((metric) => (
        <div key={metric.label} className="relative overflow-hidden rounded-2xl bg-white p-4 shadow-tier1">
          <div className="absolute -bottom-4 -right-4 h-24 w-24 rounded-full bg-surface-container-low/70" />
          <div className="relative z-10 flex items-center justify-between">
            <span className="text-[11px] font-semibold text-on-surface-variant">{metric.label}</span>
            <span className={`flex h-8 w-8 items-center justify-center rounded-full ${metric.danger ? 'bg-error-container/40 text-error' : 'bg-surface-container text-primary'}`}>
              <Icon name={metric.icon} size={18} />
            </span>
          </div>
          <div className="relative z-10 mt-3 flex items-baseline gap-1.5">
            {metric.percent ? <CountUp value={metric.value} className="font-display text-[34px] font-extrabold leading-none text-on-surface" /> : <CountUp value={metric.value} className="font-display text-[34px] font-extrabold leading-none text-on-surface" />}
            <span className="text-[10px] text-on-surface-variant">{metric.detail}</span>
          </div>
          <div className="relative z-10 mt-2 flex items-center gap-1 text-[10px] font-bold text-secondary">
            <Icon name={metric.footIcon} size={14} />
            {metric.foot}
          </div>
          {metric.percent && (
            <div className="relative z-10 mt-2 h-2 overflow-hidden rounded-full bg-surface-container">
              <div className="h-full rounded-full bg-secondary" style={{ width: `${metric.percent}%` }} />
            </div>
          )}
        </div>
      ))}
      <div className="flex items-center justify-between rounded-2xl bg-white p-4 shadow-tier1">
        <div>
          <p className="text-[11px] font-semibold text-on-surface-variant">Freshness Score</p>
          <p className="mt-1 font-display text-[34px] font-extrabold leading-none text-on-surface"><CountUp value={94.2} decimals={1} suffix="%" /></p>
          <p className="mt-2 flex items-center gap-1 text-[10px] font-bold text-secondary"><span className="h-1.5 w-1.5 rounded-full bg-secondary" />30-Day TTL Compliant</p>
        </div>
        <div className="relative flex h-16 w-16 items-center justify-center">
          <svg className="h-full w-full -rotate-90" viewBox="0 0 36 36" aria-hidden>
            <circle cx="18" cy="18" r="15.9" fill="none" stroke="currentColor" strokeWidth="3.5" className="text-surface-container" />
            <circle cx="18" cy="18" r="15.9" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeDasharray="94.2 100" className="text-primary" />
          </svg>
          <span className="absolute text-[10px] font-bold text-primary">CHO</span>
        </div>
      </div>
    </div>
  )
}
