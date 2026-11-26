import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_painters.dart';

// ---------------------------------------------------------------------------
// Breadcrumb + page chrome
// ---------------------------------------------------------------------------

class DetailBreadcrumbBar extends StatelessWidget {
  const DetailBreadcrumbBar({
    super.key,
    required this.report,
    this.onBack,
    this.onShare,
    this.onOverflow,
  });

  final EcReport report;
  final VoidCallback? onBack;
  final VoidCallback? onShare;
  final VoidCallback? onOverflow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 620;
        return Row(
          children: [
            DetailIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back to Office Inbox',
              onPressed: onBack,
            ),
            const SizedBox(width: 9),
            if (narrow)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CASE DETAIL',
                      style: EcTheme.eyebrow.copyWith(fontSize: 9),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      report.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.h3.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: Row(
                  children: [
                    Text(
                      'LGU',
                      style: EcTheme.eyebrow.copyWith(
                        fontSize: 9,
                        color: EcColors.muted,
                      ),
                    ),
                    const _CrumbChevron(),
                    Text(
                      'Office Inbox',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.muted,
                      ),
                    ),
                    const _CrumbChevron(),
                    Text(
                      report.id,
                      style: EcTheme.smallStrong.copyWith(
                        fontSize: 11,
                        color: EcColors.emerald800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    DetailChip(
                      label: report.cluster.shortLabel,
                      color: report.cluster.color,
                      soft: report.cluster.soft,
                      icon: report.cluster.icon,
                      fontSize: 9,
                      dense: true,
                    ),
                    const SizedBox(width: 6),
                    DetailChip(
                      label: 'Sample case',
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 8),
            DetailIconButton(
              icon: Icons.ios_share_rounded,
              tooltip: 'Share case link',
              onPressed: onShare,
            ),
            const SizedBox(width: 6),
            DetailIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'More case actions',
              onPressed: onOverflow,
            ),
          ],
        );
      },
    );
  }
}

class _CrumbChevron extends StatelessWidget {
  const _CrumbChevron();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 13,
        color: EcColors.mutedSoft,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------

class DetailCaseHero extends StatelessWidget {
  const DetailCaseHero({
    super.key,
    required this.report,
    required this.acknowledged,
    required this.escalated,
    this.onAcknowledge,
    this.onEscalate,
    this.onShare,
    this.onCall911,
  });

  final EcReport report;
  final bool acknowledged;
  final bool escalated;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onEscalate;
  final VoidCallback? onShare;
  final VoidCallback? onCall911;

