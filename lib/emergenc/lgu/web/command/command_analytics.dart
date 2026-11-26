import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../lgu_web_kit.dart';
import 'command_models.dart';
import 'command_painters.dart';

class CmdResponseView extends StatelessWidget {
  const CmdResponseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            final trend = _TrendCard();
            final ack = _AckCard();
            final heat = _HeatCard();
            final offices = _OfficeCard();
            if (narrow) {
              return Column(
                children: [
                  trend,
                  const SizedBox(height: 10),
                  ack,
                  const SizedBox(height: 10),
                  heat,
                  const SizedBox(height: 10),
                  offices,
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: trend),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: ack),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: heat),
                    const SizedBox(width: 10),
                    Expanded(flex: 3, child: offices),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        const CmdResolutionStrip(),
      ],
    );
  }
}

class _TrendCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Frame(
      title: 'Reporting trend',
      subtitle: 'Reports, resolutions and escalations · last 7 days',
      trailing: const LguWebChip(
        label: 'SAMPLE TREND',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        fontSize: 8,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 44,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 11,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: EcColors.border.withValues(alpha: .65),
                    strokeWidth: 1,
                    dashArray: const [4, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= CmdSample.trend.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            CmdSample.trend[index].label,
                            style: EcTheme.tiny.copyWith(fontSize: 8.5),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                lineBarsData: [
                  _line(
                    CmdSample.trend.map((e) => e.reports).toList(),
                    EcColors.emerald700,
                    true,
                  ),
                  _line(
                    CmdSample.trend.map((e) => e.resolved).toList(),
                    EcColors.limeDeep,
                    false,
                  ),
                  _line(
                    CmdSample.trend.map((e) => e.escalated).toList(),
                    EcColors.sos,
                    false,
                  ),
                ],
              ),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: const [
              _Legend(color: EcColors.emerald700, label: 'Reports'),
              SizedBox(width: 12),
              _Legend(color: EcColors.limeDeep, label: 'Resolved'),
              SizedBox(width: 12),
              _Legend(color: EcColors.sos, label: 'Escalated'),
              Spacer(),
              Text(
                'Peak Thu · 39 sample reports',
                style: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 8.5,
                  color: EcColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(List<double> values, Color color, bool primary) {
    return LineChartBarData(
      spots: [
        for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
      ],
      isCurved: true,
      curveSmoothness: .30,
      color: color,
      barWidth: primary ? 3 : 2,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: primary,
        getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
          radius: 3,
          color: Colors.white,
          strokeWidth: 2,
          strokeColor: color,
        ),
      ),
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

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
      ],
    );
  }
}

class _AckCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Frame(
      title: 'Acknowledgment bands',
      subtitle: 'Sample first-touch window',
      trailing: const LguWebChip(
        label: '4m MEDIAN',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (final bucket in CmdSample.ackBuckets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          bucket.label,
                          style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                        ),
                      ),
                      Text(
                        '${bucket.value.round()}%',
                        style: EcTheme.number.copyWith(
                          fontSize: 11,
                          color: bucket.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: bucket.value / 100,
                      minHeight: 7,
                      backgroundColor: EcColors.mint,
                      valueColor: AlwaysStoppedAnimation(bucket.color),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 14,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '42% acknowledged under 3 minutes in this sample. Targets are set by the LGU.',
                    style: EcTheme.tiny.copyWith(fontSize: 8.5, height: 1.4),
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

class _HeatCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Frame(
      title: 'Weekly rhythm',
      subtitle: 'When sample reports arrive',
      trailing: const LguWebChip(
        label: 'MID-WEEK',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: CmdHeatmapPainter(values: CmdSample.weekHeat),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final day in CmdSample.heatDays)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: EcTheme.tiny.copyWith(fontSize: 8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                size: 12,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Most sample reports arrive Wednesday to Friday, late morning.',
                  style: EcTheme.tiny.copyWith(fontSize: 8.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfficeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Frame(
      title: 'Office load',
      subtitle: 'Open cases and sample median ack',
      trailing: const LguWebChip(
        label: 'SAMPLE LOAD',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.officeLoads.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.officeLoads.length - 1 ? 0 : 8,
              ),
              child: _OfficeRow(load: CmdSample.officeLoads[i]),
            ),
        ],
      ),
    );
  }
}

class _OfficeRow extends StatelessWidget {
  const _OfficeRow({required this.load});
  final CmdOfficeLoad load;

  @override
  Widget build(BuildContext context) {
    final color = load.load > .55 ? EcColors.amber800 : EcColors.emerald700;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: load.cluster.soft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(load.cluster.icon, size: 14, color: load.cluster.color),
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
                      load.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                    ),
                  ),
                  Text(
                    '${load.open} open',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 8,
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: load.load,
                  minHeight: 6,
                  backgroundColor: EcColors.mint,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'Median ${load.median}',
                    style: EcTheme.tiny.copyWith(fontSize: 7.5),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      'Backup: ${load.backup}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 7.5),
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

class CmdResolutionStrip extends StatelessWidget {
  const CmdResolutionStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return _Frame(
      title: 'Resolution mix',
      subtitle: 'Sample case outcomes',
      trailing: const LguWebChip(
        label: 'DEMO',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 8,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: CustomPaint(
              painter: CmdDonutPainter(
                segments: const [
                  CmdDonutSlice(value: .64, color: EcColors.emerald600),
                  CmdDonutSlice(value: .24, color: EcColors.amber),
                  CmdDonutSlice(value: .12, color: EcColors.sos),
                ],
                thickness: 16,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '46',
                      style: EcTheme.number.copyWith(
                        fontSize: 20,
                        color: EcColors.ink,
                      ),
                    ),
                    Text('cases', style: EcTheme.tiny.copyWith(fontSize: 7.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          const Expanded(
            child: Column(
              children: [
                _ResolutionRow(
                  color: EcColors.emerald600,
                  label: 'Resolved in sample window',
                  value: '29',
                ),
                SizedBox(height: 7),
                _ResolutionRow(
                  color: EcColors.amber,
                  label: 'Still open or waiting',
                  value: '11',
                ),
                SizedBox(height: 7),
                _ResolutionRow(
                  color: EcColors.sos,
                  label: 'Escalated to backup',
                  value: '6',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolutionRow extends StatelessWidget {
  const _ResolutionRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Expanded(child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 9))),
        Text(value, style: EcTheme.number.copyWith(fontSize: 11, color: color)),
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: EcTheme.tiny.copyWith(fontSize: 8.5),
                      ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
          const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: const EdgeInsets.all(12), child: child),
        ],
      ),
    );
  }
}
