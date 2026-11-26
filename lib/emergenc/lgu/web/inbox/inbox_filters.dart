import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';

// ---------------------------------------------------------------------------
// Queue controls
//
// A calm control surface: one search, five status tabs, three filters, saved
// views and a sort. Everything is visible at once on a desktop and wraps
// cleanly down to a 390px phone.
// ---------------------------------------------------------------------------

enum WebInboxPreset { nextUp, criticalNow, slaRisk, restricted, closedToday }

extension WebInboxPresetX on WebInboxPreset {
  String get label => switch (this) {
    WebInboxPreset.nextUp => 'Next up',
    WebInboxPreset.criticalNow => 'Critical now',
    WebInboxPreset.slaRisk => 'SLA risk',
    WebInboxPreset.restricted => 'Restricted',
    WebInboxPreset.closedToday => 'Closed today',
  };

  String get caption => switch (this) {
    WebInboxPreset.nextUp => 'Unacknowledged, priority first',
    WebInboxPreset.criticalNow => 'Critical severity, any status',
    WebInboxPreset.slaRisk => 'Closest to the desk clock',
    WebInboxPreset.restricted => 'Welfare & protection only',
    WebInboxPreset.closedToday => 'Resolved in the last 24 hours',
  };

  IconData get icon => switch (this) {
    WebInboxPreset.nextUp => Icons.playlist_play_rounded,
    WebInboxPreset.criticalNow => Icons.priority_high_rounded,
    WebInboxPreset.slaRisk => Icons.timer_rounded,
    WebInboxPreset.restricted => Icons.lock_outline_rounded,
    WebInboxPreset.closedToday => Icons.task_alt_rounded,
  };

  Color get color => switch (this) {
    WebInboxPreset.nextUp => EcColors.emerald700,
    WebInboxPreset.criticalNow => EcColors.red700,
    WebInboxPreset.slaRisk => EcColors.amber800,
    WebInboxPreset.restricted => EcColors.violet,
    WebInboxPreset.closedToday => EcColors.emerald700,
  };

  Color get soft => switch (this) {
    WebInboxPreset.nextUp => EcColors.mint,
    WebInboxPreset.criticalNow => EcColors.redSoft,
    WebInboxPreset.slaRisk => EcColors.amberSoft,
    WebInboxPreset.restricted => EcColors.violetSoft,
    WebInboxPreset.closedToday => EcColors.emerald100,
  };
}

