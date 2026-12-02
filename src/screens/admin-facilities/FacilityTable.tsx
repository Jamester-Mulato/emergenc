import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { Icon } from '../../components/Icon'
import { StatusChip } from '../../components/StatusChip'
import type { AdminFacility } from '../../data/admin'

type Props = {
  rows: AdminFacility[]
  selected: string[]
  onSelect: (id: string) => void
  onSelectAll: () => void
  onTogglePublish: (id: string) => void
  onArchive: (id: string) => void
}

export function FacilityTable({ rows, selected, onSelect, onSelectAll, onTogglePublish, onArchive }: Props) {
  return (
    <div className="overflow-hidden rounded-2xl border border-hairline bg-white shadow-tier1">
      <div className="overflow-x-auto">
        <table className="w-full min-w-[1040px] border-collapse text-left">
          <thead>
            <tr className="border-b border-surface-container bg-surface-container-low text-[10px] font-bold uppercase tracking-wider text-on-surface-variant">
              <th className="w-10 px-3 py-2.5">
                <input type="checkbox" aria-label="Select all facilities" checked={rows.length > 0 && selected.length === rows.length} onChange={onSelectAll} className="h-4 w-4 rounded border-outline accent-primary-container" />
              </th>
              <th className="px-3 py-2.5">Facility / Location</th>
              <th className="px-3 py-2.5">Tier & Ownership</th>
              <th className="px-3 py-2.5">Live Operational Beacon</th>
              <th className="px-3 py-2.5">Verification</th>
              <th className="px-3 py-2.5">Citizen Visibility</th>
              <th className="px-3 py-2.5">Audit Stamp</th>
              <th className="px-3 py-2.5 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-surface-container">
            {rows.map((row, index) => (
              <motion.tr
                key={row.id}
                initial={{ opacity: 0, y: 6 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: Math.min(index * 0.035, 0.28) }}
                className="group text-[12px] text-on-surface transition-colors hover:bg-surface-container-low/60"
              >
                <td className="px-3 py-3">
                  <input type="checkbox" aria-label={`Select ${row.name}`} checked={selected.includes(row.id)} onChange={() => onSelect(row.id)} className="h-4 w-4 rounded border-outline accent-primary-container" />
                </td>
                <td className="px-3 py-3">
                  <div className="flex items-center gap-2.5">
                    <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary"><Icon name="local_hospital" size={21} /></span>
                    <div className="min-w-0">
                      <Link to={`/admin/facilities/${row.id}`} className="block truncate text-[13px] font-bold text-on-surface hover:text-primary">{row.name}</Link>
                      <span className="flex items-center gap-1 text-[10px] text-on-surface-variant"><Icon name="location_on" size={13} className="text-outline" />{row.area}</span>
                    </div>
                  </div>
                </td>
                <td className="px-3 py-3">
                  <p className="text-[11px] font-semibold text-on-surface">{row.ownership}</p>
                  <p className="text-[10px] text-on-surface-variant">{row.level}</p>
                </td>
                <td className="px-3 py-3">
                  <p className="flex items-center gap-1 text-[11px] font-semibold text-on-surface"><span className={`h-1.5 w-1.5 rounded-full ${row.verificationTone === 'emergency' ? 'bg-error' : 'bg-secondary'}`} />{row.beacon}</p>
                  <p className="text-[10px] text-on-surface-variant">{row.beds} • {row.ambulances}</p>
                  <p className="text-[9px] text-outline">Telemetry updated {row.updated}</p>
                </td>
                <td className="px-3 py-3"><StatusChip label={row.verification} tone={row.verificationTone} dot={row.verificationTone === 'verified'} /></td>
                <td className="px-3 py-3">
                  <button type="button" onClick={() => onTogglePublish(row.id)} className={`inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-[9px] font-bold ${row.published ? 'bg-secondary-container/40 text-on-secondary-container' : 'bg-surface-container text-on-surface-variant'}`}>
                    <Icon name={row.published ? 'visibility' : 'visibility_off'} size={12} fill />
                    {row.published ? 'Published' : 'Draft / Hidden'}
                  </button>
                </td>
                <td className="px-3 py-3"><p className="text-[10px] font-semibold text-on-surface">{row.audit}</p><p className="text-[9px] text-outline">{row.id}</p></td>
                <td className="px-3 py-3">
                  <div className="flex justify-end gap-1 opacity-100 lg:opacity-0 lg:transition-opacity lg:group-hover:opacity-100">
                    <Link to={`/admin/facilities/${row.id}`} aria-label={`Edit ${row.name}`} className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container text-on-surface-variant hover:bg-surface-container-high"><Icon name="edit" size={16} /></Link>
                    <button type="button" onClick={() => onTogglePublish(row.id)} aria-label="Toggle visibility" className="flex h-8 w-8 items-center justify-center rounded-lg bg-surface-container text-on-surface-variant hover:bg-surface-container-high"><Icon name="visibility" size={16} /></button>
                    <button type="button" onClick={() => onArchive(row.id)} aria-label={`Archive ${row.name}`} className="flex h-8 w-8 items-center justify-center rounded-lg bg-error-container/40 text-error hover:bg-error-container/70"><Icon name="archive" size={16} /></button>
                  </div>
                </td>
              </motion.tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
