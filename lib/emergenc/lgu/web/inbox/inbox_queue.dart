import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import 'inbox_cards.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';

// ---------------------------------------------------------------------------
// Queue panel
//
// The left-hand work surface. It groups the queue into "needs attention",
// "working now" and "closed", keeps the card list scrollable, and handles
// loading, empty and filtered-empty states without losing the office tone.
// ---------------------------------------------------------------------------

class InboxQueuePanel extends StatelessWidget {
  const InboxQueuePanel({
    super.key,
    required this.reports,
    required this.totalReports,
    required this.selectedId,
    required this.loading,
    required this.filter,
    required this.stats,
    required this.density,
    required this.onSelect,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onClearFilters,
    required this.onRefresh,
    required this.onOpenSla,
    this.fill = true,
    this.onSelectNext,
  });

  final List<WebInboxReport> reports;
  final int totalReports;
  final String? selectedId;
  final bool loading;
  final WebInboxFilter filter;
  final WebQueueStats stats;
  final WebDensity density;
  final ValueChanged<WebInboxReport> onSelect;
  final ValueChanged<WebInboxReport> onAcknowledge;
  final ValueChanged<WebInboxReport> onEscalate;
  final VoidCallback onClearFilters;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSla;
  final bool fill;
  final VoidCallback? onSelectNext;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFEFD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EcColors.hairline),
        boxShadow: InboxShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InboxQueueHeader(
            count: reports.length,
            total: totalReports,
            stats: stats,
            loading: loading,
            filter: filter,
            density: density,
            onRefresh: onRefresh,
            onOpenSla: onOpenSla,
          ),
          if (stats.overdue > 0 && !loading)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: InboxQueueAlert(
                overdue: stats.overdue,
                oldest: stats.oldestLabel,
                onReview: onClearFilters,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Divider(height: 1, color: EcColors.hairline),
          ),
          if (fill)
            Expanded(
              child: _QueueStateBody(
                reports: reports,
                selectedId: selectedId,
                filter: filter,
                density: density,
                loading: loading,
                fill: true,
                onSelect: onSelect,
                onAcknowledge: onAcknowledge,
                onEscalate: onEscalate,
                onClearFilters: onClearFilters,
              ),
            )
          else
            _QueueStateBody(
              reports: reports,
              selectedId: selectedId,
              filter: filter,
              density: density,
              loading: loading,
              fill: false,
              onSelect: onSelect,
              onAcknowledge: onAcknowledge,
              onEscalate: onEscalate,
              onClearFilters: onClearFilters,
            ),
          InboxQueueFooter(
            visible: reports.length,
            total: totalReports,
            filter: filter,
            onSelectNext: onSelectNext,
          ),
        ],
      ),
    );
    return content;
  }
}

class _QueueStateBody extends StatelessWidget {
  const _QueueStateBody({
    required this.reports,
    required this.selectedId,
    required this.filter,
    required this.density,
    required this.loading,
    required this.fill,
    required this.onSelect,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onClearFilters,
  });

  final List<WebInboxReport> reports;
  final String? selectedId;
  final WebInboxFilter filter;
  final WebDensity density;
  final bool loading;
  final bool fill;
  final ValueChanged<WebInboxReport> onSelect;
  final ValueChanged<WebInboxReport> onAcknowledge;
  final ValueChanged<WebInboxReport> onEscalate;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      final body = InboxLoadingQueue(rows: fill ? 2 : 4);
      if (!fill) {
        return Padding(padding: const EdgeInsets.all(12), child: body);
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: body,
      );
    }
    if (reports.isEmpty) {
      final body = InboxEmptyState(
        title: filter.hasFilters
            ? 'No reports match this view'
            : 'The queue is clear',
        message: filter.hasFilters
            ? 'Try another tab, remove a filter, or clear the search. '
                  'Nothing has been lost: the full office queue is still here.'
            : 'Every report in this desk has been acknowledged and closed. '
                  'New reports will appear here as soon as they arrive.',
        icon: filter.hasFilters
            ? Icons.filter_alt_off_rounded
            : Icons.mark_email_read_rounded,
        compact: fill,
        action: filter.hasFilters
            ? InboxButton(
                label: 'Clear filters',
                icon: Icons.restart_alt_rounded,
                tone: InboxButtonTone.soft,
                onPressed: onClearFilters,
              )
            : null,
      );
      if (!fill) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: body,
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: body,
      );
    }
    return _QueueScroll(
      reports: reports,
      selectedId: selectedId,
      filter: filter,
      density: density,
      onSelect: onSelect,
      onAcknowledge: onAcknowledge,
      onEscalate: onEscalate,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      shrinkWrap: !fill,
    );
  }
}

