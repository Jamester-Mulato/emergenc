import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import 'inbox_actions.dart';
import 'inbox_cards.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';
import 'inbox_painters.dart';

// ---------------------------------------------------------------------------
// Selected-report detail panel
//
// The right-hand pane. It is a working file, not a dashboard: routing chain,
// acknowledgment clock, timeline, location, privacy, quick replies and the
// action bar. Everything scrolls inside a fixed panel on desktop and inside a
// full-height sheet on a phone.
// ---------------------------------------------------------------------------

class InboxDetailPanel extends StatelessWidget {
  const InboxDetailPanel({
    super.key,
    required this.report,
    required this.onClose,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onResolve,
    required this.onAssign,
    required this.onReply,
    required this.onMore,
    required this.onOpen911,
    this.isSheet = false,
    this.showClose = true,
  });

  final WebInboxReport? report;
  final VoidCallback onClose;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final VoidCallback onResolve;
  final VoidCallback onAssign;
  final ValueChanged<String> onReply;
  final ValueChanged<InboxMoreAction> onMore;
  final VoidCallback onOpen911;
  final bool isSheet;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFEFD),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isSheet ? 24 : 20),
          bottom: Radius.circular(isSheet ? 0 : 20),
        ),
        border: Border.all(color: EcColors.hairline),
        boxShadow: InboxShadows.sidePanel,
      ),
      clipBehavior: Clip.antiAlias,
      child: report == null
          ? InboxDetailEmpty(onClose: onClose)
          : _DetailBody(
              report: report!,
              onClose: onClose,
              onAcknowledge: onAcknowledge,
              onEscalate: onEscalate,
              onResolve: onResolve,
              onAssign: onAssign,
              onReply: onReply,
              onMore: onMore,
              onOpen911: onOpen911,
              isSheet: isSheet,
              showClose: showClose,
            ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.report,
    required this.onClose,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onResolve,
    required this.onAssign,
    required this.onReply,
    required this.onMore,
    required this.onOpen911,
    required this.isSheet,
    required this.showClose,
  });

  final WebInboxReport report;
  final VoidCallback onClose;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final VoidCallback onResolve;
  final VoidCallback onAssign;
  final ValueChanged<String> onReply;
  final ValueChanged<InboxMoreAction> onMore;
  final VoidCallback onOpen911;
  final bool isSheet;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InboxDetailTopBar(
          report: report,
          onClose: onClose,
          onMore: onMore,
          onOpen911: onOpen911,
          isSheet: isSheet,
          showClose: showClose,
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: true, overscroll: false),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(13, 10, 13, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (report.needs911 && report.isOpen)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: InboxDetail911(
                        report: report,
                        onOpen911: onOpen911,
                      ),
                    ),
                  if (report.isRestricted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: InboxNotice(
                        title: 'Restricted welfare case',
                        message: 'Only CSWDO and the PNP Women & Children Desk can open this file. Access is logged. Details are withheld from the shared queue.',
                        icon: Icons.lock_outline_rounded,
                        color: EcColors.violet,
                        soft: EcColors.violetSoft,
                        border: EcColors.violetLine,
                      ),
                    ),
                  _DetailTitle(report: report),
                  const SizedBox(height: 9),
                  _DetailMetaRow(report: report),
                  const SizedBox(height: 11),
                  InboxDetailSection(
                    title: 'Reporter note',
                    eyebrow: 'What the desk received',
                    icon: Icons.format_quote_rounded,
                    child: _ReporterNote(report: report),
                  ),
                  const SizedBox(height: 9),
                  _QuickFacts(report: report),
                  const SizedBox(height: 9),
                  InboxDetailSection(
                    title: 'Routing chain',
                    eyebrow: 'Who owns the next step',
                    icon: Icons.alt_route_rounded,
                    trailing: InboxPill(
                      label: report.assignedTo == null
                          ? 'Primary'
                          : 'Reassigned',
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      fontSize: 9,
                    ),
                    child: InboxRoutingChain(
                      report: report,
                      onAssign: onAssign,
                    ),
                  ),
                  const SizedBox(height: 9),
                  InboxSlaCard(report: report, onAcknowledge: onAcknowledge),
                  const SizedBox(height: 9),
                  InboxDetailSection(
                    title: 'Timeline',
                    eyebrow: 'Every action leaves a trace',
                    icon: Icons.history_rounded,
                    trailing: InboxDemoChip(
                      label: '${report.timeline.length} events',
                    ),
                    child: InboxTimeline(events: report.timeline),
                  ),
                  const SizedBox(height: 9),
                  InboxLocationCard(report: report),
                  if (report.mediaCount > 0) ...[
                    const SizedBox(height: 9),
                    InboxMediaCard(report: report),
                  ],
                  const SizedBox(height: 9),
                  InboxPrivacyCard(report: report, onMore: onMore),
                  const SizedBox(height: 9),
                  InboxDetailSection(
                    title: 'Reply to the resident',
                    eyebrow: 'Plain language, no jargon',
                    icon: Icons.chat_bubble_outline_rounded,
                    child: InboxReplyComposer(report: report, onSend: onReply),
                  ),
                  if (report.status == WebQueueStatus.resolved) ...[
                    const SizedBox(height: 9),
                    _ResolvedCard(report: report),
                  ],
                ],
              ),
            ),
          ),
        ),
        InboxDetailFooter(
          report: report,
          onAcknowledge: onAcknowledge,
          onEscalate: onEscalate,
          onResolve: onResolve,
          onAssign: onAssign,
          onMore: onMore,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar
// ---------------------------------------------------------------------------

class InboxDetailTopBar extends StatelessWidget {
  const InboxDetailTopBar({
    super.key,
    required this.report,
    required this.onClose,
    required this.onMore,
    required this.onOpen911,
    required this.isSheet,
    required this.showClose,
  });

  final WebInboxReport report;
  final VoidCallback onClose;
  final ValueChanged<InboxMoreAction> onMore;
  final VoidCallback onOpen911;
  final bool isSheet;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 9, 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFBFEFC),
        border: Border(bottom: BorderSide(color: EcColors.hairline)),
      ),
      child: Row(
        children: [
          if (isSheet)
            Padding(
              padding: const EdgeInsets.only(right: 7),
              child: InboxIconButton(
                icon: Icons.keyboard_arrow_down_rounded,
                tooltip: 'Close report',
                size: 30,
                iconSize: 17,
                onPressed: onClose,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 5,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'SELECTED REPORT',
                      style: InboxText.eyebrow.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const InboxDemoChip(),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      report.id,
                      style: InboxText.mono.copyWith(
                        fontSize: 10,
                        color: EcColors.ink,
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
                    Flexible(
                      child: Text(
                        report.cluster.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InboxText.tiny.copyWith(fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (report.needs911)
            InboxIconButton(
              icon: Icons.emergency_share_rounded,
              tooltip: '911 first',
              size: 30,
              iconSize: 15,
              color: EcColors.sosDeep,
              background: EcColors.sosSoft,
              border: EcColors.sosLine,
              onPressed: onOpen911,
            ),
          const SizedBox(width: 4),
          InboxMenuButton<InboxMoreAction>(
            entries: [
              for (final action in InboxMoreAction.values)
                InboxMenuEntry(
                  value: action,
                  label: action.label,
                  icon: action.icon,
                  color: action.color,
                ),
            ],
            onSelected: onMore,
            tooltip: 'More report actions',
            child: InboxIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'More report actions',
              size: 30,
              iconSize: 16,
              onPressed: () {},
            ),
          ),
          if (showClose && !isSheet) ...[
            const SizedBox(width: 4),
            InboxIconButton(
              icon: Icons.close_rounded,
              tooltip: 'Close the panel',
              size: 30,
              iconSize: 15,
              onPressed: onClose,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Title + meta
// ---------------------------------------------------------------------------

class _DetailTitle extends StatelessWidget {
  const _DetailTitle({required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InboxIconTile(
          icon: report.cluster.icon,
          size: 44,
          color: report.cluster.color,
          soft: report.cluster.soft,
          border: report.cluster.color.withValues(alpha: .12),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  InboxPriorityTag(report: report),
                  InboxStatusChip(status: report.status),
                  if (report.needs911)
                    const InboxPill(
                      label: '911 advised',
                      icon: Icons.call_rounded,
                      color: EcColors.sosDeep,
                      soft: EcColors.sosSoft,
                      border: EcColors.sosLine,
                      fontSize: 9,
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                report.title,
                style: InboxText.heading.copyWith(fontSize: 20, height: 1.12),
              ),
              const SizedBox(height: 2),
              Text(
                report.compactPlace,
                style: InboxText.tiny.copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  const _DetailMetaRow({required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MetaCell(
              label: 'Received',
              value: webClock(report.receivedAt),
              icon: Icons.schedule_rounded,
            ),
          ),
          _MetaDivider(),
          Expanded(
            child: _MetaCell(
              label: 'Age',
              value: report.ageLabel,
              icon: Icons.hourglass_bottom_rounded,
              color: report.ackOverdue ? EcColors.red700 : EcColors.ink2,
            ),
          ),
          _MetaDivider(),
          Expanded(
            child: _MetaCell(
              label: 'Channel',
              value: report.channel.label,
              icon: report.channel.icon,
              color: report.channel.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({
    required this.label,
    required this.value,
    required this.icon,
    this.color = EcColors.ink2,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 10, color: color.withValues(alpha: .7)),
            const SizedBox(width: 3),
            Text(
              label.toUpperCase(),
              style: InboxText.label.copyWith(
                fontSize: 9,
                letterSpacing: .5,
                color: EcColors.muted2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: InboxText.labelStrong.copyWith(fontSize: 9.5, color: color),
        ),
      ],
    );
  }
}

class _MetaDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 7),
      color: EcColors.hairline,
    );
  }
}

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

class InboxDetailSection extends StatelessWidget {
  const InboxDetailSection({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.icon,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(11, 10, 11, 11),
  });

  final String title;
  final String eyebrow;
  final IconData icon;
  final Widget child;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060B1F14),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 12, color: EcColors.emerald700),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: InboxText.labelStrong.copyWith(
                          fontSize: 10.5,
                          color: EcColors.ink,
                        ),
                      ),
                      Text(
                        eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InboxText.tiny.copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 5), trailing!],
              ],
            ),
          ),
          const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class _ReporterNote extends StatelessWidget {
  const _ReporterNote({required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
          decoration: BoxDecoration(
            color: EcColors.canvasAlt,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: EcColors.hairline),
          ),
          child: Text(
            '“${report.note}”',
            style: InboxText.body.copyWith(
              fontSize: 12,
              height: 1.55,
              color: EcColors.inkSoft,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final tag in report.tags)
              InboxPill(
                label: tag,
                color: report.cluster.color,
                soft: report.cluster.soft,
                fontSize: 9,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              ),
          ],
        ),
      ],
    );
  }
}

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    final facts = [
      _FactData(
        label: 'People',
        value: report.peopleLabel,
        icon: Icons.groups_rounded,
        color: EcColors.emerald700,
        soft: EcColors.mint,
      ),
      _FactData(
        label: 'Privacy',
        value: report.isRestricted ? 'Restricted' : report.privacyLabel,
        icon: report.isRestricted
            ? Icons.lock_rounded
            : Icons.visibility_off_rounded,
        color: report.isRestricted ? EcColors.violet : EcColors.blue800,
        soft: report.isRestricted ? EcColors.violetSoft : EcColors.blueSoft,
      ),
      _FactData(
        label: 'Media',
        value: report.mediaCount == 0
            ? 'None attached'
            : webCount(report.mediaCount, 'sample photo'),
        icon: Icons.photo_library_outlined,
        color: EcColors.road,
        soft: EcColors.roadSoft,
      ),
      _FactData(
        label: 'Distance',
        value: '${report.distanceKm.toStringAsFixed(1)} km from desk',
        icon: Icons.near_me_outlined,
        color: EcColors.disaster,
        soft: EcColors.disasterSoft,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 6) / 2;
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final fact in facts)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: fact.soft,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(fact.icon, size: 12, color: fact.color),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fact.label.toUpperCase(),
                              style: InboxText.label.copyWith(
                                fontSize: 9,
                                letterSpacing: .5,
                                color: EcColors.muted2,
                              ),
                            ),
                            Text(
                              fact.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: InboxText.labelStrong.copyWith(
                                fontSize: 9,
                                color: EcColors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FactData {
  const _FactData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color soft;
}

// ---------------------------------------------------------------------------
// Routing chain
// ---------------------------------------------------------------------------

class InboxRoutingChain extends StatelessWidget {
  const InboxRoutingChain({
    super.key,
    required this.report,
    required this.onAssign,
  });

  final WebInboxReport report;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final support = report.supportOffices.take(2).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RouteRow(
          role: 'Primary',
          office: report.primaryOffice,
          caption: 'Owns the first acknowledgment',
          color: EcColors.emerald700,
          soft: EcColors.mint,
          icon: Icons.account_balance_rounded,
          active:
              report.assignedTo == null ||
              report.assignedTo == report.primaryOffice,
        ),
        if (support.isNotEmpty)
          _RouteConnector(label: '${support.length} supporting'),
        for (var i = 0; i < support.length; i++)
          _RouteRow(
            role: 'Support',
            office: support[i],
            caption: i == 0
                ? 'Copied for coordination'
                : 'Copied for awareness',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            icon: Icons.group_work_outlined,
            active: report.assignedTo == support[i],
          ),
        _RouteConnector(label: 'backup if unowned'),
        _RouteRow(
          role: 'Backup',
          office: report.backupOffice,
          caption: 'Steps in when the clock is missed',
          color: EcColors.amber800,
          soft: EcColors.amberSoft,
          icon: Icons.escalator_warning_rounded,
          active: report.assignedTo == report.backupOffice,
        ),
        if (report.assignedTo != null) ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: EcColors.emerald50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: EcColors.emerald100),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_pin_circle_rounded,
                  size: 12,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Currently assigned to ${report.assignedTo}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InboxText.label.copyWith(
                      fontSize: 9.5,
                      color: EcColors.emerald700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 7),
        InboxButton(
          label: 'Assign a different desk',
          icon: Icons.person_add_alt_1_rounded,
          tone: InboxButtonTone.soft,
          height: 32,
          fontSize: 9.5,
          expand: true,
          onPressed: onAssign,
        ),
      ],
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.role,
    required this.office,
    required this.caption,
    required this.color,
    required this.soft,
    required this.icon,
    required this.active,
  });

  final String role;
  final String office;
  final String caption;
  final Color color;
  final Color soft;
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
      decoration: BoxDecoration(
        color: active ? soft.withValues(alpha: .42) : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: active ? color.withValues(alpha: .16) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        office,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InboxText.labelStrong.copyWith(
                          fontSize: 9.5,
                          color: EcColors.ink2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      role.toUpperCase(),
                      style: InboxText.label.copyWith(
                        fontSize: 9,
                        letterSpacing: .4,
                        color: color,
                      ),
                    ),
                  ],
                ),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InboxText.tiny.copyWith(fontSize: 9),
                ),
              ],
            ),
          ),
          if (active)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}

