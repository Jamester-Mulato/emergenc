import 'package:flutter/material.dart';

import '../data/ec_sample.dart';
import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../utils/ec_formatters.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_lottie.dart';
import '../widgets/ec_widgets.dart';
import 'lgu_common.dart';

class LguCommandCenterScreen extends StatelessWidget {
  const LguCommandCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final reports = state.inboxReports;
    final unack = reports
        .where((r) => r.status == EcReportStatus.sent)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        _CommandHero(
          onEscalation: () => _showEscalation(
            context,
            state,
            unack.isEmpty ? reports.first : unack.first,
          ),
          onActivate: () {
            state.setDisasterMode(true);
            ecSnack(context, 'EOC / emergency mode activated in this demo.');
          },
        ),
        const SizedBox(height: 12),
        const _CommandMetricRow(),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 980;
            final map = _mapCard(context);
            final side = _sidePanel(context, state, unack);
            if (narrow) {
              return Column(children: [map, const SizedBox(height: 10), side]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: map),
                const SizedBox(width: 10),
                SizedBox(width: 336, child: side),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _mapCard(BuildContext context) {
    return EcCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.map_rounded,
                  size: 14,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 6),
                Text(
                  'Live incident map',
                  style: EcTheme.h3.copyWith(fontSize: 14),
                ),
                const Spacer(),
                const EcTag(
                  label: 'Updating',
                  color: EcColors.emerald700,
                  soft: EcColors.emerald50,
                  fontSize: 8.5,
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                ),
                const SizedBox(width: 4),
                const EcDemoChip(),
              ],
            ),
          ),
          EcMap(
            height: MediaQuery.sizeOf(context).width < 600 ? 340 : 520,
            radius: 0,
            showPin: false,
            dots: const [
              EcMapDot(x: .52, y: .46, color: EcColors.fire),
              EcMapDot(x: .61, y: .58, color: EcColors.road),
              EcMapDot(x: .41, y: .64, color: EcColors.med),
              EcMapDot(x: .33, y: .38, color: EcColors.disaster),
              EcMapDot(x: .69, y: .34, color: EcColors.peace),
              EcMapDot(x: .46, y: .23, color: EcColors.fire),
              EcMapDot(x: .74, y: .66, color: EcColors.welfare),
              EcMapDot(x: .25, y: .56, color: EcColors.disaster),
            ],
            topLeft: const Wrap(
              spacing: 4,
              children: [
                EcMapPill(
                  label: 'All clusters · 46',
                  icon: Icons.grid_view_rounded,
                  color: EcColors.emerald700,
                ),
                EcMapPill(
                  label: 'Unacknowledged · 8',
                  icon: Icons.schedule_rounded,
                ),
                EcMapPill(
                  label: 'Escalations · 2',
                  icon: Icons.sync_rounded,
                  color: EcColors.red700,
                ),
              ],
            ),
            topRight: const EcMapPill(
              label: 'Poblacion 2',
              icon: Icons.pin_drop_rounded,
            ),
            bottomLeft: _mapLegend(),
            bottomRight: const EcMapPill(label: 'Demo map'),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: EcColors.line2)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 11,
                  color: EcColors.muted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Pins are approximate and anonymized · exact locations visible only inside a report',
                    style: EcTheme.tiny.copyWith(fontSize: 9),
                  ),
                ),
                const EcDemoChip(label: 'Demo map'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapLegend() {
    const clusters = EcCluster.values;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: EcColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final cluster in clusters)
            Padding(
              padding: const EdgeInsets.only(right: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: cluster.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    cluster.shortLabel,
                    style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sidePanel(
    BuildContext context,
    EcAppState state,
    List<EcReport> unack,
  ) {
    return Column(
      children: [
        LguPanel(
          title: 'Active by cluster',
          icon: Icons.grid_view_rounded,
          meta: const Text(
            '46 sample',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 9,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Column(
            children: const [
              _ClusterCounter(EcCluster.medical, 12, 3),
              _ClusterCounter(EcCluster.fire, 8, 2),
              _ClusterCounter(EcCluster.peace, 5, 0),
              _ClusterCounter(EcCluster.disaster, 11, 2),
              _ClusterCounter(EcCluster.road, 7, 1),
              _ClusterCounter(EcCluster.welfare, 3, 0, restricted: true),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Unacknowledged',
          icon: Icons.schedule_rounded,
          meta: EcTag(
            label: '${unack.length}',
            color: EcColors.red700,
            soft: EcColors.redSoft,
            fontSize: 8.5,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
          child: Column(
            children: [
              if (unack.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    'No unacknowledged reports. Nice.',
                    style: EcTheme.small,
                  ),
                )
              else
                for (final report in unack.take(4))
                  _eocItem(
                    cluster: report.cluster,
                    title: '${report.type} · ${report.barangay}',
                    subtitle: '${report.primary} · Primary',
                    trailing: ecTimer(report.sentAt),
                    onTap: () => state.setSelectedInbox(report),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Escalations',
          icon: Icons.sync_rounded,
          meta: const EcTag(
            label: '2',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            fontSize: 8.5,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
          child: Column(
            children: [
              _eocItem(
                cluster: EcCluster.fire,
                title: 'Building fire · Poblacion 2',
                subtitle: 'BFP missed → CDRRMO next',
                trailing: '12:48',
                amber: true,
                onTap: () =>
                    _showEscalation(context, state, state.inboxReports.first),
              ),
              _eocItem(
                cluster: EcCluster.disaster,
                title: 'Flooding · Bay-ang',
                subtitle: 'CDRRMO missed → Barangay next',
                trailing: '04:16',
                amber: true,
                onTap: () =>
                    _showEscalation(context, state, state.inboxReports.first),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Duplicate merge suggestions',
          icon: Icons.copy_all_rounded,
          meta: const Text(
            '2',
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 9.5,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              _mergeItem(
                context,
                title: 'Building fire · Poblacion 2',
                subtitle: '3 reports within 180 m · same cluster',
              ),
              _mergeItem(
                context,
                title: 'Power line down · Sanghan',
                subtitle: '2 reports · same landmark',
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        LguPanel(
          title: 'Active multi-office incident',
          icon: Icons.groups_rounded,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: EcColors.emerald50,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: EcColors.emerald100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Building fire · Poblacion 2',
                      style: EcTheme.smallStrong.copyWith(fontSize: 9),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'BFP + PNP + Health + CDRRMO · 4 offices · sample',
                      style: EcTheme.tiny.copyWith(fontSize: 8.5),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Incident Commander',
                                style: EcTheme.tiny.copyWith(fontSize: 8.5),
                              ),
                              Text(
                                'Unassigned',
                                style: EcTheme.smallStrong.copyWith(
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        LguSmallButton(
                          label: 'Assign',
                          onPressed: () => ecSnack(
                            context,
                            'Incident Commander assignment is a design placeholder.',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: LguSmallButton(
                  label: 'Open incident board',
                  icon: Icons.list_alt_rounded,
                  onPressed: () {
                    if (unack.isNotEmpty) {
                      state.setSelectedInbox(unack.first);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _eocItem({
    required EcCluster cluster,
    required String title,
    required String subtitle,
    required String trailing,
    required VoidCallback onTap,
    bool amber = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            EcClusterIcon(cluster, size: 22),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                  ),
                  Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
                ],
              ),
            ),
            if (amber)
              EcTag(
                label: trailing,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                fontSize: 8.5,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              )
            else
              EcTimerChip(label: trailing),
          ],
        ),
      ),
    );
  }

  Widget _mergeItem(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: EcColors.blueSoft,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.copy_rounded,
              size: 9,
              color: EcColors.blue800,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
              ],
            ),
          ),
          LguSmallButton(
            label: 'Merge',
            onPressed: () => ecSnack(context, 'Reports merged in this demo.'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEscalation(
    BuildContext context,
    EcAppState state,
    EcReport report,
  ) async {
    final pageContext = context;
    await showDialog<void>(
      context: pageContext,
      builder: (context) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.amberSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.sync_rounded, color: EcColors.amber800),
        ),
        title: const Text('Acknowledgment window missed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${report.primary} did not acknowledge within the configured window. The next backup is ${report.backup}.',
              style: EcTheme.small,
            ),
            const SizedBox(height: 10),
            const EcBanner(
              kind: EcBannerKind.warn,
              icon: Icons.info_outline_rounded,
              child: Text(
                'Demo workflow · no real alert or call is sent. Timers are set by the LGU.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              ecSnack(
                pageContext,
                'Demo only — the office number is [set by LGU].',
              );
            },
            child: const Text('Call office'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EcColors.red,
              minimumSize: const Size(130, 42),
            ),
            onPressed: () {
              state.escalate(report);
              Navigator.pop(context);
              ecSnack(
                pageContext,
                'Escalated to backup ${report.backup} (Demo).',
              );
            },
            child: const Text('Escalate now'),
          ),
        ],
      ),
    );
  }
}

class _CommandHero extends StatelessWidget {
  const _CommandHero({required this.onEscalation, required this.onActivate});

  final VoidCallback onEscalation;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 720;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.heroDeep,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EcHeroPattern(opacity: .12)),
          Positioned(
            right: -54,
            top: -58,
            child: IgnorePointer(
              child: SizedBox(
                width: 260,
                height: 260,
                child: Opacity(
                  opacity: .26,
                  child: EcLottie('aurora', fill: true),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              EcPill(
                                label: 'CITY OPERATIONS',
                                color: EcColors.emerald900,
                                soft: EcColors.lime,
                                icon: Icons.radar_rounded,
                                fontSize: 9,
                              ),
                              SizedBox(width: 6),
                              EcPill(
                                label: 'LIVE SAMPLE',
                                color: EcColors.emerald900,
                                soft: Colors.white,
                                fontSize: 9.5,
                              ),
                            ],
                          ),
                          const SizedBox(height: 11),
                          Text(
                            'Every desk.\nOne picture.',
                            style: EcTheme.heroTitle.copyWith(
                              fontSize: narrow ? 29 : 34,
                              height: 1.02,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            '46 active sample reports across 6 clusters. '
                            '8 still need an acknowledgment; 2 are ready to escalate.',
                            maxLines: narrow ? 3 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(
                              fontSize: narrow ? 11 : 12,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    _OpsRing(compact: narrow),
                  ],
                ),
                const SizedBox(height: 16),
                if (narrow) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroButton(
                        label: 'Escalation queue',
                        icon: Icons.alt_route_rounded,
                        onTap: onEscalation,
                      ),
                      _HeroButton(
                        label: 'Activate EOC',
                        icon: Icons.crisis_alert_rounded,
                        lime: true,
                        onTap: onActivate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      _HeroSignal(
                        icon: Icons.schedule_rounded,
                        label: '8 unacknowledged',
                      ),
                      _HeroSignal(
                        icon: Icons.sync_rounded,
                        label: '2 escalations',
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      _HeroButton(
                        label: 'Escalation queue',
                        icon: Icons.alt_route_rounded,
                        onTap: onEscalation,
                      ),
                      const SizedBox(width: 8),
                      _HeroButton(
                        label: 'Activate EOC',
                        icon: Icons.crisis_alert_rounded,
                        lime: true,
                        onTap: onActivate,
                      ),
                      const Spacer(),
                      const _HeroSignal(
                        icon: Icons.schedule_rounded,
                        label: '8 unacknowledged',
                      ),
                      const SizedBox(width: 7),
                      const _HeroSignal(
                        icon: Icons.sync_rounded,
                        label: '2 escalations',
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpsRing extends StatelessWidget {
  const _OpsRing({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EcRing(
          value: .72,
          size: compact ? 74 : 96,
          stroke: compact ? 6 : 8,
          color: EcColors.lime,
          track: Colors.white.withValues(alpha: .14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '46',
                style: EcTheme.number.copyWith(
                  fontSize: compact ? 18 : 24,
                  color: Colors.white,
                ),
              ),
              Text(
                'ACTIVE',
                style: EcTheme.tiny.copyWith(
                  fontSize: compact ? 7 : 8,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                  color: EcColors.lime,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '6 clusters',
          style: EcTheme.tiny.copyWith(
            fontSize: compact ? 8.5 : 9,
            color: EcColors.heroMuted,
          ),
        ),
      ],
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.lime = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool lime;

  @override
  Widget build(BuildContext context) {
    final fg = lime ? EcColors.emerald900 : Colors.white;
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: lime ? EcColors.lime : Colors.white.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: lime ? EcColors.lime : Colors.white.withValues(alpha: .16),
          ),
          boxShadow: lime
              ? [
                  BoxShadow(
                    color: EcColors.limeDeep.withValues(alpha: .22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSignal extends StatelessWidget {
  const _HeroSignal({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: EcColors.heroMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 9,
              color: EcColors.heroMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommandMetricRow extends StatelessWidget {
  const _CommandMetricRow();

  @override
  Widget build(BuildContext context) {
    const cards = <Widget>[
      _CommandMetric(
        value: '46',
        label: 'Active reports',
        footnote: '6 clusters',
        icon: Icons.description_rounded,
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        spark: [22, 26, 24, 31, 29, 38, 46],
      ),
      _CommandMetric(
        value: '8',
        label: 'Unacknowledged',
        footnote: 'oldest 04:01',
        icon: Icons.schedule_rounded,
        color: EcColors.red700,
        soft: EcColors.redSoft,
        spark: [4, 6, 5, 9, 7, 8, 8],
      ),
      _CommandMetric(
        value: '2',
        label: 'Escalations',
        footnote: 'next desk named',
        icon: Icons.sync_rounded,
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        spark: [1, 2, 1, 3, 2, 3, 2],
      ),
      _CommandMetric(
        value: '4m',
        label: 'Median ack',
        footnote: 'sample timer',
        icon: Icons.timer_outlined,
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        spark: [7, 6, 6, 5, 5, 4, 4],
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        if (narrow) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 9),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: 9),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i != cards.length - 1) const SizedBox(width: 9),
            ],
          ],
        );
      },
    );
  }
}

class _CommandMetric extends StatelessWidget {
  const _CommandMetric({
    required this.value,
    required this.label,
    required this.footnote,
    required this.icon,
    required this.color,
    required this.soft,
    required this.spark,
  });

  final String value;
  final String label;
  final String footnote;
  final IconData icon;
  final Color color;
  final Color soft;
  final List<double> spark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: EcGradients.surface,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcIconTile(
                icon: icon,
                color: color,
                soft: soft,
                size: 32,
                radius: 10,
              ),
              const Spacer(),
              EcSparkline(values: spark, color: color, width: 46, height: 22),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 27, color: EcColors.ink),
          ),
          const SizedBox(height: 1),
          Text(label, style: EcTheme.caption.copyWith(fontSize: 11)),
          const SizedBox(height: 3),
          Text(
            footnote,
            style: EcTheme.tiny.copyWith(
              fontSize: 9,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClusterCounter extends StatelessWidget {
  const _ClusterCounter(
    this.cluster,
    this.total,
    this.unack, {
    this.restricted = false,
  });

  final EcCluster cluster;
  final int total;
  final int unack;
  final bool restricted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: EcColors.line2)),
      ),
      child: Row(
        children: [
          EcClusterIcon(cluster, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cluster.label,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                ),
                Text(
                  restricted
                      ? 'Restricted access'
                      : unack > 0
                      ? '$unack unacknowledged'
                      : 'All acknowledged',
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ],
            ),
          ),
          Text('$total', style: EcTheme.number.copyWith(fontSize: 15)),
          if (unack > 0) ...[
            const SizedBox(width: 4),
            EcTag(
              label: '$unack',
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
              fontSize: 8.5,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Disaster mode
// ---------------------------------------------------------------------------

class LguDisasterScreen extends StatelessWidget {
  const LguDisasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      children: [
        LguPageHeader(
          title: 'Disaster Mode',
          description: 'Emergency Operations Center · Cabadbaran City · sample activation',
          badge: const EcTag(
            label: 'EOC ACTIVE',
            color: EcColors.red700,
            soft: EcColors.redSoft,
            fontSize: 8.5,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          ),
          actions: [
            LguSmallButton(
              label: 'Broadcast advisory',
              icon: Icons.campaign_rounded,
              onPressed: () => ecSnack(
                context,
                'Broadcast advisory composer is a design placeholder.',
              ),
            ),
            LguSmallButton(
              label: 'End emergency mode',
              icon: Icons.close_rounded,
              danger: true,
              onPressed: () {
                state.setDisasterMode(false);
                ecSnack(context, 'Emergency mode ended in this demo.');
              },
            ),
          ],
        ),
        EcBanner(
          kind: EcBannerKind.disaster,
          icon: Icons.crisis_alert_rounded,
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Operations Center activated',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      'CDRRMO is coordinating. Evacuation and relief actions are live · all figures are sample data.',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const EcDemoChip(),
              const SizedBox(width: 4),
              EcTag(
                label: 'Activated 6:00 AM',
                color: EcColors.red700,
                soft: EcColors.redSoft,
                fontSize: 8.5,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: const [
            Expanded(
              child: LguKpiCard(
                label: 'Rescue requests',
                value: '18',
                sub: 'open · sample',
                icon: Icons.crisis_alert_rounded,
                color: EcColors.red700,
                soft: EcColors.redSoft,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Relief requests',
                value: '42',
                sub: 'open · sample',
                icon: Icons.cabin_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Evacuation centers',
                value: '6',
                sub: 'open · 1 near capacity',
                icon: Icons.holiday_village_rounded,
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: LguKpiCard(
                label: 'Occupancy',
                value: '62%',
                sub: 'Capacity [set by LGU]',
                icon: Icons.groups_rounded,
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 980;
            final left = Column(
              children: [
                LguPanel(
                  title: 'Rescue operations map',
                  icon: Icons.map_rounded,
                  meta: const Text(
                    'Affected areas · sample',
                    style: TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 9,
                      color: EcColors.muted,
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  child: EcMap(
                    height: 262,
                    radius: 0,
                    showPin: false,
                    dots: const [
                      EcMapDot(x: .38, y: .48, color: EcColors.red),
                      EcMapDot(x: .56, y: .62, color: EcColors.red),
                      EcMapDot(x: .68, y: .38, color: EcColors.amber),
                      EcMapDot(x: .47, y: .30, color: EcColors.blue),
                    ],
                    topLeft: const EcMapPill(
                      label: 'Flood-prone area · sample',
                      icon: Icons.waves_rounded,
                      color: EcColors.red700,
                    ),
                    topRight: const EcMapPill(label: 'EOC view'),
                    bottomLeft: _disasterLegend(),
                  ),
                ),
                LguPanel(
                  title: 'Relief requests',
                  icon: Icons.cabin_rounded,
                  meta: const Text(
                    '42 open · sample',
                    style: TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 9,
                      color: EcColors.muted,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  child: Column(
                    children: [
                      for (final request in EcSample.reliefRequests)
                        _reliefRow(request),
                    ],
                  ),
                ),
              ],
            );
            final right = Column(
              children: [
                LguPanel(
                  title: 'Evacuation centers',
                  icon: Icons.holiday_village_rounded,
                  meta: const EcTag(
                    label: '6 open',
                    color: EcColors.emerald700,
                    soft: EcColors.emerald50,
                    fontSize: 8.5,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      for (final center in EcSample.evacuationCenters)
                        _evacRow(center),
                      const SizedBox(height: 5),
                      Text(
                        'Capacity is configured by the LGU. Occupancy values are sample only.',
                        style: EcTheme.tiny.copyWith(fontSize: 8.5),
                      ),
                    ],
                  ),
                ),
                LguPanel(
                  title: 'Incident Commander',
                  icon: Icons.person_rounded,
                  meta: const EcTag(
                    label: 'REQUIRED',
                    color: EcColors.red700,
                    soft: EcColors.redSoft,
                    fontSize: 8.5,
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: EcColors.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: EcColors.emerald50,
                                shape: BoxShape.circle,
                                border: Border.all(color: EcColors.emerald200),
                              ),
                              child: const Text(
                                'IC',
                                style: TextStyle(
                                  fontFamily: EcTheme.buttonFamily,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: EcColors.emerald700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unassigned',
                                    style: EcTheme.smallStrong,
                                  ),
                                  Text(
                                    'Assign an IC for the city-wide response',
                                    style: EcTheme.tiny,
                                  ),
                                ],
                              ),
                            ),
                            LguSmallButton(
                              label: 'Assign',
                              primary: true,
                              onPressed: () => ecSnack(
                                context,
                                'Incident Commander assignment is a design placeholder.',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      _infoRow('EOC shift', '[set by LGU]'),
                      _infoRow(
                        'Provincial DRRMO liaison',
                        'Requested · sample',
                      ),
                      _infoRow('Next situation report', '[set by LGU]'),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: LguSmallButton(
                              label: 'Brief',
                              icon: Icons.description_rounded,
                              onPressed: () => ecSnack(
                                context,
                                'Situation report is a design placeholder.',
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: LguSmallButton(
                              label: 'Assistance',
                              icon: Icons.campaign_rounded,
                              danger: true,
                              onPressed: () => ecSnack(
                                context,
                                'Provincial assistance request is a design placeholder.',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
            if (narrow) {
              return Column(
                children: [left, const SizedBox(height: 10), right],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 10),
                Expanded(child: right),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _disasterLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: EcColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          _Dot(color: EcColors.red, label: 'Rescue'),
          SizedBox(width: 7),
          _Dot(color: EcColors.amber, label: 'Relief'),
          SizedBox(width: 7),
          _Dot(color: EcColors.blue, label: 'Weather'),
        ],
      ),
    );
  }

  Widget _evacRow(Map<String, dynamic> center) {
    final occupancy = center['occupancy'] as int;
    final nearFull = center['status'] == 'Near full';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      center['name'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                    ),
                    Text(
                      center['barangay'] as String,
                      style: EcTheme.tiny.copyWith(fontSize: 8.5),
                    ),
                  ],
                ),
              ),
              EcTag(
                label: center['status'] as String,
                color: nearFull ? EcColors.amber800 : EcColors.emerald700,
                soft: nearFull ? EcColors.amberSoft : EcColors.emerald50,
                fontSize: 8,
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              SizedBox(
                width: 58,
                child: Text(
                  center['capacity'] as String,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: occupancy / 100,
                    minHeight: 4,
                    backgroundColor: const Color(0xFFEDF4EF),
                    valueColor: AlwaysStoppedAnimation(
                      nearFull ? EcColors.amber : EcColors.emerald500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              SizedBox(
                width: 25,
                child: Text(
                  '$occupancy%',
                  textAlign: TextAlign.right,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reliefRow(Map<String, dynamic> request) {
    final status = request['status'] as String;
    final color = status == 'Fulfilled'
        ? EcColors.emerald700
        : status == 'Assigned'
        ? EcColors.blue800
        : EcColors.amber800;
    final soft = status == 'Fulfilled'
        ? EcColors.emerald50
        : status == 'Assigned'
        ? EcColors.blueSoft
        : EcColors.amberSoft;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: EcColors.amberSoft,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Icon(
              Icons.cabin_rounded,
              size: 10,
              color: EcColors.amber800,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request['title'] as String,
                  style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  request['detail'] as String,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          EcTag(
            label: status,
            color: color,
            soft: soft,
            fontSize: 8,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          ),
          const SizedBox(width: 5),
          Text(
            request['time'] as String,
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 9)),
          ),
          Text(
            value,
            style: EcTheme.smallStrong.copyWith(
              fontSize: 9,
              color: EcColors.amber800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 2),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
      ],
    );
  }
}
