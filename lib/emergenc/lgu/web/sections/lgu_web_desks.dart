import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';
import 'section_kit.dart';

/// The one screen that owns desks and routing. Directory and routing rules
/// belong together: a desk without a rule is a phone number, and a rule without
/// a desk is a dead end.
class LguWebDesksScreen extends StatefulWidget {
  const LguWebDesksScreen({super.key});

  @override
  State<LguWebDesksScreen> createState() => _LguWebDesksScreenState();
}

class _LguWebDesksScreenState extends State<LguWebDesksScreen> {
  String _tab = 'Directory';
  String _filter = 'All';
  String _query = '';
  String _cluster = 'Fire';
  String _severity = 'High';
  final Set<String> _rules = {
    'Auto-escalate on a missed window',
    'Merge duplicate reports',
    'Welfare stays manual',
  };

  static const _tabs = ['Directory', 'Routing'];
  static const _filters = ['All', 'Ready', 'On call', 'Offline'];
  static const _clusters = [
    'Fire',
    'Medical',
    'Disaster',
    'Road',
    'Peace',
    'Welfare',
  ];

  static const _offices = [
    (
      'BFP Cabadbaran',
      'Fire',
      'Insp. R. Salazar',
      'FO1 M. Dumanhog',
      '(085) 818-0911',
      'Ready',
      .62,
      Icons.local_fire_department_rounded,
      EcColors.sos,
      EcColors.sosSoft,
    ),
    (
      'CDRRMO Cabadbaran',
      'Disaster',
      'Engr. L. Atega',
      'R. Cabahug',
      '(085) 818-0911',
      'Ready',
      .48,
      Icons.crisis_alert_rounded,
      EcColors.emerald700,
      EcColors.mint,
    ),
    (
      'City Health Office',
      'Medical',
      'Dr. S. Plaza',
      'N. Bautista, RN',
      '(085) 818-2244',
      'On call',
      .71,
      Icons.medical_services_rounded,
      EcColors.blue800,
      EcColors.blueSoft,
    ),
    (
      'PNP Cabadbaran',
      'Peace',
      'P/Lt. J. Omandam',
      'PO2 K. Lim',
      '(085) 818-1100',
      'Ready',
      .44,
      Icons.shield_rounded,
      EcColors.blue800,
      EcColors.blueSoft,
    ),
    (
      'City Engineering',
      'Road',
      'Engr. P. Gimenez',
      'J. Tagnipez',
      '(085) 818-3311',
      'On call',
      .38,
      Icons.construction_rounded,
      EcColors.amber800,
      EcColors.amberSoft,
    ),
    (
      'CSWDO Cabadbaran',
      'Welfare',
      'Ms. E. Cabrera',
      'A. Manliguez',
      'Restricted · internal',
      'Ready',
      .52,
      Icons.volunteer_activism_rounded,
      EcColors.violet,
      EcColors.violetSoft,
    ),
  ];

  static const _matrix = [
    ('Fire', 'BFP Cabadbaran', 'CDRRMO', '4 min'),
    ('Medical', 'City Health Office', 'RHU Cabadbaran', '5 min'),
    ('Disaster', 'CDRRMO Cabadbaran', 'Barangay DRRM', '3 min'),
    ('Road', 'City Engineering', 'Traffic Management', '10 min'),
    ('Peace', 'PNP Cabadbaran', 'Barangay Peacekeeping', '5 min'),
    ('Welfare', 'CSWDO Cabadbaran', 'PNP WCPD', 'Manual'),
  ];

  static const _simRoutes = {
    'Fire': ('BFP Cabadbaran', 'CDRRMO Cabadbaran', '4 min'),
    'Medical': ('City Health Office', 'RHU Cabadbaran', '5 min'),
    'Disaster': ('CDRRMO Cabadbaran', 'Barangay DRRM', '3 min'),
    'Road': ('City Engineering', 'Traffic Management', '10 min'),
    'Peace': ('PNP Cabadbaran', 'Barangay Peacekeeping', '5 min'),
    'Welfare': ('CSWDO Cabadbaran', 'PNP WCPD', 'Manual'),
  };

