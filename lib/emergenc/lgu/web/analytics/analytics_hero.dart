import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';
import 'analytics_painters.dart';

/// Emerald analytics hero. Carries the reporting period, export action, live
/// window summary and a compact activity strip so the page opens with the
/// answer, not a filter bar.
class AnalyticsHero extends StatelessWidget {
  const AnalyticsHero({
    super.key,
    required this.snapshot,
    required this.onPeriodChanged,
    required this.onExport,
  });

  final AnalyticsSnapshot snapshot;
  final ValueChanged<AnalyticsPeriod> onPeriodChanged;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald700.withValues(alpha: .22),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: EcColors.emerald950.withValues(alpha: .18),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: AnalyticsDotGridPainter()),
          ),
          Positioned(
            right: -90,
            top: -120,
            child: _HeroOrb(
              size: 300,
              color: EcColors.lime.withValues(alpha: .10),
            ),
          ),
          Positioned(
            right: 130,
            bottom: -130,
            child: _HeroOrb(
              size: 230,
              color: EcColors.emerald300.withValues(alpha: .09),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width < AnalyticsBreakpoints.phone
                  ? 18
                  : 24,
              18,
              MediaQuery.sizeOf(context).width < AnalyticsBreakpoints.phone
                  ? 18
                  : 24,
              18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroTopRail(snapshot: snapshot),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 960;
                    final heading = _HeroHeading(
                      snapshot: snapshot,
                      onPeriodChanged: onPeriodChanged,
                      onExport: onExport,
                    );
                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          heading,
                          const SizedBox(height: 18),
                          _WindowPanel(snapshot: snapshot),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: heading),
                        const SizedBox(width: 28),
                        SizedBox(
                          width: 352,
                          child: _WindowPanel(snapshot: snapshot),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                _HeroFooterStrip(snapshot: snapshot),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOrb extends StatelessWidget {
  const _HeroOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white.withValues(alpha: .06)),
      ),
    );
  }
}

