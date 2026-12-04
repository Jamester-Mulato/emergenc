import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class CprScreen extends StatefulWidget {
  const CprScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<CprScreen> createState() => _CprScreenState();
}

class _CprScreenState extends State<CprScreen> {
  int _age = 0;

  static const _ages = [
    ('Adult', 'Puberty & older', 'Use 2 interlocked hands in center of breastbone.', '2.0 in / 5 cm deep'),
    ('Child', '1 yr to Puberty', 'Use 1 or 2 hands depending on child size.', '2.0 in / About 5 cm'),
    ('Infant', 'Under 1 year', 'Use 2 fingers or 2 thumbs just below nipple line.', '1.5 in / 4 cm deep'),
  ];

  @override
  Widget build(BuildContext context) {
    final age = _ages[_age];
    return EcShell(
      title: 'CPR First Aid Protocol',
      subtitle: 'Pasig Civic Health Network',
      onBack: widget.onBack,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: EcColors.error,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Color(0x33DC2626), blurRadius: 20, offset: Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Symbols.phone_in_talk, size: 20, color: Colors.white, fill: 1),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Call 911 Now', style: EcType.headlineSm.copyWith(fontSize: 16, color: Colors.white)),
                          Text(
                            'Direct Dispatch',
                            style: EcType.labelSm.copyWith(fontSize: 9, color: Colors.white.withValues(alpha: 0.75)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Symbols.call, size: 21, color: Colors.white, fill: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Symbols.local_hospital, size: 16, color: Colors.white, fill: 1),
                    const SizedBox(width: 5),
                    Text('Pasig Rescue (02) 8643-0000', style: EcType.labelSm.copyWith(fontSize: 10, color: Colors.white)),
                    const Spacer(),
                    const EcPill(label: 'Offline Protocol Ready', tone: EcTone.lime, icon: Symbols.offline_bolt),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              EcPill(label: 'LGU-VERIFIED', tone: EcTone.green, icon: Symbols.verified),
              SizedBox(width: 6),
              EcPill(label: 'Medical Board Reviewed v4.2', tone: EcTone.gray),
            ],
          ),
          const SizedBox(height: 8),
          Text('Cardiopulmonary Resuscitation', style: EcType.headlineXl.copyWith(fontSize: 30)),
          const SizedBox(height: 4),
          Text(
            'Verified Oct 2024 • Adult, child, and infant',
            style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.muted),
          ),
          const SizedBox(height: 14),
          EcCard(
            radius: 22,
            padding: const EdgeInsets.all(14),
            color: EcColors.surfaceLowest,
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Pacing Cadence Visualizer', style: EcType.headlineSm.copyWith(fontSize: 15)),
                    const Spacer(),
                    const EcPill(label: "Stayin' Alive 100–120", tone: EcTone.green),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '110',
                      style: EcType.headlineXl.copyWith(fontSize: 38, color: EcColors.primary, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('BPM', style: EcType.labelSm.copyWith(fontSize: 10, color: EcColors.muted)),
                    ),
                    const Spacer(),
                    const EcPill(label: 'Target Rate', tone: EcTone.lime),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < 14; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: Container(
                          height: i.isEven ? 22 : 14,
                          decoration: BoxDecoration(
                            color: i < 9 ? EcColors.secondary : EcColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Symbols.favorite, size: 16, color: EcColors.secondary, fill: 1),
                    const SizedBox(width: 4),
                    Text('PUSH 2.0" (5cm)', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.primary)),
                    const Spacer(),
                    const Icon(Symbols.vertical_align_top, size: 16, color: EcColors.secondary),
                    const SizedBox(width: 4),
                    Text('FULL RECOIL', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.primary)),
                  ],
                ),
                const SizedBox(height: 10),
                EcPrimaryButton(
                  label: 'Start Visual Pacer',
                  icon: Symbols.play_arrow,
                  height: 44,
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('Select Victim Age', style: EcType.headlineSm.copyWith(fontSize: 16)),
              const Spacer(),
              Text('Standardized Depth', style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _ages.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _age = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _age == i ? EcColors.primaryContainer : EcColors.surfaceLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _age == i ? EcColors.primaryContainer : EcColors.line),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _ages[i].$1,
                        style: EcType.labelMd.copyWith(
                          fontSize: 11,
                          color: _age == i ? Colors.white : EcColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          EcCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            color: EcColors.surfaceLow,
            child: Row(
              children: [
                const Icon(Symbols.vertical_align_bottom, size: 22, color: EcColors.secondary, fill: 1),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(age.$2, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.secondary)),
                      Text(age.$3, style: EcType.labelMd.copyWith(fontSize: 10, color: EcColors.onSurface)),
                      Text(age.$4, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Symbols.checklist, size: 18, color: EcColors.primary, fill: 1),
              const SizedBox(width: 5),
              Text('Emergency Action Flow', style: EcType.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              const EcPill(label: 'Rapid Protocol', tone: EcTone.green),
            ],
          ),
          const SizedBox(height: 8),
          for (final section in EcData.cprSections) _SectionCard(section),
          const SizedBox(height: 12),
          EcCard(
            radius: 16,
            padding: const EdgeInsets.all(12),
            color: EcColors.surfaceLow,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Symbols.policy, size: 18, color: EcColors.onSurfaceVariant, fill: 1),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Reviewed and endorsed by the Pasig City Health Department in alignment with Philippine Red Cross and AHA 2024 Guidelines. First aid protocol summaries are intended as quick citizen reference guides and do not replace certified BLS training.',
                    style: EcType.labelSm.copyWith(fontSize: 10, height: 1.45, color: EcColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Symbols.cloud_off, size: 14, color: EcColors.secondary),
              const SizedBox(width: 4),
              Text(
                'Fully available offline • Zero cellular data required',
                style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section);
  final CprSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EcColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: EcColors.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  section.letter,
                  style: EcType.headlineSm.copyWith(fontSize: 12, color: Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                section.verb.toUpperCase(),
                style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.muted),
              ),
            ],
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.title, style: EcType.headlineSm.copyWith(fontSize: 13)),
                const SizedBox(height: 5),
                for (final row in section.rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(_icon(row.$1), size: 15, color: EcColors.secondary, fill: 1),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(row.$2, style: EcType.labelSm.copyWith(fontSize: 9, color: EcColors.onSurface)),
                        ),
                        Flexible(
                          child: Text(
                            row.$3,
                            textAlign: TextAlign.right,
                            style: EcType.labelSm.copyWith(fontSize: 8, color: EcColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _icon(String name) => switch (name) {
        'front_hand' => Symbols.front_hand,
        'airwave' => Symbols.airwave,
        'call' => Symbols.call,
        'floor' => Symbols.floor,
        'health_and_safety' => Symbols.health_and_safety,
        'straighten' => Symbols.straighten,
        'replay' => Symbols.replay,
        'lungs' => Symbols.air,
        'medical_services' => Symbols.medical_services,
        'do_not_disturb' => Symbols.do_not_disturb,
        'cancel' => Symbols.cancel,
        'headset_mic' => Symbols.headset_mic,
        'location' => Symbols.location_on,
        'person' => Symbols.person,
        'ecg_heart' => Symbols.ecg_heart,
        _ => Symbols.circle,
      };
}

