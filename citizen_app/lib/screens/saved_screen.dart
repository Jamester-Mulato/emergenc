import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.onBack,
    required this.onOpenFacility,
    required this.onOpenProgramme,
    required this.onOpenSos,
  });

  final VoidCallback onBack;
  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Programme> onOpenProgramme;
  final VoidCallback onOpenSos;

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'Saved Items Hub',
      subtitle: 'Pasig Civic Health Network',
      onBack: onBack,
      onSos: onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          EcCard(
            radius: 18,
            padding: const EdgeInsets.all(13),
            color: EcColors.surfaceLow,
            child: Row(
              children: [
                const Icon(Symbols.sd_card, size: 20, color: EcColors.primary, fill: 1),
                const SizedBox(width: 7),
                Text('4.8 KB', style: EcType.headlineSm.copyWith(fontSize: 14)),
                const SizedBox(width: 5),
                Text('Encrypted', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
                const Spacer(),
                const Icon(Symbols.sync, size: 14, color: EcColors.secondary),
                const SizedBox(width: 4),
                Text('Mesh: 18m ago', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: EcStat(value: '2', label: 'Facilities', icon: Symbols.local_hospital)),
              SizedBox(width: 8),
              Expanded(child: EcStat(value: '2', label: 'Programmes', icon: Symbols.volunteer_activism)),
              SizedBox(width: 8),
              Expanded(child: EcStat(value: '2', label: 'ICE Contacts', icon: Symbols.contact_emergency)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Priority Triage & Care', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Text('2 pinned', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 8),
          for (final facility in EcData.savedFacilities)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _SavedFacilityCard(
                facility: facility,
                onTap: () => onOpenFacility(facility),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('LGU Subsidies & Benefits', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Text('2 pinned', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 8),
          for (final programme in EcData.savedProgrammes)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _SavedProgrammeCard(
                programme: programme,
                onTap: () => onOpenProgramme(programme),
              ),
            ),
          const SizedBox(height: 8),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Symbols.bolt, size: 17, color: EcColors.error, fill: 1),
                    const SizedBox(width: 5),
                    Text('In Case of Emergency', style: EcType.headlineSm.copyWith(fontSize: 15)),
                    const Spacer(),
                    const EcPill(label: 'Immediate Dial', tone: EcTone.red),
                  ],
                ),
                const SizedBox(height: 7),
                for (final contact in EcData.iceContacts) _SavedContact(contact),
              ],
            ),
          ),
          const SizedBox(height: 12),
          EcCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            color: EcColors.surfaceLow,
            child: Row(
              children: [
                const Icon(Symbols.devices, size: 18, color: EcColors.primary, fill: 1),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Device-Local', style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface)),
                      Row(
                        children: const [
                          Icon(Symbols.enhanced_encryption, size: 12, color: EcColors.secondary),
                          SizedBox(width: 3),
                          Text('Encrypted', style: TextStyle(fontFamily: 'Inter', fontSize: 9, color: EcColors.muted)),
                          SizedBox(width: 8),
                          Icon(Symbols.cloud_off, size: 12, color: EcColors.secondary),
                          SizedBox(width: 3),
                          Text('Zero Cloud', style: TextStyle(fontFamily: 'Inter', fontSize: 9, color: EcColors.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Symbols.delete_sweep, size: 16, color: EcColors.error),
                  label: Text(
                    'Clear All',
                    style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.error),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SavedFacilityCard extends StatelessWidget {
  const _SavedFacilityCard({required this.facility, required this.onTap});
  final Facility facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      radius: 18,
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EcPill(label: 'Open 24/7', tone: EcTone.green, dot: true),
              const Spacer(),
              const Icon(Symbols.bookmark_remove, size: 17, color: EcColors.outline),
            ],
          ),
          const SizedBox(height: 6),
          Text(facility.name, style: EcType.headlineSm.copyWith(fontSize: 16)),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Symbols.near_me, size: 14, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 3),
              Text(facility.distance, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              const SizedBox(width: 8),
              Text(facility.type, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
            ],
          ),
          const Divider(height: 16, color: EcColors.line),
          Row(
            children: [
              Expanded(child: Text(facility.status, style: EcType.labelMd.copyWith(fontSize: 10))),
              _action(Symbols.call),
              const SizedBox(width: 6),
              _action(Symbols.turn_right, filled: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, {bool filled = false}) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: filled ? EcColors.primary : EcColors.surfaceHigh,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 17, color: filled ? Colors.white : EcColors.onSurface, fill: 1),
      );
}

class _SavedProgrammeCard extends StatelessWidget {
  const _SavedProgrammeCard({required this.programme, required this.onTap});
  final Programme programme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      radius: 18,
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcPill(label: programme.status, tone: EcTone.green),
              const Spacer(),
              const Icon(Symbols.bookmark_remove, size: 17, color: EcColors.outline),
            ],
          ),
          const SizedBox(height: 6),
          Text(programme.agency, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
          Text(programme.name, style: EcType.headlineSm.copyWith(fontSize: 15)),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: EcColors.surfaceLow,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(programme.summary, style: EcType.labelSm.copyWith(fontSize: 9, height: 1.4)),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(Symbols.verified, size: 14, color: EcColors.secondary, fill: 1),
              const SizedBox(width: 4),
              Expanded(child: Text(programme.deadline, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted))),
              Text('View Guide', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.secondary)),
              const Icon(Symbols.arrow_forward, size: 13, color: EcColors.secondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedContact extends StatelessWidget {
  const _SavedContact(this.contact);
  final IceContact contact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(contact.icon, size: 17, color: EcColors.secondary, fill: 1),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name, style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface)),
                Text('${contact.relation} • ${contact.number}', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              ],
            ),
          ),
          _small(Symbols.call, EcColors.primary, Colors.white),
          const SizedBox(width: 5),
          _small(Symbols.close, EcColors.surfaceHigh, EcColors.onSurface),
        ],
      ),
    );
  }

  Widget _small(IconData icon, Color background, Color foreground) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 16, color: foreground, fill: 1),
      );
}