class _QueueScroll extends StatelessWidget {
  const _QueueScroll({
    required this.reports,
    required this.selectedId,
    required this.filter,
    required this.density,
    required this.onSelect,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.padding,
    this.shrinkWrap = false,
  });

  final List<WebInboxReport> reports;
  final String? selectedId;
  final WebInboxFilter filter;
  final WebDensity density;
  final ValueChanged<WebInboxReport> onSelect;
  final ValueChanged<WebInboxReport> onAcknowledge;
  final ValueChanged<WebInboxReport> onEscalate;
  final EdgeInsets padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    final grouped = filter.tab == WebTab.all && filter.sort != WebSort.oldest;
    if (grouped) {
      final fresh = reports.where((report) => report.isFresh).toList();
      final working = reports
          .where(
            (report) =>
                report.status == WebQueueStatus.acknowledged ||
                report.status == WebQueueStatus.inProgress,
          )
          .toList();
      final closed = reports
          .where((report) => report.status == WebQueueStatus.resolved)
          .toList();
      if (fresh.isNotEmpty) {
        children.add(
          InboxQueueGroupHeader(
            label: 'Needs attention',
            caption: 'Unacknowledged or escalated',
            count: fresh.length,
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            icon: Icons.notifications_active_rounded,
          ),
        );
        _appendCards(children, fresh);
      }
      if (working.isNotEmpty) {
        children.add(
          InboxQueueGroupHeader(
            label: 'Working now',
            caption: 'A desk owns the next step',
            count: working.length,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            icon: Icons.directions_run_rounded,
            top: fresh.isEmpty ? 0 : 12,
          ),
        );
        _appendCards(children, working);
      }
      if (closed.isNotEmpty) {
        children.add(
          InboxQueueGroupHeader(
            label: 'Closed',
            caption: 'Resolved with a resident-visible outcome',
            count: closed.length,
            color: EcColors.emerald700,
            soft: EcColors.emerald50,
            icon: Icons.task_alt_rounded,
            top: 12,
          ),
        );
        _appendCards(children, closed);
      }
    } else {
      if (density == WebDensity.compact) {
        children.add(const InboxCompactTableHeader());
      }
      _appendCards(children, reports);
    }

    return ScrollConfiguration(
      behavior: const MaterialScrollBehavior().copyWith(
        scrollbars: true,
        overscroll: false,
      ),
      child: ListView(
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
        children: children,
      ),
    );
  }

  void _appendCards(List<Widget> target, List<WebInboxReport> source) {
    for (var i = 0; i < source.length; i++) {
      final report = source[i];
      target.add(
        Padding(
          padding: EdgeInsets.only(bottom: i == source.length - 1 ? 2 : 8),
          child: density == WebDensity.compact
              ? InboxReportCompactRow(
                  report: report,
                  selected: report.id == selectedId,
                  onTap: () => onSelect(report),
                  onAcknowledge: () => onAcknowledge(report),
                )
              : InboxReportCard(
                  report: report,
                  selected: report.id == selectedId,
                  density: density,
                  index: i,
                  onTap: () => onSelect(report),
                  onAcknowledge: () => onAcknowledge(report),
                  onEscalate: () => onEscalate(report),
                ),
        ),
      );
    }
  }
}

class InboxQueueHeader extends StatelessWidget {
  const InboxQueueHeader({
    super.key,
    required this.count,
    required this.total,
    required this.stats,
    required this.loading,
    required this.filter,
    required this.density,
    required this.onRefresh,
    required this.onOpenSla,
  });

