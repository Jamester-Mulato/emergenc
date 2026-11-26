import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';
import 'inbox_painters.dart';

// ---------------------------------------------------------------------------
// Queue cards
//
// The card is the primary unit of the inbox: a status rail, the report story,
// routing pills, the reporter line, and the acknowledgment clock. Nothing is
// hidden behind a generic table header.
// ---------------------------------------------------------------------------

class InboxReportCard extends StatelessWidget {
  const InboxReportCard({
    super.key,
    required this.report,
    required this.selected,
    required this.density,
    required this.onTap,
    required this.onAcknowledge,
    required this.onEscalate,
    this.index = 0,
    this.showActions = true,
  });

  final WebInboxReport report;
  final bool selected;
  final WebDensity density;
  final VoidCallback onTap;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final int index;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final compact = density == WebDensity.compact;
    return InboxHover(
      onTap: onTap,
      borderRadius: 18,
      builder: (hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            hovered && !selected ? -1.5 : 0,
            0,
          ),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF7FCF9)],
                  )
                : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? EcColors.emerald300
                  : hovered
                  ? EcColors.borderStrong
                  : EcColors.hairline,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: EcColors.emerald700.withValues(alpha: .08),
                      blurRadius: 0,
                      spreadRadius: 3,
                    ),
                    ...InboxShadows.cardHover,
                  ]
                : hovered
                ? InboxShadows.cardHover
                : InboxShadows.card,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 10,
                  bottom: 10,
                  child: _StatusRail(report: report, selected: selected),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 10 : 12,
                    compact ? 12 : 14,
                    compact ? 10 : 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CardHeader(
                        report: report,
                        selected: selected,
                        hovered: hovered,
                        compact: compact,
                      ),
                      SizedBox(height: compact ? 7 : 8),
                      _CardStory(
                        report: report,
                        compact: compact,
                        expanded: selected,
                      ),
                      SizedBox(height: compact ? 7 : 9),
                      _CardRouting(report: report, compact: compact),
                      SizedBox(height: compact ? 8 : 10),
                      Divider(height: 1, color: EcColors.hairline),
                      SizedBox(height: compact ? 7 : 8),
                      _CardFooter(
                        report: report,
                        selected: selected,
                        hovered: hovered,
                        compact: compact,
                        onAcknowledge: onAcknowledge,
                        onEscalate: onEscalate,
                        showActions: showActions,
                      ),
                    ],
                  ),
                ),
                if (report.isFresh)
                  Positioned(
                    left: 0,
                    top: 10,
                    child: Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        color: report.priority.color,
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusRail extends StatelessWidget {
  const _StatusRail({required this.report, required this.selected});

  final WebInboxReport report;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = report.isFresh
        ? (report.ackOverdue ? EcColors.red : report.priority.color)
        : report.status == WebQueueStatus.resolved
        ? EcColors.emerald300
        : report.status.color.withValues(alpha: .55);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: selected ? 3.5 : 3,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: color.withValues(alpha: .23),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.report,
    required this.selected,
    required this.hovered,
    required this.compact,
  });

  final WebInboxReport report;
  final bool selected;
  final bool hovered;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InboxIconTile(
          icon: report.cluster.icon,
          size: compact ? 34 : 38,
          color: report.cluster.color,
          soft: report.cluster.soft,
          border: report.cluster.color.withValues(alpha: .09),
          badge: report.unread
              ? Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: report.priority.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.6),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (report.unread) ...[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: EcColors.emerald500,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Flexible(
                    child: Text(
                      report.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.title.copyWith(
                        fontSize: compact ? 12.5 : 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InboxPriorityTag(report: report, compact: compact),
                  if (report.needs911) ...[
                    const SizedBox(width: 4),
                    const Tooltip(
                      message: 'Call 911 first',
                      child: Icon(
                        Icons.call_rounded,
                        size: 11,
                        color: EcColors.sos,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: compact ? 2 : 3),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      report.place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.tiny.copyWith(
                        fontSize: 10,
                        color: EcColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 2,
                    height: 2,
                    decoration: const BoxDecoration(
                      color: EcColors.muted2,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    report.id,
                    style: InboxText.mono.copyWith(
                      fontSize: 9,
                      color: EcColors.muted2,
                      letterSpacing: .2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            InboxTimerPill(report: report, compact: compact),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InboxChannelChip(channel: report.channel, compact: compact),
                const SizedBox(width: 4),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 130),
                  opacity: hovered || selected ? 1 : .35,
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: EcColors.muted2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _CardStory extends StatelessWidget {
  const _CardStory({
    required this.report,
    required this.compact,
    required this.expanded,
  });

  final WebInboxReport report;
  final bool compact;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          report.note,
          maxLines: expanded ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: InboxText.body.copyWith(
            fontSize: compact ? 11 : 12,
            height: 1.5,
            color: EcColors.inkSoft,
          ),
        ),
        if (!compact && expanded) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final tag in report.tags.take(3))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.canvasAlt,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Text(
                    tag,
                    style: InboxText.label.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: EcColors.muted,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CardRouting extends StatelessWidget {
  const _CardRouting({required this.report, required this.compact});

  final WebInboxReport report;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: EcColors.emerald50,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: EcColors.emerald100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: EcColors.emerald500,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'PRIMARY',
                style: InboxText.label.copyWith(
                  fontSize: 9.8,
                  letterSpacing: .5,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            report.office,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: InboxText.labelStrong.copyWith(
              fontSize: compact ? 9.5 : 10,
              color: EcColors.ink2,
            ),
          ),
        ),
        if (report.supportOffices.isNotEmpty) ...[
          const SizedBox(width: 5),
          InboxPill(
            label: '+${report.supportOffices.length}',
            icon: Icons.group_work_outlined,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            fontSize: 9.8,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
          ),
        ],
        const SizedBox(width: 5),
        if (report.escalated)
          InboxPill(
            label: 'BACKUP',
            icon: Icons.escalator_warning_rounded,
            color: EcColors.red700,
            soft: EcColors.redSoft,
            fontSize: 9.8,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
          )
        else
          Flexible(
            child: Text(
              report.cluster.short,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.tiny.copyWith(
                fontSize: 9.5,
                color: EcColors.muted2,
              ),
            ),
          ),
      ],
    );
  }
}

class _CardFooter extends StatelessWidget {
  const _CardFooter({
    required this.report,
    required this.selected,
    required this.hovered,
    required this.compact,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.showActions,
  });

  final WebInboxReport report;
  final bool selected;
  final bool hovered;
  final bool compact;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final veryNarrow = constraints.maxWidth < 380;
        return Row(
          children: [
            InboxAvatar(
              label: report.isRestricted
                  ? '--'
                  : webInitials(report.reporterLabel),
              size: compact ? 22 : 24,
              color: report.isRestricted
                  ? EcColors.violet
                  : EcColors.emerald700,
              soft: report.isRestricted
                  ? EcColors.violetSoft
                  : EcColors.emerald50,
              icon: report.isRestricted ? Icons.lock_rounded : null,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          report.reporterLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InboxText.labelStrong.copyWith(
                            fontSize: 9,
                            color: report.isRestricted
                                ? EcColors.violet
                                : EcColors.ink2,
                          ),
                        ),
                      ),
                      if (report.mediaCount > 0) ...[
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.photo_library_rounded,
                          size: 10,
                          color: EcColors.muted2,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${report.mediaCount}',
                          style: InboxText.label.copyWith(
                            fontSize: 9.5,
                            color: EcColors.muted2,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    '${report.ageLabel} · ${webClock(report.receivedAt)}',
                    style: InboxText.tiny.copyWith(
                      fontSize: 9.5,
                      color: EcColors.muted2,
                    ),
                  ),
                ],
              ),
            ),
            if (!veryNarrow) ...[
              InboxStatusChip(status: report.status, compact: true),
              const SizedBox(width: 7),
            ],
            if (showActions && (hovered || selected) && !veryNarrow)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (report.isFresh)
                    InboxButton(
                      label: 'Acknowledge',
                      icon: Icons.check_rounded,
                      tone: InboxButtonTone.primary,
                      height: 30,
                      fontSize: 9.5,
                      onPressed: onAcknowledge,
                    )
                  else
                    InboxButton(
                      label: 'Open',
                      icon: Icons.arrow_forward_rounded,
                      tone: InboxButtonTone.soft,
                      height: 30,
                      fontSize: 9.5,
                      onPressed: onAcknowledge,
                    ),
                  const SizedBox(width: 4),
                  InboxIconButton(
                    icon: Icons.escalator_warning_rounded,
                    tooltip: 'Escalate',
                    size: 30,
                    iconSize: 14,
                    color: EcColors.amber800,
                    border: EcColors.amberLine,
                    background: EcColors.amberSoft,
                    onPressed: onEscalate,
                  ),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (report.isFresh)
                    InboxTimerTiny(report: report)
                  else if (report.status == WebQueueStatus.resolved)
                    const Icon(
                      Icons.task_alt_rounded,
                      size: 14,
                      color: EcColors.emerald600,
                    )
                  else
                    Icon(
                      report.status.icon,
                      size: 14,
                      color: report.status.color.withValues(alpha: .7),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class InboxReportCompactRow extends StatelessWidget {
  const InboxReportCompactRow({
    super.key,
    required this.report,
    required this.selected,
    required this.onTap,
    required this.onAcknowledge,
  });

  final WebInboxReport report;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    return InboxHover(
      onTap: onTap,
      builder: (hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? EcColors.emerald50
              : hovered
              ? EcColors.canvasAlt
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? EcColors.emerald200 : EcColors.hairline,
          ),
        ),
        child: Row(
          children: [
            InboxIconTile(
              icon: report.cluster.icon,
              size: 30,
              color: report.cluster.color,
              soft: report.cluster.soft,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          report.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InboxText.bodyStrong.copyWith(fontSize: 11.5),
                        ),
                      ),
                      const SizedBox(width: 5),
                      InboxPriorityTag(report: report, compact: true),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${report.place} · ${report.ageLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InboxText.tiny.copyWith(fontSize: 9),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            InboxTimerPill(report: report, compact: true, minimal: true),
            const SizedBox(width: 6),
            if (report.isFresh)
              InboxIconButton(
                icon: Icons.check_rounded,
                tooltip: 'Acknowledge',
                size: 28,
                iconSize: 13,
                background: EcColors.emerald700,
                border: EcColors.emerald700,
                color: Colors.white,
                onPressed: onAcknowledge,
              )
            else
              InboxStatusChip(status: report.status, compact: true),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small units reused in the queue and detail panel
// ---------------------------------------------------------------------------

class InboxPriorityTag extends StatelessWidget {
  const InboxPriorityTag({
    super.key,
    required this.report,
    this.compact = false,
  });

  final WebInboxReport report;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 5,
        vertical: compact ? 1.5 : 2,
      ),
      decoration: BoxDecoration(
        color: report.priority.soft,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: report.priority.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            report.priority.label.toUpperCase(),
            style: InboxText.label.copyWith(
              fontSize: compact ? 9 : 9,
              letterSpacing: .35,
              color: report.priority.color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class InboxStatusChip extends StatelessWidget {
  const InboxStatusChip({
    super.key,
    required this.status,
    this.compact = false,
  });

  final WebQueueStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: status.soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4.5,
            height: 4.5,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: InboxText.label.copyWith(
              fontSize: compact ? 9 : 9,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

class InboxChannelChip extends StatelessWidget {
  const InboxChannelChip({
    super.key,
    required this.channel,
    this.compact = false,
    this.showLabel = true,
  });

  final WebChannel channel;
  final bool compact;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: showLabel ? 5 : 3,
        vertical: 2.5,
      ),
      decoration: BoxDecoration(
        color: channel.color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: channel.color.withValues(alpha: .14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(channel.icon, size: compact ? 8 : 9, color: channel.color),
          if (showLabel) ...[
            const SizedBox(width: 3),
            Text(
              channel.label.toUpperCase(),
              style: InboxText.label.copyWith(
                fontSize: compact ? 9 : 9,
                letterSpacing: .35,
                color: channel.color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class InboxTimerPill extends StatelessWidget {
  const InboxTimerPill({
    super.key,
    required this.report,
    this.compact = false,
    this.minimal = false,
  });

  final WebInboxReport report;
  final bool compact;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    if (!report.isFresh) {
      final resolved = report.status == WebQueueStatus.resolved;
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 5 : 6,
          vertical: compact ? 2 : 2.5,
        ),
        decoration: BoxDecoration(
          color: resolved ? EcColors.emerald50 : EcColors.canvasAlt,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: resolved ? EcColors.emerald200 : EcColors.hairline,
          ),
        ),
        child: Text(
          resolved ? 'CLOSED' : report.ackLabel.toUpperCase(),
          style: InboxText.label.copyWith(
            fontSize: compact ? 9 : 9,
            letterSpacing: .35,
            color: resolved ? EcColors.emerald700 : EcColors.muted,
          ),
        ),
      );
    }
    final overdue = report.ackOverdue;
    final color = overdue
        ? EcColors.red700
        : report.ackRemainingMinutes <= 5
        ? EcColors.amber800
        : EcColors.emerald700;
    final soft = overdue
        ? EcColors.redSoft
        : report.ackRemainingMinutes <= 5
        ? EcColors.amberSoft
        : EcColors.emerald50;
    final border = overdue
        ? EcColors.redLine
        : report.ackRemainingMinutes <= 5
        ? EcColors.amberLine
        : EcColors.emerald200;
    if (minimal) {
      return Icon(
        overdue ? Icons.timer_off_rounded : Icons.timer_rounded,
        size: 14,
        color: color,
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 6,
        vertical: compact ? 2 : 2.5,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            overdue ? Icons.timer_off_rounded : Icons.timer_outlined,
            size: compact ? 8 : 9,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            report.ackLabel.toUpperCase(),
            style: InboxText.label.copyWith(
              fontSize: compact ? 9 : 9,
              letterSpacing: .25,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class InboxTimerTiny extends StatelessWidget {
  const InboxTimerTiny({super.key, required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    final overdue = report.ackOverdue;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 15,
          height: 17,
          child: CustomPaint(
            painter: InboxHourglassPainter(
              progress: report.ackProgress,
              color: overdue ? EcColors.red700 : EcColors.amber800,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          report.ackLabel,
          style: InboxText.label.copyWith(
            fontSize: 9.5,
            color: overdue ? EcColors.red700 : EcColors.amber800,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class InboxRoutingPill extends StatelessWidget {
  const InboxRoutingPill({
    super.key,
    required this.office,
    this.role = 'Primary',
    this.icon = Icons.account_balance_rounded,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.compact = false,
  });

  final String office;
  final String role;
  final IconData icon;
  final Color color;
  final Color soft;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 11 : 12, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              office,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.labelStrong.copyWith(
                fontSize: compact ? 9 : 9.5,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            role.toUpperCase(),
            style: InboxText.label.copyWith(
              fontSize: 9,
              letterSpacing: .3,
              color: color.withValues(alpha: .55),
            ),
          ),
        ],
      ),
    );
  }
}

class InboxMediaThumb extends StatelessWidget {
  const InboxMediaThumb({
    super.key,
    this.size = 54,
    this.count = 1,
    this.color = EcColors.fire,
  });

  final double size;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: .82),
                Color.lerp(color, EcColors.ink, .55)!,
              ],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: InboxShadows.card,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -6,
                bottom: -8,
                child: Icon(
                  Icons.photo_camera_rounded,
                  size: size * .7,
                  color: Colors.white.withValues(alpha: .14),
                ),
              ),
              Center(
                child: Icon(
                  Icons.landscape_rounded,
                  size: size * .38,
                  color: Colors.white.withValues(alpha: .8),
                ),
              ),
            ],
          ),
        ),
        if (count > 1)
          Positioned(
            right: 3,
            bottom: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: EcColors.ink.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '+${count - 1}',
                style: InboxText.label.copyWith(
                  fontSize: 9.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class InboxPrivacyChip extends StatelessWidget {
  const InboxPrivacyChip({
    super.key,
    required this.report,
    this.compact = false,
  });

  final WebInboxReport report;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final restricted = report.isRestricted;
    return InboxPill(
      label: restricted ? 'Restricted' : report.privacyLabel,
      icon: restricted ? Icons.lock_rounded : Icons.visibility_off_outlined,
      color: restricted ? EcColors.violet : EcColors.emerald800,
      soft: restricted ? EcColors.violetSoft : EcColors.mint,
      border: restricted ? EcColors.violetLine : EcColors.emerald200,
      fontSize: compact ? 9 : 9,
    );
  }
}

class InboxReporterLine extends StatelessWidget {
  const InboxReporterLine({super.key, required this.report, this.size = 26});

  final WebInboxReport report;
  final double size;

  @override
  Widget build(BuildContext context) {
    final restricted = report.isRestricted;
    return Row(
      children: [
        InboxAvatar(
          label: restricted ? '--' : webInitials(report.reporterLabel),
          size: size,
          color: restricted ? EcColors.violet : EcColors.emerald700,
          soft: restricted ? EcColors.violetSoft : EcColors.emerald50,
          icon: restricted ? Icons.lock_rounded : null,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                report.reporterLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InboxText.labelStrong.copyWith(
                  fontSize: 10,
                  color: restricted ? EcColors.violet : EcColors.ink2,
                ),
              ),
              Text(
                report.channel.verification,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InboxText.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class InboxSlaMiniBar extends StatelessWidget {
  const InboxSlaMiniBar({super.key, required this.report, this.width = 96});

  final WebInboxReport report;
  final double width;

  @override
  Widget build(BuildContext context) {
    final overdue = report.ackOverdue;
    final color = overdue
        ? EcColors.red700
        : report.ackProgress > .7
        ? EcColors.amber800
        : EcColors.emerald600;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                overdue ? 'OVER CLOCK' : 'ACK CLOCK',
                style: InboxText.label.copyWith(
                  fontSize: 9.5,
                  letterSpacing: .5,
                  color: color,
                ),
              ),
              const Spacer(),
              Text(
                report.ackLabel,
                style: InboxText.labelStrong.copyWith(
                  fontSize: 9,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          InboxMeter(
            value: report.ackProgress,
            color: color,
            track: EcColors.mint,
            height: 4,
          ),
        ],
      ),
    );
  }
}
