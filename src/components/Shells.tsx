import type { ReactNode } from 'react'
import { CitizenShell } from './CitizenShell'

export function TabShell({ title, subtitle, children, avatar = false, flush = false }: { title: string; subtitle?: string; children: ReactNode; avatar?: boolean; flush?: boolean }) {
  return (
    <CitizenShell title={title} subtitle={subtitle} avatar={avatar} flush={flush}>
      {children}
    </CitizenShell>
  )
}

export function StackShell({
  title,
  subtitle,
  children,
  onBack,
}: {
  title: string
  subtitle?: string
  children: ReactNode
  onBack?: () => void
}) {
  return (
    <CitizenShell title={title} subtitle={subtitle} back onBack={onBack} hideNav>
      {children}
    </CitizenShell>
  )
}
