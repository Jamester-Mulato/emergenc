import { AnimatePresence, motion } from 'framer-motion'
import type { ReactNode } from 'react'
import { useEffect } from 'react'
import { Icon } from './Icon'

type Props = {
  open: boolean
  onClose: () => void
  title?: string
  eyebrow?: string
  children: ReactNode
  tall?: boolean
}

export function BottomSheet({ open, onClose, title, eyebrow, children, tall = false }: Props) {
  useEffect(() => {
    if (!open) return
    const onKey = (event: KeyboardEvent) => event.key === 'Escape' && onClose()
    window.addEventListener('keydown', onKey)
    document.body.style.overflow = 'hidden'
    return () => {
      window.removeEventListener('keydown', onKey)
      document.body.style.overflow = ''
    }
  }, [open, onClose])

  return (
    <AnimatePresence>
      {open && (
        <motion.div
          className="fixed inset-0 z-[80] flex items-end justify-center"
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          role="dialog"
          aria-modal="true"
          aria-label={title ?? 'Sheet'}
        >
          <button type="button" aria-label="Close sheet" className="absolute inset-0 bg-ink/60 backdrop-blur-[2px]" onClick={onClose} />
          <motion.div
            drag="y"
            dragConstraints={{ top: 0, bottom: 0 }}
            dragElastic={{ top: 0, bottom: 0.5 }}
            onDragEnd={(_, info) => info.offset.y > 96 && onClose()}
            initial={{ y: '100%' }}
            animate={{ y: 0 }}
            exit={{ y: '100%' }}
            transition={{ type: 'spring', stiffness: 320, damping: 34 }}
            className={`relative z-10 w-full max-w-[430px] rounded-t-[30px] bg-surface px-5 pb-[max(env(safe-area-inset-bottom),1.25rem)] pt-3 shadow-tier3 lg:max-w-[390px] ${tall ? 'max-h-[88dvh]' : 'max-h-[78dvh]'}`}
          >
            <div className="mx-auto mb-3 h-1.5 w-10 rounded-full bg-outline-variant/60" />
            {(title || eyebrow) && (
              <div className="mb-4 flex items-start gap-3">
                <div className="min-w-0 flex-1">
                  {eyebrow && <p className="text-[9px] font-bold uppercase tracking-[.12em] text-secondary">{eyebrow}</p>}
                  {title && <h2 className="mt-0.5 font-display text-[22px] font-bold tracking-[-.02em] text-on-surface">{title}</h2>}
                </div>
                <button type="button" onClick={onClose} aria-label="Close" className="flex h-9 w-9 items-center justify-center rounded-full bg-surface-container-low text-on-surface-variant">
                  <Icon name="close" size={19} />
                </button>
              </div>
            )}
            <div className="overflow-y-auto">{children}</div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  )
}