  List<
    (
      String,
      String,
      String,
      String,
      String,
      String,
      double,
      IconData,
      Color,
      Color,
    )
  >
  get _visible {
    final query = _query.trim().toLowerCase();
    return _offices.where((office) {
      final matchesFilter = _filter == 'All' || office.$6 == _filter;
      final matchesQuery =
          query.isEmpty ||
          office.$1.toLowerCase().contains(query) ||
          office.$2.toLowerCase().contains(query) ||
          office.$4.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final route = _simRoutes[_cluster]!;
    final visible = _visible;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
      children: [
        WebPageHero(
          eyebrow: 'Desks & rules',
          title: 'One desk owns it.\nA rule catches it.',
          subtitle:
              'The people behind each cluster, and the policy that moves a '
              'report when the first desk cannot answer.',
          chips: [
            const LguWebChip(
              label: '24 DESKS',
              color: EcColors.emerald900,
              soft: Colors.white,
              fontSize: 8,
            ),
            const LguWebChip(
              label: 'SAMPLE DIRECTORY',
              color: EcColors.emerald900,
              soft: EcColors.lime,
              fontSize: 7.5,
            ),
            WebDot(color: EcColors.lime, size: 8),
          ],
          actions: [
            WebHeroAction(
              label: 'Add desk',
              icon: Icons.add_business_rounded,
              lime: true,
              onTap: () => ecSnack(context, 'Sample desk form opened.'),
            ),
            WebHeroAction(
              label: 'Coverage gaps',
              icon: Icons.warning_amber_rounded,
              onTap: () =>
                  ecSnack(context, '2 sample gaps: Traffic, RHU night shift.'),
            ),
            WebHeroAction(
              label: 'Export directory',
              icon: Icons.ios_share_rounded,
              onTap: () => ecSnack(context, 'Sample directory export queued.'),
            ),
          ],
          metric: '21/24',
          metricLabel: 'ready desks',
          metricCaption: '3 on call · 1 offline · sample',
          lottie: 'shield',
        ),
        const SizedBox(height: 14),
        const WebMetricRow(
          metrics: [
            WebMetric(
              label: 'Desks online',
              value: '21',
              icon: Icons.sensors_rounded,
              caption: 'Duty officer signed in',
            ),
            WebMetric(
              label: 'Median response',
              value: '6m 20s',
              icon: Icons.timer_outlined,
              caption: 'First acknowledgment',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
            WebMetric(
              label: 'Backup ready',
              value: '23/24',
              icon: Icons.alt_route_rounded,
              caption: 'One desk without a named backup',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
            WebMetric(
              label: 'Open cases',
              value: '46',
              icon: Icons.inbox_rounded,
              caption: 'Across all sample desks',
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            WebSegmented(
              options: _tabs,
              value: _tab,
              onChanged: (value) => setState(() => _tab = value),
              fontSize: 9.5,
            ),
            Text(
              _tab == 'Directory'
                  ? '${visible.length} of ${_offices.length} sample desks'
                  : '6 sample clusters · one policy',
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: _tab == 'Directory' ? _directory(visible) : _routing(route),
          ),
        ),
        const SizedBox(height: 12),
        const WebNote(
          text:
              'Sample directory and rules. Names, numbers and windows are '
              'invented for this preview. In a real emergency, call 911.',
        ),
      ],
    );
  }

  Widget _directory(
    List<
      (
        String,
        String,
        String,
        String,
        String,
        String,
        double,
        IconData,
        Color,
        Color,
      )
    >
    visible,
  ) {
    return Column(
      children: [
        WebPanel(
          title: 'Directory',
          meta: 'Search by desk, cluster or duty officer',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  WebSegmented(
                    options: _filters,
                    value: _filter,
                    onChanged: (value) => setState(() => _filter = value),
                  ),
                  SizedBox(
                    width: 240,
                    child: WebSearchField(
                      hint: 'Search desk or officer',
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                const WebEmpty(
                  title: 'No desks match that search',
                  body: 'Try another desk name, cluster or duty officer.',
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1100
                        ? 3
                        : constraints.maxWidth >= 720
                        ? 2
                        : 1;
                    final width =
                        (constraints.maxWidth - 12 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final office in visible)
                          SizedBox(
                            width: width,
                            child: _DeskCard(
                              office: office,
                              onCall: () => ecSnack(
                                context,
                                'Calling ${office.$1} (sample).',
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) {
              return const Column(
                children: [
                  _DutyRoster(),
                  SizedBox(height: 12),
                  _CoverageGaps(),
                ],
              );
            }
            return const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _DutyRoster()),
                SizedBox(width: 12),
                Expanded(flex: 2, child: _CoverageGaps()),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _routing((String, String, String) route) {
    return Column(
      children: [
        WebPanel(
          title: 'Cluster routing',
          meta: 'Primary → backup → acknowledgment window',
          trailing: const WebTag(
            label: 'POLICY v3',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
          child: Column(
            children: [
              const _MatrixHeader(),
              const SizedBox(height: 6),
              for (var i = 0; i < _matrix.length; i++) ...[
                _MatrixRow(
                  cluster: _matrix[i].$1,
                  primary: _matrix[i].$2,
                  backup: _matrix[i].$3,
                  window: _matrix[i].$4,
                ),
                if (i != _matrix.length - 1) const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 900) {
              return Column(
                children: [
                  _Simulator(
                    cluster: _cluster,
                    severity: _severity,
                    route: route,
                    onCluster: (value) => setState(() => _cluster = value),
                    onSeverity: (value) => setState(() => _severity = value),
                  ),
                  const SizedBox(height: 12),
                  _RulesPanel(
                    rules: _rules,
                    onToggle: (label) => setState(() {
                      _rules.contains(label)
                          ? _rules.remove(label)
                          : _rules.add(label);
                    }),
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _Simulator(
                    cluster: _cluster,
                    severity: _severity,
                    route: route,
                    onCluster: (value) => setState(() => _cluster = value),
                    onSeverity: (value) => setState(() => _severity = value),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _RulesPanel(
                    rules: _rules,
                    onToggle: (label) => setState(() {
                      _rules.contains(label)
                          ? _rules.remove(label)
                          : _rules.add(label);
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DeskCard extends StatelessWidget {
  const _DeskCard({required this.office, required this.onCall});

  final (
    String,
    String,
    String,
    String,
    String,
    String,
    double,
    IconData,
    Color,
    Color,
  )
  office;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final name = office.$1;
    final cluster = office.$2;
    final head = office.$3;
    final duty = office.$4;
    final hotline = office.$5;
    final state = office.$6;
    final load = office.$7;
    final icon = office.$8;
    final color = office.$9;
    final soft = office.$10;
    final ready = state == 'Ready';
    final offline = state == 'Offline';
    final stateColor = offline
        ? EcColors.sos
        : ready
        ? EcColors.emerald700
        : EcColors.amber800;
    final stateSoft = offline
        ? EcColors.sosSoft
        : ready
        ? EcColors.mint
        : EcColors.amberSoft;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const Spacer(),
              WebTag(
                label: state.toUpperCase(),
                color: stateColor,
                soft: stateSoft,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            '$cluster cluster · $head',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
          const SizedBox(height: 9),
          _DeskLine(icon: Icons.badge_outlined, label: 'Duty', value: duty),
          const SizedBox(height: 4),
          _DeskLine(
            icon: Icons.call_outlined,
            label: 'Hotline',
            value: hotline,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: load,
                    minHeight: 6,
                    backgroundColor: EcColors.mint,
                    valueColor: AlwaysStoppedAnimation(
                      load > .68 ? EcColors.amber800 : EcColors.emerald600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '${(load * 100).round()}% load',
                style: EcTheme.tiny.copyWith(fontSize: 8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Call sample desk',
              icon: Icons.call_rounded,
              onPressed: onCall,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeskLine extends StatelessWidget {
  const _DeskLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: EcColors.muted),
        const SizedBox(width: 5),
        SizedBox(
          width: 44,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: EcColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}

class _DutyRoster extends StatelessWidget {
  const _DutyRoster();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'On duty now',
      meta: 'Day shift · 06:00 to 18:00 · sample',
      trailing: const WebTag(label: '6 SIGNED IN', color: EcColors.emerald700),
      child: Column(
        children: const [
          WebRowTile(
            icon: Icons.crisis_alert_rounded,
            title: 'R. Cabahug',
            subtitle: 'EOC lead · CDRRMO',
            color: EcColors.emerald700,
            dense: true,
            trailing: WebTag(label: 'EOC', color: EcColors.emerald700),
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.local_fire_department_rounded,
            title: 'FO1 M. Dumanhog',
            subtitle: 'Fire desk · BFP',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            dense: true,
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.medical_services_rounded,
            title: 'N. Bautista, RN',
            subtitle: 'Medical desk · City Health',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.shield_rounded,
            title: 'PO2 K. Lim',
            subtitle: 'Peace desk · PNP',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            dense: true,
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.volunteer_activism_rounded,
            title: 'A. Manliguez',
            subtitle: 'Welfare desk · CSWDO',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            dense: true,
          ),
          SizedBox(height: 8),
          WebRowTile(
            icon: Icons.groups_rounded,
            title: 'T. Palanas',
            subtitle: 'Barangay DRRM · Poblacion 2',
            color: EcColors.emerald700,
            dense: true,
          ),
        ],
      ),
    );
  }
}

class _CoverageGaps extends StatelessWidget {
  const _CoverageGaps();

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Coverage gaps',
      meta: 'Sample review list',
      trailing: const WebTag(
        label: '2 OPEN',
        color: EcColors.sos,
        soft: EcColors.sosSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WebRowTile(
            icon: Icons.traffic_rounded,
            title: 'Traffic Management',
            subtitle: 'Offline · backup is City Engineering',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            dense: true,
            trailing: WebTag(
              label: 'FIX',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
            ),
          ),
          const SizedBox(height: 8),
          const WebRowTile(
            icon: Icons.nightlight_round,
            title: 'RHU night shift',
            subtitle: 'No sample officer after 22:00',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            dense: true,
            trailing: WebTag(
              label: 'REVIEW',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
          ),
          const SizedBox(height: 10),
          const WebMeter(
            label: 'Cluster coverage',
            value: .79,
            caption: '19 of 24 sample desks fully covered',
            color: EcColors.amber800,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Open gap review',
              icon: Icons.rule_rounded,
              onPressed: () => ecSnack(context, 'Sample gap review opened.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatrixHeader extends StatelessWidget {
  const _MatrixHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'CLUSTER',
              style: EcTheme.eyebrow.copyWith(fontSize: 7),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'PRIMARY',
              style: EcTheme.eyebrow.copyWith(fontSize: 7),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text('BACKUP', style: EcTheme.eyebrow.copyWith(fontSize: 7)),
          ),
          Expanded(
            flex: 2,
            child: Text('WINDOW', style: EcTheme.eyebrow.copyWith(fontSize: 7)),
          ),
        ],
      ),
    );
  }
}

class _MatrixRow extends StatelessWidget {
  const _MatrixRow({
    required this.cluster,
    required this.primary,
    required this.backup,
    required this.window,
  });

  final String cluster;
  final String primary;
  final String backup;
  final String window;

  @override
  Widget build(BuildContext context) {
    final manual = window == 'Manual';
    final color = manual ? EcColors.violet : EcColors.emerald700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                WebDot(color: color, size: 6),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    cluster,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              primary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: EcColors.ink,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              backup,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 8.5),
            ),
          ),
          Expanded(
            flex: 2,
            child: WebTag(
              label: window.toUpperCase(),
              color: color,
              soft: manual ? EcColors.violetSoft : EcColors.mint,
              fontSize: 6.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Simulator extends StatelessWidget {
  const _Simulator({
    required this.cluster,
    required this.severity,
    required this.route,
    required this.onCluster,
    required this.onSeverity,
  });

  final String cluster;
  final String severity;
  final (String, String, String) route;
  final ValueChanged<String> onCluster;
  final ValueChanged<String> onSeverity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF042416), Color(0xFF073A24), Color(0xFF0E6B40)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_rounded, size: 15, color: EcColors.lime),
              const SizedBox(width: 6),
              Text(
                'ROUTE SIMULATOR',
                style: EcTheme.eyebrow.copyWith(
                  fontSize: 8,
                  color: EcColors.lime,
                ),
              ),
              const Spacer(),
              const LguWebChip(
                label: 'DEMO',
                color: EcColors.emerald900,
                soft: Colors.white,
                fontSize: 7,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in _LguWebDesksScreenState._clusters)
                _DarkChip(
                  label: item,
                  selected: cluster == item,
                  onTap: () => onCluster(item),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in const ['Low', 'Medium', 'High', 'Critical'])
                _DarkChip(
                  label: item,
                  selected: severity == item,
                  onTap: () => onSeverity(item),
                  accent: item == 'Critical' ? EcColors.sos : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$severity $cluster case',
            style: EcTheme.h3.copyWith(fontSize: 17, color: Colors.white),
          ),
          const SizedBox(height: 9),
          const WebFlowStrip(
            steps: ['Intake', 'Triage', 'Primary', 'Backup'],
            active: 2,
            color: EcColors.lime,
          ),
          const SizedBox(height: 10),
          _SimLine(label: 'Primary', value: route.$1),
          _SimLine(label: 'Backup', value: route.$2),
          _SimLine(label: 'Ack window', value: route.$3),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            ),
            child: Text(
              cluster == 'Welfare'
                  ? 'Restricted path. CSWDO sees the file; every other desk sees a marker.'
                  : 'If the window is missed, the backup desk takes the case automatically.',
              style: EcTheme.tiny.copyWith(
                fontSize: 8,
                height: 1.45,
                color: EcColors.heroMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimLine extends StatelessWidget {
  const _SimLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 8,
                color: EcColors.heroMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: EcTheme.tiny.copyWith(
                fontSize: 9,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? EcColors.lime;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: .15),
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 8,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? EcColors.emerald900 : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _RulesPanel extends StatelessWidget {
  const _RulesPanel({required this.rules, required this.onToggle});

  final Set<String> rules;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return WebPanel(
      title: 'Policy rules',
      meta: '${rules.length} of 4 sample rules on',
      trailing: const WebTag(
        label: 'SAMPLE',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
      ),
      child: Column(
        children: [
          for (final rule in const [
            (
              'Auto-escalate on a missed window',
              'Move the case to the named backup without waiting.',
            ),
            (
              'Merge duplicate reports',
              'Link reports with the same cluster and landmark inside 30 minutes.',
            ),
            (
              'Welfare stays manual',
              'Restricted reports never auto-route. CSWDO reviews first.',
            ),
            (
              'After-hours relay',
              'Route to the on-call desk between 22:00 and 06:00.',
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rule.$1,
                          style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                        ),
                        Text(
                          rule.$2,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 8,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Transform.scale(
                    scale: .68,
                    child: Switch(
                      value: rules.contains(rule.$1),
                      onChanged: (_) => onToggle(rule.$1),
                      activeThumbColor: Colors.white,
                      activeTrackColor: EcColors.emerald600,
                      inactiveTrackColor: EcColors.borderStrong,
                    ),
                  ),
                ],
              ),
            ),
          const WebNote(
            icon: Icons.edit_note_rounded,
            text: 'Toggling a rule only changes this demo preview.',
          ),
        ],
      ),
    );
  }
}