  @override
  Widget build(BuildContext context) {
    final resolved = report.status == EcReportStatus.resolved;
    final progress = _progressIndex(acknowledged, resolved, escalated);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: escalated || report.severity == EcSeverity.critical
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF061E12),
                  Color(0xFF083A24),
                  Color(0xFF0A5B2F),
                  Color(0xFF0E7A3E),
                ],
                stops: [0, .38, .72, 1],
              )
            : EcGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: escalated
                ? EcColors.red.withValues(alpha: .18)
                : EcColors.emerald700.withValues(alpha: .30),
            blurRadius: 38,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: DetailHeroPatternPainter()),
            ),
          ),
          Positioned(
            right: -90,
            top: -120,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      EcColors.lime.withValues(alpha: .11),
                      EcColors.lime.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 700;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _topRow(context, narrow),
                    const SizedBox(height: 18),
                    if (narrow)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _titleBlock(context),
                          const SizedBox(height: 16),
                          _clockCard(context, progress),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _titleBlock(context)),
                          const SizedBox(width: 24),
                          _clockCard(context, progress),
                        ],
                      ),
                    const SizedBox(height: 18),
                    _metricRow(narrow),
                    const SizedBox(height: 18),
                    DetailHeroStepRail(
                      report: report,
                      acknowledged: acknowledged,
                      resolved: resolved,
                      escalated: escalated,
                    ),
                    const SizedBox(height: 16),
                    _disclosureBar(narrow),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _topRow(BuildContext context, bool narrow) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DetailChip(
          label: report.cluster.label.toUpperCase(),
          color: Colors.white,
          soft: Colors.white.withValues(alpha: .11),
          icon: report.cluster.icon,
          fontSize: 9.5,
          dense: true,
        ),
        DetailChip(
          label: report.severity.label.toUpperCase(),
          color: report.severity.color,
          soft: report.severity.soft,
          dot: true,
          fontSize: 9.5,
          dense: true,
        ),
        DetailChip(
          label: escalated ? 'ESCALATED' : report.status.label.toUpperCase(),
          color: escalated ? Colors.white : EcColors.emerald900,
          soft: escalated ? EcColors.red : EcColors.lime,
          icon: escalated ? Icons.sync_problem_rounded : Icons.bolt_rounded,
          fontSize: 9.5,
          dense: true,
        ),
        if (report.anonymous)
          DetailChip(
            label: 'ANONYMOUS',
            color: EcColors.heroMuted,
            soft: Colors.white.withValues(alpha: .08),
            icon: Icons.visibility_off_rounded,
            fontSize: 9,
            dense: true,
          ),
        const SizedBox(width: 2),
        if (!acknowledged)
          DetailButton(
            label: 'Acknowledge',
            icon: Icons.check_rounded,
            tone: DetailButtonTone.lime,
            size: DetailButtonSize.small,
            onPressed: onAcknowledge,
          )
        else
          DetailButton(
            label: 'Acknowledged',
            icon: Icons.check_circle_rounded,
            tone: DetailButtonTone.secondary,
            size: DetailButtonSize.small,
            enabled: false,
            onPressed: () {},
          ),
        if (!acknowledged)
          DetailButton(
            label: 'Escalate',
            icon: Icons.sync_rounded,
            tone: DetailButtonTone.secondary,
            size: DetailButtonSize.small,
            onPressed: onEscalate,
          ),
        DetailButton(
          label: '911 first',
          icon: Icons.call_rounded,
          tone: DetailButtonTone.danger,
          size: DetailButtonSize.small,
          onPressed: onCall911,
        ),
        DetailIconButton(
          icon: Icons.ios_share_rounded,
          tooltip: 'Share case',
          onPressed: onShare,
          soft: Colors.white.withValues(alpha: .10),
          border: Colors.white.withValues(alpha: .14),
          color: Colors.white,
          size: 34,
        ),
      ],
    );
  }

  Widget _titleBlock(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Colors.white.withValues(alpha: .12)),
              ),
              child: Text(
                report.id,
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 10,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .9,
                  color: EcColors.lime,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 7),
            DetailChip(
              label: 'DEMO RECORD',
              color: EcColors.heroMuted,
              soft: Colors.white.withValues(alpha: .07),
              fontSize: 9,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          report.type,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.heroTitle.copyWith(
            fontSize: 34,
            height: 1.04,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 12,
          runSpacing: 5,
          children: [
            _HeroMeta(icon: Icons.pin_drop_rounded, label: report.barangay),
            _HeroMeta(icon: Icons.place_outlined, label: report.landmark),
            _HeroMeta(
              icon: report.channel.icon,
              label: 'Via ${report.channel.label}',
            ),
          ],
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            DetailSample.summary(report),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.heroSub.copyWith(
              fontSize: 12.5,
              height: 1.55,
              color: Colors.white.withValues(alpha: .74),
            ),
          ),
        ),
      ],
    );
  }

  Widget _clockCard(BuildContext context, int progress) {
    final remaining = DetailSample.ackRemaining(report);
    final overdue = remaining < 0 && !acknowledged;
    final color = acknowledged
        ? EcColors.lime
        : overdue
        ? const Color(0xFFFF8D85)
        : Colors.white;
    return Container(
      width: 214,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const DetailMicroLabel(
                'CASE CLOCK',
                color: EcColors.heroMuted,
                fontSize: 9,
              ),
              const Spacer(),
              if (!acknowledged)
                DetailLiveDot(
                  color: overdue ? const Color(0xFFFF8D85) : EcColors.lime,
                  size: 5.5,
                ),
            ],
          ),
          const SizedBox(height: 5),
          DetailTicker(since: report.sentAt, color: Colors.white, fontSize: 31),
          const SizedBox(height: 1),
          Text(
            'Elapsed from receipt · live sample',
            style: EcTheme.tiny.copyWith(
              fontSize: 9.5,
              color: EcColors.heroMuted,
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: Colors.white.withValues(alpha: .10)),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                acknowledged
                    ? Icons.mark_email_read_rounded
                    : overdue
                    ? Icons.timer_off_rounded
                    : Icons.timer_outlined,
                size: 13,
                color: color,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  acknowledged
                      ? 'Acknowledged · ${DetailSample.ackTargetLabel(report)} target'
                      : overdue
                      ? 'Acknowledgment overdue'
                      : 'Ack due in ${detailDuration(remaining.abs())}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: acknowledged ? 1 : DetailSample.ackProgress(report),
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: .12),
              valueColor: AlwaysStoppedAnimation(
                acknowledged ? EcColors.lime : color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricRow(bool narrow) {
    final metrics = DetailSample.heroMetrics(report);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = narrow ? 2 : 4;
        final gap = narrow ? 7.0 : 8.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < metrics.length; i++)
              SizedBox(
                width: width,
                child: _HeroMetricTile(
                  metric: metrics[i],
                  first: i == 0,
                  since: report.sentAt,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _disclosureBar(bool narrow) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .10)),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: EcColors.red.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.call_rounded,
              size: 12,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              narrow ? '911 first. This desk view does not replace a call.' : '911 first. In immediate danger, call 911. This LGU desk view is sample data and does not dispatch anyone.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 10,
                height: 1.4,
                color: EcColors.heroMuted,
              ),
            ),
          ),
          if (!narrow) ...[
            const SizedBox(width: 10),
            const DetailChip(
              label: 'NO DISPATCH',
              color: EcColors.heroMuted,
              soft: Color(0x14FFFFFF),
              fontSize: 9,
              dense: true,
            ),
          ],
        ],
      ),
    );
  }

  int _progressIndex(bool acknowledged, bool resolved, bool escalated) {
    if (resolved) return 3;
    if (report.status == EcReportStatus.inProgress) return 2;
    if (escalated) return 2;
    if (acknowledged) return 1;
    return 0;
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: EcColors.lime),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.heroMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroMetricTile extends StatelessWidget {
  const _HeroMetricTile({
    required this.metric,
    required this.first,
    required this.since,
  });

  final DetailMetric metric;
  final bool first;
  final DateTime since;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: .11)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(metric.icon, size: 13, color: EcColors.heroMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  metric.label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: 9,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .65,
                    color: EcColors.heroMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (first)
            DetailTicker(since: since, color: Colors.white, fontSize: 21)
          else
            Text(
              metric.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.number.copyWith(fontSize: 21, color: Colors.white),
            ),
          const SizedBox(height: 1),
          Text(
            metric.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 9,
              color: EcColors.heroMuted.withValues(alpha: .72),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step rail
// ---------------------------------------------------------------------------

class DetailHeroStepRail extends StatelessWidget {
  const DetailHeroStepRail({
    super.key,
    required this.report,
    required this.acknowledged,
    required this.resolved,
    required this.escalated,
  });

  final EcReport report;
  final bool acknowledged;
  final bool resolved;
  final bool escalated;

  @override
  Widget build(BuildContext context) {
    final active = resolved
        ? 3
        : report.status == EcReportStatus.inProgress
        ? 2
        : acknowledged
        ? 1
        : 0;
    final steps = [
      _HeroStep(
        label: 'Received',
        time: detailClock(report.sentAt),
        icon: Icons.send_rounded,
      ),
      _HeroStep(
        label: acknowledged ? 'Acknowledged' : 'Awaiting ack',
        time: acknowledged ? '00:42' : DetailSample.ackTargetLabel(report),
        icon: Icons.mark_email_read_rounded,
      ),
      _HeroStep(
        label: escalated ? 'Escalated' : 'Responding',
        time: report.status == EcReportStatus.inProgress || escalated
            ? 'Live'
            : 'Expected',
        icon: escalated ? Icons.sync_rounded : Icons.local_shipping_rounded,
        alert: escalated,
      ),
      _HeroStep(
        label: 'Resolved',
        time: resolved ? 'Closed' : 'Pending',
        icon: Icons.check_circle_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: compact ? 11 : 14,
                      left: 4,
                      right: 4,
                    ),
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: i <= active
                            ? EcColors.lime
                            : Colors.white.withValues(alpha: .13),
                      ),
                    ),
                  ),
                ),
              _HeroNode(
                step: steps[i],
                active: i == active,
                done: i < active,
                compact: compact,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HeroStep {
  const _HeroStep({
    required this.label,
    required this.time,
    required this.icon,
    this.alert = false,
  });

  final String label;
  final String time;
  final IconData icon;
  final bool alert;
}

class _HeroNode extends StatelessWidget {
  const _HeroNode({
    required this.step,
    required this.active,
    required this.done,
    required this.compact,
  });

  final _HeroStep step;
  final bool active;
  final bool done;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = step.alert
        ? const Color(0xFFFF8D85)
        : done || active
        ? EcColors.lime
        : EcColors.heroMuted;
    return SizedBox(
      width: compact ? 54 : 74,
      child: Column(
        children: [
          Container(
            width: compact ? 24 : 29,
            height: compact ? 24 : 29,
            decoration: BoxDecoration(
              color: done
                  ? EcColors.lime
                  : active
                  ? EcColors.lime.withValues(alpha: .16)
                  : Colors.white.withValues(alpha: .06),
              shape: BoxShape.circle,
              border: Border.all(
                color: active || done
                    ? EcColors.lime
                    : Colors.white.withValues(alpha: .16),
                width: active ? 1.6 : 1,
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: EcColors.lime.withValues(alpha: .22),
                        blurRadius: 14,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              done ? Icons.check_rounded : step.icon,
              size: compact ? 12 : 14,
              color: done ? EcColors.emerald900 : color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            step.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: compact ? 8.5 : 9,
              height: 1.2,
              fontWeight: active || done ? FontWeight.w700 : FontWeight.w500,
              color: active || done
                  ? Colors.white
                  : Colors.white.withValues(alpha: .55),
            ),
          ),
          if (!compact)
            Text(
              step.time,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: EcTheme.tiny.copyWith(
                fontSize: 9,
                color: EcColors.heroMuted.withValues(alpha: .62),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Case summary strip
// ---------------------------------------------------------------------------

class DetailSummaryStrip extends StatelessWidget {
  const DetailSummaryStrip({
    super.key,
    required this.report,
    required this.onOpenEvidence,
  });

  final EcReport report;
  final VoidCallback onOpenEvidence;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String)>[
      (
        Icons.people_alt_rounded,
        'People affected',
        report.helperNeeded.contains('Rescue')
            ? '2–5 · rescue'
            : 'Not confirmed',
      ),
      (
        Icons.health_and_safety_rounded,
        'Help requested',
        report.helperNeeded.isEmpty
            ? 'Not specified'
            : report.helperNeeded.join(' · '),
      ),
      (
        Icons.photo_library_rounded,
        'Evidence',
        report.mediaCount == 0
            ? 'No media · note only'
            : '${report.mediaCount} sample item${report.mediaCount == 1 ? '' : 's'}',
      ),
      (
        Icons.schedule_rounded,
        'Received',
        '${detailClock(report.sentAt)} · ${detailAgo(report.sentAt)}',
      ),
    ];
    return DetailSurface(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 700;
          return Wrap(
            children: [
              for (var i = 0; i < items.length; i++)
                SizedBox(
                  width: narrow
                      ? constraints.maxWidth / 2
                      : constraints.maxWidth / 4,
                  child: _SummaryCell(
                    icon: items[i].$1,
                    label: items[i].$2,
                    value: items[i].$3,
                    onTap: i == 2 ? onOpenEvidence : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DetailTap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Row(
          children: [
            DetailIconTile(
              icon: icon,
              color: EcColors.emerald700,
              soft: EcColors.mint,
              size: 32,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DetailMicroLabel(label, fontSize: 9),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: EcColors.mutedSoft,
              ),
          ],
        ),
      ),
    );
  }
}
