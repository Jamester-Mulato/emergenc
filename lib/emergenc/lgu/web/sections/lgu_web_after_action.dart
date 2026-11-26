import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';
import 'section_kit.dart';

class LguWebAfterActionScreen extends StatefulWidget {
  const LguWebAfterActionScreen({super.key});

  @override
  State<LguWebAfterActionScreen> createState() =>
      _LguWebAfterActionScreenState();
}

class _LguWebAfterActionScreenState extends State<LguWebAfterActionScreen> {
  String _incident = 'Flood · Bay-ang';
  final Set<String> _lessons = {'Radio clarity'};

  static const _incidents = [
    'Flood · Bay-ang',
    'Fire · Poblacion 2',
    'Typhoon drill',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      children: [
        WebPageHero(
          eyebrow: 'After-action',
          title: 'After the response,\nthe honest report.',
          subtitle:
              'What happened, what held, what slipped. A calm review that '
              'ends in a short list of changes — not a wall of blame.',
          chips: [
            const LguWebChip(
              label: 'DRAFT',
              color: EcColors.emerald900,
              soft: Colors.white,
              fontSize: 8,
            ),
            const LguWebChip(
              label: 'SAMPLE INCIDENT',
              color: EcColors.emerald900,
              soft: EcColors.lime,
              fontSize: 7.5,
            ),
            WebDot(color: EcColors.lime, size: 8),
          ],
          actions: [
            WebHeroAction(
              label: 'Continue draft',
              icon: Icons.edit_note_rounded,
              lime: true,
              onTap: () => ecSnack(context, 'Sample draft opened.'),
            ),
            WebHeroAction(
              label: 'Export PDF',
              icon: Icons.picture_as_pdf_rounded,
              onTap: () => ecSnack(context, 'Sample PDF export queued.'),
            ),
            WebHeroAction(
              label: 'Share with EOC',
              icon: Icons.ios_share_rounded,
              onTap: () => ecSnack(context, 'Sample share sheet opened.'),
            ),
          ],
          metric: '91%',
          metricLabel: 'closure quality',
          metricCaption: 'Sample score · 5 lessons logged',
          lottie: 'check',
        ),
        const SizedBox(height: 12),
        const WebMetricRow(
          metrics: [
            WebMetric(
              label: 'First acknowledgment',
              value: '3m 12s',
              icon: Icons.timer_outlined,
              caption: 'Target was 5 minutes · sample',
              spark: [6.2, 5.8, 5.1, 4.6, 4.2, 3.6, 3.2],
            ),
            WebMetric(
              label: 'Dispatch',
              value: '7m 40s',
              icon: Icons.local_shipping_rounded,
              caption: 'CDRRMO + BFP together',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
            WebMetric(
              label: 'Scene clear',
              value: '4h 20m',
              icon: Icons.task_alt_rounded,
              caption: 'Water receded · sample',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
            WebMetric(
              label: 'Families served',
              value: '58',
              icon: Icons.groups_rounded,
              caption: 'All placed in sample shelters',
              color: EcColors.emerald700,
            ),
            WebMetric(
              label: 'Lessons logged',
              value: '5',
              icon: Icons.school_rounded,
              caption: '3 accepted · 2 still open',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        WebPanel(
          title: 'Incident summary',
          meta: 'Sample review · edited by EOC lead',
          trailing: WebSegmented(
            options: _incidents,
            value: _incident,
            onChanged: (value) => setState(() => _incident = value),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 1000;
              final summary = _SummaryCard(incident: _incident);
              const timeline = _TimelinePanel();
              if (narrow) {
                return Column(
                  children: [summary, const SizedBox(height: 10), timeline],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: summary),
                  const SizedBox(width: 10),
                  const Expanded(flex: 2, child: timeline),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            final score = const _ScorePanel();
            final lessons = _LessonPanel(
              lessons: _lessons,
              onToggle: (value) => setState(() {
                _lessons.contains(value)
                    ? _lessons.remove(value)
                    : _lessons.add(value);
              }),
            );
            const actions = _ActionList();
            if (narrow) {
              return Column(
                children: [
                  score,
                  const SizedBox(height: 10),
                  lessons,
                  const SizedBox(height: 10),
                  actions,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: score),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: lessons),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: actions),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            const attendees = _AttendeesPanel();
            const signoff = _SignOffPanel();
            if (narrow) {
              return const Column(
                children: [attendees, SizedBox(height: 10), signoff],
              );
            }
            return const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: attendees),
                SizedBox(width: 10),
                Expanded(flex: 2, child: signoff),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        const WebNote(
          text:
              'A design sample. The incident, people and numbers are invented. '
              'Nothing is filed with a real office.',
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.incident});

  final String incident;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF042416), Color(0xFF073A24), Color(0xFF0E6B40)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'INCIDENT',
                style: EcTheme.eyebrow.copyWith(
                  fontSize: 8,
                  color: EcColors.lime,
                ),
              ),
              const Spacer(),
              const LguWebChip(
                label: 'CLOSED',
                color: EcColors.emerald900,
                soft: EcColors.lime,
                fontSize: 7.5,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            incident,
            style: EcTheme.h3.copyWith(fontSize: 18, color: Colors.white),
          ),
          const SizedBox(height: 3),
          Text(
            'Opened 14:02 · closed 18:22 · sample incident',
            style: EcTheme.tiny.copyWith(
              fontSize: 8.5,
              color: EcColors.heroMuted,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            ),
            child: Text(
              'Heavy rain raised the Agusan river beside Bay-ang. Three sample '
              'households reported water at the door within 12 minutes. CDRRMO '
              'and the barangay DRRM moved 58 people to two shelters. No sample '
              'injuries were recorded.',
              style: EcTheme.small.copyWith(
                fontSize: 9,
                height: 1.55,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: const [
              Expanded(
                child: _MiniFact(label: 'Offices', value: '4'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _MiniFact(label: 'Reports linked', value: '9'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _MiniFact(label: 'Shelters', value: '2'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _MiniFact(label: 'Injuries', value: '0'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniFact extends StatelessWidget {
  const _MiniFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(fontSize: 17, color: Colors.white),
        ),
        Text(
          label,
          style: EcTheme.tiny.copyWith(fontSize: 7, color: EcColors.heroMuted),
        ),
      ],
    );
  }
}

class _TimelinePanel extends StatelessWidget {
  const _TimelinePanel();

  static const _events = [
    ('14:02', 'First sample report', 'SMS · water at the door', EcColors.sos),
    ('14:05', 'Acknowledged', 'Barangay DRRM desk', EcColors.emerald700),
    ('14:12', 'CDRRMO dispatched', 'Rescue boat + 2 crews', EcColors.blue800),
    ('15:04', 'Shelters opened', 'Bay-ang + Sanghan', EcColors.violet),
    ('18:22', 'Case closed', 'Water receded · sample', EcColors.emerald700),
  ];

  @override
  Widget build(BuildContext context) {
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
          Text(
            'RESPONSE TIMELINE',
            style: EcTheme.eyebrow.copyWith(fontSize: 7.5),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _events.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        color: _events[i].$4,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i != _events.length - 1)
                      Container(
                        width: 1.5,
                        height: 26,
                        color: EcColors.hairline,
                      ),
                  ],
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == _events.length - 1 ? 0 : 5,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _events[i].$2,
                                style: EcTheme.smallStrong.copyWith(
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            Text(
                              _events[i].$1,
                              style: EcTheme.number.copyWith(
                                fontSize: 8.5,
                                color: EcColors.muted,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _events[i].$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 7.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Response score',
      meta: 'Sample rubric',
      trailing: const WebTag(label: '91/100', color: EcColors.emerald700),
      child: Column(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CustomPaint(
                    painter: WebRingPainter(
                      value: .91,
                      color: EcColors.emerald600,
                      track: EcColors.mint,
                      stroke: 9,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '91',
                      style: EcTheme.number.copyWith(
                        fontSize: 28,
                        color: EcColors.ink,
                      ),
                    ),
                    Text('SAMPLE', style: EcTheme.tiny.copyWith(fontSize: 7)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const WebMeter(
            label: 'Speed',
            value: .94,
            caption: 'First acknowledgment inside target',
          ),
          const SizedBox(height: 7),
          const WebMeter(
            label: 'Coordination',
            value: .88,
            caption: '4 offices, one shared sample log',
            color: EcColors.blue800,
          ),
          const SizedBox(height: 7),
          const WebMeter(
            label: 'Communication',
            value: .82,
            caption: 'Barangay relay missed two streets',
            color: EcColors.amber800,
          ),
          const SizedBox(height: 7),
          const WebMeter(
            label: 'Documentation',
            value: .96,
            caption: 'All sample actions have a timestamp',
            color: EcColors.violet,
          ),
        ],
      ),
    );
  }
}

class _LessonPanel extends StatelessWidget {
  const _LessonPanel({required this.lessons, required this.onToggle});

  final Set<String> lessons;
  final ValueChanged<String> onToggle;

  static const _items = [
    (
      'Radio clarity',
      'Two sample transmissions were repeated because the desk used different landmarks.',
    ),
    (
      'Barangay relay coverage',
      'Two streets did not receive the sample advisory inside the first hour.',
    ),
    (
      'Shelter intake form',
      'The paper form duplicated work already done by the desk.',
    ),
    ('Boat staging', 'The second sample boat was staged 18 minutes late.'),
    (
      'Night shift handover',
      'The incoming lead needed a cleaner one-page summary.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Lessons',
      meta: '${lessons.length} accepted of ${_items.length} · sample',
      trailing: const WebTag(
        label: 'REVIEW',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        children: [
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: EcPressable(
                onTap: () => onToggle(item.$1),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: EcMotion.fast,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: lessons.contains(item.$1)
                            ? EcColors.emerald700
                            : Colors.white,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: lessons.contains(item.$1)
                              ? EcColors.emerald700
                              : EcColors.borderStrong,
                        ),
                      ),
                      child: lessons.contains(item.$1)
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                          ),
                          Text(
                            item.$2,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 8,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const WebNote(
            icon: Icons.school_outlined,
            text: 'Accepting a lesson only marks it for the sample improvement plan.',
          ),
        ],
      ),
    );
  }
}

class _ActionList extends StatelessWidget {
  const _ActionList();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'What changes next',
      meta: 'Owner and sample due date',
      trailing: const WebTag(
        label: '3 ACTIONS',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
      ),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.campaign_rounded,
            title: 'Standard landmark script',
            subtitle: 'Owner: EOC lead · due Friday · sample',
            dense: true,
            trailing: WebTag(
              label: 'OPEN',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.groups_rounded,
            title: 'Add two barangay relay leads',
            subtitle: 'Owner: Barangay DRRM · due next week',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
            trailing: WebTag(
              label: 'OPEN',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.description_rounded,
            title: 'One-page shift handover',
            subtitle: 'Owner: CDRRMO · accepted sample',
            color: EcColors.emerald700,
            dense: true,
            trailing: WebTag(label: 'DONE', color: EcColors.emerald700),
          ),
          SizedBox(height: 9),
          WebMeter(
            label: 'Action completion',
            value: .67,
            caption: '2 of 3 sample actions done or scheduled',
            color: EcColors.emerald600,
          ),
          SizedBox(height: 9),
          WebNote(
            icon: Icons.schedule_rounded,
            text: 'Next sample review is booked for Monday 09:00.',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
        ],
      ),
    );
  }
}

class _AttendeesPanel extends StatelessWidget {
  const _AttendeesPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Participating desks',
      meta: 'Sample attendance',
      trailing: const WebTag(
        label: '4 OFFICES',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
      ),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.crisis_alert_rounded,
            title: 'CDRRMO Cabadbaran',
            subtitle: 'Incident lead · 7 sample responders',
            color: EcColors.emerald700,
            dense: true,
            trailing: WebTag(label: 'LEAD', color: EcColors.emerald700),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.groups_rounded,
            title: 'Barangay DRRM · Bay-ang',
            subtitle: 'First acknowledgment · 4 sample responders',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
            trailing: WebTag(
              label: 'FIRST',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.local_fire_department_rounded,
            title: 'BFP Cabadbaran',
            subtitle: 'Support · 2 sample units',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            dense: true,
            trailing: WebTag(
              label: 'SUPPORT',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
          ),
          SizedBox(height: 7),
          WebRowTile(
            icon: Icons.medical_services_rounded,
            title: 'City Health Office',
            subtitle: 'Standby · 1 sample ambulance',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
            trailing: WebTag(
              label: 'STANDBY',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignOffPanel extends StatelessWidget {
  const _SignOffPanel();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Sign-off',
      meta: 'Two sample reviewers',
      trailing: const WebTag(
        label: 'PENDING',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WebRowTile(
            icon: Icons.badge_rounded,
            title: 'R. Cabahug · EOC lead',
            subtitle: 'Signed 19:04 · sample',
            dense: true,
            trailing: WebTag(label: 'SIGNED', color: EcColors.emerald700),
          ),
          const SizedBox(height: 7),
          const WebRowTile(
            icon: Icons.badge_outlined,
            title: 'Engr. L. Atega · CDRRMO',
            subtitle: 'Awaiting sample review',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            dense: true,
            trailing: WebTag(
              label: 'WAITING',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Request review',
              icon: Icons.send_rounded,
              primary: true,
              onPressed: () => ecSnack(context, 'Sample review request sent.'),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Add note',
              icon: Icons.edit_rounded,
              onPressed: () => ecSnack(context, 'Sample note composer opened.'),
            ),
          ),
        ],
      ),
    );
  }
}
