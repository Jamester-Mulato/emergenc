import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';
import 'analytics_painters.dart';

/// Volume trend. One panel carries the chart, the period comparison and the
/// plain-language reading of the shape.
class AnalyticsTrendSection extends StatefulWidget {
  const AnalyticsTrendSection({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<AnalyticsTrendSection> createState() => _AnalyticsTrendSectionState();
}

class _AnalyticsTrendSectionState extends State<AnalyticsTrendSection> {
  late TrendMode _mode = _defaultMode(widget.snapshot.period);

  static TrendMode _defaultMode(AnalyticsPeriod period) {
    return period == AnalyticsPeriod.quarter
        ? TrendMode.weekly
        : TrendMode.daily;
  }

  @override
  void didUpdateWidget(covariant AnalyticsTrendSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.period != widget.snapshot.period) {
      _mode = _defaultMode(widget.snapshot.period);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final points = _pointsFor(snapshot, _mode);
    final total = points.fold<int>(0, (sum, point) => sum + point.reports);
    final resolved = points.fold<int>(0, (sum, point) => sum + point.resolved);
    final peak = _peak(points);
    final quiet = _quiet(points);
    final showToggle = snapshot.period == AnalyticsPeriod.month;
    final canToggle = snapshot.period != AnalyticsPeriod.week;
    return AnalyticsPanel(
      eyebrow: 'OVER TIME',
      title: 'Volume & resolution trend',
      subtitle:
          '${_mode == TrendMode.daily ? 'Daily' : 'Weekly'} points · ${points.length} readings · weekend bars use a warmer tint',
      icon: Icons.show_chart_rounded,
      iconColor: EcColors.emerald700,
      iconSoft: EcColors.mint,
      trailing: showToggle
          ? AnalyticsSegmented(
              options: const ['Daily', 'Weekly'],
              selected: _mode == TrendMode.daily ? 'Daily' : 'Weekly',
              onSelected: (value) {
                setState(() {
                  _mode = value == 'Daily' ? TrendMode.daily : TrendMode.weekly;
                });
              },
              minWidth: 124,
              fontSize: 9,
            )
          : AnalyticsPill(
              label: snapshot.period == AnalyticsPeriod.week
                  ? 'Daily pulse'
                  : 'Weekly rollup',
              color: EcColors.emerald700,
              soft: EcColors.emerald50,
              icon: Icons.auto_graph_rounded,
              fontSize: 8.5,
            ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text: 'Bars behind the line summarise report volume. The average line is the mean across displayed points, not an LGU target.',
              icon: Icons.straighten_rounded,
            ),
          ),
          if (canToggle && !showToggle) ...[
            const SizedBox(width: 8),
            AnalyticsPill(
              label: _mode == TrendMode.daily ? 'Daily' : 'Weekly',
              color: EcColors.muted,
              soft: EcColors.bg,
              fontSize: 7.5,
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TrendHeadline(
            snapshot: snapshot,
            total: total,
            resolved: resolved,
            peak: peak,
            quiet: quiet,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AnalyticsLegend(
                items: [
                  AnalyticsLegendItem(
                    color: EcColors.emerald700,
                    label: 'Reports',
                    value: '$total',
                  ),
                  AnalyticsLegendItem(
                    color: EcColors.teal,
                    label: 'Resolved',
                    value: '$resolved',
                  ),
                  AnalyticsLegendItem(
                    color: EcColors.limeDeep,
                    label: 'Average',
                    dot: false,
                  ),
                ],
                spacing: 14,
              ),
              Text(
                snapshot.period.comparisonLabel,
                style: AnalyticsType.micro.copyWith(fontSize: 8),
              ),
              AnalyticsDelta(value: snapshot.comparisonPercent, fontSize: 8),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 252,
            child: _TrendChart(
              points: points,
              mode: _mode,
              average: total / math.max(1, points.length),
            ),
          ),
          const SizedBox(height: 11),
          _WeekendRhythm(points: points),
          const SizedBox(height: 13),
          AnalyticsSplit(
            left: AnalyticsInsight(
              eyebrow: 'THE SHAPE',
              title: _shapeTitle(points, peak),
              body:
                  '${peak.fullLabel} carried the highest volume at ${peak.reports} reports. ${quiet.fullLabel} was the quietest reading at ${quiet.reports}.',
              color: EcColors.emerald700,
              soft: EcColors.emerald50,
              icon: Icons.insights_rounded,
              metric: peak.label,
              footnote: 'Sample series; dates are illustrative.',
              compact: true,
            ),
            right: AnalyticsInsight(
              eyebrow: 'FIRST TOUCH',
              title: _ackTitle(points),
              body:
                  'The displayed points average ${analyticsMinutes(_averageAck(points))} to first touch. Use the acknowledgment card below for the full minute-by-minute distribution.',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
              icon: Icons.timer_outlined,
              metric: analyticsMinutes(_averageAck(points)),
              footnote:
                  'Time is measured from receipt to first human response.',
              compact: true,
            ),
            breakpoint: 760,
            gap: 12,
          ),
        ],
      ),
    );
  }

  List<TrendPoint> _pointsFor(AnalyticsSnapshot snapshot, TrendMode mode) {
    if (mode == TrendMode.daily || snapshot.period == AnalyticsPeriod.quarter) {
      return snapshot.trend;
    }
    return _aggregate(snapshot.trend);
  }

  List<TrendPoint> _aggregate(List<TrendPoint> points) {
    if (points.length <= 7) return points;
    final buckets = <TrendPoint>[];
    for (var start = 0; start < points.length; start += 7) {
      final end = math.min(start + 7, points.length);
      final slice = points.sublist(start, end);
      final reports = slice.fold<int>(0, (sum, point) => sum + point.reports);
      final resolved = slice.fold<int>(0, (sum, point) => sum + point.resolved);
      final ack =
          slice.fold<double>(0, (sum, point) => sum + point.ackMinutes) /
          math.max(1, slice.length);
      buckets.add(
        TrendPoint(
          label: slice.length == 1
              ? slice.first.label
              : '${slice.first.label}–${slice.last.label}',
          fullLabel: '${slice.first.fullLabel} to ${slice.last.fullLabel}',
          reports: reports,
          resolved: resolved,
          ackMinutes: ack,
          weekend: slice.any((point) => point.weekend),
        ),
      );
    }
    return buckets;
  }

  TrendPoint _peak(List<TrendPoint> points) {
    var best = points.first;
    for (final point in points) {
      if (point.reports > best.reports) best = point;
    }
    return best;
  }

  TrendPoint _quiet(List<TrendPoint> points) {
    var best = points.first;
    for (final point in points) {
      if (point.reports < best.reports) best = point;
    }
    return best;
  }

  double _averageAck(List<TrendPoint> points) {
    if (points.isEmpty) return 0;
    return points.fold<double>(0, (sum, point) => sum + point.ackMinutes) /
        points.length;
  }

  String _shapeTitle(List<TrendPoint> points, TrendPoint peak) {
    if (points.length < 2) return 'A single reading';
    final firstHalf = points.take(points.length ~/ 2);
    final secondHalf = points.skip(points.length ~/ 2);
    final first = firstHalf.fold<int>(0, (sum, point) => sum + point.reports);
    final second = secondHalf.fold<int>(0, (sum, point) => sum + point.reports);
    if (second > first) {
      return 'Volume is rising into the close of the window';
    }
    if (second < first) {
      return 'Volume eased after an early peak';
    }
    return 'Volume is broadly flat across the window';
  }

  String _ackTitle(List<TrendPoint> points) {
    if (points.isEmpty) return 'No acknowledgment readings';
    final first = points.first.ackMinutes;
    final last = points.last.ackMinutes;
    if (last < first) return 'First touch is trending faster';
    if (last > first) return 'First touch slowed at the end of the window';
    return 'First touch held steady';
  }
}

class _TrendHeadline extends StatelessWidget {
  const _TrendHeadline({
    required this.snapshot,
    required this.total,
    required this.resolved,
    required this.peak,
    required this.quiet,
  });

