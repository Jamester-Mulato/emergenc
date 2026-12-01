import { motion, useReducedMotion } from 'framer-motion'
import type { ReactNode } from 'react'

const tab = {
  initial: { opacity: 0, y: 8 },
  animate: { opacity: 1, y: 0, transition: { duration: 0.28, ease: [0.16, 1, 0.3, 1] } },
  exit: { opacity: 0, y: -6, transition: { duration: 0.18 } },
}

const stack = {
  initial: { opacity: 0, x: 24 },
  animate: { opacity: 1, x: 0, transition: { duration: 0.28, ease: [0.16, 1, 0.3, 1] } },
  exit: { opacity: 0, x: -12, transition: { duration: 0.18 } },
}

const admin = {
  initial: { opacity: 0, y: 6 },
  animate: { opacity: 1, y: 0, transition: { duration: 0.22, ease: [0.16, 1, 0.3, 1] } },
  exit: { opacity: 0, transition: { duration: 0.14 } },
}

export function PageTransition({ pathname, children }: { pathname: string; children: ReactNode }) {
  const reduced = useReducedMotion()
  const isAdmin = pathname.startsWith('/admin')
  const isStack =
    pathname.startsWith('/sos') ||
    pathname.startsWith('/facility/') ||
    pathname.startsWith('/saved/') ||
    (pathname.startsWith('/assistance/') && pathname !== '/assistance')
  const variants = reduced ? { initial: { opacity: 0 }, animate: { opacity: 1 }, exit: { opacity: 0 } } : isAdmin ? admin : isStack ? stack : tab
  return (
    <motion.div key={pathname} variants={variants} initial="initial" animate="animate" exit="exit" className="min-h-dvh">
      {children}
    </motion.div>
  )
}
