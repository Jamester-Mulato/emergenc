import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';

// ---------------------------------------------------------------------------
// Office load
// ---------------------------------------------------------------------------

class OfficeLoadSection extends StatefulWidget {
  const OfficeLoadSection({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<OfficeLoadSection> createState() => _OfficeLoadSectionState();
}

class _OfficeLoadSectionState extends State<OfficeLoadSection> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant OfficeLoadSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.snapshot.offices.length) _selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final offices = snapshot.offices;
    final selected = offices[_selected.clamp(0, offices.length - 1)];
    final within = offices
        .where((office) => office.state == OfficeState.withinTarget)
        .length;
    final watch = offices
        .where((office) => office.state == OfficeState.watch)
        .length;
    final breach = offices
        .where((office) => office.state == OfficeState.breach)
        .length;
    final totalHandled = offices.fold<int>(
      0,
      (sum, office) => sum + office.handled,
    );
    final avgLoad =
        offices.fold<double>(0, (sum, office) => sum + office.load) /
        offices.length;
    return AnalyticsPanel(
      eyebrow: 'STEWARDSHIP',
      title: 'Office load & first touch',
      subtitle: 'Six offices share the sample queue. Load is handled ÷ period capacity, not staff utilisation.',
      icon: Icons.account_tree_outlined,
      iconColor: EcColors.emerald700,
      iconSoft: EcColors.mint,
      trailing: AnalyticsPill(
        label: '${offices.length} offices',
        color: EcColors.emerald700,
        soft: EcColors.emerald50,
        fontSize: 8.5,
      ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text: 'Targets are illustrative and would be configured by the LGU. Capacity is a reporting denominator, not a statement about staffing levels.',
              icon: Icons.tune_rounded,
            ),
          ),
          const SizedBox(width: 8),
          AnalyticsPill(
            label: 'avg load ${analyticsPercent(avgLoad)}',
            color: EcColors.muted,
            soft: EcColors.bg,
            fontSize: 7.5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfficeSummaryStrip(
            totalHandled: totalHandled,
            within: within,
            watch: watch,
            breach: breach,
            total: offices.length,
          ),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 840) {
                return Column(
                  children: [
                    for (var i = 0; i < offices.length; i++) ...[
                      if (i > 0) const SizedBox(height: 7),
                      _OfficeMobileTile(
                        office: offices[i],
                        selected: i == _selected,
                        onTap: () => setState(() => _selected = i),
                      ),
                    ],
                  ],
                );
              }
              return _OfficeTable(
                offices: offices,
                selected: _selected,
                onSelect: (index) => setState(() => _selected = index),
              );
            },
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: EcMotion.standard,
            switchInCurve: EcCurves.enter,
            switchOutCurve: EcCurves.exit,
            child: _OfficeDetail(
              key: ValueKey('office-${selected.shortName}-${snapshot.period}'),
              office: selected,
              onOpenQueue: () => ecSnack(
                context,
                '${selected.name} queue is a design placeholder. No live records are opened.',
              ),
              onViewSla: () => ecSnack(
                context,
                'SLA detail is a design placeholder. Targets are configured by the LGU.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficeSummaryStrip extends StatelessWidget {
  const _OfficeSummaryStrip({
    required this.totalHandled,
    required this.within,
    required this.watch,
    required this.breach,
    required this.total,
  });

  final int totalHandled;
  final int within;
  final int watch;
  final int breach;
  final int total;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final items = <Widget>[
          _OfficeSummaryItem(
            value: '$totalHandled',
            label: 'Handled',
            note: 'across $total offices',
            color: EcColors.emerald700,
            soft: EcColors.emerald50,
            icon: Icons.inbox_outlined,
          ),
          _OfficeSummaryItem(
            value: '$within/$total',
            label: 'Within target',
            note: 'first touch inside SLA',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            icon: Icons.verified_outlined,
          ),
          _OfficeSummaryItem(
            value: '$watch',
            label: 'On watch',
            note: 'close to the line',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            icon: Icons.visibility_outlined,
          ),
          _OfficeSummaryItem(
            value: '$breach',
            label: 'Needs attention',
            note: 'outside first-touch target',
            color: EcColors.red700,
            soft: EcColors.redSoft,
            icon: Icons.priority_high_rounded,
          ),
        ];
        if (constraints.maxWidth < 650) {
          return Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final item in items)
                SizedBox(width: (constraints.maxWidth - 7) / 2, child: item),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 7),
              Expanded(child: items[i]),
            ],
          ],
        );
      },
    );
  }
}