  final int count;
  final int total;
  final WebQueueStats stats;
  final bool loading;
  final WebInboxFilter filter;
  final WebDensity density;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSla;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InboxIconTile(
                icon: Icons.inbox_rounded,
                size: 34,
                color: EcColors.emerald700,
                soft: EcColors.mint,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Office queue',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InboxText.title.copyWith(fontSize: 14.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const InboxLiveDot(size: 5),
                        const SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: InboxText.label.copyWith(
                            fontSize: 9.5,
                            letterSpacing: .7,
                            color: EcColors.emerald600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loading
                          ? 'Refreshing the queue…'
                          : '${webCount(count, 'report')} in view · ${filter.sort.label.toLowerCase()} · ${stats.criticalOpen} critical open',
                      style: InboxText.tiny.copyWith(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InboxIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh the queue',
                size: 30,
                iconSize: 14,
                onPressed: onRefresh,
              ),
              const SizedBox(width: 4),
              InboxIconButton(
                icon: Icons.timer_outlined,
                tooltip: 'Acknowledgment rules',
                size: 30,
                iconSize: 14,
                onPressed: onOpenSla,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InboxQueueAlert extends StatelessWidget {
  const InboxQueueAlert({
    super.key,
    required this.overdue,
    required this.oldest,
    required this.onReview,
  });

  final int overdue;
  final String oldest;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 8, 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.amberLine),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFFFBE7BE),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.timer_off_rounded,
              size: 12,
              color: EcColors.amber800,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text.rich(
              TextSpan(
                text:
                    '$overdue ${overdue == 1 ? 'report is' : 'reports are'} past the acknowledgment clock. ',
                style: InboxText.tinyStrong.copyWith(
                  fontSize: 9.5,
                  color: EcColors.amber800,
                ),
                children: [
                  TextSpan(
                    text: 'Oldest open report: $oldest.',
                    style: InboxText.tiny.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: EcColors.amber800.withValues(alpha: .8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          InboxPressable(
            onTap: onReview,
            child: Text(
              'Review',
              style: InboxText.label.copyWith(
                fontSize: 9,
                color: EcColors.amber800,
                decoration: TextDecoration.underline,
                decorationColor: EcColors.amberLine,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InboxQueueGroupHeader extends StatelessWidget {
  const InboxQueueGroupHeader({
    super.key,
    required this.label,
    required this.caption,
    required this.count,
    required this.color,
    required this.soft,
    required this.icon,
    this.top = 0,
  });

  final String label;
  final String caption;
  final int count;
  final Color color;
  final Color soft;
  final IconData icon;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 6, left: 2, right: 2),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 11, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: InboxText.labelStrong.copyWith(
              fontSize: 9.5,
              color: color,
              letterSpacing: .15,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '$count',
              style: InboxText.label.copyWith(fontSize: 9, color: color),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.tiny.copyWith(
                fontSize: 9.5,
                color: EcColors.muted2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InboxCompactTableHeader extends StatelessWidget {
  const InboxCompactTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: EcColors.canvasAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          const SizedBox(width: 38),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'INCIDENT',
              style: InboxText.label.copyWith(
                fontSize: 9.5,
                letterSpacing: .7,
                color: EcColors.muted2,
              ),
            ),
          ),
          Text(
            'CLOCK',
            style: InboxText.label.copyWith(
              fontSize: 9.5,
              letterSpacing: .7,
              color: EcColors.muted2,
            ),
          ),
          const SizedBox(width: 46),
        ],
      ),
    );
  }
}

class InboxQueueFooter extends StatelessWidget {
  const InboxQueueFooter({
    super.key,
    required this.visible,
    required this.total,
    required this.filter,
    this.onSelectNext,
  });

  final int visible;
  final int total;
  final WebInboxFilter filter;
  final VoidCallback? onSelectNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 9, 10, 9),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFDFB),
        border: Border(top: BorderSide(color: EcColors.hairline)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 12,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              '$visible of $total sample reports · acknowledgments are demo actions',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.tiny.copyWith(fontSize: 9.5),
            ),
          ),
          if (onSelectNext != null) ...[
            const SizedBox(width: 5),
            _QueueKeyHint(keyLabel: 'J', label: 'next', onTap: onSelectNext),
          ],
          const SizedBox(width: 6),
          const _QueueKeyHint(keyLabel: '/', label: 'search'),
        ],
      ),
    );
  }
}

class _QueueKeyHint extends StatelessWidget {
  const _QueueKeyHint({required this.label, this.keyLabel = '/', this.onTap});

  final String label;
  final String keyLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: EcColors.border),
          ),
          child: Text(
            keyLabel,
            style: InboxText.label.copyWith(
              fontSize: 9,
              color: EcColors.muted2,
            ),
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: InboxText.tiny.copyWith(fontSize: 9.5)),
      ],
    );
    if (onTap == null) return content;
    return InboxPressable(onTap: onTap, child: content);
  }
}

class InboxQueuePanelSkeleton extends StatelessWidget {
  const InboxQueuePanelSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: EcColors.hairline),
        boxShadow: InboxShadows.card,
      ),
      child: const InboxLoadingQueue(rows: 4),
    );
  }
}