class _RouteConnector extends StatelessWidget {
  const _RouteConnector({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 1, bottom: 1),
      child: Row(
        children: [
          Container(width: 1, height: 8, color: EcColors.border),
          const SizedBox(width: 8),
          Text(
            label,
            style: InboxText.label.copyWith(
              fontSize: 9,
              letterSpacing: .3,
              color: EcColors.muted2,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SLA card
// ---------------------------------------------------------------------------

class InboxSlaCard extends StatelessWidget {
  const InboxSlaCard({
    super.key,
    required this.report,
    required this.onAcknowledge,
  });

  final WebInboxReport report;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final overdue = report.ackOverdue;
    final closed = report.status == WebQueueStatus.resolved;
    final color = closed
        ? EcColors.emerald700
        : overdue
        ? EcColors.red700
        : report.ackProgress > .7
        ? EcColors.amber800
        : EcColors.emerald700;
    final soft = closed
        ? EcColors.emerald50
        : overdue
        ? EcColors.redSoft
        : report.ackProgress > .7
        ? EcColors.amberSoft
        : EcColors.mint;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: closed ? EcColors.hairline : color.withValues(alpha: .16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: InboxGaugePainter(
                          value: closed ? 1 : report.ackProgress,
                          color: color,
                          track: soft,
                          stroke: 5,
                          ticks: 7,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          closed
                              ? 'OK'
                              : overdue
                              ? '+${webDuration(-report.ackRemainingMinutes)}'
                              : webDuration(report.ackRemainingMinutes),
                          style: InboxText.number.copyWith(
                            fontSize: 11,
                            color: color,
                            letterSpacing: -.3,
                          ),
                        ),
                        Text(
                          closed ? 'closed' : 'left',
                          style: InboxText.tiny.copyWith(
                            fontSize: 9,
                            color: color.withValues(alpha: .7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                            closed
                                ? 'Acknowledgment complete'
                                : overdue
                                ? 'Past the acknowledgment clock'
                                : 'Acknowledgment clock',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InboxText.labelStrong.copyWith(
                              fontSize: 10,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InboxDemoChip(label: 'Timer'),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      closed
                          ? 'This case was closed with a resident-visible outcome.'
                          : 'Target is ${report.ackTargetMinutes} minutes from receipt. '
                                'Age is ${webDuration(report.ageMinutes)}. Set by the LGU routing matrix.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.tiny.copyWith(
                        fontSize: 9.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    InboxMeter(
                      value: closed ? 1 : report.ackProgress,
                      color: color,
                      track: soft,
                      height: 5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (report.isFresh) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Acknowledging stops the clock and tells the resident a desk owns it.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: InboxText.tiny.copyWith(fontSize: 10),
                  ),
                ),
                const SizedBox(width: 6),
                InboxButton(
                  label: overdue ? 'Acknowledge now' : 'Acknowledge',
                  icon: Icons.check_rounded,
                  tone: InboxButtonTone.primary,
                  height: 30,
                  fontSize: 9,
                  onPressed: onAcknowledge,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------------

class InboxTimeline extends StatelessWidget {
  const InboxTimeline({super.key, required this.events});

  final List<WebTimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Text(
        'No updates yet. The first acknowledgment will appear here.',
        style: InboxText.tiny.copyWith(fontSize: 10),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          _TimelineRow(event: events[i], last: i == events.length - 1),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event, required this.last});

  final WebTimelineEvent event;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = event.kind.color;
    final soft = event.kind.soft;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: soft,
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: .15)),
                  ),
                  child: Icon(event.kind.icon, size: 10, color: color),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: EcColors.hairline,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          event.actor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InboxText.labelStrong.copyWith(
                            fontSize: 9,
                            color: EcColors.ink2,
                          ),
                        ),
                      ),
                      if (event.role.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Text(
                          '· ${event.role}',
                          style: InboxText.tiny.copyWith(
                            fontSize: 9,
                            color: color,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        event.timeLabel,
                        style: InboxText.mono.copyWith(
                          fontSize: 9,
                          color: EcColors.muted2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.text,
                    style: InboxText.tiny.copyWith(
                      fontSize: 9,
                      height: 1.45,
                      color: EcColors.inkSoft,
                    ),
                  ),
                  if (event.demo) ...[
                    const SizedBox(height: 3),
                    Text(
                      'DEMO EVENT',
                      style: InboxText.label.copyWith(
                        fontSize: 9,
                        letterSpacing: .5,
                        color: EcColors.muted2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Location + media
// ---------------------------------------------------------------------------

class InboxLocationCard extends StatelessWidget {
  const InboxLocationCard({super.key, required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.map_rounded,
                    size: 12,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Approximate location',
                        style: InboxText.labelStrong.copyWith(
                          fontSize: 10.5,
                          color: EcColors.ink,
                        ),
                      ),
                      Text(
                        '${report.barangay} · ${report.distanceKm.toStringAsFixed(1)} km from desk',
                        style: InboxText.tiny.copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                const InboxPill(
                  label: 'Approx. pin',
                  color: EcColors.muted,
                  soft: EcColors.canvasAlt,
                  icon: Icons.my_location_rounded,
                  fontSize: 9.5,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 126,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: InboxMiniMapPainter(
                      pinX: report.mapX,
                      pinY: report.mapY,
                      pinColor: report.cluster.color,
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .9),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: EcColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pin_drop_rounded,
                          size: 10,
                          color: EcColors.emerald700,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          report.barangay,
                          style: InboxText.label.copyWith(
                            fontSize: 9.5,
                            color: EcColors.emerald800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xEFFFFFFF),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: EcColors.border),
                    ),
                    child: Text(
                      'Exact coordinates withheld · demo',
                      style: InboxText.label.copyWith(
                        fontSize: 9.5,
                        color: EcColors.muted,
                      ),
                    ),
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

class InboxMediaCard extends StatelessWidget {
  const InboxMediaCard({super.key, required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return InboxDetailSection(
      title: 'Media attached',
      eyebrow:
          '${webCount(report.mediaCount, 'sample photo')} · no real resident images',
      icon: Icons.photo_library_outlined,
      child: Row(
        children: [
          for (var i = 0; i < report.mediaCount && i < 3; i++) ...[
            InboxMediaThumb(
              size: 58,
              count: i == 0 ? report.mediaCount : 1,
              color: report.cluster.color,
            ),
            const SizedBox(width: 6),
          ],
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              'Demo media is abstract. In production, images are stripped of location '
              'metadata before a desk can view them.',
              style: InboxText.tiny.copyWith(fontSize: 9, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Privacy
// ---------------------------------------------------------------------------

class InboxPrivacyCard extends StatelessWidget {
  const InboxPrivacyCard({
    super.key,
    required this.report,
    required this.onMore,
  });

  final WebInboxReport report;
  final ValueChanged<InboxMoreAction> onMore;

  @override
  Widget build(BuildContext context) {
    final restricted = report.isRestricted;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        color: restricted
            ? EcColors.violetSoft.withValues(alpha: .45)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: restricted ? EcColors.violetLine : EcColors.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InboxIconTile(
                icon: restricted ? Icons.lock_rounded : Icons.shield_outlined,
                size: 28,
                color: restricted ? EcColors.violet : EcColors.emerald700,
                soft: restricted ? Colors.white : EcColors.mint,
                radius: 8,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restricted ? 'Restricted access' : 'Privacy posture',
                      style: InboxText.labelStrong.copyWith(
                        fontSize: 10,
                        color: restricted ? EcColors.violet : EcColors.ink,
                      ),
                    ),
                    Text(
                      restricted ? 'CSWDO + PNP WCPD only · access logged' : 'Anonymous by default · contact hidden from the queue',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              InboxPressable(
                onTap: () => onMore(InboxMoreAction.privacy),
                child: Text(
                  'Review',
                  style: InboxText.label.copyWith(
                    fontSize: 9.5,
                    color: restricted ? EcColors.violet : EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          _PrivacyLine(
            icon: Icons.person_outline_rounded,
            label: 'Reporter',
            value: report.reporterLabel,
            restricted: restricted,
          ),
          _PrivacyLine(
            icon: report.channel.icon,
            label: 'Channel',
            value: report.channel.verification,
          ),
          _PrivacyLine(
            icon: Icons.phone_outlined,
            label: 'Contact',
            value: restricted
                ? 'Withheld from the shared queue'
                : report.anonymous
                ? 'Not collected (anonymous default)'
                : 'Shared with the assigned desk',
          ),
        ],
      ),
    );
  }
}

class _PrivacyLine extends StatelessWidget {
  const _PrivacyLine({
    required this.icon,
    required this.label,
    required this.value,
    this.restricted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool restricted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 10,
            color: restricted ? EcColors.violet : EcColors.muted2,
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 48,
            child: Text(
              label,
              style: InboxText.label.copyWith(
                fontSize: 9,
                color: EcColors.muted2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.tiny.copyWith(
                fontSize: 9.5,
                color: restricted ? EcColors.violet : EcColors.ink2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 911 banner, resolved card, empty, footer
// ---------------------------------------------------------------------------

class InboxDetail911 extends StatelessWidget {
  const InboxDetail911({
    super.key,
    required this.report,
    required this.onOpen911,
  });

  final WebInboxReport report;
  final VoidCallback onOpen911;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [EcColors.sosSoft, EcColors.sosSoft.withValues(alpha: .45)],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.sosLine),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: EcColors.sos,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.call_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Call 911 first for this report',
                  style: InboxText.labelStrong.copyWith(
                    fontSize: 9.5,
                    color: EcColors.sosDeep,
                  ),
                ),
                Text(
                  'Critical ${report.cluster.short.toLowerCase()} incident. The office inbox is the record, not dispatch.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: InboxText.tiny.copyWith(
                    fontSize: 9,
                    color: EcColors.sosDeep.withValues(alpha: .8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          InboxPressable(
            onTap: onOpen911,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: EcColors.sos,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                '911',
                style: InboxText.labelStrong.copyWith(
                  fontSize: 9,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvedCard extends StatelessWidget {
  const _ResolvedCard({required this.report});

  final WebInboxReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: EcColors.emerald50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.emerald100),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 18,
            color: EcColors.emerald600,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Closed with a resident-visible outcome',
                  style: InboxText.labelStrong.copyWith(
                    fontSize: 9.5,
                    color: EcColors.emerald800,
                  ),
                ),
                Text(
                  report.timelineLead,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: InboxText.tiny.copyWith(
                    fontSize: 9,
                    color: EcColors.emerald800.withValues(alpha: .72),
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

class InboxDetailEmpty extends StatelessWidget {
  const InboxDetailEmpty({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InboxDetailTopBarEmpty(onClose: onClose),
        const Expanded(
          child: Center(
            child: InboxEmptyState(
              title: 'Select a report',
              message: 'Choose a card from the queue to open its full file: routing, clock, timeline, privacy and the next action.',
              icon: Icons.description_outlined,
              compact: true,
            ),
          ),
        ),
      ],
    );
  }
}

class InboxDetailTopBarEmpty extends StatelessWidget {
  const InboxDetailTopBarEmpty({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 9, 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFBFEFC),
        border: Border(bottom: BorderSide(color: EcColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'REPORT FILE',
              style: InboxText.eyebrow.copyWith(
                fontSize: 9.5,
                letterSpacing: 1.1,
              ),
            ),
          ),
          InboxIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Close the panel',
            size: 30,
            iconSize: 15,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class InboxDetailFooter extends StatelessWidget {
  const InboxDetailFooter({
    super.key,
    required this.report,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onResolve,
    required this.onAssign,
    required this.onMore,
  });

  final WebInboxReport report;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final VoidCallback onResolve;
  final VoidCallback onAssign;
  final ValueChanged<InboxMoreAction> onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFBFEFC),
        border: Border(top: BorderSide(color: EcColors.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InboxActionBar(
            report: report,
            onAcknowledge: onAcknowledge,
            onEscalate: onEscalate,
            onResolve: onResolve,
            onAssign: onAssign,
            onMore: onMore,
            compact: true,
          ),
          const SizedBox(height: 5),
          Text(
            'Demo actions only. No office, resident or dispatch line is contacted.',
            textAlign: TextAlign.center,
            style: InboxText.tiny.copyWith(
              fontSize: 9.8,
              color: EcColors.muted2,
            ),
          ),
        ],
      ),
    );
  }
}