class _OfficeSummaryItem extends StatelessWidget {
  const _OfficeSummaryItem({
    required this.value,
    required this.label,
    required this.note,
    required this.color,
    required this.soft,
    required this.icon,
  });

  final String value;
  final String label;
  final String note;
  final Color color;
  final Color soft;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: soft.withValues(alpha: .48),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: .10)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.numberSmall.copyWith(
                    fontSize: 16,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.microStrong.copyWith(fontSize: 8.5),
                ),
                Text(
                  note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficeTable extends StatelessWidget {
  const _OfficeTable({
    required this.offices,
    required this.selected,
    required this.onSelect,
  });

  final List<OfficeMetric> offices;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: EcColors.bg.withValues(alpha: .75),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
            ),
            child: const Row(
              children: [
                Expanded(flex: 30, child: _TableHead('Office')),
                Expanded(
                  flex: 11,
                  child: _TableHead('Handled', alignEnd: true),
                ),
                Expanded(flex: 17, child: _TableHead('Load')),
                Expanded(
                  flex: 13,
                  child: _TableHead('First touch', alignEnd: true),
                ),
                Expanded(
                  flex: 13,
                  child: _TableHead('Resolved', alignEnd: true),
                ),
                SizedBox(width: 102, child: _TableHead('State')),
                SizedBox(width: 20),
              ],
            ),
          ),
          for (var i = 0; i < offices.length; i++)
            _OfficeTableRow(
              office: offices[i],
              selected: i == selected,
              last: i == offices.length - 1,
              onTap: () => onSelect(i),
            ),
        ],
      ),
    );
  }
}

class _TableHead extends StatelessWidget {
  const _TableHead(this.label, {this.alignEnd = false});

  final String label;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: AnalyticsType.micro.copyWith(
        fontSize: 7.5,
        letterSpacing: .55,
        fontWeight: FontWeight.w700,
        color: EcColors.mutedSoft,
      ),
    );
  }
}

class _OfficeTableRow extends StatelessWidget {
  const _OfficeTableRow({
    required this.office,
    required this.selected,
    required this.last,
    required this.onTap,
  });

