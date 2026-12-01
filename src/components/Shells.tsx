import type { ReactNode } from 'react'
import { CitizenShell } from './CitizenShell'

export function TabShell({ title, subtitle, children, avatar = false }: { title: string; subtitle?: string; children: ReactNode; avatar?: boolean }) {
  return (
    <CitizenShell title={title} subtitle={subtitle} avatar={avatar}>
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
    <CitizenShell title={title} subtitle={subtitle} back onBack={onBack}>
      {children}
    </CitizenShell>
  )
}