class InboxFilterBar extends StatelessWidget {
  const InboxFilterBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.filter,
    required this.stats,
    required this.resultCount,
    required this.totalCount,
    required this.density,
    required this.onChanged,
    required this.onPreset,
    required this.onDensityChanged,
    required this.onClear,
    required this.onExport,
    required this.onNewReport,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final WebInboxFilter filter;
  final WebQueueStats stats;
  final int resultCount;
  final int totalCount;
  final WebDensity density;
  final ValueChanged<WebInboxFilter> onChanged;
  final ValueChanged<WebInboxPreset> onPreset;
  final ValueChanged<WebDensity> onDensityChanged;
  final VoidCallback onClear;
  final VoidCallback onExport;
  final VoidCallback onNewReport;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        final veryNarrow = constraints.maxWidth < 520;
        return Container(
          padding: EdgeInsets.fromLTRB(
            narrow ? 10 : 11,
            narrow ? 9 : 9,
            narrow ? 10 : 11,
            narrow ? 9 : 9,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: EcColors.hairline),
            boxShadow: InboxShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (narrow) ...[
                _SearchRow(
                  controller: controller,
                  focusNode: focusNode,
                  filter: filter,
                  onChanged: onChanged,
                  onPreset: onPreset,
                  density: density,
                  onDensityChanged: onDensityChanged,
                  onExport: onExport,
                  onNewReport: onNewReport,
                  narrow: true,
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _SearchRow(
                        controller: controller,
                        focusNode: focusNode,
                        filter: filter,
                        onChanged: onChanged,
                        onPreset: onPreset,
                        density: density,
                        onDensityChanged: onDensityChanged,
                        onExport: onExport,
                        onNewReport: onNewReport,
                        narrow: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InboxButton(
                      label: 'New report',
                      icon: Icons.add_rounded,
                      tone: InboxButtonTone.primary,
                      height: 40,
                      onPressed: onNewReport,
                    ),
                  ],
                ),
              if (narrow) ...[
                const SizedBox(height: 7),
                Divider(height: 1, color: EcColors.hairline),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(child: _tabs(stats, onChanged, filter)),
                    if (!veryNarrow) ...[
                      const SizedBox(width: 8),
                      _ResultCount(
                        result: resultCount,
                        total: totalCount,
                        active: filter.hasFilters,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Divider(height: 1, color: EcColors.hairline),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _ClusterMenu(filter: filter, onChanged: onChanged),
                      const SizedBox(width: 6),
                      _PriorityMenu(filter: filter, onChanged: onChanged),
                      const SizedBox(width: 6),
                      _ChannelMenu(filter: filter, onChanged: onChanged),
                      if (filter.hasFilters) ...[
                        const SizedBox(width: 2),
                        _ClearFilterButton(onClear: onClear),
                      ],
                      if (!veryNarrow) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 1,
                          height: 18,
                          color: EcColors.hairline,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'SAVED',
                          style: InboxText.label.copyWith(
                            fontSize: 9,
                            letterSpacing: .8,
                            color: EcColors.muted2,
                          ),
                        ),
                        const SizedBox(width: 5),
                        _PresetChip(
                          preset: WebInboxPreset.nextUp,
                          onTap: () => onPreset(WebInboxPreset.nextUp),
                        ),
                        const SizedBox(width: 5),
                        _PresetChip(
                          preset: WebInboxPreset.criticalNow,
                          onTap: () => onPreset(WebInboxPreset.criticalNow),
                        ),
                        const SizedBox(width: 5),
                        _PresetChip(
                          preset: WebInboxPreset.slaRisk,
                          onTap: () => onPreset(WebInboxPreset.slaRisk),
                        ),
                      ],
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Divider(height: 1, color: EcColors.hairline),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(child: _tabs(stats, onChanged, filter)),
                    if (constraints.maxWidth >= 900) ...[
                      const SizedBox(width: 6),
                      _ResultCount(
                        result: resultCount,
                        total: totalCount,
                        active: filter.hasFilters,
                      ),
                    ],
                    const SizedBox(width: 8),
                    _ClusterMenu(filter: filter, onChanged: onChanged),
                    const SizedBox(width: 5),
                    _PriorityMenu(filter: filter, onChanged: onChanged),
                    const SizedBox(width: 5),
                    _ChannelMenu(filter: filter, onChanged: onChanged),
                    if (filter.hasFilters) ...[
                      const SizedBox(width: 2),
                      _ClearFilterButton(onClear: onClear),
                    ],
                  ],
                ),
              ],
              if (filter.hasFilters) ...[
                const SizedBox(height: 7),
                InboxActiveFilters(
                  filter: filter,
                  onChanged: onChanged,
                  onClear: onClear,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _tabs(
    WebQueueStats stats,
    ValueChanged<WebInboxFilter> onChanged,
    WebInboxFilter filter,
  ) {
    return InboxTabStrip(
      tabs: [
        InboxTabData(
          label: WebTab.all.shortLabel,
          count: stats.countFor(WebTab.all),
          icon: WebTab.all.icon,
        ),
        InboxTabData(
          label: WebTab.fresh.shortLabel,
          count: stats.countFor(WebTab.fresh),
          icon: WebTab.fresh.icon,
        ),
        InboxTabData(
          label: WebTab.acknowledged.shortLabel,
          count: stats.countFor(WebTab.acknowledged),
          icon: WebTab.acknowledged.icon,
        ),
        InboxTabData(
          label: WebTab.inProgress.shortLabel,
          count: stats.countFor(WebTab.inProgress),
          icon: WebTab.inProgress.icon,
        ),
        InboxTabData(
          label: WebTab.resolved.shortLabel,
          count: stats.countFor(WebTab.resolved),
          icon: WebTab.resolved.icon,
        ),
      ],
      selected: filter.tab.index,
      onSelected: (index) =>
          onChanged(filter.copyWith(tab: WebTab.values[index])),
      compact: true,
    );
  }
}

class _ClearFilterButton extends StatelessWidget {
  const _ClearFilterButton({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return InboxPressable(
      onTap: onClear,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.filter_alt_off_rounded,
              size: 12,
              color: EcColors.red700,
            ),
            const SizedBox(width: 4),
            Text(
              'Clear',
              style: InboxText.label.copyWith(
                fontSize: 9.5,
                color: EcColors.red700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.focusNode,
    required this.filter,
    required this.onChanged,
    required this.onPreset,
    required this.density,
    required this.onDensityChanged,
    required this.onExport,
    required this.onNewReport,
    required this.narrow,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;
  final ValueChanged<WebInboxPreset> onPreset;
  final WebDensity density;
  final ValueChanged<WebDensity> onDensityChanged;
  final VoidCallback onExport;
  final VoidCallback onNewReport;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final search = InboxSearchField(
      controller: controller,
      focusNode: focusNode,
      height: 38,
      hint: narrow
          ? 'Search this queue…'
          : 'Search reports, places, desks, tags…',
      onChanged: (value) => onChanged(filter.copyWith(query: value)),
      onClear: () => onChanged(filter.copyWith(query: '')),
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          search,
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InboxMenuButton<WebInboxPreset>(
                entries: [
                  for (final preset in WebInboxPreset.values)
                    InboxMenuEntry(
                      value: preset,
                      label: preset.label,
                      subtitle: preset.caption,
                      icon: preset.icon,
                      color: preset.color,
                    ),
                ],
                onSelected: onPreset,
                child: InboxFilterButton(
                  label: 'Saved views',
                  icon: Icons.bookmark_border_rounded,
                  height: 34,
                  trailing: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 14,
                    color: EcColors.muted2,
                  ),
                ),
              ),
              InboxSortButton(filter: filter, onChanged: onChanged, height: 34),
              InboxIconButton(
                icon: density.icon,
                tooltip: '${density.label} density',
                size: 34,
                iconSize: 15,
                onPressed: () => onDensityChanged(
                  density == WebDensity.comfortable
                      ? WebDensity.compact
                      : WebDensity.comfortable,
                ),
              ),
              InboxIconButton(
                icon: Icons.ios_share_rounded,
                tooltip: 'Export this queue',
                size: 34,
                iconSize: 15,
                onPressed: onExport,
              ),
            ],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(flex: 5, child: search),
        const SizedBox(width: 6),
        InboxSortButton(filter: filter, onChanged: onChanged, height: 40),
        const SizedBox(width: 6),
        InboxMenuButton<WebInboxPreset>(
          entries: [
            for (final preset in WebInboxPreset.values)
              InboxMenuEntry(
                value: preset,
                label: preset.label,
                subtitle: preset.caption,
                icon: preset.icon,
                color: preset.color,
              ),
          ],
          onSelected: onPreset,
          tooltip: 'Saved views',
          child: InboxIconButton(
            icon: Icons.bookmark_border_rounded,
            tooltip: 'Saved views',
            size: 40,
            iconSize: 16,
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 6),
        InboxIconButton(
          icon: density.icon,
          tooltip: '${density.label} density',
          size: 40,
          iconSize: 16,
          onPressed: () => onDensityChanged(
            density == WebDensity.comfortable
                ? WebDensity.compact
                : WebDensity.comfortable,
          ),
        ),
        const SizedBox(width: 6),
        InboxIconButton(
          icon: Icons.ios_share_rounded,
          tooltip: 'Export this queue',
          size: 40,
          iconSize: 16,
          onPressed: onExport,
        ),
      ],
    );
  }
}

class InboxSortButton extends StatelessWidget {
  const InboxSortButton({
    super.key,
    required this.filter,
    required this.onChanged,
    this.height = 38,
  });

  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InboxMenuButton<WebSort>(
      entries: [
        for (final sort in WebSort.values)
          InboxMenuEntry(
            value: sort,
            label: sort.label,
            icon: sort.icon,
            selected: sort == filter.sort,
          ),
      ],
      onSelected: (sort) => onChanged(filter.copyWith(sort: sort)),
      tooltip: 'Sort this queue',
      child: InboxFilterButton(
        label: filter.sort.label,
        icon: filter.sort.icon,
        height: height,
        active: filter.sort != WebSort.priority,
        trailing: const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 14,
          color: EcColors.muted2,
        ),
      ),
    );
  }
}

class _ClusterMenu extends StatelessWidget {
  const _ClusterMenu({required this.filter, required this.onChanged});

  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final cluster = filter.cluster;
    return InboxMenuButton<int>(
      entries: [
        const InboxMenuEntry(
          value: -1,
          label: 'All clusters',
          icon: Icons.apps_rounded,
          subtitle: 'Every desk in this office view',
        ),
        for (var i = 0; i < WebCluster.values.length; i++)
          InboxMenuEntry(
            value: i,
            label: WebCluster.values[i].label,
            icon: WebCluster.values[i].icon,
            color: WebCluster.values[i].color,
            selected: cluster == WebCluster.values[i],
          ),
      ],
      onSelected: (index) => onChanged(
        filter.copyWith(cluster: index < 0 ? null : WebCluster.values[index]),
      ),
      tooltip: 'Filter by cluster',
      child: InboxFilterButton(
        label: cluster?.short ?? 'All clusters',
        icon: cluster?.icon ?? Icons.account_tree_outlined,
        active: cluster != null,
      ),
    );
  }
}