class _HeroTopRail extends StatelessWidget {
  const _HeroTopRail({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CABADBARAN CITY · LGU WORKSPACE',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.heroEyebrow.copyWith(fontSize: 8.5),
            ),
            const SizedBox(height: 2),
            Text(
              'Reports & Analytics',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.heroSub.copyWith(
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: .92),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
        final left = Row(
          mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Container(
              width: 33,
              height: 33,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: .12)),
              ),
              child: const Icon(
                Icons.insights_rounded,
                size: 16,
                color: EcColors.lime,
              ),
            ),
            const SizedBox(width: 9),
            if (compact) Expanded(child: titleBlock) else titleBlock,
          ],
        );
        final right = Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _GlassPill(
              label: 'SAMPLE DATASET',
              icon: Icons.science_outlined,
              color: EcColors.lime,
            ),
            _GlassPill(
              label: 'DEMO',
              color: Colors.white,
              background: Colors.white.withValues(alpha: .09),
            ),
            _GlassPill(
              label: snapshot.freshnessLabel,
              icon: Icons.sync_rounded,
              color: EcColors.heroMuted,
              background: Colors.transparent,
              border: false,
            ),
          ],
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [left, const SizedBox(height: 10), right],
          );
        }
        return Row(children: [left, const Spacer(), right]);
      },
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.label,
    required this.color,
    this.icon,
    this.background,
    this.border = true,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final Color? background;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? Colors.white.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(99),
        border: border
            ? Border.all(color: Colors.white.withValues(alpha: .11))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 8.5,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: .2,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeading extends StatelessWidget {
  const _HeroHeading({
    required this.snapshot,
    required this.onPeriodChanged,
    required this.onExport,
  });

  final AnalyticsSnapshot snapshot;
  final ValueChanged<AnalyticsPeriod> onPeriodChanged;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final narrow =
        MediaQuery.sizeOf(context).width < AnalyticsBreakpoints.tablet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: EcColors.lime.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: EcColors.lime.withValues(alpha: .25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: EcColors.lime,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'NOVEMBER REPORTING WINDOW',
                    style: EcTheme.heroEyebrow.copyWith(fontSize: 8.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Reports '),
              TextSpan(
                text: '& insights',
                style: EcTheme.heroTitle.copyWith(
                  fontSize: narrow ? 29 : 34,
                  color: EcColors.lime,
                ),
              ),
            ],
          ),
          style: EcTheme.heroTitle.copyWith(fontSize: narrow ? 29 : 34),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            'A clearer picture of every report — from the first touch at the duty desk to the closed case. '
            'Volume, acknowledgment, resolution and office load, in one sample view.',
            style: EcTheme.heroSub.copyWith(fontSize: 12, height: 1.55),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _GlassPill(
              label: snapshot.windowLabel,
              icon: Icons.calendar_month_rounded,
              color: Colors.white,
              background: Colors.white.withValues(alpha: .10),
            ),
            const _GlassPill(
              label: 'LGU-configured targets',
              icon: Icons.tune_rounded,
              color: EcColors.heroMuted,
              background: Colors.transparent,
            ),
            const _GlassPill(
              label: 'No personal data',
              icon: Icons.lock_outline_rounded,
              color: EcColors.heroMuted,
              background: Colors.transparent,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _HeroPeriodSwitch(
              selected: snapshot.period,
              onChanged: onPeriodChanged,
            ),
            _HeroAction(
              label: 'Export report',
              icon: Icons.download_rounded,
              primary: true,
              onTap: onExport,
            ),
            _HeroAction(
              label: 'Share view',
              icon: Icons.ios_share_rounded,
              onTap: () {
                ecSnack(
                  context,
                  'Share link is a design placeholder. Nothing leaves this sample screen.',
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroPeriodSwitch extends StatelessWidget {
  const _HeroPeriodSwitch({required this.selected, required this.onChanged});

  final AnalyticsPeriod selected;
  final ValueChanged<AnalyticsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: .11)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final period in AnalyticsPeriod.values)
            EcPressable(
              onTap: () => onChanged(period),
              child: AnimatedContainer(
                duration: EcMotion.fast,
                curve: EcCurves.enter,
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected == period
                      ? EcColors.lime
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  period.chipLabel,
                  style: TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: 9.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: selected == period
                        ? EcColors.emerald950
                        : Colors.white.withValues(alpha: .78),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: primary ? EcColors.lime : Colors.white.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: primary
                ? EcColors.limeDeep
                : Colors.white.withValues(alpha: .14),
          ),
          boxShadow: primary
              ? [
                  BoxShadow(
                    color: EcColors.lime.withValues(alpha: .22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: primary ? EcColors.emerald950 : Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: primary ? EcColors.emerald950 : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowPanel extends StatelessWidget {
  const _WindowPanel({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: EcColors.lime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'REPORTING WINDOW',
                  style: EcTheme.heroEyebrow.copyWith(fontSize: 8.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  snapshot.period.chipLabel,
                  style: EcTheme.heroSub.copyWith(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            snapshot.period.label,
            style: EcTheme.heroSub.copyWith(
              fontSize: 10.5,
              color: EcColors.heroMuted,
            ),
          ),
          const SizedBox(height: 13),
          _WindowActivityStrip(snapshot: snapshot),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  value: '${snapshot.totalReports}',
                  label: 'Reports',
                  hint: snapshot.period.chipLabel,
                  accent: EcColors.lime,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  value: analyticsPercent(snapshot.resolutionRate),
                  label: 'Resolved',
                  hint: '${snapshot.resolved} closed',
                  accent: EcColors.emerald300,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  value: snapshot.medianAckLabel,
                  label: 'Median ack',
                  hint: 'target ${snapshot.ackTargetMinutes.toInt()}m',
                  accent: EcColors.lime,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  value: '${snapshot.open}',
                  label: 'Open',
                  hint: '${snapshot.unacknowledged} unacknowledged',
                  accent: EcColors.amberSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 11,
                color: EcColors.lime,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'First touch beats target in ${analyticsPercent(snapshot.withinAckTargetRate)} of acknowledged reports.',
                  style: EcTheme.heroSub.copyWith(
                    fontSize: 8.5,
                    height: 1.4,
                    color: EcColors.heroMuted,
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    required this.hint,
    required this.accent,
  });

  final String value;
  final String label;
  final String hint;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .055),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.number.copyWith(fontSize: 21, color: Colors.white),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: EcTheme.heroSub.copyWith(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: .86),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.heroSub.copyWith(
              fontSize: 7.5,
              color: accent.withValues(alpha: .85),
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowActivityStrip extends StatelessWidget {
  const _WindowActivityStrip({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final points = snapshot.trend;
    if (points.isEmpty) return const SizedBox.shrink();
    final maxReports = points
        .map((point) => point.reports)
        .reduce((a, b) => a > b ? a : b);
    final peak = snapshot.peakTrendPoint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'REPORT VOLUME',
              style: EcTheme.heroEyebrow.copyWith(
                fontSize: 7.5,
                color: EcColors.heroMuted,
              ),
            ),
            const Spacer(),
            Text(
              'Peak ${peak.label} · ${peak.reports}',
              style: EcTheme.heroSub.copyWith(
                fontSize: 7.5,
                color: EcColors.lime,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 42,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i == points.length - 1 ? 0 : 2,
                    ),
                    child: Tooltip(
                      message:
                          '${points[i].label} · ${points[i].reports} reports',
                      child: Container(
                        height:
                            12 +
                            26 *
                                (points[i].reports /
                                    (maxReports == 0 ? 1 : maxReports)),
                        decoration: BoxDecoration(
                          color: points[i].weekend
                              ? EcColors.lime.withValues(alpha: .82)
                              : Colors.white.withValues(alpha: .22),
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              points.first.label,
              style: EcTheme.heroSub.copyWith(
                fontSize: 7,
                color: EcColors.heroMuted,
              ),
            ),
            const Spacer(),
            Text(
              points.last.label,
              style: EcTheme.heroSub.copyWith(
                fontSize: 7,
                color: EcColors.heroMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroFooterStrip extends StatelessWidget {
  const _HeroFooterStrip({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      _HeroFooterItem(
        icon: Icons.trending_up_rounded,
        label: 'vs. previous window',
        value: analyticsSignedPercent(snapshot.comparisonPercent),
        tone: EcColors.lime,
      ),
      _HeroFooterItem(
        icon: Icons.timer_outlined,
        label: 'within 15-minute first touch',
        value: analyticsPercent(snapshot.withinAckTargetRate),
        tone: EcColors.emerald300,
      ),
      _HeroFooterItem(
        icon: Icons.location_on_outlined,
        label: 'barangays reached',
        value: '${snapshot.barangaysReached} of 18',
        tone: Colors.white,
      ),
      _HeroFooterItem(
        icon: Icons.account_tree_outlined,
        label: 'offices in the loop',
        value: '${snapshot.activeOffices}',
        tone: Colors.white,
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return Wrap(
              spacing: 20,
              runSpacing: 10,
              children: [
                for (final item in items) SizedBox(width: 170, child: item),
              ],
            );
          }
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: items[i]),
                if (i < items.length - 1)
                  Container(
                    width: 1,
                    height: 24,
                    color: Colors.white.withValues(alpha: .08),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeroFooterItem extends StatelessWidget {
  const _HeroFooterItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: tone.withValues(alpha: .9)),
        const SizedBox(width: 6),
        Expanded(
          child: Row(
            children: [
              Text(
                value,
                style: EcTheme.number.copyWith(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.heroSub.copyWith(
                    fontSize: 8,
                    color: EcColors.heroMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Export flow
// ---------------------------------------------------------------------------

Future<void> showAnalyticsExportDialog(
  BuildContext context,
  AnalyticsSnapshot snapshot,
) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _AnalyticsExportDialog(snapshot: snapshot),
  );
}

class _AnalyticsExportDialog extends StatefulWidget {
  const _AnalyticsExportDialog({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<_AnalyticsExportDialog> createState() => _AnalyticsExportDialogState();
}

class _AnalyticsExportDialogState extends State<_AnalyticsExportDialog> {
  int _format = 0;
  bool _includeCharts = true;
  bool _includeNotes = true;
  bool _schedule = false;

  static const _formats = <_ExportFormat>[
    _ExportFormat(
      label: 'PDF report',
      extension: '.pdf',
      icon: Icons.picture_as_pdf_rounded,
      note: 'Print-ready A4 brief with charts and insight notes.',
      color: EcColors.red700,
      soft: EcColors.redSoft,
    ),
    _ExportFormat(
      label: 'CSV dataset',
      extension: '.csv',
      icon: Icons.table_chart_rounded,
      note: 'One row per report. Columns follow the analytics dictionary.',
      color: EcColors.emerald700,
      soft: EcColors.emerald50,
    ),
    _ExportFormat(
      label: 'Chart image',
      extension: '.png',
      icon: Icons.image_rounded,
      note: 'Transparent chart panels for briefings and slide decks.',
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final format = _formats[_format];
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: EcColors.hairline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AnalyticsIconTile(
                    icon: Icons.download_rounded,
                    size: 38,
                    radius: 12,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Export this view',
                          style: AnalyticsType.title.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.snapshot.period.label} · sample data only',
                          style: AnalyticsType.caption.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  AnalyticsIconAction(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.pop(context),
                    background: EcColors.bg,
                    border: EcColors.hairline,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const AnalyticsRuleLabel(label: 'Choose a format'),
              const SizedBox(height: 9),
              for (var i = 0; i < _formats.length; i++) ...[
                if (i > 0) const SizedBox(height: 7),
                _ExportFormatTile(
                  format: _formats[i],
                  selected: _format == i,
                  onTap: () => setState(() => _format = i),
                ),
              ],
              const SizedBox(height: 15),
              const AnalyticsRuleLabel(label: 'What to include'),
              const SizedBox(height: 5),
              _ExportToggle(
                label: 'Chart panels',
                hint: 'Volume, cluster, barangay and heatmap visuals.',
                value: _includeCharts,
                onChanged: (value) => setState(() => _includeCharts = value),
              ),
              _ExportToggle(
                label: 'Insight notes',
                hint: 'The written takeaways and sample-data disclaimer.',
                value: _includeNotes,
                onChanged: (value) => setState(() => _includeNotes = value),
              ),
              _ExportToggle(
                label: 'Schedule weekly delivery',
                hint: 'Design placeholder — no email is sent.',
                value: _schedule,
                onChanged: (value) => setState(() => _schedule = value),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: EcColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EcColors.hairline),
                ),
                child: Row(
                  children: [
                    Icon(format.icon, size: 15, color: format.color),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'EmergenC_LGU_Analytics_${widget.snapshot.period.compactLabel.replaceAll(' ', '')}${format.extension}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.microStrong.copyWith(
                          fontSize: 9.5,
                          color: EcColors.inkSoft,
                        ),
                      ),
                    ),
                    AnalyticsPill(
                      label: format.label,
                      color: format.color,
                      soft: format.soft,
                      fontSize: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Preview only. No file is generated in this design build.',
                style: AnalyticsType.micro.copyWith(fontSize: 8.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        side: const BorderSide(color: EcColors.border),
                        foregroundColor: EcColors.ink2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ecSnack(
                          context,
                          'Export preview only — no ${format.label.toLowerCase()} is generated.',
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: EcColors.emerald700,
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(format.icon, size: 15),
                      label: Text(
                        _schedule ? 'Schedule & export' : 'Generate preview',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportFormat {
  const _ExportFormat({
    required this.label,
    required this.extension,
    required this.icon,
    required this.note,
    required this.color,
    required this.soft,
  });

  final String label;
  final String extension;
  final IconData icon;
  final String note;
  final Color color;
  final Color soft;
}

class _ExportFormatTile extends StatelessWidget {
  const _ExportFormatTile({
    required this.format,
    required this.selected,
    required this.onTap,
  });

  final _ExportFormat format;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald50 : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.hairline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: format.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(format.icon, size: 16, color: format.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        format.label,
                        style: AnalyticsType.bodyStrong.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        format.extension,
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 8.5,
                          color: EcColors.mutedSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    format.note,
                    style: AnalyticsType.caption.copyWith(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? EcColors.emerald600 : Colors.transparent,
                border: Border.all(
                  color: selected ? EcColors.emerald600 : EcColors.borderStrong,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportToggle extends StatelessWidget {
  const _ExportToggle({
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AnalyticsType.bodyStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(hint, style: AnalyticsType.micro.copyWith(fontSize: 9)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: EcColors.emerald600,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
