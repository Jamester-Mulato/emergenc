import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'reports_painters.dart';
import 'reports_samples.dart';

// ---------------------------------------------------------------------------
// Section chrome
// ---------------------------------------------------------------------------

class ReportsSectionTitle extends StatelessWidget {
  const ReportsSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.top = 0,
    this.bottom = 12,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
                const SizedBox(height: 4),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 22)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: EcTheme.caption),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

class ReportsPanel extends StatelessWidget {
  const ReportsPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(15),
    this.radius = EcRadius.lg,
    this.color,
    this.border = false,
    this.onTap,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final bool border;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: shadow ?? EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class ReportsDividerLabel extends StatelessWidget {
  const ReportsDividerLabel({super.key, required this.label, this.top = 12});

  final String label;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 8),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: EcColors.mutedSoft,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(child: EcSoftDivider()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Metrics
// ---------------------------------------------------------------------------

class ReportsMetricTile extends StatelessWidget {
  const ReportsMetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.spark,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? caption;
  final Color color;
  final Color soft;
  final List<double>? spark;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: EdgeInsets.all(compact ? 11 : 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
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
                size: compact ? 26 : 30,
                radius: compact ? 9 : 10,
              ),
              const Spacer(),
              if (spark != null)
                SizedBox(
                  width: compact ? 32 : 40,
                  height: compact ? 16 : 18,
                  child: CustomPaint(
                    painter: _ReportsSparkPainter(values: spark!, color: color),
                  ),
                ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          Text(
            value,
            style: EcTheme.number.copyWith(
              fontSize: compact ? 18 : 22,
              color: EcColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: compact ? 8 : 9),
          ),
          if (caption != null) ...[
            const SizedBox(height: 3),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
    return onTap == null ? tile : EcPressable(onTap: onTap, child: tile);
  }
}

class _ReportsSparkPainter extends CustomPainter {
  const _ReportsSparkPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final span = (max - min).abs() < .01 ? 1.0 : max - min;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - min) / span) * (size.height - 2) - 1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawCircle(
      Offset(
        size.width,
        size.height - ((values.last - min) / span) * (size.height - 2) - 1,
      ),
      2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ReportsSparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class ReportsScoreBadge extends StatelessWidget {
  const ReportsScoreBadge({
    super.key,
    required this.label,
    required this.value,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
  });

  final String label;
  final String value;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 13.5, color: color),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsLegendDot extends StatelessWidget {
  const ReportsLegendDot({
    super.key,
    required this.color,
    required this.label,
    this.value,
  });

  final Color color;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        if (value != null) ...[
          const SizedBox(width: 4),
          Text(
            value!,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: EcColors.inkSoft,
            ),
          ),
        ],
      ],
    );
  }
}

class ReportsProgressRow extends StatelessWidget {
  const ReportsProgressRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.trailing,
    this.height = 7,
  });

  final String label;
  final double value;
  final Color color;
  final String? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                trailing ?? '${(value * 100).round()}%',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: const Duration(milliseconds: 700),
              curve: EcCurves.enter,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: height,
                backgroundColor: EcColors.mint,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small chips and meta
// ---------------------------------------------------------------------------

class ReportsMetaChip extends StatelessWidget {
  const ReportsMetaChip({
    super.key,
    required this.label,
    this.icon,
    this.color = EcColors.muted,
    this.soft = EcColors.surface2,
    this.fontSize = 10.5,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color soft;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: fontSize,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsChannelBadge extends StatelessWidget {
  const ReportsChannelBadge({
    super.key,
    required this.channel,
    this.fontSize = 10.5,
  });

  final EcChannel channel;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ReportsMetaChip(
      label: channel.label,
      icon: channel.icon,
      color: channel.color,
      soft: channel.color.withValues(alpha: .08),
      fontSize: fontSize,
    );
  }
}

class ReportsSeverityBar extends StatelessWidget {
  const ReportsSeverityBar({super.key, required this.severity});

  final EcSeverity severity;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Container(
            width: 12,
            height: 4,
            decoration: BoxDecoration(
              color: i <= EcSeverity.values.indexOf(severity)
                  ? severity.color
                  : EcColors.border,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          if (i != 2) const SizedBox(width: 2),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Status + routing
// ---------------------------------------------------------------------------

class ReportsStatusDot extends StatelessWidget {
  const ReportsStatusDot({super.key, required this.status, this.size = 8});

  final EcReportStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: status.color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: status.color.withValues(alpha: .30), blurRadius: 6),
        ],
      ),
    );
  }
}