class _PriorityMenu extends StatelessWidget {
  const _PriorityMenu({required this.filter, required this.onChanged});

  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final priority = filter.priority;
    return InboxMenuButton<int>(
      entries: [
        const InboxMenuEntry(
          value: -1,
          label: 'All severity',
          icon: Icons.layers_outlined,
          subtitle: 'Critical, major and minor',
        ),
        for (var i = 0; i < WebPriority.values.length; i++)
          InboxMenuEntry(
            value: i,
            label: WebPriority.values[i].label,
            icon: WebPriority.values[i].icon,
            color: WebPriority.values[i].color,
            selected: priority == WebPriority.values[i],
          ),
      ],
      onSelected: (index) => onChanged(
        filter.copyWith(priority: index < 0 ? null : WebPriority.values[index]),
      ),
      tooltip: 'Filter by severity',
      child: InboxFilterButton(
        label: priority?.label ?? 'All severity',
        icon: Icons.flag_outlined,
        active: priority != null,
      ),
    );
  }
}

class _ChannelMenu extends StatelessWidget {
  const _ChannelMenu({required this.filter, required this.onChanged});

  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final channel = filter.channel;
    return InboxMenuButton<int>(
      entries: [
        const InboxMenuEntry(
          value: -1,
          label: 'All channels',
          icon: Icons.call_merge_rounded,
          subtitle: 'App, web, SMS, phone, barangay',
        ),
        for (var i = 0; i < WebChannel.values.length; i++)
          InboxMenuEntry(
            value: i,
            label: WebChannel.values[i].label,
            icon: WebChannel.values[i].icon,
            color: WebChannel.values[i].color,
            selected: channel == WebChannel.values[i],
          ),
      ],
      onSelected: (index) => onChanged(
        filter.copyWith(channel: index < 0 ? null : WebChannel.values[index]),
      ),
      tooltip: 'Filter by channel',
      child: InboxFilterButton(
        label: channel?.label ?? 'All channels',
        icon: channel?.icon ?? Icons.call_merge_rounded,
        active: channel != null,
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.preset, required this.onTap});

