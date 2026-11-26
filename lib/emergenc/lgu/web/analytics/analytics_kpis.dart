import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../widgets/ec_kit.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';

/// Four headline metrics. Every card carries a sparkline, a comparison and a
/// small explanatory note so the number never floats without context.
class AnalyticsKpiGrid extends StatelessWidget {
  const AnalyticsKpiGrid({super.key, required this.snapshot, this.onInspect});

  final AnalyticsSnapshot snapshot;
  final ValueChanged<String>? onInspect;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      _KpiCard(
        label: 'Reports received',
        value: '${snapshot.totalReports}',
        unit: 'reports',
        caption: '${snapshot.period.compactLabel} · all channels',
        delta: snapshot.comparisonPercent,
        deltaLabel: 'vs. previous',
        icon: Icons.description_rounded,
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        spark: snapshot.reportSpark,
        progress: null,
        progressLabel: null,
        note:
            '${snapshot.reportsPerDay.toStringAsFixed(1)} reports per day · ${snapshot.barangaysReached} barangays',
        onTap: () => onInspect?.call('Reports received'),
      ),
      _KpiCard(
        label: 'Median acknowledgment',
        value: snapshot.medianAckLabel,
        unit: 'first touch',
        caption:
            '${snapshot.acknowledged} acknowledged · ${snapshot.unacknowledged} waiting',
        delta: -23.4,
        positiveIsGood: false,
        deltaLabel: 'faster',
        icon: Icons.timer_outlined,
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        spark: snapshot.ackSpark,
        progress: snapshot.withinAckTargetRate,
        target: .90,
        progressLabel:
            '${analyticsPercent(snapshot.withinAckTargetRate)} within 15 min · target 90%',
        note: 'Duty-desk pickup · four reports still awaiting a first touch',
        onTap: () => onInspect?.call('Median acknowledgment'),
      ),
      _KpiCard(
        label: 'Resolution rate',
        value: analyticsPercent(snapshot.resolutionRate),
        unit: 'verified closed',
        caption: '${snapshot.resolved} resolved · ${snapshot.open} still open',
        delta: 4.8,
        deltaLabel: 'vs. previous',
        icon: Icons.task_alt_rounded,
        color: EcColors.teal,
        soft: EcColors.mint,
        spark: snapshot.resolvedSpark,
        progress: snapshot.resolutionRate,
        target: snapshot.resolutionTarget,
        progressLabel:
            '${analyticsPercent(snapshot.resolutionRate)} closed · target ${analyticsPercent(snapshot.resolutionTarget)}',
        note:
            'Median close ${snapshot.medianResolveHours.toStringAsFixed(1)} h after acknowledgment',
        onTap: () => onInspect?.call('Resolution rate'),
      ),
      _KpiCard(
        label: 'False reports',
        value: '${snapshot.falseReports}',
        unit: analyticsPercent(snapshot.falseRate),
        caption:
            '${snapshot.falseReasons.fold<int>(0, (sum, reason) => sum + reason.count)} reviewed · sample',
        delta: -19.8,
        positiveIsGood: false,
        deltaLabel: 'fewer flags',
        icon: Icons.flag_outlined,
        color: EcColors.red700,
        soft: EcColors.redSoft,
        spark: const [3, 4, 3, 2, 3, 2, 2, 1, 2],
        progress: (snapshot.falseRate / .06).clamp(0.0, 1.0),
        target: .5,
        progressLabel:
            '${analyticsPercent(snapshot.falseRate)} of reports flagged · ceiling 5%',
        note: 'Duplicate, prank or unverifiable after review',
        onTap: () => onInspect?.call('False reports'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnalyticsSectionHeader(
          eyebrow: 'AT A GLANCE',
          title: 'Four numbers that frame the window',
          subtitle: 'Volume, first touch, closure and misuse — read together, never in isolation.',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnalyticsPill(
                label: snapshot.period.chipLabel,
                icon: Icons.calendar_today_rounded,
                fontSize: 9,
              ),
              const SizedBox(width: 6),
              const AnalyticsPill(
                label: 'DEMO NUMBERS',
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                icon: Icons.science_outlined,
                fontSize: 8.5,
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 1080
                ? 4
                : width >= 620
                ? 2
                : 1;
            final gap = width >= 1080 ? 14.0 : 12.0;
            final cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < cards.length; i++)
                  SizedBox(
                    width: cardWidth,
                    child: AnalyticsReveal(
                      delay: Duration(milliseconds: 55 * i),
                      child: cards[i],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        _KpiReconciliationStrip(snapshot: snapshot),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.delta,
    required this.deltaLabel,
    required this.icon,
    required this.color,
    required this.soft,
    required this.spark,
    required this.note,
    this.progress,
    this.target,
    this.progressLabel,
    this.positiveIsGood = true,
    this.onTap,
  });

  final String label;
  final String value;
  final String unit;
  final String caption;
  final double delta;
  final String deltaLabel;
  final IconData icon;
  final Color color;
  final Color soft;
  final List<double> spark;
  final String note;
  final double? progress;
  final double? target;
  final String? progressLabel;
  final bool positiveIsGood;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: EcColors.shadowSoft,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: EcColors.shadowPanel,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: .24)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        label.toUpperCase(),
                        style: AnalyticsType.label.copyWith(
                          fontSize: 9,
                          letterSpacing: .8,
                          color: EcColors.muted,
                        ),
                      ),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: soft,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: color.withValues(alpha: .10)),
                      ),
                      child: Icon(icon, size: 15, color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.number.copyWith(
                          fontSize: value.length > 7 ? 25 : 31,
                          color: EcColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        unit,
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 9,
                          color: EcColors.mutedSoft,
                        ),
                      ),
                    ),
                    const Spacer(),
                    AnalyticsSpark(
                      values: spark,
                      color: color,
                      width: 70,
                      height: 25,
                      fill: true,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    AnalyticsDelta(
                      value: delta,
                      positiveIsGood: positiveIsGood,
                      fontSize: 8.5,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        deltaLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.micro.copyWith(fontSize: 8.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.caption.copyWith(
                    fontSize: 9.5,
                    color: EcColors.inkSoft,
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 10),
                  AnalyticsProgress(
                    value: progress!,
                    target: target,
                    color: color,
                    height: 5,
                    background: soft,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    progressLabel ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AnalyticsType.micro.copyWith(
                      fontSize: 8,
                      color: color.withValues(alpha: .9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 9),
                Container(height: 1, color: EcColors.hairline),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 10,
                      color: EcColors.mutedSoft,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 8.5,
                          height: 1.35,
                          color: EcColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return AnalyticsHover(
      child: EcPressable(onTap: onTap, child: card),
    );
  }
}

class _KpiReconciliationStrip extends StatelessWidget {
  const _KpiReconciliationStrip({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: EcColors.mint.withValues(alpha: .58),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = <Widget>[
            _ReconcileItem(
              icon: Icons.rule_rounded,
              label: 'Reconciles',
              value:
                  '${snapshot.resolved} resolved + ${snapshot.open} open + ${snapshot.falseReports} false = ${snapshot.totalReports}',
            ),
            _ReconcileItem(
              icon: Icons.timer_outlined,
              label: 'Acknowledgment',
              value:
                  '${snapshot.acknowledged} acknowledged · ${snapshot.unacknowledged} awaiting first touch',
            ),
            _ReconcileItem(
              icon: Icons.verified_user_outlined,
              label: 'Sample guardrail',
              value: 'No real statistics · targets set by the LGU',
            ),
          ];
          if (constraints.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 7),
                  items[i],
                ],
              ],
            );
          }
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: EcColors.borderStrong.withValues(alpha: .5),
                  ),
                Expanded(child: items[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ReconcileItem extends StatelessWidget {
  const _ReconcileItem({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 12, color: EcColors.emerald700),
        const SizedBox(width: 5),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label · ',
                  style: AnalyticsType.microStrong.copyWith(
                    fontSize: 8.5,
                    color: EcColors.emerald800,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 8.5,
                    color: EcColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