  final AnalyticsSnapshot snapshot;
  final int total;
  final int resolved;
  final TrendPoint peak;
  final TrendPoint quiet;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final items = <Widget>[
          _TrendMetric(
            value: '$total',
            label: 'Reports in view',
            hint: snapshot.period.windowNoun,
            color: EcColors.emerald700,
            soft: EcColors.emerald50,
            icon: Icons.description_outlined,
          ),
          _TrendMetric(
            value: '$resolved',
            label: 'Resolved in view',
            hint: analyticsPercent(total == 0 ? 0 : resolved / total),
            color: EcColors.teal,
            soft: EcColors.mint,
            icon: Icons.check_circle_outline_rounded,
          ),
          _TrendMetric(
            value: peak.label,
            label: 'Peak reading',
            hint: '${peak.reports} reports',
            color: EcColors.road,
            soft: EcColors.roadSoft,
            icon: Icons.local_fire_department_outlined,
          ),
          _TrendMetric(
            value: quiet.label,
            label: 'Quietest reading',
            hint: '${quiet.reports} reports',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            icon: Icons.nightlight_outlined,
          ),
        ];
        if (constraints.maxWidth < 720) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                SizedBox(width: (constraints.maxWidth - 8) / 2, child: item),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: items[i]),
            ],
          ],
        );
      },
    );
  }
}

