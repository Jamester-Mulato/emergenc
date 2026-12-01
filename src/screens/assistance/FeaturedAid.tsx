import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Icon } from '../../components/Icon'
import { SmartImage } from '../../components/SmartImage'
import { StatusChip } from '../../components/StatusChip'
import type { Programme } from '../../data/programmes'

export const ASSISTANCE_IMAGE =
  'https://lh3.googleusercontent.com/aida-public/AB6AXuCr0RlNeukreOpuZ6ZQRY_4YjnS9OoWESW6CWu0IOZ0ZKBvxg7Jddjnskd5iVwhjfQecyr3KW52PyDm_gwK1YF-G8k5idkQsffnbGBR-C2g1RA2jznxS7ZNzMi3v9ylT8Wh46WHynYTAAqfF36tDTXvZ1VZzviXWui5JQBFqEwDcE6zHbykTdweYd9eZFQxZvHc14q6YgVMhBYHiv9I50W8D0nWtdnVL2myVav-xv4'

export function FeaturedAid({ programme }: { programme: Programme }) {
  return (
    <motion.article
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.4, ease: [0.16, 1, 0.3, 1] }}
      className="overflow-hidden rounded-3xl border border-hairline bg-white shadow-tier2"
    >
      <div className="h-2 bg-tertiary-fixed" />
      <div className="p-5">
        <div className="flex items-center gap-2">
          <StatusChip label="Featured city programme • Active" tone="urgent" dot uppercase className="!text-[8px]" />
          <span className="flex-1" />
          <span className="flex h-7 w-7 items-center justify-center rounded-full bg-surface-container-low text-primary-container">
            <Icon name="verified" size={16} fill />
          </span>
        </div>
        <h2 className="mt-3 text-balance font-display text-[18px] font-bold leading-tight tracking-[-.01em] text-on-surface">{programme.title}</h2>
        <div className="mt-1 flex items-center gap-1.5">
          <Icon name="account_balance" size={15} fill className="text-secondary" />
          <p className="text-[10px] font-medium leading-snug text-on-surface-variant">{programme.agency}</p>
        </div>

        <SmartImage src={ASSISTANCE_IMAGE} alt="Pasig City social welfare desk assisting residents with medical subsidy documents" className="mt-3 h-[128px] rounded-2xl" fallbackIcon="account_balance" fallbackLabel="Pasig CSWDO intake desk" />
        <div className="-mt-[34px] px-3 pb-3">
          <div className="relative flex items-center gap-1.5 rounded-full bg-ink/70 px-2.5 py-1.5 backdrop-blur">
            <Icon name="payments" size={16} fill className="text-secondary-container" />
            <p className="text-[9px] font-semibold text-white">Subsidy ceiling: <span className="tnum font-extrabold">₱50,000</span></p>
            <span className="flex-1" />
            <span className="rounded-full bg-white/20 px-2 py-0.5 text-[8px] font-semibold text-white">Direct Hospital Billing</span>
          </div>
        </div>

        <div className="rounded-2xl bg-surface-container-low p-3.5">
          <div className="flex items-center gap-1.5">
            <Icon name="medical_services" size={15} fill className="text-primary-container" />
            <p className="text-[9px] font-bold uppercase tracking-[.06em] text-primary-container">Core coverage & disbursement</p>
          </div>
          <p className="mt-1.5 text-[11px] leading-relaxed text-on-surface-variant">{programme.summary}</p>
        </div>

        <div className="mt-3 space-y-2">
          <div className="flex items-start gap-2">
            <Icon name="badge" size={16} fill className="mt-0.5 shrink-0 text-primary-container" />
            <p className="text-[10px] leading-snug text-on-surface-variant">{programme.eligibility[0]}</p>
          </div>
          <div className="flex items-start gap-2">
            <Icon name="event_repeat" size={16} fill className="mt-0.5 shrink-0 text-primary-container" />
            <p className="text-[10px] font-medium leading-snug text-on-surface">{programme.cycle} — Ongoing open cycle.</p>
          </div>
        </div>

        <div className="mt-3 flex items-center gap-2">
          <span className="inline-flex items-center gap-1 rounded-full bg-surface-container px-2 py-1 text-[8px] font-semibold text-on-surface-variant">
            <Icon name="check_circle" size={12} fill className="text-verified" />
            {programme.verified}
          </span>
          <span className="flex-1" />
          <span className="text-[8px] text-outline">Ref: {programme.ref}</span>
        </div>

        <Link to={`/assistance/${programme.id}`} className="mt-3 flex h-[52px] w-full items-center justify-center gap-2 rounded-2xl bg-primary-container text-label-lg font-bold text-white shadow-[0_8px_20px_-8px_rgba(10,107,61,.55)] transition-colors hover:bg-primary active:scale-[.98]">
          View full requirements & desk locations
          <Icon name="arrow_forward" size={18} />
        </Link>
      </div>
    </motion.article>
  )
}
