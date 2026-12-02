import { useNavigate } from 'react-router-dom'
import { Link } from 'react-router-dom'
import { Icon } from './Icon'

type Props = {
  title: string
  subtitle?: string
  back?: boolean
  onBack?: () => void
  avatar?: boolean
  action?: 'sos' | 'none' | 'person'
}

export function TopBar({ title, subtitle = 'City of Pasig — Verified Care Portal', back = false, onBack, avatar = false }: Props) {
  const navigate = useNavigate()
  return (
    <header className="sticky top-0 z-40 border-b border-white/60 bg-surface/85 pt-safe backdrop-blur-xl">
      <div className="flex h-16 items-center gap-2 px-4">
        {back ? (
          <button
            type="button"
            onClick={onBack ?? (() => navigate(-1))}
            aria-label="Go back"
            className="flex h-11 w-11 -ml-2 shrink-0 items-center justify-center rounded-full text-on-surface transition-colors hover:bg-surface-variant/50 active:scale-95"
          >
            <Icon name="arrow_back" size={24} />
          </button>
        ) : (
          <Link to="/" aria-label="EmergenC home" className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full border-2 border-primary-container/15 bg-surface-container-high">
            <Icon name="shield" size={20} fill className="text-primary-container" />
          </Link>
        )}

        <div className="min-w-0 flex-1">
          <div className="flex items-baseline gap-1.5">
            <span className="font-display text-[17px] font-extrabold leading-none tracking-[-.04em] text-primary">EmergenC</span>
            <span className="text-[13px] leading-none text-outline-variant">•</span>
            <span className="truncate text-label-md font-bold leading-none text-on-surface">{title}</span>
          </div>
          <div className="mt-1 flex items-center gap-1.5">
            <span className="relative flex h-1.5 w-1.5">
              <span className="absolute inline-flex h-full w-full animate-ping-soft rounded-full bg-verified opacity-50" />
              <span className="relative inline-flex h-1.5 w-1.5 rounded-full bg-verified" />
            </span>
            <span className="truncate text-[10px] font-semibold text-on-surface-variant">{subtitle}</span>
          </div>
        </div>

        {avatar && (
          <Link to="/saved" aria-label="Open profile" className="tap-target flex h-9 w-9 items-center justify-center rounded-full bg-primary-container text-white">
            <Icon name="person" size={19} fill />
          </Link>
        )}

        <Link
          to="/sos"
          aria-label="Open SOS emergency dispatch"
          className="tap-target inline-flex h-9 shrink-0 items-center gap-1 rounded-full border border-emergency/20 bg-error-container/70 px-2.5 shadow-[0_4px_12px_-4px_rgba(220,38,38,.45)] transition-transform active:scale-95"
        >
          <Icon name="emergency" size={18} fill className="text-emergency" />
          <span className="text-[10px] font-extrabold tracking-[.08em] text-emergency">SOS</span>
        </Link>
      </div>
    </header>
  )
}
