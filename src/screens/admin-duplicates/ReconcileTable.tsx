import { motion } from 'framer-motion'
import { Icon } from '../../components/Icon'
import { duplicateFields } from '../../data/admin'

export type Pick = 'canonical' | 'candidate'

export function ReconcileTable({ picks, onPick }: { picks: Record<string, Pick>; onPick: (field: string, pick: Pick) => void }) {
  return (
    <section className="rounded-2xl border border-hairline bg-white p-4 shadow-tier1">
      <div className="flex items-center gap-2">
        <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-surface-container-low text-primary"><Icon name="rule" size={18} /></span>
        <div className="flex-1">
          <p className="text-[13px] font-bold text-on-surface">Field-by-field reconciliation</p>
          <p className="text-[9px] text-muted">Review how conflict fields will be processed during consolidation.</p>
        </div>
        <span className="rounded-full bg-surface-container px-2 py-1 text-[8px] font-bold text-on-surface-variant">v4</span>
      </div>
      <div className="mt-3 overflow-x-auto">
        <table className="w-full min-w-[720px] text-left">
          <thead><tr className="border-b border-hairline text-[8px] font-bold uppercase tracking-wider text-muted"><th className="py-2 pr-2">Field</th><th className="py-2 pr-2">Canonical</th><th className="py-2 pr-2">Candidate</th><th className="py-2 text-right">Keep</th></tr></thead>
          <tbody className="divide-y divide-hairline">
            {duplicateFields.map((row) => {
              const pick = picks[row.field] ?? 'canonical'
              return (
                <tr key={row.field} className="text-[10px]">
                  <td className="py-2.5 pr-2 font-semibold text-on-surface">{row.field}</td>
                  <td className={`py-2.5 pr-2 ${pick === 'canonical' ? 'font-bold text-primary' : 'text-on-surface-variant'}`}>{row.canonical}{pick === 'canonical' && <motion.span layoutId={`pick-${row.field}`} className="ml-1 inline-block h-1.5 w-1.5 rounded-full bg-verified" />}</td>
                  <td className={`py-2.5 pr-2 ${pick === 'candidate' ? 'font-bold text-primary' : 'text-on-surface-variant'}`}>{row.candidate}{pick === 'candidate' && <motion.span layoutId={`pick-${row.field}`} className="ml-1 inline-block h-1.5 w-1.5 rounded-full bg-verified" />}</td>
                  <td className="py-2.5">
                    <div className="flex justify-end gap-1">
                      {(['canonical', 'candidate'] as Pick[]).map((value) => (
                        <button key={value} type="button" onClick={() => onPick(row.field, value)} aria-pressed={pick === value} className={`rounded-full px-2 py-1 text-[8px] font-bold ${pick === value ? 'bg-primary-container text-white' : 'bg-surface-container text-on-surface-variant'}`}>
                          {value === 'canonical' ? 'A' : 'B'}
                        </button>
                      ))}
                    </div>
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </section>
  )
}
