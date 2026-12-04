import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../map_art.dart';
import '../theme.dart';
import '../widgets.dart';

class DirectionsScreen extends StatelessWidget {
  const DirectionsScreen({
    super.key,
    required this.onBack,
    required this.onOpenSos,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenSos;

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'Facility Details',
      subtitle: 'Pasig Health Network',
      onBack: onBack,
      onSos: onOpenSos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Row(
            children: [
              const EcPill(label: 'Verified LGU Route', tone: EcTone.green, icon: Symbols.verified),
              const SizedBox(width: 6),
              const EcPill(label: 'Live Traffic Cache', tone: EcTone.gray, icon: Symbols.sync),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(
                child: _QuickDial(
                  icon: Symbols.e911_emergency,
                  title: 'Pasig Rescue',
                  detail: '8643-0000',
                  danger: true,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _QuickDial(
                  icon: Symbols.local_hospital,
                  title: 'ER Triage',
                  detail: 'Loc. 101 • Gate 2',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _QuickDial(
                  icon: Symbols.contact_emergency,
                  title: 'ICE Mom',
                  detail: 'Emergency',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 280,
              child: Stack(
                children: [
                  const Positioned.fill(child: EcMapArt(variant: EcMapVariant.route)),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: EcShadow.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.block, size: 13, color: EcColors.error, fill: 1),
                          const SizedBox(width: 4),
                          Text('Main Lobby Closed', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.error)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: EcColors.primary,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: EcShadow.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.medical_services, size: 13, color: EcColors.secondaryContainer, fill: 1),
                          const SizedBox(width: 4),
                          Text(
                            'ER TRAUMA BAY',
                            style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: EcShadow.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.my_location, size: 13, color: EcColors.secondary, fill: 1),
                          const SizedBox(width: 4),
                          Text('14.5782° N, 121.0874° E', style: EcType.labelSm.copyWith(fontSize: 8)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: EcColors.surfaceLowest.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: EcShadow.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Symbols.sensor_door, size: 13, color: EcColors.secondary, fill: 1),
                          const SizedBox(width: 4),
                          Text('West Gate • Gate 2', style: EcType.labelSm.copyWith(fontSize: 8)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          EcCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            color: EcColors.surfaceLow,
            child: Row(
              children: [
                const Icon(Symbols.priority_high, size: 17, color: EcColors.error, fill: 1),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Enter Eusebio Ave West Gate (Gate 2) Only',
                    style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.error, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('Approach Steps', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Text('4 Visual Steps', style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 8),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < EcData.routeSteps.length; i++)
                  _StepRow(
                    icon: _stepIcon(EcData.routeSteps[i].$1),
                    distance: EcData.routeSteps[i].$2,
                    title: EcData.routeSteps[i].$3,
                    detail: EcData.routeSteps[i].$4,
                    last: i == EcData.routeSteps.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EcPrimaryButton(
                  label: 'Maps / Waze',
                  icon: Symbols.open_in_new,
                  height: 46,
                  background: EcColors.surfaceHigh,
                  foreground: EcColors.onSurface,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EcPrimaryButton(
                  label: 'Start Guidance',
                  icon: Symbols.navigation,
                  height: 46,
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          EcCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            color: EcColors.errorContainer.withValues(alpha: 0.45),
            child: Row(
              children: [
                const Icon(Symbols.e911_emergency, size: 18, color: EcColors.error, fill: 1),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Patient condition worsening on road?',
                    style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.error),
                  ),
                ),
                Text(
                  'Request Pasig Ambulance (911)',
                  style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.error, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  IconData _stepIcon(String name) => switch (name) {
        'straight' => Symbols.straight,
        'fork_right' => Symbols.fork_right,
        'turn_left' => Symbols.turn_left,
        _ => Symbols.local_hospital,
      };
}

class _QuickDial extends StatelessWidget {
  const _QuickDial({
    required this.icon,
    required this.title,
    required this.detail,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: danger ? EcColors.errorContainer.withValues(alpha: 0.6) : EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: danger ? EcColors.error.withValues(alpha: 0.2) : EcColors.line),
        boxShadow: EcShadow.card,
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: danger ? EcColors.error : EcColors.primary, fill: 1),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcType.labelSm.copyWith(fontSize: 9, color: danger ? EcColors.error : EcColors.onSurface),
          ),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcType.labelSm.copyWith(fontSize: 7.5, color: EcColors.muted),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.icon,
    required this.distance,
    required this.title,
    required this.detail,
    required this.last,
  });

  final IconData icon;
  final String distance;
  final String title;
  final String detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: EcColors.surfaceContainer,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: EcColors.primary, fill: 1),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.onSurface)),
                if (detail.isNotEmpty)
                  Text(detail, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
              ],
            ),
          ),
          Text(distance, style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.secondary)),
        ],
      ),
    );
  }
}
