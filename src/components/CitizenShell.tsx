import type { ReactNode } from 'react'
import { BottomNav } from './BottomNav'
import { TopBar } from './TopBar'

type Props = {
  title: string
  subtitle?: string
  children: ReactNode
  back?: boolean
  onBack?: () => void
  avatar?: boolean
  hideChrome?: boolean
  flush?: boolean
}

export function CitizenShell({ title, subtitle, children, back, onBack, avatar, hideChrome = false, flush = false }: Props) {
  return (
    <div className="app-gradient min-h-dvh">
      <div className="relative mx-auto flex min-h-dvh w-full max-w-[430px] flex-col bg-surface shadow-[0_0_80px_-20px_rgba(10,107,61,.18)] lg:max-w-[390px] lg:border-x lg:border-white">
        {!hideChrome && <TopBar title={title} subtitle={subtitle} back={back} onBack={onBack} avatar={avatar} />}
        <main className={flush ? 'flex-1' : 'flex-1 pb-nav'}>{children}</main>
        <BottomNav />
      </div>
    </div>
  )
}
