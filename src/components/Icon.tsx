import clsx from 'clsx'

type IconProps = {
  name: string
  size?: number | string
  fill?: boolean | number
  weight?: number
  grade?: number
  className?: string
  label?: string
}

export function Icon({ name, size = 24, fill = false, weight = 400, grade = 0, className, label }: IconProps) {
  return (
    <span
      className={clsx('material-symbols-outlined shrink-0', className)}
      style={{
        fontSize: size,
        fontVariationSettings: `'FILL' ${fill ? 1 : 0}, 'wght' ${weight}, 'GRAD' ${grade}, 'opsz' 24`,
      }}
      aria-hidden={label ? undefined : true}
      aria-label={label}
      role={label ? 'img' : undefined}
    >
      {name}
    </span>
  )
}
