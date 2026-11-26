import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'tracking_models.dart';

class TrackSectionTitle extends StatelessWidget {
  const TrackSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.bottom = 9,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
                const SizedBox(height: 3),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 21)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: EcTheme.caption.copyWith(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class TrackPanel extends StatelessWidget {
  const TrackPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.color,
    this.onTap,
    this.border = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class TrackHero extends StatelessWidget {
  const TrackHero({super.key, required this.report, required this.onShare});

  final EcReport report;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final done = report.status == EcReportStatus.resolved;
    final escalated = report.status == EcReportStatus.escalated;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: escalated
            ? EcGradients.sos
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF052E1C),
                  Color(0xFF0A4B30),
                  Color(0xFF0F7A44),
                ],
              ),
        borderRadius: BorderRadius.circular(EcRadius.hero),
        boxShadow: escalated ? EcShadows.sosGlow : EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EcHeroPattern()),
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: .24,
                child: EcLottie(
                  done ? 'aurora' : 'pulse',
                  fill: true,
                  repeat: !done,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EcPill(
                      label: report.cluster.shortLabel.toUpperCase(),
                      color: EcColors.emerald900,
                      soft: report.cluster.soft,
                      fontSize: 10.5,
                      icon: report.cluster.icon,
                    ),
                    const Spacer(),
                    EcStatusPill(report.status, fontSize: 10.5),
                    const SizedBox(width: 5),
                    EcPressable(
                      onTap: onShare,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .10),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .14),
                          ),
                        ),
                        child: const Icon(
                          Icons.ios_share_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    EcRing(
                      value: switch (report.status) {
                        EcReportStatus.sent => .25,
                        EcReportStatus.acknowledged => .5,
                        EcReportStatus.inProgress => .75,
                        EcReportStatus.escalated => .75,
                        EcReportStatus.resolved => 1,
                      },
                      size: 76,
                      stroke: 7,
                      color: done ? EcColors.lime : Colors.white,
                      track: Colors.white.withValues(alpha: .16),
                      child: Icon(
                        done
                            ? Icons.check_rounded
                            : escalated
                            ? Icons.priority_high_rounded
                            : Icons.bolt_rounded,
                        size: 25,
                        color: done ? EcColors.lime : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.status.label,
                            style: EcTheme.heroTitle.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            report.type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: .92),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            report.place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TrackHeroChip(
                        icon: Icons.schedule_rounded,
                        label: TrackElapsed(report.sentAt).value,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TrackHeroChip(
                        icon: report.channel.icon,
                        label: report.channel.label,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TrackHeroChip(
                        icon: Icons.photo_library_rounded,
                        label: report.mediaCount == 0
                            ? 'No photos'
                            : '${report.mediaCount} photo${report.mediaCount == 1 ? '' : 's'}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 10,
                        color: EcColors.lime,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          report.anonymous
                              ? 'Anonymous by default · EMS sees the case'
                              : 'Name shared with the assigned team',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.heroMuted,
                          ),
                        ),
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

class TrackHeroChip extends StatelessWidget {
  const TrackHeroChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 11, color: EcColors.heroMuted),
          const SizedBox(width: 3),
          Flexible(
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
      ),
    );
  }
}

class TrackProgressPanel extends StatelessWidget {
  const TrackProgressPanel({super.key, required this.report});

  final EcReport report;

