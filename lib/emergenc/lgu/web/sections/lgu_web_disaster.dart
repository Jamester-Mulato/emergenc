import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../lgu_web_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import 'section_kit.dart';

class LguWebDisasterScreen extends StatefulWidget {
  const LguWebDisasterScreen({super.key});

  @override
  State<LguWebDisasterScreen> createState() => _LguWebDisasterScreenState();
}

class _LguWebDisasterScreenState extends State<LguWebDisasterScreen> {
  bool _activated = false;
  String _scenario = 'Typhoon';
  String _level = 'Level 2';
  final Set<String> _checks = {'Shelters opened', 'Radio check'};

  static const _scenarios = ['Typhoon', 'Flood', 'Fire', 'Earthquake'];

  static const _steps = [
    ('Shelters opened', '6 of 7 sample shelters accepting families'),
    ('Radio check', 'All 24 sample desks answered the roll call'),
    ('Backup desks briefed', 'Named backups confirmed for every cluster'),
    ('Public advisory', 'Draft ready · not yet broadcast'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      children: [
        WebPageHero(
          eyebrow: _activated ? 'Emergency operations' : 'Crisis surface',
          title: _activated
              ? 'The city is in\nemergency mode.'
              : 'Ready before\nthe storm.',
          subtitle: _activated
              ? 'Sample EOC is active. Shelters, desks and the broadcast desk are '
                    'coordinated from this page. All figures are demo data.'
              : 'A calm, rehearsed crisis surface. Flip the sample EOC on to see '
                    'shelters, roll call, advisories and deployment in one place.',
          colors: _activated
              ? const [Color(0xFF3B1503), Color(0xFF7A2E05), Color(0xFFB45309)]
              : const [Color(0xFF042416), Color(0xFF073A24), Color(0xFF0E6B40)],
          accent: _activated ? const Color(0xFFFFD27A) : EcColors.lime,
          lottie: _activated ? 'pulse' : 'shield',
          chips: [
            LguWebChip(
              label: _activated ? 'EOC ACTIVE' : 'EOC STANDBY',
              color: _activated ? Colors.white : EcColors.emerald900,
              soft: _activated ? EcColors.sos : Colors.white,
              fontSize: 8,
            ),
            LguWebChip(
              label: 'SAMPLE · DEMO ONLY',
              color: _activated ? Colors.white : EcColors.emerald900,
              soft: Colors.white,
              fontSize: 7.5,
            ),
            WebDot(color: _activated ? EcColors.sos : EcColors.lime, size: 8),
          ],
          actions: [
            WebHeroAction(
              label: _activated ? 'Stand down EOC' : 'Activate EOC',
              icon: _activated
                  ? Icons.power_settings_new_rounded
                  : Icons.crisis_alert_rounded,
              lime: !_activated,
              danger: _activated,
              onTap: () {
                EcHaptics.tap();
                setState(() => _activated = !_activated);
              },
            ),
            WebHeroAction(
              label: 'Broadcast advisory',
              icon: Icons.campaign_rounded,
              onTap: () => _advisory(context),
            ),
            WebHeroAction(
              label: 'Roll call',
              icon: Icons.mic_rounded,
              onTap: () => ecSnack(context, 'Sample radio roll call started.'),
            ),
          ],
          metric: _activated ? 'L3' : 'L2',
          metricLabel: 'alert level',
          metricCaption: _activated
              ? 'Sample escalation · response desks fully staffed'
              : 'Sample readiness · no active emergency',
        ),
        const SizedBox(height: 12),
        const WebMetricRow(
          metrics: [
            WebMetric(
              label: 'Shelters accepting',
              value: '6',
              icon: Icons.home_work_rounded,
              caption: '480 sample family capacity',
              spark: [4, 4, 5, 5, 6, 6, 6],
            ),
            WebMetric(
              label: 'Evacuees placed',
              value: '214',
              icon: Icons.groups_rounded,
              caption: 'Demo families · 92% of planned',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
              delta: '+18',
            ),
            WebMetric(
              label: 'Units deployed',
              value: '18',
              icon: Icons.local_fire_department_rounded,
              caption: 'BFP 6 · CDRRMO 7 · PNP 5',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
            WebMetric(
              label: 'Advisory reach',
              value: '12.4k',
              icon: Icons.campaign_rounded,
              caption: 'Sample SMS + social estimate',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
            WebMetric(
              label: 'Roll call',
              value: '24/24',
              icon: Icons.mic_rounded,
              caption: 'All sample desks answered',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        WebPanel(
          title: 'Scenario',
          meta: 'Design preview · nothing is dispatched',
          trailing: WebSegmented(
            options: _scenarios,
            value: _scenario,
            onChanged: (value) => setState(() => _scenario = value),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 980;
              final console = _ActivationConsole(
                checks: _checks,
                steps: _steps,
                onToggle: (label) => setState(() {
                  _checks.contains(label)
                      ? _checks.remove(label)
                      : _checks.add(label);
                }),
                activated: _activated,
              );
              final dial = _LevelDial(
                level: _level,
                onLevel: (value) => setState(() => _level = value),
                scenario: _scenario,
                activated: _activated,
              );
              if (narrow) {
                return Column(
                  children: [console, const SizedBox(height: 10), dial],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: console),
                  const SizedBox(width: 10),
                  Expanded(flex: 2, child: dial),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            final shelters = const _ShelterPanel();
            final broadcast = _BroadcastPanel(onSend: () => _advisory(context));
            final resources = const _ResourcePanel();
            final ticker = const _RadioTicker();
            if (narrow) {
              return Column(
                children: [
                  shelters,
                  const SizedBox(height: 10),
                  broadcast,
                  const SizedBox(height: 10),
                  resources,
                  const SizedBox(height: 10),
                  ticker,
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: shelters),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: broadcast),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: resources),
                    const SizedBox(width: 10),
                    Expanded(flex: 3, child: ticker),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        const WebNote(
          icon: Icons.verified_user_outlined,
          text:
              'This is a design prototype. Activation, advisories, shelters and '
              'deployment are all sample data. In a real emergency, call 911 first.',
        ),
      ],
    );
  }

  Future<void> _advisory(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.amberSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.campaign_rounded, color: EcColors.amber800),
        ),
        title: const Text('Broadcast sample advisory'),
        content: Text(
          'A $_scenario advisory at $_level would be sent to the sample SMS list, '
          'barangay channels and the public page. No message is actually sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ecSnack(context, 'Sample advisory queued for review.');
            },
            child: const Text('Queue advisory'),
          ),
        ],
      ),
    );
  }
}

class _ActivationConsole extends StatelessWidget {
  const _ActivationConsole({
    required this.checks,
    required this.steps,
    required this.onToggle,
    required this.activated,
  });

  final Set<String> checks;
  final List<(String, String)> steps;
  final ValueChanged<String> onToggle;
  final bool activated;

  @override
  Widget build(BuildContext context) {
    final done = checks.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.checklist_rounded,
                size: 15,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 5),
              Text(
                'ACTIVATION CHECKLIST',
                style: EcTheme.eyebrow.copyWith(fontSize: 8),
              ),
              const Spacer(),
              WebTag(
                label: '$done/${steps.length} READY',
                color: done == steps.length
                    ? EcColors.emerald700
                    : EcColors.amber800,
                soft: done == steps.length ? EcColors.mint : EcColors.amberSoft,
              ),
            ],
          ),
          const SizedBox(height: 9),
          for (var i = 0; i < steps.length; i++) ...[
            _StepRow(
              title: steps[i].$1,
              detail: steps[i].$2,
              done: checks.contains(steps[i].$1),
              onTap: () => onToggle(steps[i].$1),
            ),
            if (i != steps.length - 1)
              const Padding(
                padding: EdgeInsets.only(left: 13),
                child: SizedBox(
                  height: 12,
                  child: VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: EcColors.hairline,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 9),
          WebNote(
            icon: activated
                ? Icons.check_circle_rounded
                : Icons.lock_clock_rounded,
            color: activated ? EcColors.emerald700 : EcColors.amber800,
            soft: activated ? EcColors.mint : EcColors.amberSoft,
            text: activated
                ? 'EOC is active in this sample. The checklist stays editable.'
                : 'The activation button on the hero is the only thing that changes state in this demo.',
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.detail,
    required this.done,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: EcMotion.fast,
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: done ? EcColors.emerald700 : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? EcColors.emerald700 : EcColors.borderStrong,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : const Icon(
                    Icons.circle_outlined,
                    size: 12,
                    color: EcColors.mutedSoft,
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 10,
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done ? EcColors.muted : EcColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(detail, style: EcTheme.tiny.copyWith(fontSize: 8)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelDial extends StatelessWidget {
  const _LevelDial({
    required this.level,
    required this.onLevel,
    required this.scenario,
    required this.activated,
  });

  final String level;
  final ValueChanged<String> onLevel;
  final String scenario;
  final bool activated;

  @override
  Widget build(BuildContext context) {
    final active = activated;
    final value = switch (level) {
      'Level 1' => .2,
      'Level 2' => .4,
      'Level 3' => .6,
      'Level 4' => .8,
      _ => 1.0,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: active
              ? const [Color(0xFF2B1202), Color(0xFF6B2E05)]
              : const [Color(0xFF052E1C), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.speed_rounded,
                size: 15,
                color: active ? const Color(0xFFFFD27A) : EcColors.lime,
              ),
              const SizedBox(width: 5),
              Text(
                'ALERT LEVEL',
                style: EcTheme.eyebrow.copyWith(
                  fontSize: 8,
                  color: active ? const Color(0xFFFFD27A) : EcColors.lime,
                ),
              ),
              const Spacer(),
              LguWebChip(
                label: scenario.toUpperCase(),
                color: Colors.white,
                soft: Colors.white,
                fontSize: 7,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              SizedBox(
                width: 74,
                height: 74,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 74,
                      height: 74,
                      child: CustomPaint(
                        painter: WebRingPainter(
                          value: value,
                          color: active ? EcColors.amber : EcColors.lime,
                          track: Colors.white.withValues(alpha: .14),
                          stroke: 8,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          level.split(' ').last,
                          style: EcTheme.number.copyWith(
                            fontSize: 24,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'OF 5',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 7,
                            color: EcColors.heroMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final option in const [
                      'Level 1',
                      'Level 2',
                      'Level 3',
                      'Level 4',
                      'Level 5',
                    ])
                      EcPressable(
                        onTap: () => onLevel(option),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: option == level
                                ? Colors.white.withValues(alpha: .14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            option,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 8,
                              fontWeight: option == level
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: option == level
                                  ? Colors.white
                                  : EcColors.heroMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            active
                ? 'Level changes are sample-only and do not page anyone.'
                : 'Pick a level to preview how the surface would read.',
            style: EcTheme.tiny.copyWith(
              fontSize: 8,
              height: 1.4,
              color: EcColors.heroMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShelterPanel extends StatelessWidget {
  const _ShelterPanel();

  static const _shelters = [
    ('Poblacion Central School', 86, 120, 'Open', 'Poblacion 2'),
    ('Sanghan Covered Court', 54, 80, 'Open', 'Sanghan'),
    ('Bay-ang Barangay Hall', 38, 60, 'Open', 'Bay-ang'),
    ('Comagascas Gym', 24, 90, 'Open', 'Comagascas'),
    ('Agusan NHS Annex', 12, 80, 'Filling', 'Poblacion 5'),
    ('Cabadbaran SPED Center', 0, 50, 'Standby', 'Poblacion 1'),
  ];

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Shelter capacity',
      meta: 'Sample occupancy · updated 2 min ago',
      trailing: const LguWebChip(
        label: '6 ACCEPTING',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (var i = 0; i < _shelters.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == _shelters.length - 1 ? 0 : 9,
              ),
              child: _ShelterRow(
                name: _shelters[i].$1,
                occupied: _shelters[i].$2,
                capacity: _shelters[i].$3,
                state: _shelters[i].$4,
                place: _shelters[i].$5,
              ),
            ),
        ],
      ),
    );
  }
}

class _ShelterRow extends StatelessWidget {
  const _ShelterRow({
    required this.name,
    required this.occupied,
    required this.capacity,
    required this.state,
    required this.place,
  });

  final String name;
  final int occupied;
  final int capacity;
  final String state;
  final String place;

  @override
  Widget build(BuildContext context) {
    final load = capacity == 0 ? 0.0 : occupied / capacity;
    final color = load > .85
        ? EcColors.sos
        : load > .6
        ? EcColors.amber800
        : EcColors.emerald700;
    final soft = load > .85
        ? EcColors.sosSoft
        : load > .6
        ? EcColors.amberSoft
        : EcColors.mint;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(Icons.home_work_rounded, size: 14, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                    ),
                  ),
                  Text(
                    '$occupied/$capacity',
                    style: EcTheme.number.copyWith(fontSize: 10, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: load,
                  minHeight: 5,
                  backgroundColor: EcColors.mint,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(place, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
                  const Spacer(),
                  WebTag(
                    label: state.toUpperCase(),
                    color: color,
                    soft: soft,
                    fontSize: 6.5,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BroadcastPanel extends StatelessWidget {
  const _BroadcastPanel({required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Broadcast desk',
      meta: 'Draft · sample audience',
      trailing: const WebTag(
        label: 'NOT SENT',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: EcColors.bg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Text(
              '“Sample advisory: households near the Agusan riverbank are asked '
              'to move to the nearest open shelter. Bring water and documents. '
              'Call 911 only for emergencies.”',
              style: EcTheme.small.copyWith(fontSize: 9.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 9),
          const WebMeter(
            label: 'SMS list readiness',
            value: .92,
            caption: '12,400 of 13,500 sample numbers verified',
          ),
          const SizedBox(height: 8),
          const WebMeter(
            label: 'Barangay relay readiness',
            value: .75,
            caption: '15 of 20 sample barangay channels connected',
            color: EcColors.amber800,
          ),
          const SizedBox(height: 9),
          Row(
            children: const [
              WebTag(
                label: 'SMS',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
              ),
              SizedBox(width: 4),
              WebTag(
                label: 'RADIO',
                color: EcColors.violet,
                soft: EcColors.violetSoft,
              ),
              SizedBox(width: 4),
              WebTag(label: 'PUBLIC PAGE', color: EcColors.emerald700),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Review draft',
              icon: Icons.campaign_rounded,
              primary: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourcePanel extends StatelessWidget {
  const _ResourcePanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Deployment',
      meta: 'Sample units by desk',
      trailing: const WebTag(
        label: '18 UNITS',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
      ),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.local_fire_department_rounded,
            title: 'BFP Cabadbaran',
            subtitle: '6 units · 2 pumping · 1 rescue tender',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            trailing: WebTag(
              label: 'ON SCENE',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
            dense: true,
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.health_and_safety_rounded,
            title: 'CDRRMO',
            subtitle: '7 units · 3 ambulances · 2 rescue boats',
            color: EcColors.emerald700,
            dense: true,
            trailing: WebTag(label: 'STAGED', color: EcColors.emerald700),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.shield_rounded,
            title: 'PNP Cabadbaran',
            subtitle: '5 units · traffic and evacuation support',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
            trailing: WebTag(
              label: 'PATROL',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
          ),
          SizedBox(height: 8),
          WebMeter(
            label: 'Fuel and relief buffer',
            value: .64,
            caption: 'Sample stock · resupply in 6 hours',
            color: EcColors.amber800,
          ),
        ],
      ),
    );
  }
}

class _RadioTicker extends StatefulWidget {
  const _RadioTicker();

  @override
  State<_RadioTicker> createState() => _RadioTickerState();
}

class _RadioTickerState extends State<_RadioTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _transmissions = [
    ('BFP-2', 'Sanghan · pumping station primed, water level stable.', '2m'),
    ('CDRRMO-1', 'Bay-ang bridge passable to light vehicles only.', '4m'),
    (
      'PNP-3',
      'Poblacion 2 · evacuation route clear, two marshals posted.',
      '6m',
    ),
    ('BRGY-7', 'Comagascas gym at 24 of 90 sample capacity.', '9m'),
    ('EOC', 'Roll call complete. Next check in 30 minutes.', '12m'),
  ];

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Radio log',
      meta: 'Sample transmissions · newest first',
      trailing: const LguWebChip(
        label: 'LIVE SAMPLE',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        fontSize: 8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: IgnorePointer(
              child: Opacity(
                opacity: .55,
                child: EcLottie('pulse', fill: true),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < _transmissions.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == _transmissions.length - 1 ? 0 : 7,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.mint,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            _transmissions[i].$1,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              color: EcColors.emerald800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _transmissions[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.tiny.copyWith(fontSize: 8.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _transmissions[i].$3,
                          style: EcTheme.tiny.copyWith(fontSize: 7.5),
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
}
