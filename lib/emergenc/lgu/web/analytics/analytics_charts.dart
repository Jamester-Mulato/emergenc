import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';
import 'analytics_painters.dart';

// ---------------------------------------------------------------------------
// Reports by cluster
// ---------------------------------------------------------------------------

class ClusterBreakdownCard extends StatefulWidget {
  const ClusterBreakdownCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<ClusterBreakdownCard> createState() => _ClusterBreakdownCardState();
}

class _ClusterBreakdownCardState extends State<ClusterBreakdownCard> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant ClusterBreakdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.snapshot.clusters.length) {
      _selected = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final clusters = snapshot.clusters;
    final selected = clusters[_selected.clamp(0, clusters.length - 1)];
    final maxReports = clusters
        .map((cluster) => cluster.reports)
        .reduce((a, b) => a > b ? a : b);
    return AnalyticsPanel(
      eyebrow: 'DEMAND MIX',
      title: 'Reports by cluster',
      subtitle: 'Where the window’s volume came from. Tap a slice to focus.',
      icon: Icons.grid_view_rounded,
      trailing: AnalyticsPill(
        label: '${clusters.length} clusters',
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        fontSize: 8.5,
      ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text:
                  'Cluster totals reconcile to ${snapshot.totalReports} reports. Sample data; not real statistics.',
              icon: Icons.rule_rounded,
            ),
          ),
          const SizedBox(width: 8),
          AnalyticsPill(
            label:
                '${analyticsPercent(snapshot.topCluster.shareOf(snapshot.totalReports))} medical',
            color: EcColors.med,
            soft: EcColors.medSoft,
            fontSize: 8,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 470;
          final donut = _ClusterDonut(
            snapshot: snapshot,
            selectedIndex: _selected,
            onSelect: (index) => setState(() => _selected = index),
          );
          final legend = _ClusterLegend(
            clusters: clusters,
            total: snapshot.totalReports,
            selectedIndex: _selected,
            onSelect: (index) => setState(() => _selected = index),
          );
          final balance = _ClusterBalance(
            clusters: clusters,
            maxReports: maxReports,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (narrow) ...[
                Center(child: donut),
                const SizedBox(height: 14),
                legend,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 192, child: donut),
                    const SizedBox(width: 14),
                    Expanded(child: legend),
                  ],
                ),
              const SizedBox(height: 13),
              const AnalyticsRuleLabel(label: 'Mix at a glance'),
              const SizedBox(height: 9),
              balance,
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected.cluster.soft.withValues(alpha: .56),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected.cluster.color.withValues(alpha: .12),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      selected.cluster.icon,
                      size: 14,
                      color: selected.cluster.color,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  selected.cluster.label,
                                  style: AnalyticsType.bodyStrong.copyWith(
                                    fontSize: 10.5,
                                    color: selected.cluster.color,
                                  ),
                                ),
                              ),
                              Text(
                                '${selected.reports} reports · ${(selected.resolutionRate * 100).round()}% closed',
                                style: AnalyticsType.micro.copyWith(
                                  fontSize: 8.5,
                                  color: selected.cluster.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selected.note,
                            style: AnalyticsType.caption.copyWith(
                              fontSize: 9,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClusterDonut extends StatelessWidget {
  const _ClusterDonut({
    required this.snapshot,
    required this.selectedIndex,
    required this.onSelect,
  });

  final AnalyticsSnapshot snapshot;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final clusters = snapshot.clusters;
    final selected = clusters[selectedIndex.clamp(0, clusters.length - 1)];
    return SizedBox(
      width: 182,
      height: 182,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: PieChart(
              PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: 3,
                centerSpaceRadius: 57,
                borderData: FlBorderData(show: false),
                pieTouchData: PieTouchData(
                  enabled: true,
                  touchCallback: (event, response) {
                    if (event is! FlTapUpEvent) return;
                    final index = response?.touchedSection?.touchedSectionIndex;
                    if (index != null &&
                        index >= 0 &&
                        index < clusters.length) {
                      onSelect(index);
                    }
                  },
                ),
                sections: [
                  for (var i = 0; i < clusters.length; i++)
                    PieChartSectionData(
                      value: clusters[i].reports.toDouble(),
                      color: clusters[i].cluster.color,
                      radius: i == selectedIndex ? 24 : 18,
                      showTitle: false,
                      borderSide: BorderSide(
                        color: Colors.white,
                        width: i == selectedIndex ? 2 : 1,
                      ),
                    ),
                ],
              ),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: EcColors.hairline),
                  boxShadow: const [
                    BoxShadow(
                      color: EcColors.shadowSoft,
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected.cluster.icon,
                      size: 14,
                      color: selected.cluster.color,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${selected.reports}',
                      style: AnalyticsType.numberSmall.copyWith(fontSize: 18),
                    ),
                    Text(
                      '${(selected.shareOf(snapshot.totalReports) * 100).round()}%',
                      style: AnalyticsType.micro.copyWith(
                        fontSize: 8,
                        color: selected.cluster.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClusterLegend extends StatelessWidget {
  const _ClusterLegend({
    required this.clusters,
    required this.total,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<ClusterMetric> clusters;
  final int total;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < clusters.length; i++) ...[
          if (i > 0) const SizedBox(height: 3),
          EcPressable(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: EcMotion.fast,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                color: selectedIndex == i
                    ? clusters[i].cluster.soft.withValues(alpha: .70)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: selectedIndex == i
                      ? clusters[i].cluster.color.withValues(alpha: .18)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: clusters[i].cluster.color,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      clusters[i].cluster.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AnalyticsType.microStrong.copyWith(
                        fontSize: 9.5,
                        color: selectedIndex == i
                            ? clusters[i].cluster.color
                            : EcColors.inkSoft,
                      ),
                    ),
                  ),
                  Text(
                    '${clusters[i].reports}',
                    style: AnalyticsType.numberSmall.copyWith(
                      fontSize: 10,
                      color: EcColors.ink,
                    ),
                  ),
                  const SizedBox(width: 5),
                  SizedBox(
                    width: 32,
                    child: Text(
                      analyticsPercent(clusters[i].shareOf(total), decimals: 0),
                      textAlign: TextAlign.right,
                      style: AnalyticsType.micro.copyWith(
                        fontSize: 8.5,
                        color: EcColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ClusterBalance extends StatelessWidget {
  const _ClusterBalance({required this.clusters, required this.maxReports});

  final List<ClusterMetric> clusters;
  final int maxReports;

  @override
  Widget build(BuildContext context) {
    final topTwo = clusters.map((cluster) => cluster.reports).toList()
      ..sort((a, b) => b.compareTo(a));
    final concentration =
        (topTwo[0] + topTwo[1]) /
        math.max(1, topTwo.fold<int>(0, (a, b) => a + b));
    final values = clusters
        .map((cluster) => cluster.reports / math.max(1, maxReports))
        .toList(growable: false);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 84,
          height: 84,
          child: CustomPaint(
            painter: AnalyticsRadarPainter(
              values: values,
              color: EcColors.emerald600,
              fillOpacity: .12,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Two clusters carry ${(concentration * 100).round()}% of volume',
                style: AnalyticsType.bodyStrong.copyWith(fontSize: 10.5),
              ),
              const SizedBox(height: 3),
              Text(
                'Medical and fire dominate. Welfare is the smallest queue, but it has the longest first touch — volume alone does not tell the whole story.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AnalyticsType.caption.copyWith(
                  fontSize: 9,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  AnalyticsPill(
                    label: 'Top 2 ${(concentration * 100).round()}%',
                    color: EcColors.emerald700,
                    soft: EcColors.emerald50,
                    fontSize: 7.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                  ),
                  const SizedBox(width: 5),
                  AnalyticsPill(
                    label: '6 clusters',
                    color: EcColors.muted,
                    soft: EcColors.bg,
                    fontSize: 7.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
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

// ---------------------------------------------------------------------------
// Reports by barangay
// ---------------------------------------------------------------------------

class BarangayBreakdownCard extends StatelessWidget {
  const BarangayBreakdownCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  static const _display = <String>[
    'Pob. 2',
    'Sanghan',
    'Bay-ang',
    'Comag.',
    'Del Pilar',
    'La Union',
    'Mahaba',
    'Tolosa',
  ];

  @override
  Widget build(BuildContext context) {
    final barangays = snapshot.barangays;
    final maxReports = barangays
        .map((barangay) => barangay.reports)
        .reduce((a, b) => a > b ? a : b);
    final maxY = (maxReports * 1.28).ceilToDouble();
    final average =
        barangays.fold<int>(0, (a, b) => a + b.reports) / barangays.length;
    final fastest = [...barangays]
      ..sort((a, b) => a.medianAckMinutes.compareTo(b.medianAckMinutes));
    final topThree = barangays.take(3).fold<int>(0, (a, b) => a + b.reports);
    return AnalyticsPanel(
      eyebrow: 'GEOGRAPHY',
      title: 'Reports by barangay',
      subtitle: 'Top eight by volume. The remaining ten barangays contribute the rest.',
      icon: Icons.pin_drop_rounded,
      trailing: AnalyticsPill(
        label: '18 barangays',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        fontSize: 8.5,
      ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text:
                  'Top three hold $topThree of ${topThree + _sumAfterThree(barangays)} reports in the top eight; ${snapshot.otherBarangayReports} reports came from the other ten barangays. Sample labels.',
              icon: Icons.map_outlined,
            ),
          ),
          const SizedBox(width: 8),
          AnalyticsPill(
            label: 'Avg ${average.toStringAsFixed(1)}',
            color: EcColors.emerald700,
            soft: EcColors.emerald50,
            fontSize: 7.5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AnalyticsLegend(
                  items: const [
                    AnalyticsLegendItem(
                      color: EcColors.emerald600,
                      label: 'Reports received',
                    ),
                    AnalyticsLegendItem(
                      color: EcColors.limeDeep,
                      label: 'Average line',
                      dot: false,
                    ),
                  ],
                  spacing: 12,
                ),
              ),
              const SizedBox(width: 8),
              AnalyticsPill(
                label: '${snapshot.busiestBarangay.name} leads',
                color: EcColors.emerald700,
                soft: EcColors.mint,
                fontSize: 8,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 218,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => EcColors.emerald900,
                    tooltipBorderRadius: BorderRadius.circular(8),
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final index = group.x.toInt();
                      final name = index >= 0 && index < barangays.length
                          ? barangays[index].name
                          : '';
                      final value = rod.toY.round();
                      return BarTooltipItem(
                        '$name\n',
                        const TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(
                            text: '$value reports',
                            style: TextStyle(
                              fontFamily: EcTheme.buttonFamily,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              color: EcColors.lime,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: EcColors.border.withValues(alpha: .62),
                    strokeWidth: 1,
                    dashArray: const [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: average,
                      color: EcColors.limeDeep.withValues(alpha: .85),
                      strokeWidth: 1.2,
                      dashArray: const [5, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        padding: const EdgeInsets.only(right: 2, bottom: 2),
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 8,
                          color: EcColors.road,
                          fontWeight: FontWeight.w700,
                        ),
                        labelResolver: (line) =>
                            'avg ${average.toStringAsFixed(1)}',
                      ),
                    ),
                  ],
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Text(
                            value.round().toString(),
                            textAlign: TextAlign.right,
                            style: AnalyticsType.micro.copyWith(
                              fontSize: 8,
                              color: EcColors.mutedSoft,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= barangays.length) {
                          return const SizedBox.shrink();
                        }
                        final label = index < _display.length
                            ? _display[index]
                            : barangays[index].name;
                        return Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AnalyticsType.micro.copyWith(
                              fontSize: 8,
                              color: index == 0
                                  ? EcColors.emerald700
                                  : EcColors.muted,
                              fontWeight: index == 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < barangays.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: barangays[i].reports.toDouble(),
                          width: 20,
                          borderRadius: BorderRadius.circular(5),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: i == 0
                                ? [EcColors.emerald600, EcColors.emerald800]
                                : [
                                    EcColors.emerald300.withValues(alpha: .72),
                                    EcColors.emerald500,
                                  ],
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: maxY,
                            color: EcColors.bg.withValues(alpha: .65),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              duration: const Duration(milliseconds: 560),
              curve: Curves.easeOutCubic,
            ),
          ),
          const SizedBox(height: 11),
          AnalyticsTriple(
            breakpoint: 620,
            gap: 8,
            children: [
              _BarangayNote(
                icon: Icons.emoji_events_outlined,
                label: 'Busiest',
                value: snapshot.busiestBarangay.name,
                caption: '${snapshot.busiestBarangay.reports} reports',
                color: EcColors.emerald700,
              ),
              _BarangayNote(
                icon: Icons.bolt_rounded,
                label: 'Fastest first touch',
                value: fastest.first.name,
                caption: analyticsMinutes(fastest.first.medianAckMinutes),
                color: EcColors.blue800,
              ),
              _BarangayNote(
                icon: Icons.trending_up_rounded,
                label: 'Largest increase',
                value: 'Poblacion 2',
                caption: '+12.4% vs. previous',
                color: EcColors.road,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static int _sumAfterThree(List<BarangayMetric> barangays) {
    if (barangays.length <= 3) return 0;
    return barangays.skip(3).fold<int>(0, (a, b) => a + b.reports);
  }
}

class _BarangayNote extends StatelessWidget {
  const _BarangayNote({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: EcColors.bg.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 7.5,
                    letterSpacing: .4,
                    color: EcColors.mutedSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.bodyStrong.copyWith(fontSize: 9.5),
                ),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 8,
                    color: color,
                    fontWeight: FontWeight.w600,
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

// ---------------------------------------------------------------------------
// Acknowledgment distribution
// ---------------------------------------------------------------------------

class AcknowledgmentCard extends StatefulWidget {
  const AcknowledgmentCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<AcknowledgmentCard> createState() => _AcknowledgmentCardState();
}

class _AcknowledgmentCardState extends State<AcknowledgmentCard> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant AcknowledgmentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.snapshot.ackBuckets.length) _selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final buckets = snapshot.ackBuckets;
    final maxCount = buckets
        .map((bucket) => bucket.count)
        .reduce((a, b) => a > b ? a : b);
    final medianBucketIndex = _medianBucket(buckets, snapshot.acknowledged);
    final medianRatio = medianBucketIndex / buckets.length;
    final selected = buckets[_selected.clamp(0, buckets.length - 1)];
    final within = buckets
        .where((bucket) => bucket.upperMinutes <= 15)
        .fold<int>(0, (sum, bucket) => sum + bucket.count);
    final withinRate = snapshot.acknowledged == 0
        ? 0.0
        : within / snapshot.acknowledged;
    return AnalyticsPanel(
      eyebrow: 'FIRST TOUCH',
      title: 'Acknowledgment time',
      subtitle: 'Minutes from report received to the first human response.',
      icon: Icons.timer_outlined,
      iconColor: EcColors.blue800,
      iconSoft: EcColors.blueSoft,
      trailing: AnalyticsPill(
        label: 'target ${snapshot.ackTargetMinutes.toInt()} min',
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        fontSize: 8.5,
      ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text:
                  'Buckets are categorical, not a continuous time axis. Median is interpolated inside its bucket. ${snapshot.unacknowledged} reports have no first touch yet.',
              icon: Icons.straighten_rounded,
            ),
          ),
          const SizedBox(width: 8),
          AnalyticsPill(
            label: '${analyticsPercent(withinRate)} ≤ 15m',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            fontSize: 7.5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _AckHeadline(
                value: snapshot.medianAckLabel,
                label: 'Median first touch',
                color: EcColors.blue800,
              ),
              const SizedBox(width: 8),
              _AckHeadline(
                value: analyticsPercent(withinRate),
                label: 'Inside 15 minutes',
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 8),
              _AckHeadline(
                value: '${buckets.last.count}',
                label: 'Over one hour',
                color: EcColors.red700,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Text(
                  'REPORTS BY BUCKET',
                  style: AnalyticsType.label.copyWith(
                    fontSize: 8,
                    color: EcColors.mutedSoft,
                  ),
                ),
              ),
              Text(
                'shaded = 15-minute target',
                style: AnalyticsType.micro.copyWith(fontSize: 8),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              for (var i = 0; i < buckets.length; i++)
                Expanded(
                  child: Text(
                    '${buckets[i].count}',
                    textAlign: TextAlign.center,
                    style: AnalyticsType.numberSmall.copyWith(
                      fontSize: 10,
                      color: i == _selected
                          ? buckets[i].tone.color
                          : EcColors.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) {
                  final slot = constraints.maxWidth / buckets.length;
                  final index = (details.localPosition.dx / slot).floor().clamp(
                    0,
                    buckets.length - 1,
                  );
                  setState(() => _selected = index);
                },
                child: SizedBox(
                  height: 126,
                  child: CustomPaint(
                    painter: AnalyticsHistogramPainter(
                      counts: [for (final bucket in buckets) bucket.count],
                      colors: [for (final bucket in buckets) bucket.tone.color],
                      maxCount: maxCount,
                      medianRatio: medianRatio,
                      targetRatio: .4,
                      selected: _selected,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              for (var i = 0; i < buckets.length; i++)
                Expanded(
                  child: Text(
                    buckets[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AnalyticsType.micro.copyWith(
                      fontSize: 7.5,
                      color: i == _selected ? EcColors.ink : EcColors.muted,
                      fontWeight: i == _selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 9),
          AnimatedSwitcher(
            duration: EcMotion.standard,
            child: Container(
              key: ValueKey('ack-detail-$_selected-${snapshot.period}'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected.tone.soft.withValues(alpha: .65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected.tone.color.withValues(alpha: .13),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnalyticsIconTile(
                    icon: selected.tone == AckTone.late
                        ? Icons.priority_high_rounded
                        : selected.tone == AckTone.watch
                        ? Icons.visibility_outlined
                        : Icons.bolt_rounded,
                    color: selected.tone.color,
                    soft: Colors.white.withValues(alpha: .65),
                    size: 28,
                    radius: 8,
                    iconSize: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              selected.label,
                              style: AnalyticsType.bodyStrong.copyWith(
                                fontSize: 10,
                                color: selected.tone.color,
                              ),
                            ),
                            const SizedBox(width: 5),
                            AnalyticsPill(
                              label: analyticsPercent(
                                selected.shareOf(snapshot.acknowledged),
                              ),
                              color: selected.tone.color,
                              soft: Colors.white.withValues(alpha: .55),
                              fontSize: 7.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2.5,
                              ),
                              border: false,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected.hint,
                          style: AnalyticsType.caption.copyWith(fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 11,
                color: EcColors.amber800,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Two reports breached the target on Nov 18 during the night-desk handover.',
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 8.5,
                    color: EcColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _medianBucket(List<AckBucket> buckets, int total) {
    if (total <= 0) return 0;
    final half = total / 2;
    var running = 0;
    for (var i = 0; i < buckets.length; i++) {
      if (running + buckets[i].count >= half) return i;
      running += buckets[i].count;
    }
    return buckets.length - 1;
  }
}

class _AckHeadline extends StatelessWidget {
  const _AckHeadline({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .055),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: .10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AnalyticsType.numberSmall.copyWith(
                fontSize: 16,
                color: color,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AnalyticsType.micro.copyWith(fontSize: 7.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Resolution and false reports
// ---------------------------------------------------------------------------

class ResolutionOutcomeCard extends StatelessWidget {
  const ResolutionOutcomeCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final total = snapshot.totalReports;
    return AnalyticsPanel(
      eyebrow: 'CLOSURE',
      title: 'Resolution & false reports',
      subtitle:
          'What happened after acknowledgment. Parts are mutually exclusive.',
      icon: Icons.insights_rounded,
      trailing: AnalyticsPill(
        label: '${snapshot.resolved} closed',
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        fontSize: 8.5,
      ),
      footer: AnalyticsFootnote(
        text: 'Resolution rate = resolved ÷ all reports. False reports are excluded from the numerator but stay in the denominator.',
        icon: Icons.calculate_outlined,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 430;
          final donut = _OutcomeDonut(snapshot: snapshot);
          final list = _OutcomeList(snapshot: snapshot);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (narrow) ...[
                Center(child: donut),
                const SizedBox(height: 10),
                list,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    donut,
                    const SizedBox(width: 14),
                    Expanded(child: list),
                  ],
                ),
              const SizedBox(height: 12),
              const AnalyticsRuleLabel(label: 'False-report review'),
              const SizedBox(height: 8),
              for (var i = 0; i < snapshot.falseReasons.length; i++) ...[
                if (i > 0) const SizedBox(height: 5),
                _FalseReasonRow(
                  reason: snapshot.falseReasons[i],
                  maxCount: snapshot.falseReasons
                      .map((reason) => reason.count)
                      .reduce((a, b) => a > b ? a : b),
                  total: total,
                ),
              ],
              const SizedBox(height: 9),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: EcColors.amberSoft.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: EcColors.amberLine.withValues(alpha: .6),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.fact_check_outlined,
                      size: 12,
                      color: EcColors.amber800,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${_pendingReview(snapshot)} of ${snapshot.falseReports} flagged reports are still with the abuse review desk.',
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 8.5,
                          color: EcColors.amber800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  int _pendingReview(AnalyticsSnapshot snapshot) {
    return math.max(1, (snapshot.falseReports * .34).round());
  }
}

class _OutcomeDonut extends StatelessWidget {
  const _OutcomeDonut({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: 3,
              centerSpaceRadius: 48,
              borderData: FlBorderData(show: false),
              sections: [
                for (final part in snapshot.outcomes)
                  PieChartSectionData(
                    value: part.count.toDouble(),
                    color: part.color,
                    radius: 18,
                    showTitle: false,
                    borderSide: const BorderSide(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                analyticsPercent(snapshot.resolutionRate),
                style: AnalyticsType.numberSmall.copyWith(fontSize: 21),
              ),
              Text(
                'resolved',
                style: AnalyticsType.micro.copyWith(fontSize: 8.5),
              ),
              const SizedBox(height: 1),
              Text(
                'target ${analyticsPercent(snapshot.resolutionTarget)}',
                style: AnalyticsType.micro.copyWith(
                  fontSize: 7,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OutcomeList extends StatelessWidget {
  const _OutcomeList({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < snapshot.outcomes.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          _OutcomeRow(part: snapshot.outcomes[i], total: snapshot.totalReports),
        ],
      ],
    );
  }
}

class _OutcomeRow extends StatelessWidget {
  const _OutcomeRow({required this.part, required this.total});

  final OutcomePart part;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: part.soft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(part.icon, size: 13, color: part.color),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    part.label,
                    style: AnalyticsType.bodyStrong.copyWith(fontSize: 10),
                  ),
                  const Spacer(),
                  Text(
                    '${part.count}',
                    style: AnalyticsType.numberSmall.copyWith(
                      fontSize: 11,
                      color: part.color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 30,
                    child: Text(
                      analyticsPercent(part.shareOf(total)),
                      textAlign: TextAlign.right,
                      style: AnalyticsType.micro.copyWith(fontSize: 8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                part.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AnalyticsType.micro.copyWith(fontSize: 8),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FalseReasonRow extends StatelessWidget {
  const _FalseReasonRow({
    required this.reason,
    required this.maxCount,
    required this.total,
  });

  final FalseReason reason;
  final int maxCount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = maxCount == 0 ? 0.0 : reason.count / maxCount;
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: reason.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 92,
          child: Text(
            reason.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.micro.copyWith(
              fontSize: 8.5,
              color: EcColors.inkSoft,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 5,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: EcColors.bg)),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0),
                    child: ColoredBox(
                      color: reason.color.withValues(alpha: .72),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 18,
          child: Text(
            '${reason.count}',
            textAlign: TextAlign.right,
            style: AnalyticsType.microStrong.copyWith(fontSize: 8.5),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 30,
          child: Text(
            analyticsPercent(total == 0 ? 0 : reason.count / total),
            textAlign: TextAlign.right,
            style: AnalyticsType.micro.copyWith(fontSize: 7.5),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Small supporting module: channel fingerprint (shared by charts section)
// ---------------------------------------------------------------------------

class ClusterFingerprintCard extends StatelessWidget {
  const ClusterFingerprintCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final maxReports = snapshot.clusters
        .map((cluster) => cluster.reports)
        .reduce((a, b) => a > b ? a : b);
    final values = [
      for (final cluster in snapshot.clusters)
        cluster.reports / math.max(1, maxReports),
    ];
    return AnalyticsPanel(
      eyebrow: 'BALANCE',
      title: 'Cluster fingerprint',
      subtitle: 'Volume shape across the six response clusters.',
      icon: Icons.radar_rounded,
      child: Column(
        children: [
          SizedBox(
            height: 170,
            child: Center(
              child: SizedBox(
                width: 156,
                height: 156,
                child: CustomPaint(
                  painter: AnalyticsRadarPainter(
                    values: values,
                    color: EcColors.emerald600,
                    fillOpacity: .16,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final cluster in snapshot.clusters)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: cluster.cluster.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      cluster.cluster.shortLabel,
                      style: AnalyticsType.micro.copyWith(fontSize: 8),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          AnalyticsScopeNote(
            text: 'A wide shape means volume is spread across clusters; a narrow shape means one or two clusters dominate.',
          ),
        ],
      ),
    );
  }
}