  final WebInboxPreset preset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InboxHover(
      onTap: onTap,
      builder: (hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: hovered ? preset.soft : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: hovered
                ? preset.color.withValues(alpha: .18)
                : EcColors.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(preset.icon, size: 11, color: preset.color),
            const SizedBox(width: 4),
            Text(
              preset.label,
              style: InboxText.label.copyWith(
                fontSize: 9,
                color: hovered ? preset.color : EcColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InboxActiveFilters extends StatelessWidget {
  const InboxActiveFilters({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.onClear,
  });

  final WebInboxFilter filter;
  final ValueChanged<WebInboxFilter> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
      decoration: BoxDecoration(
        color: EcColors.canvasAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'ACTIVE',
            style: InboxText.label.copyWith(
              fontSize: 9,
              letterSpacing: .7,
              color: EcColors.muted2,
            ),
          ),
          if (filter.cluster != null)
            _ActiveChip(
              label: filter.cluster!.label,
              icon: filter.cluster!.icon,
              color: filter.cluster!.color,
              onRemove: () => onChanged(filter.copyWith(cluster: null)),
            ),
          if (filter.priority != null)
            _ActiveChip(
              label: filter.priority!.label,
              icon: filter.priority!.icon,
              color: filter.priority!.color,
              onRemove: () => onChanged(filter.copyWith(priority: null)),
            ),
          if (filter.channel != null)
            _ActiveChip(
              label: filter.channel!.label,
              icon: filter.channel!.icon,
              color: filter.channel!.color,
              onRemove: () => onChanged(filter.copyWith(channel: null)),
            ),
          if (filter.query.trim().isNotEmpty)
            _ActiveChip(
              label: '“${filter.query.trim()}”',
              icon: Icons.search_rounded,
              color: EcColors.emerald700,
              onRemove: () => onChanged(filter.copyWith(query: '')),
            ),
          const SizedBox(width: 2),
          InboxPressable(
            onTap: onClear,
            child: Text(
              'Reset all',
              style: InboxText.label.copyWith(
                fontSize: 9,
                color: EcColors.emerald700,
                decoration: TextDecoration.underline,
                decorationColor: EcColors.emerald300,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onRemove,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 3, 4, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: InboxText.label.copyWith(fontSize: 9, color: color),
          ),
          const SizedBox(width: 3),
          InboxPressable(
            onTap: onRemove,
            child: Icon(Icons.close_rounded, size: 11, color: color),
          ),
        ],
      ),
    );
  }
}

class _ResultCount extends StatelessWidget {
  const _ResultCount({
    required this.result,
    required this.total,
    required this.active,
  });

  final int result;
  final int total;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (active)
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: EcColors.emerald500,
              shape: BoxShape.circle,
            ),
          ),
        if (active) const SizedBox(width: 5),
        Text(
          active ? '$result of $total' : '$total reports',
          style: InboxText.tinyStrong.copyWith(
            fontSize: 9.5,
            color: active ? EcColors.emerald700 : EcColors.muted,
          ),
        ),
      ],
    );
  }
}