class ReportsStatusLegend extends StatelessWidget {
  const ReportsStatusLegend({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: compact ? 8 : 10,
      runSpacing: 5,
      children: [
        for (final status in EcReportStatus.values)
          ReportsLegendDot(color: status.color, label: status.label),
      ],
    );
  }
}

class ReportsRouteStrip extends StatelessWidget {
  const ReportsRouteStrip({super.key, required this.steps, this.progress = .5});

  final List<ReportRouteStep> steps;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 18,
          child: CustomPaint(
            painter: ReportsRoutePainter(progress: progress),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      steps[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: i <= (progress * (steps.length - 1)).round()
                            ? EcColors.emerald700
                            : EcColors.mutedSoft,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      steps[i].detail,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Icons
// ---------------------------------------------------------------------------

class ReportsIconArt extends StatelessWidget {
  const ReportsIconArt({
    super.key,
    required this.name,
    required this.color,
    required this.soft,
    this.size = 36,
  });

  final String name;
  final Color color;
  final Color soft;
  final double size;

  IconData get _icon => switch (name) {
    'follow' => Icons.notifications_active_rounded,
    'restricted' => Icons.lock_rounded,
    'calendar' => Icons.calendar_month_rounded,
    'updates' => Icons.forum_rounded,
    'person' => Icons.person_rounded,
    'filter' => Icons.filter_alt_rounded,
    'office' => Icons.account_balance_rounded,
    'backup' => Icons.alt_route_rounded,
    'send' => Icons.send_rounded,
    'check' => Icons.check_circle_rounded,
    'shield' => Icons.shield_rounded,
    'star' => Icons.star_rounded,
    'lock' => Icons.lock_outline_rounded,
    'location' => Icons.my_location_rounded,
    'tag' => Icons.sell_rounded,
    _ => Icons.description_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return EcIconTile(icon: _icon, color: color, soft: soft, size: size);
  }
}

// ---------------------------------------------------------------------------
// Timeline / milestones
// ---------------------------------------------------------------------------

class ReportsMilestoneRow extends StatelessWidget {
  const ReportsMilestoneRow({
    super.key,
    required this.milestone,
    required this.last,
  });

  final ReportMilestone milestone;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = milestone.done ? EcColors.emerald700 : EcColors.mutedSoft;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: milestone.done ? EcColors.mint : EcColors.surface2,
                shape: BoxShape.circle,
                border: Border.all(
                  color: milestone.done ? EcColors.emerald200 : EcColors.border,
                ),
              ),
              child: Icon(
                milestone.done ? Icons.check_rounded : Icons.circle_outlined,
                size: 14,
                color: color,
              ),
            ),
            if (!last)
              Container(width: 2, height: 28, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        milestone.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                      ),
                    ),
                    Text(
                      milestone.time,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  milestone.detail,
                  style: EcTheme.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Office load
// ---------------------------------------------------------------------------

class ReportsOfficeRow extends StatelessWidget {
  const ReportsOfficeRow({
    super.key,
    required this.office,
    this.last = false,
    this.onTap,
  });

  final ReportOfficeLoad office;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final loadColor = office.load > .6
        ? EcColors.amber800
        : office.load > .4
        ? EcColors.blue800
        : EcColors.emerald700;
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EcIconTile(
              icon: office.cluster.icon,
              color: office.cluster.color,
              soft: office.cluster.soft,
              size: 34,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          office.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                        ),
                      ),
                      Text(
                        '${office.open} open',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: loadColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: office.load.clamp(0, 1),
                      minHeight: 5,
                      backgroundColor: EcColors.mint,
                      valueColor: AlwaysStoppedAnimation(loadColor),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        'Median ack ${office.medianAck}',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          'Backup: ${office.backup}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Integrity + tips
// ---------------------------------------------------------------------------

class ReportsIntegrityRow extends StatelessWidget {
  const ReportsIntegrityRow({super.key, required this.check});

  final ReportIntegrityCheck check;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportsIconArt(
            name: check.icon,
            color: EcColors.emerald700,
            soft: EcColors.mint,
            size: 28,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  check.label,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 1),
                Text(
                  check.detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: EcColors.emerald500,
          ),
        ],
      ),
    );
  }
}

class ReportsTipCard extends StatelessWidget {
  const ReportsTipCard({
    super.key,
    required this.tip,
    required this.index,
    required this.count,
    required this.onNext,
  });

