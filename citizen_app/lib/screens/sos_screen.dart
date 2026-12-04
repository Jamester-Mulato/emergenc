import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({
    super.key,
    required this.onBack,
    required this.onOpenCpr,
    required this.onOpenDirections,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenCpr;
  final VoidCallback onOpenDirections;

  @override
  Widget build(BuildContext context) {
    return EcShell(
      title: 'SOS Dispatch',
      subtitle: 'Pasig Health Network',
      onBack: onBack,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: EcColors.errorContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Symbols.warning, size: 18, color: EcColors.error, fill: 1),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Direct Dial Only • Not GPS Tracked',
                    style: EcType.labelMd.copyWith(fontSize: 11, color: EcColors.error),
                  ),
                ),
                const EcPill(label: 'Live', tone: EcTone.red, dot: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: EcColors.error,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Color(0x3DDC2626), blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'EMERGENCY VOICE LINE • 24/7 FREE',
                  style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white.withValues(alpha: 0.8), letterSpacing: 0.7),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Symbols.call, size: 26, color: Colors.white, fill: 1),
                    const SizedBox(width: 7),
                    Text(
                      '911',
                      style: EcType.headlineXl.copyWith(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Tap for Immediate Rescue',
                  style: EcType.labelMd.copyWith(fontSize: 11, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          EcPrimaryButton(
            label: 'Pasig Rescue (02) 8643-0000',
            icon: Symbols.domain,
            height: 46,
            background: EcColors.surfaceHigh,
            foreground: EcColors.onSurface,
            onTap: () {},
          ),
          const SizedBox(height: 14),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(13),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Symbols.local_hospital, size: 19, color: EcColors.error, fill: 1),
                    const SizedBox(width: 6),
                    Text('Nearest ER Beacon', style: EcType.headlineSm.copyWith(fontSize: 15)),
                    const Spacer(),
                    const EcPill(label: 'Open • Ready', tone: EcTone.green, dot: true),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Pasig City General', style: EcType.headlineSm.copyWith(fontSize: 15)),
                    const Spacer(),
                    Text('1.2 km • 4m', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
                  ],
                ),
                Text('Trauma Bay Direct Entrance', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: EcPrimaryButton(
                        label: 'Route ER',
                        icon: Symbols.directions,
                        height: 42,
                        onTap: onOpenDirections,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: EcPrimaryButton(
                        label: 'Call Triage',
                        icon: Symbols.call,
                        height: 42,
                        background: EcColors.surfaceHigh,
                        foreground: EcColors.onSurface,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          EcCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            color: EcColors.primary,
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Symbols.cardiology, size: 19, color: EcColors.secondaryContainer, fill: 1),
                    const SizedBox(width: 6),
                    Text(
                      'CPR Pacer',
                      style: EcType.headlineSm.copyWith(fontSize: 15, color: Colors.white),
                    ),
                    const Spacer(),
                    const EcPill(label: 'Offline', tone: EcTone.lime, icon: Symbols.offline_bolt),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Symbols.music_note, size: 16, color: EcColors.onPrimaryContainer, fill: 1),
                    const SizedBox(width: 5),
                    Text(
                      '100-120 BPM Beat',
                      style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onPrimaryContainer),
                    ),
                    const Spacer(),
                    Text(
                      '110 BPM',
                      style: EcType.headlineSm.copyWith(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _beatBar(0.7),
                    const SizedBox(width: 4),
                    _beatBar(0.9),
                    const SizedBox(width: 4),
                    _beatBar(0.5),
                    const SizedBox(width: 8),
                    EcPrimaryButton(
                      label: 'Start Beat',
                      icon: Symbols.play_arrow,
                      height: 34,
                      expand: false,
                      background: EcColors.secondaryContainer,
                      foreground: EcColors.onSecondaryContainer,
                      onTap: onOpenCpr,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: _CprStep('1', 'Check Response', 'Tap shoulders')),
              SizedBox(width: 6),
              Expanded(child: _CprStep('2', 'Call 911 & AED', 'Speaker active')),
              SizedBox(width: 6),
              Expanded(child: _CprStep('3', '30 Compressions', 'Hard & fast 2"')),
              SizedBox(width: 6),
              Expanded(child: _CprStep('4', '2 Breaths', 'Chest rise')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Offline Emergency Guidance', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              const EcPill(label: 'v4.2', tone: EcTone.green, icon: Symbols.verified),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Medical Board Reviewed • Immediate Action Protocols',
            style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
          ),
          const SizedBox(height: 9),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 7,
            crossAxisSpacing: 7,
            childAspectRatio: 2.6,
            children: [
              for (final item in EcData.emergencyGuidance)
                _GuidanceTile(
                  icon: _symbol(item.$1),
                  tone: item.$2,
                  title: item.$3,
                  detail: item.$4,
                  onTap: item.$3 == 'No Breath' ? onOpenCpr : () {},
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Symbols.health_and_safety, size: 15, color: EcColors.muted, fill: 1),
              const SizedBox(width: 4),
              Text(
                'Pasig Health & Philippine Red Cross Approved',
                style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _beatBar(double factor) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: SizedBox(
          height: 8,
          child: Stack(
            children: [
              Container(color: Colors.white.withValues(alpha: 0.16)),
              FractionallySizedBox(
                widthFactor: factor,
                child: Container(color: EcColors.secondaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _symbol(String name) => switch (name) {
        'cardiology' => Symbols.cardiology,
        'bloodtype' => Symbols.bloodtype,
        'air' => Symbols.air,
        'ecg_heart' => Symbols.ecg_heart,
        'psychology' => Symbols.psychology,
        'mode_heat' => Symbols.mode_heat,
        _ => Symbols.medical_services,
      };
}

class _CprStep extends StatelessWidget {
  const _CprStep(this.number, this.title, this.detail);
  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: EcColors.primary, shape: BoxShape.circle),
            child: Text(
              number,
              style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.onSurface)),
          Text(detail, textAlign: TextAlign.center, style: EcType.labelSm.copyWith(fontSize: 7, color: EcColors.muted)),
        ],
      ),
    );
  }
}

class _GuidanceTile extends StatelessWidget {
  const _GuidanceTile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String tone;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final critical = tone.toLowerCase() == 'critical';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: EcColors.surfaceLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: EcColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: critical ? EcColors.error : EcColors.secondary, fill: 1),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tone,
                    style: EcType.labelSm.copyWith(
                      fontSize: 8,
                      color: critical ? EcColors.error : EcColors.secondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(title, style: EcType.headlineSm.copyWith(fontSize: 10, fontWeight: FontWeight.w700)),
                  Text(detail, style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