class InboxQueueStatusStrip extends StatelessWidget {
  const InboxQueueStatusStrip({
    super.key,
    required this.stats,
    required this.onOpenSla,
    this.compact = false,
  });

  final WebQueueStats stats;
  final VoidCallback onOpenSla;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final items = [
      _StripItem(
        label: 'Needs attention',
        value: '${stats.fresh}',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        icon: Icons.schedule_rounded,
      ),
      _StripItem(
        label: 'Past clock',
        value: '${stats.overdue}',
        color: stats.overdue > 0 ? EcColors.red700 : EcColors.emerald700,
        soft: stats.overdue > 0 ? EcColors.redSoft : EcColors.emerald50,
        icon: Icons.timer_off_rounded,
      ),
      _StripItem(
        label: 'Critical open',
        value: '${stats.criticalOpen}',
        color: EcColors.red700,
        soft: EcColors.redSoft,
        icon: Icons.local_fire_department_rounded,
      ),
      _StripItem(
        label: 'Owned',
        value: webPercent(stats.ownershipShare),
        color: EcColors.emerald700,
        soft: EcColors.mint,
        icon: Icons.verified_rounded,
      ),
    ];
    return Wrap(
      spacing: compact ? 5 : 7,
      runSpacing: 6,
      children: [
        for (final item in items)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 9,
              vertical: compact ? 4 : 5,
            ),
            decoration: BoxDecoration(
              color: item.soft,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: item.color.withValues(alpha: .13)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 11, color: item.color),
                const SizedBox(width: 4),
                Text(
                  item.value,
                  style: InboxText.labelStrong.copyWith(
                    fontSize: 9.5,
                    color: item.color,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  item.label,
                  style: InboxText.tiny.copyWith(
                    fontSize: 9.5,
                    color: item.color.withValues(alpha: .8),
                  ),
                ),
              ],
            ),
          ),
        InboxPressable(
          onTap: onOpenSla,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Timer rules',
                  style: InboxText.label.copyWith(
                    fontSize: 9,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.arrow_outward_rounded,
                  size: 10,
                  color: EcColors.emerald700,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StripItem {
  const _StripItem({
    required this.label,
    required this.value,
    required this.color,
    required this.soft,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final Color soft;
  final IconData icon;
}
