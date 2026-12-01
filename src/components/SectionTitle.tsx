import type { ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { Icon } from './Icon'

export function SectionTitle({ title, trailing, to, icon = 'arrow_forward' }: { title: string; trailing?: string; to?: string; icon?: string }) {
  return (
    <div className="flex items-center gap-2">
      <span className="h-4 w-1 rounded-full bg-tertiary-fixed" />
      <h2 className="min-w-0 flex-1 font-display text-[17px] font-bold tracking-[-.01em] text-on-surface">{title}</h2>
      {trailing && (
        to ? (
          <Link to={to} className="inline-flex items-center gap-0.5 text-[10px] font-bold text-secondary">
            {trailing}
            <Icon name={icon} size={13} />
          </Link>
        ) : (
          <span className="text-[10px] font-semibold text-muted">{trailing}</span>
        )
      )}
    </div>
  )
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <section className={`rounded-3xl border border-hairline bg-white shadow-tier1 ${className}`}>{children}</section>
}