  final String tip;
  final int index;
  final int count;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EcLottie('shield', size: 48),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'GOOD TO KNOW',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const Spacer(),
                    Text(
                      '${index + 1} / $count',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: EcMotion.standard,
                  child: Text(
                    tip,
                    key: ValueKey(tip),
                    style: EcTheme.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.45,
                      color: EcColors.inkSoft,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                EcPressable(
                  onTap: onNext,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next tip',
                        style: EcTheme.label.copyWith(
                          fontSize: 11,
                          color: EcColors.emerald700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 11,
                        color: EcColors.emerald700,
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

// ---------------------------------------------------------------------------
// Empty + skeleton
// ---------------------------------------------------------------------------

class ReportsEmpty extends StatelessWidget {
  const ReportsEmpty({
    super.key,
    required this.title,
    required this.message,
    required this.onReport,
    this.filtered = false,
    this.onClear,
  });

  final String title;
  final String message;
  final VoidCallback onReport;
  final bool filtered;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        gradient: EcGradients.mint,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        border: Border.all(color: EcColors.border),
      ),
      child: Column(
        children: [
          EcLottie('empty', size: 94, repeat: false),
          const SizedBox(height: 10),
          Text(title, style: EcTheme.h3, textAlign: TextAlign.center),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: EcTheme.small.copyWith(height: 1.5),
          ),
          const SizedBox(height: 15),
          if (filtered && onClear != null)
            EcSheenButton(
              label: 'Clear filters',
              icon: Icons.filter_alt_off_rounded,
              tone: EcButtonTone.ghost,
              height: 46,
              expand: false,
              onPressed: onClear,
            )
          else
            EcSheenButton(
              label: 'Report an emergency',
              icon: Icons.add_rounded,
              height: 48,
              expand: false,
              onPressed: onReport,
            ),
        ],
      ),
    );
  }
}

class ReportsSkeletonCard extends StatelessWidget {
  const ReportsSkeletonCard({super.key, this.index = 0});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EcShimmerBox(height: 42, width: 42, radius: 14),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcShimmerBox(height: 11, width: 160 + index * 10),
                    const SizedBox(height: 6),
                    const EcShimmerBox(height: 8, width: 210),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const EcShimmerBox(height: 7),
          const SizedBox(height: 8),
          const EcShimmerBox(height: 7, width: 240),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Archive
// ---------------------------------------------------------------------------

class ReportsArchiveCard extends StatelessWidget {
  const ReportsArchiveCard({
    super.key,
    required this.month,
    this.selected = false,
    this.onTap,
  });

  final ReportArchiveMonth month;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        width: 116,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald700 : EcColors.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: selected ? EcColors.emerald700 : EcColors.hairline,
          ),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              month.month,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 11,
                color: selected ? Colors.white : EcColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${month.total}',
              style: EcTheme.number.copyWith(
                fontSize: 20,
                color: selected ? EcColors.lime : EcColors.ink,
              ),
            ),
            Text(
              'reports',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: selected ? EcColors.heroMuted : EcColors.mutedSoft,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: month.total == 0 ? 0 : month.resolved / month.total,
                minHeight: 4,
                backgroundColor: selected
                    ? Colors.white.withValues(alpha: .16)
                    : EcColors.mint,
                valueColor: AlwaysStoppedAnimation(
                  selected ? EcColors.lime : EcColors.emerald600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${month.resolved} closed',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: selected ? EcColors.heroMuted : EcColors.mutedSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Misc
// ---------------------------------------------------------------------------

class ReportsButtonRow extends StatelessWidget {
  const ReportsButtonRow({
    super.key,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.secondaryIcon,
    required this.onSecondary,
  });

  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final IconData secondaryIcon;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: EcSheenButton(
            label: primaryLabel,
            icon: primaryIcon,
            height: 48,
            onPressed: onPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: EcSheenButton(
            label: secondaryLabel,
            icon: secondaryIcon,
            tone: EcButtonTone.ghost,
            height: 48,
            onPressed: onSecondary,
          ),
        ),
      ],
    );
  }
}

class ReportsAnimatedCount extends StatelessWidget {
  const ReportsAnimatedCount({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
  });

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: EcCurves.enter,
      builder: (context, v, _) =>
          Text('${v.round()}$suffix', style: style ?? EcTheme.number),
    );
  }
}

class ReportsSearchSummary extends StatelessWidget {
  const ReportsSearchSummary({
    super.key,
    required this.query,
    required this.onClear,
  });

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 7, 7),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 14,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              'Showing matches for “$query”',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 11),
            ),
          ),
          EcPressable(
            onTap: onClear,
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, size: 14, color: EcColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