class _TrendMetric extends StatelessWidget {
  const _TrendMetric({
    required this.value,
    required this.label,
    required this.hint,
    required this.color,
    required this.soft,
    required this.icon,
  });

  final String value;
  final String label;
  final String hint;
  final Color color;
  final Color soft;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: soft.withValues(alpha: .52),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 7.5,
                    letterSpacing: .5,
                    fontWeight: FontWeight.w700,
                    color: color.withValues(alpha: .82),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.numberSmall.copyWith(
              fontSize: value.length > 9 ? 13 : 18,
              color: EcColors.ink,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.micro.copyWith(fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({
    required this.points,
    required this.mode,
    required this.average,
  });

  final List<TrendPoint> points;
  final TrendMode mode;
  final double average;

  @override
  Widget build(BuildContext context) {
    final maxReports = points
        .map((point) => math.max(point.reports, point.resolved))
        .reduce((a, b) => a > b ? a : b);
    final maxY = math.max(1.0, maxReports * 1.3);
    final interval = math.max(1.0, (maxY / 4).ceilToDouble());
    final labelEvery = points.length > 14 ? 3 : 1;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: math.max(1, points.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        clipData: const FlClipData.all(),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (spot) => EcColors.emerald900,
            tooltipBorderRadius: BorderRadius.circular(8),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 7,
            ),
            getTooltipItems: (spots) {
              return [
                for (final spot in spots)
                  LineTooltipItem(
                    '${spot.barIndex == 0 ? 'Reports' : 'Resolved'} · ',
                    const TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w500,
                      color: EcColors.heroMuted,
                    ),
                    children: [
                      TextSpan(
                        text: '${spot.y.round()}',
                        style: TextStyle(
                          fontFamily: EcTheme.buttonFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: spot.barIndex == 0
                              ? EcColors.lime
                              : EcColors.emerald300,
                        ),
                      ),
                    ],
                  ),
              ];
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: EcColors.border.withValues(alpha: .55),
            strokeWidth: 1,
            dashArray: const [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: average,
              color: EcColors.limeDeep.withValues(alpha: .7),
              strokeWidth: 1,
              dashArray: const [5, 4],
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
              reservedSize: 27,
              interval: interval,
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
              reservedSize: 25,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                final show =
                    index == 0 ||
                    index == points.length - 1 ||
                    index % labelEvery == 0;
                if (!show) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(
                    points[index].label
                        .replaceAll('Nov ', '')
                        .replaceAll('Sep ', 'S'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AnalyticsType.micro.copyWith(
                      fontSize: 7.5,
                      color: points[index].weekend
                          ? EcColors.road
                          : EcColors.muted,
                      fontWeight: points[index].weekend
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          _line(
            points: points,
            valueOf: (point) => point.reports.toDouble(),
            color: EcColors.emerald700,
            fill: true,
          ),
          _line(
            points: points,
            valueOf: (point) => point.resolved.toDouble(),
            color: EcColors.teal,
            fill: false,
          ),
        ],
      ),
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeOutCubic,
    );
  }

  LineChartBarData _line({
    required List<TrendPoint> points,
    required double Function(TrendPoint) valueOf,
    required Color color,
    required bool fill,
  }) {
    return LineChartBarData(
      spots: [
        for (var i = 0; i < points.length; i++)
          FlSpot(i.toDouble(), valueOf(points[i])),
      ],
      isCurved: true,
      curveSmoothness: .28,
      color: color,
      barWidth: fill ? 2.7 : 1.9,
      isStrokeCapRound: true,
      dashArray: fill ? null : const [4, 3],
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, bar, index) {
          final isLast = index == points.length - 1;
          return FlDotCirclePainter(
            radius: isLast ? 3.1 : 0,
            color: Colors.white,
            strokeWidth: isLast ? 1.8 : 0,
            strokeColor: color,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: fill,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .22), color.withValues(alpha: .01)],
        ),
      ),
    );
  }
}

