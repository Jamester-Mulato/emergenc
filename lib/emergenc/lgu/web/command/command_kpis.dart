import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import 'command_models.dart';
import 'command_painters.dart';

class CmdMetricGrid extends StatelessWidget {
  const CmdMetricGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        if (narrow) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: _card(CmdSample.metrics[0])),
                  const SizedBox(width: 10),
                  Expanded(child: _card(CmdSample.metrics[1])),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _card(CmdSample.metrics[2])),
                  const SizedBox(width: 10),
                  Expanded(child: _card(CmdSample.metrics[3])),
                ],
              ),
              const SizedBox(height: 10),
              _card(CmdSample.metrics[4]),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < CmdSample.metrics.length; i++) ...[
              Expanded(child: _card(CmdSample.metrics[i])),
              if (i != CmdSample.metrics.length - 1) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }

  Widget _card(CmdMetric metric) => CmdMetricCard(metric: metric);
}

class CmdMetricCard extends StatelessWidget {
  const CmdMetricCard({super.key, required this.metric});

  final CmdMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x110B1F14),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: metric.soft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(metric.icon, size: 16, color: metric.color),
              ),
              const Spacer(),
              SizedBox(
                width: 52,
                height: 24,
                child: CustomPaint(
                  painter: CmdSparkPainter(
                    values: metric.spark,
                    color: metric.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                metric.value,
                style: EcTheme.number.copyWith(
                  fontSize: 30,
                  color: EcColors.ink,
                ),
              ),
              const SizedBox(width: 7),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: metric.soft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    metric.delta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 8,
                      color: metric.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(metric.label, style: EcTheme.caption.copyWith(fontSize: 11.5)),
          const SizedBox(height: 3),
          Text(
            metric.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}

class CmdHealthRow extends StatelessWidget {
  const CmdHealthRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Expanded(
          flex: 3,
          child: CmdHealthCard(
            title: 'Acknowledgment health',
            value: .78,
            caption: '78% acknowledged inside the sample window',
            color: EcColors.emerald600,
            footnote: '18 of 23 reports · oldest 04:01',
            icon: Icons.timer_outlined,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: CmdHealthCard(
            title: 'Resolution health',
            value: .62,
            caption: '62% of active sample cases closed',
            color: EcColors.teal,
            footnote: '17 closed today · 4 with updates',
            icon: Icons.check_circle_outline_rounded,
          ),
        ),
      ],
    );
  }
}

class CmdHealthCard extends StatelessWidget {
  const CmdHealthCard({
    super.key,
    required this.title,
    required this.value,
    required this.caption,
    required this.color,
    required this.footnote,
    required this.icon,
  });

  final String title;
  final double value;
  final String caption;
  final Color color;
  final String footnote;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 64,
            child: CustomPaint(
              painter: CmdGaugePainter(
                value: value,
                color: color,
                track: EcColors.mint,
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    Text(
                      '${(value * 100).round()}%',
                      style: EcTheme.number.copyWith(
                        fontSize: 17,
                        color: EcColors.ink,
                      ),
                    ),
                    Text('sample', style: EcTheme.tiny.copyWith(fontSize: 7.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    const Spacer(),
                    Icon(icon, size: 14, color: color),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.4),
                ),
                const SizedBox(height: 5),
                Text(
                  footnote,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 8.5,
                    color: color,
                    fontWeight: FontWeight.w700,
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

class CmdQueuePulse extends StatelessWidget {
  const CmdQueuePulse({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF072A1A), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Row(
        children: [
          const EcSosPulse(size: 36),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '8 reports still need an acknowledgment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(
                    color: Colors.white,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Oldest is 04:01 old · two cases have a named backup desk.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    color: EcColors.heroMuted,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: EcColors.lime,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'Review queue',
              style: EcTheme.tiny.copyWith(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: EcColors.emerald900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
