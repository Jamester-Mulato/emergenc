import clsx from 'clsx'
import type { FormEvent, ReactNode } from 'react'
import { useEffect, useRef, useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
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
  const navigate = useNavigate()
  const [search, setSearch] = useState('')
  const searchRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault()
        searchRef.current?.focus()
      }
      if (event.key === 'Escape') searchRef.current?.blur()
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [])

  const submit = (event: FormEvent) => {
    event.preventDefault()
    navigate(`/admin/facilities?q=${encodeURIComponent(search.trim())}`)
  }

  return (
    <div className="min-h-dvh bg-canvas">
      <a href="#admin-content" className="sr-only focus:not-sr-only focus:fixed focus:left-3 focus:top-3 focus:z-[100] focus:rounded-xl focus:bg-primary focus:px-4 focus:py-2 focus:text-label-md focus:text-white">Skip to console content</a>
      <AdminSidebar />
      <div className="lg:pl-[280px]">
        <header className="fixed left-0 right-0 top-0 z-40 flex h-16 items-center justify-between border-b border-white/60 bg-surface/85 px-4 backdrop-blur-xl lg:left-[280px] lg:px-10">
          <div className="flex min-w-0 items-center gap-3">
            <span className="flex h-8 w-8 items-center justify-center rounded-full bg-primary-container text-white lg:hidden">
              <Icon name="shield" size={17} fill />
            </span>
            <form onSubmit={submit} className="flex items-center gap-2 rounded-xl bg-white px-3 py-1.5 shadow-tier1" role="search">
              <Icon name="search" size={18} className="text-outline" />
              <input ref={searchRef} value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search records, facilities, or ID..." aria-label="Search the LGU registry" className="w-[150px] bg-transparent text-[11px] text-on-surface placeholder:text-outline focus:outline-none sm:w-[230px]" />
              <kbd className="hidden rounded bg-surface-container px-1.5 py-0.5 text-[9px] font-bold text-on-surface-variant sm:inline">⌘K</kbd>
            </form>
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
        <main id="admin-content" className="mx-auto w-full max-w-[1280px] px-4 pb-10 pt-[7.5rem] lg:px-10 lg:pt-24">{children}</main>
      </div>
    </div>
  )
}
