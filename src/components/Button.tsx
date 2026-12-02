import clsx from 'clsx'
import { motion } from 'framer-motion'
import type { ReactNode } from 'react'
import { Link } from 'react-router-dom'

const variants = {
  primary: 'bg-primary-container text-white shadow-[0_8px_20px_-8px_rgba(10,107,61,.55)] hover:bg-primary-pressed',
  secondary: 'bg-white text-on-surface border border-hairline hover:bg-surface-container-low shadow-tier1',
  emergency: 'bg-emergency text-white shadow-[0_8px_20px_-8px_rgba(220,38,38,.5)] hover:bg-emergency-pressed',
  lime: 'bg-tertiary-fixed text-ink hover:bg-lime-pressed',
  ghost: 'bg-transparent text-primary-container hover:bg-primary-container/5',
  dark: 'bg-ink text-white hover:bg-ink-raised',
}

const sizes = {
  sm: 'h-11 px-3 text-label-md rounded-xl gap-1.5',
  md: 'h-12 px-4 text-label-lg rounded-2xl gap-2',
  lg: 'h-[52px] px-5 text-label-lg rounded-2xl gap-2',
}

type Common = {
  children: ReactNode
  variant?: keyof typeof variants
  size?: keyof typeof sizes
  icon?: string
  iconRight?: string
  full?: boolean
  className?: string
}

type ButtonProps = Common & {
  onClick?: () => void
  disabled?: boolean
  type?: 'button' | 'submit' | 'reset'
  ariaLabel?: string
}

export function Button({ children, variant = 'primary', size = 'lg', icon, iconRight, full, className, onClick, disabled, type = 'button', ariaLabel }: ButtonProps) {
  return (
    <motion.button
      whileTap={{ scale: 0.97 }}
      type={type}
      onClick={onClick}
      disabled={disabled}
      aria-label={ariaLabel}
      className={clsx(
        'inline-flex select-none items-center justify-center font-body font-semibold transition-colors focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50',
        variants[variant],
        sizes[size],
        full && 'w-full',
        className,
      )}
    >
      {icon && <span className="material-symbols-outlined text-[20px]" style={{ fontVariationSettings: "'FILL' 1" }}>{icon}</span>}
      <span className="truncate">{children}</span>
      {iconRight && <span className="material-symbols-outlined text-[18px]">{iconRight}</span>}
    </motion.button>
  )
}

type LinkButtonProps = Common & {
  to: string
  ariaLabel?: string
  onClick?: () => void
}

export function LinkButton({ to, children, variant = 'primary', size = 'lg', icon, iconRight, full, className, ariaLabel }: LinkButtonProps) {
  return (
    <Link
      to={to}
      aria-label={ariaLabel}
      className={clsx(
        'inline-flex select-none items-center justify-center font-body font-semibold transition-colors active:scale-[.97]',
        variants[variant],
        sizes[size],
        full && 'w-full',
        className,
      )}
    >
      {icon && <span className="material-symbols-outlined text-[20px]" style={{ fontVariationSettings: "'FILL' 1" }}>{icon}</span>}
      <span className="truncate">{children}</span>
      {iconRight && <span className="material-symbols-outlined text-[18px]">{iconRight}</span>}
    </Link>
  )
}
