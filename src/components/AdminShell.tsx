import clsx from 'clsx'
import type { ReactNode } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { Icon } from './Icon'

const nav = [
  { icon: 'local_hospital', label: 'Facilities', to: '/admin/facilities', match: '/admin' },
  { icon: 'emergency', label: 'Assistance', to: '/admin/programmes', match: '/admin/programmes' },
  { icon: 'settings', label: 'Settings', to: '/admin/settings', match: '/admin/settings' },
]

function isNavActive(item: (typeof nav)[number], pathname: string) {
  if (item.to === '/admin/facilities') {
    return (
      pathname.startsWith('/admin/facilities') ||
      pathname.startsWith('/admin/deepsearch') ||
      pathname.startsWith('/admin/duplicates')
    )
  }
  return pathname.startsWith(item.to)
}

function SidebarLink({ item, pathname }: { item: (typeof nav)[number]; pathname: string }) {
  const active = isNavActive(item, pathname)
  return (
    <Link
      to={item.to}
      aria-current={active ? 'page' : undefined}
      className={clsx(
        'flex items-center gap-3 rounded-xl px-3 py-2.5 text-label-lg transition-colors',
        active
          ? 'bg-primary-container font-bold text-white shadow-[0_4px_16px_-2px_rgba(10,107,61,.12)]'
          : 'text-on-surface-variant hover:bg-surface-container hover:text-on-surface',
      )}
    >
      <Icon name={item.icon} size={20} fill={active} />
      {item.label}
    </Link>
  )
}

export function AdminSidebar() {
  const { pathname } = useLocation()
  return (
    <aside className="fixed left-0 top-0 z-50 hidden h-full w-[280px] flex-col justify-between bg-surface-container-low p-3 shadow-[0_4px_16px_-2px_rgba(10,107,61,.06)] lg:flex">
      <div className="flex flex-col gap-4">
        <div className="flex items-center gap-2 px-1 py-1">
          <span className="flex h-9 w-9 items-center justify-center rounded-full bg-primary-container text-white">
            <Icon name="shield" size={19} fill />
          </span>
          <div>
            <p className="font-display text-[18px] font-bold leading-none tracking-tight text-primary">EmergenC</p>
            <p className="mt-0.5 text-[10px] font-semibold leading-none text-on-surface-variant">CHO LGU Console</p>
          </div>
        </div>
        <div className="flex items-center gap-2 rounded-xl bg-surface-container px-3 py-2">
          <span className="relative flex h-2 w-2">
            <span className="absolute h-full w-full animate-ping rounded-full bg-verified opacity-60" />
            <span className="relative h-2 w-2 rounded-full bg-verified" />
          </span>
          <span className="truncate text-[10px] font-bold text-secondary">Supabase Live: Pasig CHO</span>
        </div>
        <nav className="flex flex-col gap-1 pt-1" aria-label="Console">
          {nav.map((item) => (
            <SidebarLink key={item.to} item={item} pathname={pathname} />
          ))}
        </nav>
      </div>
      <div className="flex flex-col gap-2 rounded-xl bg-white p-2 shadow-tier1">
        <div className="flex items-center gap-2">
          <span className="flex h-8 w-8 items-center justify-center rounded-full bg-primary text-white">
            <Icon name="person" size={17} fill />
          </span>
          <div className="min-w-0">
            <p className="truncate text-[11px] font-bold text-on-surface">Officer J. Santos, R.N.</p>
            <p className="truncate text-[9px] text-on-surface-variant">CHO Verification Lead</p>
          </div>
        </div>
        <Link to="/" className="flex w-full items-center justify-center gap-1 rounded-lg bg-surface-container-high px-2 py-2 text-[10px] font-bold text-on-surface transition-colors hover:bg-surface-container-highest">
          <Icon name="logout" size={15} />
          Sign Out
        </Link>
      </div>
    </aside>
  )
}

export function AdminShell({ children }: { children: ReactNode }) {
  const { pathname } = useLocation()
  return (
    <div className="min-h-dvh bg-canvas">
      <AdminSidebar />
      <div className="lg:pl-[280px]">
        <header className="fixed left-0 right-0 top-0 z-40 flex h-16 items-center justify-between border-b border-white/60 bg-surface/85 px-4 backdrop-blur-xl lg:left-[280px] lg:px-10">
          <div className="flex min-w-0 items-center gap-3">
            <span className="flex h-8 w-8 items-center justify-center rounded-full bg-primary-container text-white lg:hidden">
              <Icon name="shield" size={17} fill />
            </span>
            <div className="flex items-center gap-2 rounded-xl bg-white px-3 py-1.5 shadow-tier1">
              <Icon name="search" size={18} className="text-outline" />
              <span className="max-w-[160px] truncate text-[11px] text-outline sm:max-w-none">Search records, facilities, or ID...</span>
              <kbd className="hidden rounded bg-surface-container px-1.5 py-0.5 text-[9px] font-bold text-on-surface-variant sm:inline">⌘K</kbd>
            </div>
          </div>
          <div className="flex items-center gap-2 sm:gap-3">
            <div className="hidden items-center gap-1.5 rounded-full bg-secondary-container px-3 py-1.5 shadow-tier1 md:flex">
              <span className="h-2 w-2 animate-ping rounded-full bg-on-secondary-container" />
              <span className="text-[9px] font-bold text-on-secondary-container">Publishing to Citizen App</span>
            </div>
            <button type="button" className="hidden items-center gap-1.5 rounded-xl bg-primary px-3 py-2 text-[10px] font-bold text-white shadow-tier1 transition-colors hover:bg-primary-container sm:flex">
              <Icon name="add_circle" size={17} />
              New Update
            </button>
            <span className="flex h-8 w-8 items-center justify-center rounded-full bg-primary text-white">
              <Icon name="person" size={17} fill />
            </span>
          </div>
        </header>
        <nav className="fixed left-0 right-0 top-16 z-30 flex gap-1 overflow-x-auto border-b border-hairline bg-surface px-3 py-2 lg:hidden" aria-label="Console navigation">
          {nav.map((item) => {
            const active = isNavActive(item, pathname)
            return (
              <Link
                key={item.to}
                to={item.to}
                className={clsx('flex shrink-0 items-center gap-1 rounded-full px-3 py-1.5 text-[10px] font-bold', active ? 'bg-primary-container text-white' : 'bg-white text-on-surface-variant')}
              >
                <Icon name={item.icon} size={15} fill={active} />
                {item.label}
              </Link>
            )
          })}
        </nav>
        <main className="mx-auto w-full max-w-[1280px] px-4 pb-10 pt-[7.5rem] lg:px-10 lg:pt-24">{children}</main>
      </div>
    </div>
  )
}
