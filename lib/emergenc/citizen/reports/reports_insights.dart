import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import 'reports_models.dart';
import 'reports_widgets.dart';

class ReportsInsights extends StatefulWidget {
  const ReportsInsights({super.key, required this.metrics});

  final ReportMetrics metrics;

  @override
  State<ReportsInsights> createState() => _ReportsInsightsState();
}

class _ReportsInsightsState extends State<ReportsInsights> {
  ReportInsightRange _range = ReportInsightRange.week;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportsSectionTitle(
          eyebrow: 'Your numbers',
          title: 'Report insight',
          subtitle: 'A quiet read on what you have sent.',
          trailing: EcPill(
            label: _range.label,
            color: EcColors.emerald700,
            soft: EcColors.mint,
            fontSize: 10.5,
            dot: true,
          ),
          bottom: 10,
        ),
        ReportsPanel(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
          child: Column(
            children: [
              EcSegmented(
                options: ReportInsightRange.values
                    .map((range) => range.label)
                    .toList(growable: false),
                selected: _range.label,
                onChanged: (value) {
                  EcHaptics.tap();
                  setState(() {
                    _range = ReportInsightRange.values.firstWhere(
                      (range) => range.label == value,
                    );
                  });
                },
              ),
              const SizedBox(height: 11),
              SizedBox(height: 128, child: _ReportVolumeChart(range: _range)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ReportsLegendDot(
                    color: EcColors.emerald700,
                    label: 'Reports',
                    value: '${_range.reports.reduce((a, b) => a + b).round()}',
                  ),
                  const SizedBox(width: 13),
                  ReportsLegendDot(
                    color: EcColors.limeDeep,
                    label: 'Resolved',
                    value: '${_range.resolved.reduce((a, b) => a + b).round()}',
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 11),
              const EcSoftDivider(),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _InsightMetric(
                      value: '${widget.metrics.active}',
                      label: 'Still moving',
                      color: EcColors.blue800,
                      icon: Icons.bolt_rounded,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: _InsightMetric(
                      value: '4m',
                      label: 'Median ack',
                      color: EcColors.amber800,
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _InsightMetric(
                      value: widget.metrics.total == 0
                          ? '—'
                          : '${(widget.metrics.resolutionRate * 100).round()}%',
                      label: 'Closed',
                      color: EcColors.teal,
                      icon: Icons.check_circle_outline_rounded,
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

class _ReportVolumeChart extends StatelessWidget {
  const _ReportVolumeChart({required this.range});

  final ReportInsightRange range;

  @override
  Widget build(BuildContext context) {
    final maxValue = [
      ...range.reports,
      ...range.resolved,
    ].reduce((a, b) => a > b ? a : b);
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (range.reports.length - 1).toDouble(),
        minY: 0,
        maxY: maxValue + 4,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxValue / 2,
          getDrawingHorizontalLine: (value) => FlLine(
            color: EcColors.border.withValues(alpha: .65),
            strokeWidth: 1,
            dashArray: const [4, 4],
          ),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          _line(range.reports, EcColors.emerald700, true),
          _line(range.resolved, EcColors.limeDeep, false),
        ],
      ),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
    );
  }

  LineChartBarData _line(List<double> values, Color color, bool primary) {
    return LineChartBarData(
      spots: [
        for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
      ],
      isCurved: true,
      curveSmoothness: .32,
      color: color,
      barWidth: primary ? 2.8 : 2,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: primary,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .18), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _InsightMetric extends StatelessWidget {
  const _InsightMetric({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  final String value;
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 11, color: color),
              const Spacer(),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 16, color: EcColors.ink),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
