import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../utils/ec_formatters.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'reports_models.dart';
import 'reports_widgets.dart';

// ---------------------------------------------------------------------------
// Controls
// ---------------------------------------------------------------------------

class ReportsSearchRow extends StatelessWidget {
  const ReportsSearchRow({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilter,
    required this.onSort,
    required this.filterCount,
    required this.sortLabel,
    this.focusNode,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
  final VoidCallback onSort;
  final int filterCount;
  final String sortLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(EcRadius.sm),
                  border: Border.all(color: EcColors.hairline),
                  boxShadow: EcShadows.soft,
                ),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  style: EcTheme.body.copyWith(color: EcColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Search reports or offices',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: EcColors.muted,
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 40),
                    suffixIcon: controller.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              controller.clear();
                              onChanged('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 17,
                              color: EcColors.muted,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            EcPressable(
              onTap: onFilter,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: EcGradients.hero,
                  borderRadius: BorderRadius.circular(EcRadius.sm),
                  boxShadow: EcShadows.greenGlow,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    if (filterCount > 0)
                      Positioned(
                        right: 7,
                        top: 7,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 14),
                          height: 14,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: EcColors.lime,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: EcColors.emerald700),
                          ),
                          child: Center(
                            child: Text(
                              '$filterCount',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: EcColors.emerald900,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 7),
            EcPressable(
              onTap: onSort,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(EcRadius.sm),
                  border: Border.all(color: EcColors.hairline),
                  boxShadow: EcShadows.soft,
                ),
                child: const Icon(
                  Icons.swap_vert_rounded,
                  size: 19,
                  color: EcColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.sort_rounded, size: 11, color: EcColors.mutedSoft),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                'Sorted by $sortLabel · filtering stays on this phone',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(fontSize: 10.5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportsStatusChips extends StatelessWidget {
  const ReportsStatusChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ReportStatusFilter selected;
  final ValueChanged<ReportStatusFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final filter in ReportStatusFilter.values) ...[
            _StatusChip(
              filter: filter,
              selected: selected == filter,
              onTap: () {
                EcHaptics.tap();
                onChanged(filter);
              },
            ),
            if (filter != ReportStatusFilter.values.last)
              const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final ReportStatusFilter filter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (filter) {
      ReportStatusFilter.all => EcColors.emerald700,
      ReportStatusFilter.active => EcColors.blue800,
      ReportStatusFilter.sent => EcColors.amber800,
      ReportStatusFilter.resolved => EcColors.emerald700,
      ReportStatusFilter.sms => EcColors.violet,
    };
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.standard,
        curve: EcCurves.enter,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? color : EcColors.border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: .22),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(Icons.check_rounded, size: 11, color: Colors.white),
              ),
            Text(
              filter.label,
              style: EcTheme.label.copyWith(
                fontSize: 11,
                color: selected ? Colors.white : EcColors.inkSoft,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsActiveFilters extends StatelessWidget {
  const ReportsActiveFilters({
    super.key,
    required this.filters,
    required this.onClear,
    required this.onEdit,
  });

  final ReportFilters filters;
  final VoidCallback onClear;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    if (filters.activeCount == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.filter_alt_rounded,
            size: 13,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                if (filters.status != ReportStatusFilter.all)
                  ReportsMetaChip(
                    label: filters.status.label,
                    color: EcColors.emerald700,
                    soft: Colors.white,
                  ),
                if (filters.severity != null)
                  ReportsMetaChip(
                    label: filters.severity!.label,
                    color: filters.severity!.color,
                    soft: Colors.white,
                  ),
                if (filters.cluster != null)
                  ReportsMetaChip(
                    label: filters.cluster!.shortLabel,
                    color: filters.cluster!.color,
                    soft: Colors.white,
                  ),
                if (filters.query.trim().isNotEmpty)
                  ReportsMetaChip(
                    label: '“${filters.query.trim()}”',
                    color: EcColors.inkSoft,
                    soft: Colors.white,
                  ),
                if (filters.onlyEscalated)
                  ReportsMetaChip(
                    label: 'Backup only',
                    color: EcColors.sos,
                    soft: Colors.white,
                  ),
                if (filters.onlyWithUpdates)
                  ReportsMetaChip(
                    label: 'With updates',
                    color: EcColors.blue800,
                    soft: Colors.white,
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Edit',
              style: EcTheme.label.copyWith(
                fontSize: 10.5,
                color: EcColors.emerald700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          EcPressable(
            onTap: onClear,
            child: const Padding(
              padding: EdgeInsets.all(3),
              child: Icon(Icons.close_rounded, size: 14, color: EcColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsResultBar extends StatelessWidget {
  const ReportsResultBar({
    super.key,
    required this.visible,
    required this.total,
    required this.onClear,
  });

  final int visible;
  final int total;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          visible == total ? '$total reports' : '$visible of $total reports',
          style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
        ),
        const Spacer(),
        if (visible != total)
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(0, 26),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Show all',
              style: EcTheme.label.copyWith(
                fontSize: 10.5,
                color: EcColors.emerald700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(width: 4),
        const Icon(
          Icons.lock_outline_rounded,
          size: 11,
          color: EcColors.mutedSoft,
        ),
        const SizedBox(width: 3),
        Text('local', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Group feed
// ---------------------------------------------------------------------------

class ReportsGroupedFeed extends StatelessWidget {
  const ReportsGroupedFeed({
    super.key,
    required this.groups,
    required this.onTrack,
    required this.onMenu,
    required this.onUpdate,
  });

  final List<ReportGroup> groups;
  final ValueChanged<EcReport> onTrack;
  final ValueChanged<EcReport> onMenu;
  final ValueChanged<EcReport> onUpdate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var g = 0; g < groups.length; g++) ...[
          Padding(
            padding: EdgeInsets.only(top: g == 0 ? 0 : 14, bottom: 8),
            child: Row(
              children: [
                Text(
                  groups[g].label.toUpperCase(),
                  style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                ),
                const SizedBox(width: 6),
                ReportsMetaChip(
                  label: '${groups[g].reports.length}',
                  color: EcColors.muted,
                  soft: EcColors.surface2,
                  fontSize: 10.5,
                ),
                const SizedBox(width: 8),
                const Expanded(child: EcSoftDivider()),
              ],
            ),
          ),
          for (var i = 0; i < groups[g].reports.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == groups[g].reports.length - 1 ? 0 : 9,
              ),
              child: ReportsFeedCard(
                report: groups[g].reports[i],
                onTrack: () => onTrack(groups[g].reports[i]),
                onMenu: () => onMenu(groups[g].reports[i]),
                onUpdate: () => onUpdate(groups[g].reports[i]),
              ),
            ),
        ],
      ],
    );
  }
}

class ReportsFeedCard extends StatefulWidget {
  const ReportsFeedCard({
    super.key,
    required this.report,
    required this.onTrack,
    required this.onMenu,
    required this.onUpdate,
  });

  final EcReport report;
  final VoidCallback onTrack;
  final VoidCallback onMenu;
  final VoidCallback onUpdate;

  @override
  State<ReportsFeedCard> createState() => _ReportsFeedCardState();
}

class _ReportsFeedCardState extends State<ReportsFeedCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final active = report.status != EcReportStatus.resolved;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.surface,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(
          color: report.escalated ? EcColors.sosLine : EcColors.hairline,
        ),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        children: [
          EcPressable(
            onTap: () {
              EcHaptics.tap();
              setState(() => _expanded = !_expanded);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 13, 13, 10),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          EcIconTile(
                            icon: report.cluster.icon,
                            color: report.cluster.color,
                            soft: report.cluster.soft,
                            size: 44,
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: EcColors.hairline),
                              ),
                              child: Center(
                                child: ReportsStatusDot(
                                  status: report.status,
                                  size: 7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    report.type,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EcTheme.title.copyWith(fontSize: 14),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                EcStatusPill(report.status, fontSize: 10.5),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${report.id} · ${report.place}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.caption.copyWith(fontSize: 11),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 5,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                EcSeverityPill(report.severity, fontSize: 10.5),
                                ReportsMetaChip(
                                  label: ecRelative(report.sentAt),
                                  icon: Icons.schedule_rounded,
                                  fontSize: 10.5,
                                ),
                                ReportsChannelBadge(
                                  channel: report.channel,
                                  fontSize: 10.5,
                                ),
                                if (report.mediaCount > 0)
                                  ReportsMetaChip(
                                    label: '${report.mediaCount}',
                                    icon: Icons.photo_library_rounded,
                                    color: EcColors.blue800,
                                    soft: EcColors.blueSoft,
                                    fontSize: 10.5,
                                  ),
                                if (report.escalated)
                                  const ReportsMetaChip(
                                    label: 'BACKUP',
                                    color: EcColors.sos,
                                    soft: EcColors.sosSoft,
                                    fontSize: 10.5,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  EcStatusRail(status: report.status, compact: true),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_rounded,
                        size: 12,
                        color: EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          report.escalated
                              ? '${report.backup} · backup desk'
                              : report.primary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.inkSoft,
                          ),
                        ),
                      ),
                      if (active)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: const BoxDecoration(
                            color: EcColors.emerald500,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Text(
                        _expanded ? 'Less' : 'Details',
                        style: EcTheme.label.copyWith(
                          fontSize: 10.5,
                          color: EcColors.emerald700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AnimatedRotation(
                        turns: _expanded ? .5 : 0,
                        duration: EcMotion.fast,
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 15,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: EcMotion.standard,
            curve: EcCurves.enter,
            alignment: Alignment.topCenter,
            child: _expanded
                ? _ExpandedReportBody(
                    report: report,
                    onTrack: widget.onTrack,
                    onMenu: widget.onMenu,
                    onUpdate: widget.onUpdate,
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (!_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 0, 13, 11),
              child: Row(
                children: [
                  Expanded(
                    child: EcPressable(
                      onTap: widget.onTrack,
                      child: Container(
                        height: 34,
                        decoration: BoxDecoration(
                          color: EcColors.mint,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: EcColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              active
                                  ? Icons.near_me_rounded
                                  : Icons.receipt_long_rounded,
                              size: 13,
                              color: EcColors.emerald700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              active ? 'Track this report' : 'View record',
                              style: EcTheme.label.copyWith(
                                fontSize: 10.5,
                                color: EcColors.emerald700,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  EcPressable(
                    onTap: widget.onMenu,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: EcColors.surface2,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: EcColors.hairline),
                      ),
                      child: const Icon(
                        Icons.more_horiz_rounded,
                        size: 16,
                        color: EcColors.inkSoft,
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

class _ExpandedReportBody extends StatelessWidget {
  const _ExpandedReportBody({
    required this.report,
    required this.onTrack,
    required this.onMenu,
    required this.onUpdate,
  });

  final EcReport report;
  final VoidCallback onTrack;
  final VoidCallback onMenu;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EcSoftDivider(),
          const SizedBox(height: 10),
          if (report.note.trim().isNotEmpty) ...[
            Text('YOUR NOTE', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
            const SizedBox(height: 3),
            Text(
              report.note,
              style: EcTheme.caption.copyWith(fontSize: 11, height: 1.45),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: _DetailCell(
                  label: 'Severity',
                  value: report.severity.label,
                  color: report.severity.color,
                  icon: Icons.priority_high_rounded,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DetailCell(
                  label: 'Channel',
                  value: report.channel.label,
                  color: report.channel.color,
                  icon: report.channel.icon,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DetailCell(
                  label: 'Privacy',
                  value: report.anonymous ? 'Anonymous' : 'Named',
                  color: EcColors.emerald700,
                  icon: report.anonymous
                      ? Icons.visibility_off_rounded
                      : Icons.person_rounded,
                ),
              ),
            ],
          ),
          if (report.helperNeeded.isNotEmpty) ...[
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                for (final helper in report.helperNeeded)
                  EcPill(
                    label: helper,
                    color: EcColors.fire,
                    soft: EcColors.fireSoft,
                    icon: Icons.volunteer_activism_rounded,
                    fontSize: 10.5,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 9),
          ReportsDividerLabel(label: 'Routing', top: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OfficeLine(
                      label: 'Primary',
                      name: report.primary,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(height: 5),
                    _OfficeLine(
                      label: 'Backup',
                      name: report.backup,
                      color: report.escalated ? EcColors.sos : EcColors.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                decoration: BoxDecoration(
                  color: EcColors.mint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  report.cluster.shortLabel,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (report.updates.isNotEmpty) ...[
            const SizedBox(height: 8),
            ReportsDividerLabel(label: 'Updates', top: 0),
            for (var i = 0; i < report.updates.length && i < 3; i++)
              _InlineUpdate(update: report.updates[i], last: i == 2),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: report.status == EcReportStatus.resolved
                      ? 'View record'
                      : 'Track report',
                  icon: Icons.arrow_forward_rounded,
                  height: 38,
                  onPressed: onTrack,
                ),
              ),
              const SizedBox(width: 6),
              EcPressable(
                onTap: onUpdate,
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(EcRadius.pill),
                    border: Border.all(color: EcColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_comment_rounded,
                        size: 13,
                        color: EcColors.emerald700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Update',
                        style: EcTheme.label.copyWith(
                          fontSize: 10.5,
                          color: EcColors.emerald700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              EcPressable(
                onTap: onMenu,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: EcColors.surface2,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: const Icon(
                    Icons.more_horiz_rounded,
                    size: 16,
                    color: EcColors.inkSoft,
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

class _DetailCell extends StatelessWidget {
  const _DetailCell({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: EcColors.ink,
            ),
          ),
          Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _OfficeLine extends StatelessWidget {
  const _OfficeLine({
    required this.label,
    required this.name,
    required this.color,
  });

  final String label;
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 34,
          child: Text(
            label,
            style: EcTheme.tiny.copyWith(fontSize: 10.5, color: color),
          ),
        ),
        Expanded(
          child: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineUpdate extends StatelessWidget {
  const _InlineUpdate({required this.update, required this.last});

  final EcReportUpdate update;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: update.demo ? EcColors.amberSoft : EcColors.blueSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                update.by == 'You'
                    ? Icons.person_rounded
                    : Icons.campaign_rounded,
                size: 9,
                color: update.demo ? EcColors.amber800 : EcColors.blue800,
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 24, color: EcColors.hairline),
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
                      const ReportsMetaChip(
                        label: 'DEMO',
                        color: EcColors.amber800,
                        soft: EcColors.amberSoft,
                        fontSize: 10.5,
                      ),
                    const SizedBox(width: 4),
                    Text(
                      ecRelative(update.at),
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  update.text,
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

// ---------------------------------------------------------------------------
// Filtered empty + footer
// ---------------------------------------------------------------------------

class ReportsFeedEmpty extends StatelessWidget {
  const ReportsFeedEmpty({
    super.key,
    required this.filtered,
    required this.onClear,
    required this.onReport,
  });

  final bool filtered;
  final VoidCallback onClear;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return ReportsEmpty(
      title: filtered ? 'Nothing matched' : 'No reports yet',
      message: filtered
          ? 'Try a different word, or clear the filters to see the full record.'
          : 'When you send a report, its live status and the office handling it appear here.',
      onReport: onReport,
      onClear: onClear,
      filtered: filtered,
    );
  }
}

class ReportsFeedFooter extends StatelessWidget {
  const ReportsFeedFooter({super.key, required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            gradient: EcGradients.mint,
            borderRadius: BorderRadius.circular(EcRadius.lg),
            border: Border.all(color: EcColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EcLottie('shield', size: 42),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your history stays yours',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reports are kept for the retention period set by the LGU. '
                      'You can delete local history any time in Profile.',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$total local records · sample data for design preview',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.mutedSoft,
          ),
        ),
      ],
    );
  }
}
