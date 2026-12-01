import { useState } from 'react'
import { Icon } from './Icon'

type Props = {
  src?: string
  alt: string
  className?: string
  fallbackIcon?: string
  fallbackLabel?: string
}

export function SmartImage({ src, alt, className = '', fallbackIcon = 'image', fallbackLabel }: Props) {
  const [state, setState] = useState<'loading' | 'ready' | 'error'>(src ? 'loading' : 'error')
  return (
    <div className={`relative overflow-hidden bg-surface-container ${className}`}>
      {state === 'loading' && <div className="absolute inset-0 skeleton" aria-hidden />}
      {state === 'error' ? (
        <div className="absolute inset-0 flex flex-col items-center justify-center gap-1 bg-gradient-to-br from-surface-container-high via-surface-container to-surface-container-low text-primary-container">
          <Icon name={fallbackIcon} size={34} fill />
          {fallbackLabel && <span className="px-3 text-center text-[10px] font-semibold text-on-surface-variant">{fallbackLabel}</span>}
        </div>
      ) : (
        <img
          src={src}
          alt={alt}
          loading="lazy"
          decoding="async"
          onLoad={() => setState('ready')}
          onError={() => setState('error')}
          className={`h-full w-full object-cover transition-opacity duration-500 ${state === 'ready' ? 'opacity-100' : 'opacity-0'}`}
        />
      )}
    </div>
  )
}
