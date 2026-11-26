import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_painters.dart';

// ---------------------------------------------------------------------------
// Routing panel
// ---------------------------------------------------------------------------

class DetailRoutingPanel extends StatelessWidget {
  const DetailRoutingPanel({
    super.key,
    required this.report,
    required this.acknowledged,
    required this.escalated,
    this.onRequestBackup,
    this.onMessageOffices,
    this.onEditRule,
    this.onCallOffice,
    this.onOpenOffice,
  });

  final EcReport report;
  final bool acknowledged;
  final bool escalated;
  final VoidCallback? onRequestBackup;
  final VoidCallback? onMessageOffices;
  final VoidCallback? onEditRule;
  final ValueChanged<String>? onCallOffice;
  final ValueChanged<DetailOffice>? onOpenOffice;

  @override
  Widget build(BuildContext context) {
    final offices = DetailSample.offices(report);
    final primary = offices.firstWhere(
      (office) => office.role == DetailOfficeRole.primary,
      orElse: () => offices.first,
    );
    final support = offices
        .where((office) => office.role == DetailOfficeRole.support)
        .toList();
    final backup = offices.firstWhere(
      (office) => office.role == DetailOfficeRole.backup,
      orElse: () => offices.last,
    );
    final command = offices
        .where((office) => office.role == DetailOfficeRole.command)
        .toList();

    return DetailPanel(
      icon: Icons.alt_route_rounded,
      eyebrow: 'Routing',
      title: 'Where this case is going',
      subtitle: 'Primary ownership, supporting desks and the named backup.',
      badge: DetailChip(
        label: escalated ? 'ESCALATED' : 'DEMO ROUTE',
        color: escalated ? EcColors.red700 : EcColors.amber800,
        soft: escalated ? EcColors.redSoft : EcColors.amberSoft,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.settings_suggest_rounded,
        tooltip: 'Open routing matrix',
        onPressed: onEditRule,
      ),
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PulseStrip(
            report: report,
            acknowledged: acknowledged,
            support: support,
            escalated: escalated,
          ),
          const SizedBox(height: 13),
          _PrimaryOfficeCard(
            office: primary,
            report: report,
            acknowledged: acknowledged,
            escalated: escalated,
            onCall: onCallOffice,
            onOpen: onOpenOffice,
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const DetailMicroLabel('Supporting desks'),
              DetailCountChip(
                count: '${support.length}',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
              ),
              Text(
                'Copied, not closing',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < support.length; i++) ...[
            _SupportOfficeRow(
              office: support[i],
              index: i,
              onOpen: onOpenOffice,
            ),
            if (i != support.length - 1) const SizedBox(height: 7),
          ],
          const SizedBox(height: 12),
          _BackupOfficeCard(
            office: backup,
            report: report,
            escalated: escalated,
            onOpen: onOpenOffice,
          ),
          if (command.isNotEmpty) ...[
            const SizedBox(height: 12),
            _CommandCard(
              office: command.first,
              report: report,
              onOpen: onOpenOffice,
            ),
          ],
          const SizedBox(height: 13),
          _ChainCard(
            report: report,
            primary: primary,
            backup: backup,
            escalated: escalated,
          ),
          const SizedBox(height: 12),
          DetailBanner(
            tone: escalated ? DetailBannerTone.danger : DetailBannerTone.info,
            icon: escalated ? Icons.sync_problem_rounded : Icons.rule_rounded,
            title: escalated
                ? 'Backup route is active'
                : 'Routing rule · sample',
            message: escalated
                ? '${report.backup} has taken over. Every new action is recorded against the escalated route.'
                : DetailSample.routingRule(report),
            trailing: TextButton(
              onPressed: onEditRule,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View rule',
                style: EcTheme.tiny.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: escalated ? EcColors.red700 : EcColors.blue800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 500;
        final buttons = <Widget>[
          DetailButton(
            label: 'Message offices',
            icon: Icons.forum_rounded,
            tone: DetailButtonTone.secondary,
            size: DetailButtonSize.small,
            onPressed: onMessageOffices,
          ),
          DetailButton(
            label: escalated ? 'Backup already active' : 'Request backup',
            icon: Icons.sync_rounded,
            tone: DetailButtonTone.danger,
            size: DetailButtonSize.small,
            enabled: !escalated,
            onPressed: onRequestBackup,
          ),
        ];
        return narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const DetailMeta(
                        icon: Icons.lock_outline_rounded,
                        label: 'Office scope is logged',
                        fontSize: 9.5,
                      ),
                      const Spacer(),
                      DetailCountChip(
                        count: 'AUDIT',
                        color: EcColors.violet,
                        soft: EcColors.violetSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      for (var i = 0; i < buttons.length; i++) ...[
                        if (i > 0) const SizedBox(width: 7),
                        Expanded(child: buttons[i]),
                      ],
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  const DetailMeta(
                    icon: Icons.lock_outline_rounded,
                    label: 'Office scope is logged in the audit trail',
                    fontSize: 9.5,
                  ),
                  const Spacer(),
                  buttons[0],
                  const SizedBox(width: 7),
                  buttons[1],
                ],
              );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Pulse strip
// ---------------------------------------------------------------------------

class _PulseStrip extends StatelessWidget {
  const _PulseStrip({
    required this.report,
    required this.acknowledged,
    required this.support,
    required this.escalated,
  });

  final EcReport report;
  final bool acknowledged;
  final List<DetailOffice> support;
  final bool escalated;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 460;
          final cells = <Widget>[
            _PulseCell(
              label: 'Primary',
              value: escalated
                  ? 'Overridden'
                  : acknowledged
                  ? 'Handling'
                  : 'Waiting',
              color: escalated
                  ? EcColors.red700
                  : acknowledged
                  ? EcColors.emerald700
                  : EcColors.amber800,
              icon: escalated
                  ? Icons.error_rounded
                  : acknowledged
                  ? Icons.check_circle_rounded
                  : Icons.schedule_rounded,
              live: !acknowledged,
            ),
            _PulseCell(
              label: 'Support',
              value: support.isEmpty
                  ? 'None'
                  : '${support.where((o) => o.state != DetailOfficeState.waiting).length}/${support.length} notified',
              color: EcColors.blue800,
              icon: Icons.groups_rounded,
            ),
            _PulseCell(
              label: 'Backup',
              value: escalated ? 'Active' : 'Standby',
              color: escalated ? EcColors.red700 : EcColors.amber800,
              icon: escalated ? Icons.sync_rounded : Icons.pause_circle_rounded,
            ),
            _PulseCell(
              label: 'SLA',
              value: DetailSample.ackWindowLabel(report),
              color: acknowledged
                  ? EcColors.emerald700
                  : DetailSample.ackRemaining(report) < 0
                  ? EcColors.red700
                  : EcColors.amber800,
              icon: Icons.timer_outlined,
              live: !acknowledged,
            ),
          ];
          if (narrow) {
            return Wrap(
              runSpacing: 9,
              children: [
                for (final cell in cells)
                  SizedBox(width: constraints.maxWidth / 2 - 5, child: cell),
              ],
            );
          }
          return Row(
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    height: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: EcColors.border,
                  ),
                Expanded(child: cells[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PulseCell extends StatelessWidget {
  const _PulseCell({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.live = false,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DetailMicroLabel(label, fontSize: 9, color: EcColors.muted2),
                  if (live) ...[
                    const SizedBox(width: 4),
                    DetailLiveDot(color: color, size: 4.5),
                  ],
                ],
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.smallStrong.copyWith(fontSize: 10, color: color),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Primary office
// ---------------------------------------------------------------------------

class _PrimaryOfficeCard extends StatelessWidget {
  const _PrimaryOfficeCard({
    required this.office,
    required this.report,
    required this.acknowledged,
    required this.escalated,
    this.onCall,
    this.onOpen,
  });

  final DetailOffice office;
  final EcReport report;
  final bool acknowledged;
  final bool escalated;
  final ValueChanged<String>? onCall;
  final ValueChanged<DetailOffice>? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2FBF5), Color(0xFFE7F7EC)],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: escalated ? EcColors.redLine : EcColors.emerald100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailIconTile(
                icon: escalated
                    ? Icons.sync_problem_rounded
                    : Icons.account_balance_rounded,
                color: escalated ? EcColors.red700 : EcColors.emerald700,
                soft: Colors.white,
                size: 44,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DetailChip(
                          label: 'PRIMARY',
                          color: EcColors.emerald800,
                          soft: EcColors.mint,
                          fontSize: 9,
                          dense: true,
                        ),
                        const SizedBox(width: 5),
                        DetailChip(
                          label: office.state.label,
                          color: office.state.color,
                          soft: office.state.soft,
                          icon: office.state.icon,
                          fontSize: 9,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      office.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${office.desk} · ${office.lead}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (MediaQuery.sizeOf(context).width > 520) ...[
                const SizedBox(width: 8),
                _AckDial(report: report, acknowledged: acknowledged),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (MediaQuery.sizeOf(context).width <= 520) ...[
            _AckDial(report: report, acknowledged: acknowledged, wide: true),
            const SizedBox(height: 10),
          ],
          Container(height: 1, color: EcColors.emerald100),
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 430;
              final meta = Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  DetailMeta(
                    icon: Icons.phone_rounded,
                    label: office.phone,
                    fontSize: 10,
                    color: EcColors.inkSoft,
                  ),
                  DetailMeta(
                    icon: Icons.schedule_rounded,
                    label: office.coverage,
                    fontSize: 10,
                  ),
                  if (office.ackIn.isNotEmpty)
                    DetailMeta(
                      icon: Icons.check_rounded,
                      label: 'Ack ${office.ackIn}',
                      fontSize: 10,
                      color: EcColors.emerald700,
                    ),
                ],
              );
              final actions = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DetailButton(
                    label: 'Call desk',
                    icon: Icons.phone_in_talk_rounded,
                    tone: DetailButtonTone.secondary,
                    size: DetailButtonSize.small,
                    onPressed: onCall == null
                        ? null
                        : () => onCall!(office.name),
                  ),
                  const SizedBox(width: 6),
                  DetailButton(
                    label: 'Open',
                    icon: Icons.open_in_new_rounded,
                    tone: DetailButtonTone.soft,
                    size: DetailButtonSize.small,
                    onPressed: onOpen == null ? null : () => onOpen!(office),
                  ),
                ],
              );
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [meta, const SizedBox(height: 9), actions],
                );
              }
              return Row(
                children: [
                  Expanded(child: meta),
                  const SizedBox(width: 8),
                  actions,
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            office.note,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              height: 1.45,
              color: EcColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _AckDial extends StatelessWidget {
  const _AckDial({
    required this.report,
    required this.acknowledged,
    this.wide = false,
  });

  final EcReport report;
  final bool acknowledged;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final remaining = DetailSample.ackRemaining(report);
    final overdue = remaining < 0 && !acknowledged;
    final color = acknowledged
        ? EcColors.emerald600
        : overdue
        ? EcColors.red
        : EcColors.amber;
    final value = acknowledged ? 1.0 : DetailSample.ackProgress(report);
    final dial = SizedBox(
      width: 66,
      height: 66,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(66),
            painter: DetailRingPainter(
              value: value,
              color: color,
              track: Colors.white.withValues(alpha: .82),
              stroke: 5,
              ticks: 12,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                acknowledged
                    ? Icons.check_rounded
                    : overdue
                    ? Icons.timer_off_rounded
                    : Icons.timer_outlined,
                size: 13,
                color: color,
              ),
              const SizedBox(height: 1),
              Text(
                acknowledged
                    ? 'MET'
                    : overdue
                    ? 'LATE'
                    : detailDuration(remaining.abs()),
                style: EcTheme.number.copyWith(fontSize: 10.5, color: color),
              ),
            ],
          ),
        ],
      ),
    );
    if (!wide) return dial;
    return Row(
      children: [
        dial,
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailMicroLabel(
                'ACKNOWLEDGMENT WINDOW',
                fontSize: 9,
                color: color,
              ),
              const SizedBox(height: 3),
              Text(
                DetailSample.ackWindowLabel(report),
                style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 2),
              Text(
                'Target ${DetailSample.ackTargetLabel(report)} · set by LGU',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Support offices
// ---------------------------------------------------------------------------

class _SupportOfficeRow extends StatelessWidget {
  const _SupportOfficeRow({
    required this.office,
    required this.index,
    this.onOpen,
  });

  final DetailOffice office;
  final int index;
  final ValueChanged<DetailOffice>? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: EcColors.blueSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'S${index + 1}',
              style: EcTheme.number.copyWith(
                fontSize: 9.5,
                color: EcColors.blue800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  office.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  '${office.desk} · ${office.coverage}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          DetailChip(
            label: office.state.label,
            color: office.state.color,
            soft: office.state.soft,
            icon: office.state.icon,
            fontSize: 9,
            dense: true,
          ),
          if (MediaQuery.sizeOf(context).width > 560) ...[
            const SizedBox(width: 4),
            DetailIconButton(
              icon: Icons.chevron_right_rounded,
              size: 28,
              soft: EcColors.surface2,
              border: EcColors.hairline,
              color: EcColors.muted,
              tooltip: 'Open office',
              onPressed: onOpen == null ? null : () => onOpen!(office),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Backup + command
// ---------------------------------------------------------------------------

class _BackupOfficeCard extends StatelessWidget {
  const _BackupOfficeCard({
    required this.office,
    required this.report,
    required this.escalated,
    this.onOpen,
  });

  final DetailOffice office;
  final EcReport report;
  final bool escalated;
  final ValueChanged<DetailOffice>? onOpen;

  @override
  Widget build(BuildContext context) {
    final color = escalated ? EcColors.red700 : EcColors.amber800;
    final soft = escalated ? EcColors.redSoft : EcColors.amberSoft;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: escalated ? EcColors.redLine : EcColors.amberLine,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailIconTile(
                icon: escalated
                    ? Icons.sync_rounded
                    : Icons.pause_circle_rounded,
                color: color,
                soft: Colors.white.withValues(alpha: .7),
                size: 38,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DetailChip(
                          label: escalated ? 'TAKING OVER' : 'BACKUP',
                          color: color,
                          soft: Colors.white,
                          fontSize: 9,
                          dense: true,
                        ),
                        const SizedBox(width: 5),
                        DetailChip(
                          label: office.state.label,
                          color: office.state.color,
                          soft: Colors.white.withValues(alpha: .7),
                          fontSize: 9,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      office.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      escalated
                          ? 'Case handed over after the primary missed its window.'
                          : 'Activates if ${report.primary} misses the ${DetailSample.ackTargetLabel(report)} window.',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10,
                        height: 1.4,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Container(height: 1, color: color.withValues(alpha: .16)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DetailMeta(
                  icon: Icons.phone_rounded,
                  label: office.phone,
                  fontSize: 9.5,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              DetailButton(
                label: 'Open backup',
                icon: Icons.arrow_outward_rounded,
                tone: DetailButtonTone.secondary,
                size: DetailButtonSize.small,
                onPressed: onOpen == null ? null : () => onOpen!(office),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommandCard extends StatelessWidget {
  const _CommandCard({required this.office, required this.report, this.onOpen});

  final DetailOffice office;
  final EcReport report;
  final ValueChanged<DetailOffice>? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: EcColors.violetSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EcColors.violetLine),
      ),
      child: Row(
        children: [
          const DetailIconTile(
            icon: Icons.radar_rounded,
            color: EcColors.violet,
            soft: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  office.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 11,
                    color: EcColors.violet,
                  ),
                ),
                Text(
                  'Command visibility · ${report.id} · ${office.desk}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          DetailChip(
            label: 'WATCHING',
            color: EcColors.violet,
            soft: Colors.white.withValues(alpha: .72),
            fontSize: 9,
            dense: true,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escalation chain
// ---------------------------------------------------------------------------

class _ChainCard extends StatelessWidget {
  const _ChainCard({
    required this.report,
    required this.primary,
    required this.backup,
    required this.escalated,
  });

  final EcReport report;
  final DetailOffice primary;
  final DetailOffice backup;
  final bool escalated;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: DetailMicroLabel('Escalation chain')),
              const SizedBox(width: 5),
              DetailChip(
                label: escalated ? 'Backup active' : 'Auto after SLA',
                color: escalated ? EcColors.red700 : EcColors.amber800,
                soft: escalated ? EcColors.redSoft : EcColors.amberSoft,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 440;
              final nodes = <Widget>[
                _ChainNode(
                  title: 'Primary',
                  office: primary.name,
                  state: escalated ? 'Missed' : primary.state.label,
                  color: escalated ? EcColors.red700 : EcColors.emerald700,
                  icon: Icons.account_balance_rounded,
                ),
                _ChainNode(
                  title: 'Backup',
                  office: backup.name,
                  state: escalated ? 'Active' : 'Standby',
                  color: escalated ? EcColors.red700 : EcColors.amber800,
                  icon: Icons.sync_rounded,
                ),
                const _ChainNode(
                  title: 'Command',
                  office: 'CDRRMO · EOC',
                  state: 'Watch',
                  color: EcColors.violet,
                  icon: Icons.radar_rounded,
                ),
              ];
              if (compact) {
                return Column(
                  children: [
                    for (var i = 0; i < nodes.length; i++) ...[
                      nodes[i],
                      if (i != nodes.length - 1)
                        Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: SizedBox(
                            height: 12,
                            child: CustomPaint(
                              painter: const DetailDottedRailPainter(
                                color: EcColors.borderStrong,
                                spacing: 5,
                                radius: 1.3,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < nodes.length; i++) ...[
                    Expanded(child: nodes[i]),
                    if (i != nodes.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(top: 15),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: EcColors.mutedSoft,
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChainNode extends StatelessWidget {
  const _ChainNode({
    required this.title,
    required this.office,
    required this.state,
    required this.color,
    required this.icon,
  });

  final String title;
  final String office;
  final String state;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 29,
          height: 29,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: color.withValues(alpha: .14)),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailMicroLabel(title, fontSize: 9, color: color),
              const SizedBox(height: 1),
              Text(
                office,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(
                  fontSize: 9.5,
                  height: 1.3,
                  color: EcColors.inkSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                state,
                style: EcTheme.tiny.copyWith(
                  fontSize: 9,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