  @override
  Widget build(BuildContext context) {
    final stages = TrackingSample.stages(report);
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('PROGRESS', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
              const Spacer(),
              Text(
                report.status == EcReportStatus.resolved
                    ? 'Closed'
                    : 'EMS timeline',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: report.status == EcReportStatus.resolved
                      ? EcColors.emerald700
                      : EcColors.amber800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          EcStatusRail(status: report.status, compact: true),
          const SizedBox(height: 10),
          const EcSoftDivider(),
          const SizedBox(height: 8),
          for (var i = 0; i < stages.length; i++)
            _StageRow(stage: stages[i], last: i == stages.length - 1),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({required this.stage, required this.last});

  final TrackStage stage;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: stage.state.soft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: stage.state.color.withValues(alpha: .18),
                ),
              ),
              child: Icon(
                stage.state == TrackStageState.done
                    ? Icons.check_rounded
                    : stage.icon,
                size: 11,
                color: stage.state.color,
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 26, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stage.title,
                        style: EcTheme.smallStrong.copyWith(
                          fontSize: 11,
                          color: stage.state == TrackStageState.pending
                              ? EcColors.mutedSoft
                              : EcColors.inkSoft,
                        ),
                      ),
                    ),
                    if (stage.demo)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: EcColors.amberSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'DEMO',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            letterSpacing: .4,
                            fontWeight: FontWeight.w800,
                            color: EcColors.amber800,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(stage.time, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  stage.detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TrackMetricsRow extends StatelessWidget {
  const TrackMetricsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < TrackingSample.metrics.length; i++) ...[
          Expanded(child: TrackMetricTile(metric: TrackingSample.metrics[i])),
          if (i != TrackingSample.metrics.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class TrackMetricTile extends StatelessWidget {
  const TrackMetricTile({super.key, required this.metric});

  final TrackMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(metric.icon, size: 12, color: metric.color),
          const SizedBox(height: 5),
          Text(
            metric.value,
            style: EcTheme.number.copyWith(fontSize: 14, color: EcColors.ink),
          ),
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class TrackOfficePanel extends StatelessWidget {
  const TrackOfficePanel({
    super.key,
    required this.report,
    required this.offices,
    required this.onOpen,
  });

  final EcReport report;
  final List<String> offices;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      onTap: onOpen,
      child: Column(
        children: [
          Row(
            children: [
              EcIconTile(
                icon: Icons.account_balance_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                size: 38,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.primary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      report.escalated
                          ? 'Escalated · ${report.backup}'
                          : 'EMS team · backup named',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPill(
                label: report.acknowledged ? 'Assigned' : 'Requested',
                color: report.acknowledged
                    ? EcColors.emerald700
                    : EcColors.amber800,
                soft: report.acknowledged ? EcColors.mint : EcColors.amberSoft,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const EcSoftDivider(),
          const SizedBox(height: 7),
          for (var i = 0; i < offices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i == 0
                          ? EcColors.emerald600
                          : EcColors.borderStrong,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      offices[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 3),
          const EcSoftDivider(),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 10,
                color: EcColors.mutedSoft,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  'Sample teams. No real team receives this request.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 13,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TrackUpdatesPanel extends StatelessWidget {
  const TrackUpdatesPanel({
    super.key,
    required this.report,
    required this.onAdd,
  });

  final EcReport report;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        children: [
          Row(
            children: [
              Text('UPDATES', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
              const Spacer(),
              TextButton(
                onPressed: onAdd,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Add',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          if (report.updates.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.forum_outlined,
                    size: 17,
                    color: EcColors.mutedSoft,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'No updates yet. Add what changed, if it is safe.',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < report.updates.length; i++)
              TrackUpdateRow(
                update: report.updates[i],
                last: i == report.updates.length - 1,
              ),
          const SizedBox(height: 6),
          EcPressable(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: EcColors.mint,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EcColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_comment_rounded,
                    size: 12,
                    color: EcColors.emerald700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Add an update',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrackUpdateRow extends StatelessWidget {
  const TrackUpdateRow({super.key, required this.update, this.last = false});

  final EcReportUpdate update;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final own = update.by == 'You';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: update.demo ? EcColors.amberSoft : EcColors.mint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                own ? Icons.person_rounded : Icons.campaign_rounded,
                size: 11,
                color: update.demo ? EcColors.amber800 : EcColors.emerald700,
              ),
            ),
            if (!last)
              Container(width: 1.4, height: 22, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        update.by,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: EcColors.inkSoft,
                        ),
                      ),
                    ),
                    if (update.demo)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: EcColors.amberSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'DEMO',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            letterSpacing: .4,
                            fontWeight: FontWeight.w800,
                            color: EcColors.amber800,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      TrackElapsed(update.at).value,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  update.text,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TrackEvidencePanel extends StatelessWidget {
  const TrackEvidencePanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'WHAT YOU SHARED',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in TrackingSample.evidence)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Icon(item.icon, size: 12, color: item.color),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      item.title,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      item.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    item.available
                        ? Icons.check_circle_rounded
                        : Icons.lock_outline_rounded,
                    size: 10,
                    color: item.available
                        ? EcColors.emerald500
                        : EcColors.mutedSoft,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class TrackSafetyPanel extends StatelessWidget {
  const TrackSafetyPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EcLottie('shield', size: 38),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safety while you wait',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    Text(
                      'Three simple rules.',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 7),
          for (final tip in TrackingSample.safety)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(tip.icon, size: 11, color: tip.color),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${tip.title} — ${tip.body}',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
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

class TrackFeedbackPanel extends StatefulWidget {
  const TrackFeedbackPanel({super.key, required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<TrackFeedbackPanel> createState() => _TrackFeedbackPanelState();
}

class _TrackFeedbackPanelState extends State<TrackFeedbackPanel> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'SAMPLE FEEDBACK',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              Text('optional', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final option in TrackingSample.feedback)
                EcPressable(
                  onTap: () => setState(() => _selected = option.label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _selected == option.label
                          ? option.color
                          : option.soft,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: _selected == option.label
                            ? option.color
                            : option.color.withValues(alpha: .12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          option.icon,
                          size: 9,
                          color: _selected == option.label
                              ? Colors.white
                              : option.color,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          option.label,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: _selected == option.label
                                ? Colors.white
                                : option.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Demo only. Feedback is not sent anywhere.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          if (_selected != null) ...[
            const SizedBox(height: 6),
            EcPressable(
              onTap: () => widget.onSubmit(_selected!),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: EcColors.mint,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: EcColors.border),
                ),
                child: Center(
                  child: Text(
                    'Submit sample feedback',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TrackResolutionPanel extends StatelessWidget {
  const TrackResolutionPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return TrackPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      color: EcColors.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 15,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 5),
              Text(
                'Closing checklist',
                style: EcTheme.smallStrong.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in TrackingSample.resolutionChecklist)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  const Icon(
                    Icons.circle_outlined,
                    size: 9,
                    color: EcColors.emerald600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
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

class TrackFooter extends StatelessWidget {
  const TrackFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TrackPanel(
          padding: const EdgeInsets.all(11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: EcColors.amber800,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'These acknowledgments and updates are samples. '
                  'A live LGU would set the real status and response times. '
                  'In immediate danger, call 911 — do not wait for an app status.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sample case for design preview only.',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(fontSize: 10.5, color: EcColors.mutedSoft),
        ),
      ],
    );
  }
}

class TrackElapsed {
  TrackElapsed(this.since);

  final DateTime since;

  String get value {
    final diff = DateTime.now().difference(since);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} hr';
    return '${diff.inDays} d';
  }
}
