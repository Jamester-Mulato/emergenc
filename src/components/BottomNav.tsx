import clsx from 'clsx'
import { motion } from 'framer-motion'
import { Link, useLocation } from 'react-router-dom'
import { spring } from '../lib/motion'

const items = [
  { icon: 'local_hospital', label: 'Care', to: '/' },
  { icon: 'distance', label: 'Map', to: '/map' },
  { icon: 'health_and_safety', label: 'Assistance', to: '/assistance' },
  { icon: 'shield_person', label: 'You', to: '/saved' },
]

function isActive(path: string, to: string) {
  if (to === '/') return path === '/'
  return path === to || path.startsWith(`${to}/`)
}

export function BottomNav() {
  const { pathname } = useLocation()
  return (
    <nav
      className="fixed bottom-0 left-1/2 z-50 w-full max-w-[430px] -translate-x-1/2 border-t border-hairline bg-white/95 pb-[max(env(safe-area-inset-bottom),0px)] shadow-[0_-8px_24px_-12px_rgba(10,107,61,.22)] backdrop-blur-xl lg:max-w-[390px] lg:rounded-t-[26px] lg:border-x"
      aria-label="Primary"
    >
      <div className="flex h-[66px] items-stretch justify-around px-2">
        {items.map((item) => {
          const active = isActive(pathname, item.to)
          return (
            <Link
              key={item.to}
              to={item.to}
              aria-label={item.label}
              aria-current={active ? 'page' : undefined}
              className="relative flex min-h-[44px] flex-1 flex-col items-center justify-center gap-0.5 py-1.5"
            >
              {active && (
                <motion.span
                  layoutId="nav-active-pill"
                  transition={spring}
                  className="absolute inset-x-2 inset-y-1 -z-10 rounded-2xl bg-surface-container-low"
                />
              )}
              <span
                className={clsx(
                  'material-symbols-outlined text-[23px] transition-colors',
                  active ? 'text-primary-container' : 'text-on-surface-variant',
                )}
                style={{ fontVariationSettings: `'FILL' ${active ? 1 : 0}, 'wght' ${active ? 600 : 400}` }}
              >
                {item.icon}
              </span>
              <span className={clsx('text-[10px] leading-none', active ? 'font-bold text-primary-container' : 'font-semibold text-on-surface-variant')}>
                {item.label}
              </span>
            </Link>
          )
        })}
      </div>
    </nav>
  )
}