class _WeekendRhythm extends StatelessWidget {
  const _WeekendRhythm({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final values = [for (final point in points) point.reports.toDouble()];
    final peakIndex = values.isEmpty
        ? -1
        : values.indexOf(values.reduce(math.max));
    return LayoutBuilder(
      builder: (context, constraints) {
        final bars = SizedBox(
          width: math.min(190, constraints.maxWidth * .48),
          height: 19,
          child: CustomPaint(
            painter: AnalyticsMiniBarsPainter(
              values: values,
              color: EcColors.emerald300,
              highlight: peakIndex,
              highlightColor: EcColors.emerald700,
              gap: 2,
            ),
          ),
        );
        final label = Text(
          'VOLUME SHAPE',
          style: AnalyticsType.label.copyWith(
            fontSize: 7.5,
            color: EcColors.mutedSoft,
          ),
        );
        final legend = const AnalyticsLegend(
          items: [
            AnalyticsLegendItem(color: EcColors.emerald300, label: 'Reading'),
            AnalyticsLegendItem(color: EcColors.emerald700, label: 'Peak'),
          ],
          spacing: 8,
        );
        final count = Text(
          '${points.length} readings',
          style: AnalyticsType.micro.copyWith(fontSize: 8),
        );
        if (constraints.maxWidth < 540) {
          return Column(
            children: [
              Row(
                children: [
                  label,
                  const SizedBox(width: 9),
                  Expanded(child: bars),
                  const SizedBox(width: 8),
                  count,
                ],
              ),
              const SizedBox(height: 5),
              Align(alignment: Alignment.centerLeft, child: legend),
            ],
          );
        }
        return Row(
          children: [
            label,
            const SizedBox(width: 9),
            bars,
            const SizedBox(width: 8),
            legend,
            const Spacer(),
            count,
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Channels
// ---------------------------------------------------------------------------

class ChannelMixCard extends StatelessWidget {
  const ChannelMixCard({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final channels = snapshot.channels;
    final total = snapshot.totalReports;
    final fastest = [...channels]..sort((a, b) => b.count.compareTo(a.count));
    return AnalyticsPanel(
      eyebrow: 'INTAKE',
      title: 'How reports arrived',
      subtitle:
          'Every channel lands in the same queue, but not at the same pace.',
      icon: Icons.call_split_rounded,
      iconColor: EcColors.violet,
      iconSoft: EcColors.violetSoft,
      trailing: AnalyticsPill(
        label: '${channels.length} channels',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
        fontSize: 8.5,
      ),
      footer: AnalyticsFootnote(
        text:
            'Channel counts sum to ${snapshot.totalReports}. A report may be followed up by phone even when it arrived in the app.',
        icon: Icons.alt_route_rounded,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${fastest.first.channel.label} is the front door',
                  style: AnalyticsType.bodyStrong.copyWith(fontSize: 10.5),
                ),
              ),
              Text(
                analyticsPercent(fastest.first.shareOf(total)),
                style: AnalyticsType.numberSmall.copyWith(
                  fontSize: 16,
                  color: EcColors.violet,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 20,
            child: CustomPaint(
              painter: AnalyticsStackedBarPainter(
                values: [for (final channel in channels) channel.count],
                colors: [for (final channel in channels) channel.channel.color],
                gap: 2,
                height: 16,
              ),
            ),
          ),
          const SizedBox(height: 9),
          AnalyticsLegend(
            items: [
              for (final channel in channels)
                AnalyticsLegendItem(
                  color: channel.channel.color,
                  label: channel.channel.label,
                  value: '${channel.count}',
                ),
            ],
            spacing: 11,
            runSpacing: 6,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 620 ? 3 : 2;
              final gap = 7.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final channel in channels)
                    SizedBox(
                      width: width,
                      child: _ChannelTile(channel: channel, total: total),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({required this.channel, required this.total});

  final ChannelMetric channel;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = channel.channel.color;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.bg.withValues(alpha: .66),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(channel.channel.icon, size: 13, color: color),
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
                        channel.channel.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.microStrong.copyWith(
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                    Text(
                      analyticsPercent(channel.shareOf(total)),
                      style: AnalyticsType.micro.copyWith(
                        fontSize: 8,
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Text(
                      '${channel.count}',
                      style: AnalyticsType.numberSmall.copyWith(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      channel.growing
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 9,
                      color: channel.growing
                          ? EcColors.emerald600
                          : EcColors.red700,
                    ),
                    Flexible(
                      child: Text(
                        '${channel.changePercent.abs().toStringAsFixed(1)}%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 7.5,
                          color: channel.growing
                              ? EcColors.emerald700
                              : EcColors.red700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'demo',
                      style: AnalyticsType.micro.copyWith(
                        fontSize: 6.5,
                        color: EcColors.mutedSoft,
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
  }
}