  final OfficeMetric office;
  final bool selected;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = office.state;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? EcColors.emerald50.withValues(alpha: .72)
              : Colors.white,
          border: Border(
            bottom: last || selected
                ? BorderSide.none
                : const BorderSide(color: EcColors.hairline),
            left: BorderSide(
              color: selected ? EcColors.emerald600 : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 30,
              child: Row(
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      color: office.cluster.soft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      office.cluster.icon,
                      size: 13,
                      color: office.cluster.color,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          office.shortName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AnalyticsType.microStrong.copyWith(
                            fontSize: 10,
                            color: selected
                                ? EcColors.emerald800
                                : EcColors.ink,
                          ),
                        ),
                        Text(
                          office.focus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 11,
              child: Text(
                '${office.handled}',
                textAlign: TextAlign.right,
                style: AnalyticsType.numberSmall.copyWith(fontSize: 11),
              ),
            ),
            Expanded(
              flex: 17,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          analyticsPercent(office.load),
                          style: AnalyticsType.microStrong.copyWith(
                            fontSize: 8.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${office.capacity} cap.',
                          style: AnalyticsType.micro.copyWith(fontSize: 7),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    AnalyticsProgress(
                      value: office.load,
                      color: office.load > .82
                          ? EcColors.amber
                          : office.cluster.color,
                      height: 4,
                      showTarget: false,
                      background: EcColors.bg,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    office.ackLabel,
                    style: AnalyticsType.microStrong.copyWith(
                      fontSize: 9,
                      color: state.color,
                    ),
                  ),
                  Text(
                    'target ${office.targetMinutes}m',
                    style: AnalyticsType.micro.copyWith(fontSize: 7),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    analyticsPercent(office.resolutionRate),
                    style: AnalyticsType.microStrong.copyWith(fontSize: 9),
                  ),
                  Text(
                    '${office.escalations} esc.',
                    style: AnalyticsType.micro.copyWith(fontSize: 7),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 102,
              child: Center(
                child: AnalyticsPill(
                  label: state.label,
                  color: state.color,
                  soft: state.soft,
                  icon: state.icon,
                  fontSize: 7.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3.5,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 20,
              child: Icon(
                selected
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: selected ? EcColors.emerald700 : EcColors.mutedSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficeMobileTile extends StatelessWidget {
  const _OfficeMobileTile({
    required this.office,
    required this.selected,
    required this.onTap,
  });

  final OfficeMetric office;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = office.state;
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
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: office.cluster.soft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    office.cluster.icon,
                    size: 14,
                    color: office.cluster.color,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        office.shortName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.bodyStrong.copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                      Text(
                        office.focus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                      ),
                    ],
                  ),
                ),
                AnalyticsPill(
                  label: state.label,
                  color: state.color,
                  soft: state.soft,
                  fontSize: 7,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MobileStat(
                    value: '${office.handled}',
                    label: 'handled',
                  ),
                ),
                Expanded(
                  child: _MobileStat(
                    value: office.ackLabel,
                    label: 'first touch',
                    color: state.color,
                  ),
                ),
                Expanded(
                  child: _MobileStat(
                    value: analyticsPercent(office.resolutionRate),
                    label: 'resolved',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            AnalyticsProgress(
              value: office.load,
              color: office.load > .82 ? EcColors.amber : office.cluster.color,
              height: 5,
              showTarget: false,
              background: EcColors.bg,
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${analyticsPercent(office.load)} of period capacity',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'target ${office.targetMinutes}m · ${office.escalations} escalations',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileStat extends StatelessWidget {
  const _MobileStat({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AnalyticsType.numberSmall.copyWith(
            fontSize: 13,
            color: color ?? EcColors.ink,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AnalyticsType.micro.copyWith(fontSize: 7),
        ),
      ],
    );
  }
}

class _OfficeDetail extends StatelessWidget {
  const _OfficeDetail({
    super.key,
    required this.office,
    required this.onOpenQueue,
    required this.onViewSla,
  });

  final OfficeMetric office;
  final VoidCallback onOpenQueue;
  final VoidCallback onViewSla;

  @override
  Widget build(BuildContext context) {
    final state = office.state;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [EcColors.surface2, Colors.white],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 720;
          final heading = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: office.cluster.soft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  office.cluster.icon,
                  size: 17,
                  color: office.cluster.color,
                ),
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
                            office.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AnalyticsType.title.copyWith(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        AnalyticsPill(
                          label: state.label,
                          color: state.color,
                          soft: state.soft,
                          icon: state.icon,
                          fontSize: 7,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      office.note,
                      maxLines: narrow ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: AnalyticsType.caption.copyWith(
                        fontSize: 9,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final stats = Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _OfficeDetailStat(
                label: 'Handled',
                value: '${office.handled}',
                note: 'of ${office.capacity} capacity',
              ),
              _OfficeDetailStat(
                label: 'First touch',
                value: office.ackLabel,
                note: 'target ${office.targetMinutes}m',
                color: state.color,
              ),
              _OfficeDetailStat(
                label: 'Resolved',
                value: analyticsPercent(office.resolutionRate),
                note: '${office.escalations} escalations',
              ),
              _OfficeDetailStat(
                label: 'Load',
                value: analyticsPercent(office.load),
                note: office.load > .8
                    ? 'above comfort band'
                    : 'within the band',
                color: office.load > .8
                    ? EcColors.amber800
                    : EcColors.emerald700,
              ),
            ],
          );
          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnalyticsSpark(
                values: office.spark,
                color: office.cluster.color,
                width: 64,
                height: 22,
              ),
              const SizedBox(width: 8),
              _DetailAction(
                label: 'Open queue',
                icon: Icons.open_in_new_rounded,
                onTap: onOpenQueue,
              ),
              const SizedBox(width: 6),
              _DetailAction(
                label: 'SLA',
                icon: Icons.tune_rounded,
                onTap: onViewSla,
              ),
            ],
          );
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                const SizedBox(height: 9),
                stats,
                const SizedBox(height: 9),
                Align(alignment: Alignment.centerLeft, child: actions),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: heading),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: stats),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: AnalyticsProgress(
                      value: office.load,
                      color: office.cluster.color,
                      height: 6,
                      showTarget: false,
                      background: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  actions,
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OfficeDetailStat extends StatelessWidget {
  const _OfficeDetailStat({
    required this.label,
    required this.value,
    required this.note,
    this.color,
  });

  final String label;
  final String value;
  final String note;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .74),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.micro.copyWith(
              fontSize: 7,
              letterSpacing: .4,
              fontWeight: FontWeight.w700,
              color: EcColors.mutedSoft,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.numberSmall.copyWith(
              fontSize: 12,
              color: color ?? EcColors.ink,
            ),
          ),
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AnalyticsType.micro.copyWith(fontSize: 6.5),
          ),
        ],
      ),
    );
  }
}

class _DetailAction extends StatelessWidget {
  const _DetailAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: EcColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10, color: EcColors.emerald700),
            const SizedBox(width: 3),
            Text(
              label,
              style: AnalyticsType.microStrong.copyWith(
                fontSize: 7.5,
                color: EcColors.emerald800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two office-specific insights that sit directly under the table.
class OfficeInsightStrip extends StatelessWidget {
  const OfficeInsightStrip({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final engineering = snapshot.offices.firstWhere(
      (office) => office.cluster.name == 'road',
      orElse: () => snapshot.offices.last,
    );
    return AnalyticsSplit(
      left: AnalyticsInsight(
        eyebrow: 'NEEDS ATTENTION',
        title: '${engineering.shortName} is outside its first-touch target',
        body:
            '${engineering.ackLabel} against a ${engineering.targetMinutes}-minute target. Road-clearing volume is modest, so the delay is dispatch, not demand.',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        icon: Icons.priority_high_rounded,
        metric: engineering.ackLabel,
        footnote: 'Illustrative target and median.',
        compact: true,
      ),
      right: AnalyticsInsight(
        eyebrow: 'PATTERN, NOT A VERDICT',
        title: 'Late touches gather on the night shift',
        body: 'Five of the nine reports over 30 minutes arrived between 21:00 and 03:00. The next step is a handover check, not a volume campaign.',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        icon: Icons.nightlight_outlined,
        metric: '5 of 9',
        footnote: 'Derived from the sample acknowledgment buckets.',
        compact: true,
      ),
      breakpoint: 760,
      gap: 10,
    );
  }
}

// ---------------------------------------------------------------------------
// After-action highlight
// ---------------------------------------------------------------------------

class AfterActionSection extends StatefulWidget {
  const AfterActionSection({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<AfterActionSection> createState() => _AfterActionSectionState();
}

class _AfterActionSectionState extends State<AfterActionSection> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant AfterActionSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.snapshot.afterActions.length) _selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final actions = widget.snapshot.afterActions;
    final selected = actions[_selected.clamp(0, actions.length - 1)];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF041E12), Color(0xFF06301D), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald800.withValues(alpha: .24),
            blurRadius: 28,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EcColors.lime.withValues(alpha: .055),
                border: Border.all(color: Colors.white.withValues(alpha: .06)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 31,
                      height: 31,
                      decoration: BoxDecoration(
                        color: EcColors.lime.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: EcColors.lime.withValues(alpha: .22),
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_stories_outlined,
                        size: 15,
                        color: EcColors.lime,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEARNING LOOP',
                            style: EcTheme.heroEyebrow.copyWith(fontSize: 8),
                          ),
                          Text(
                            'After-action highlight',
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnalyticsPill(
                      label: '${actions.length} entries',
                      color: EcColors.lime,
                      soft: Colors.white.withValues(alpha: .08),
                      fontSize: 7.5,
                      border: false,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: selected.cluster.color.withValues(alpha: .20),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: selected.cluster.color.withValues(alpha: .35),
                        ),
                      ),
                      child: Icon(
                        selected.cluster.icon,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selected.cluster.label.toUpperCase(),
                        style: EcTheme.heroEyebrow.copyWith(
                          fontSize: 7.5,
                          color: selected.cluster.color == EcColors.amber
                              ? EcColors.amberSoft
                              : EcColors.emerald300,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        selected.stage,
                        style: EcTheme.heroSub.copyWith(
                          fontSize: 7.5,
                          color: EcColors.heroMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                AnimatedSwitcher(
                  duration: EcMotion.standard,
                  child: Column(
                    key: ValueKey('after-action-$_selected'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.title,
                        style: EcTheme.heroTitle.copyWith(
                          fontSize: 18,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selected.summary,
                        style: EcTheme.heroSub.copyWith(
                          fontSize: 9.5,
                          height: 1.6,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .055),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .08),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selected.metricLabel.toUpperCase(),
                              style: EcTheme.heroEyebrow.copyWith(
                                fontSize: 7,
                                color: EcColors.heroMuted,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              selected.metricValue,
                              style: EcTheme.number.copyWith(
                                fontSize: 20,
                                color: EcColors.lime,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: Colors.white.withValues(alpha: .10),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selected.owner,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.heroSub.copyWith(
                                fontSize: 8.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              selected.dateLabel,
                              style: EcTheme.heroSub.copyWith(
                                fontSize: 7.5,
                                color: EcColors.heroMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                EcPressable(
                  onTap: () => ecSnack(
                    context,
                    'After-action review is a design placeholder. No record is opened.',
                  ),
                  child: Container(
                    height: 34,
                    decoration: BoxDecoration(
                      color: EcColors.lime,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: [
                        BoxShadow(
                          color: EcColors.lime.withValues(alpha: .18),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Open after-action review',
                          style: EcTheme.button.copyWith(
                            fontSize: 9.5,
                            color: EcColors.emerald950,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: EcColors.emerald950,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'OTHER ENTRIES',
                  style: EcTheme.heroEyebrow.copyWith(
                    fontSize: 7.5,
                    color: EcColors.heroMuted,
                  ),
                ),
                const SizedBox(height: 5),
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(height: 4),
                  _AfterActionTab(
                    action: actions[i],
                    selected: i == _selected,
                    onTap: () => setState(() => _selected = i),
                  ),
                ],
                const SizedBox(height: 11),
                const _LearningLoopSteps(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AfterActionTab extends StatelessWidget {
  const _AfterActionTab({
    required this.action,
    required this.selected,
    required this.onTap,
  });

  final AfterActionNote action;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: .09)
              : Colors.white.withValues(alpha: .035),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? EcColors.lime.withValues(alpha: .22)
                : Colors.white.withValues(alpha: .06),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: selected ? EcColors.lime : EcColors.heroMuted,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                action.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.heroSub.copyWith(
                  fontSize: 8.5,
                  color: selected ? Colors.white : EcColors.heroMuted,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              action.dateLabel.replaceAll(', 2026', ''),
              style: EcTheme.heroSub.copyWith(
                fontSize: 7,
                color: EcColors.heroMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningLoopSteps extends StatelessWidget {
  const _LearningLoopSteps();

  @override
  Widget build(BuildContext context) {
    const steps = <String>['Capture', 'Assign', 'Verify'];
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: Colors.white.withValues(alpha: .12),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: EcColors.lime.withValues(alpha: i == 0 ? .95 : .16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 8,
                  color: i == 0 ? EcColors.emerald950 : EcColors.heroMuted,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                steps[i],
                style: EcTheme.heroSub.copyWith(
                  fontSize: 7,
                  color: i == 0 ? EcColors.lime : EcColors.heroMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
