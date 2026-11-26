import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show EcSeverityBadge;
import '../lgu_web_kit.dart';
import 'command_models.dart';

class CmdPriorityQueue extends StatelessWidget {
  const CmdPriorityQueue({super.key, required this.onFocus});

  final ValueChanged<CmdIncident> onFocus;

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Priority queue',
      subtitle: 'Oldest unacknowledged cases first',
      trailing: const LguWebChip(
        label: '8 WAITING',
        color: EcColors.sos,
        soft: EcColors.sosSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.incidents.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.incidents.length - 1 ? 0 : 8,
              ),
              child: CmdIncidentRow(
                incident: CmdSample.incidents[i],
                index: i,
                onTap: () => onFocus(CmdSample.incidents[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class CmdIncidentRow extends StatelessWidget {
  const CmdIncidentRow({
    super.key,
    required this.incident,
    required this.index,
    required this.onTap,
  });

  final CmdIncident incident;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final critical = incident.severity == EcSeverity.critical;
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        decoration: BoxDecoration(
          color: critical
              ? EcColors.redSoft.withValues(alpha: .38)
              : EcColors.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: critical ? EcColors.sosLine : EcColors.hairline,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: incident.cluster.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                incident.cluster.icon,
                size: 16,
                color: incident.cluster.color,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: critical ? EcColors.sos : EcColors.surface2,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '#${incident.priority}',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 7,
                            fontWeight: FontWeight.w800,
                            color: critical ? Colors.white : EcColors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          incident.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                        ),
                      ),
                      Text(
                        incident.time,
                        style: EcTheme.number.copyWith(
                          fontSize: 11,
                          color: critical ? EcColors.sos : EcColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    incident.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      EcSeverityBadge(incident.severity, fontSize: 7.5),
                      const SizedBox(width: 4),
                      _StatusPill(status: incident.status),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${incident.primary} · backup ${incident.backup}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 7.5),
                        ),
                      ),
                      if (incident.reports > 1) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.blueSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${incident.reports} reports',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 6.5,
                              color: EcColors.blue800,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Sent' => EcColors.amber800,
      'Acknowledged' => EcColors.blue800,
      'In progress' => EcColors.blue800,
      'Resolved' => EcColors.emerald700,
      _ => EcColors.muted,
    };
    final soft = switch (status) {
      'Sent' => EcColors.amberSoft,
      'Acknowledged' => EcColors.blueSoft,
      'In progress' => EcColors.blueSoft,
      'Resolved' => EcColors.mint,
      _ => EcColors.surface2,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: EcTheme.tiny.copyWith(
          fontSize: 6.5,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class CmdClusterPanel extends StatelessWidget {
  const CmdClusterPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Active by cluster',
      subtitle: '46 sample reports · 6 clusters',
      trailing: const Icon(
        Icons.grid_view_rounded,
        size: 16,
        color: EcColors.emerald700,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.clusters.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.clusters.length - 1 ? 0 : 7,
              ),
              child: CmdClusterRow(load: CmdSample.clusters[i]),
            ),
        ],
      ),
    );
  }
}

class CmdClusterRow extends StatelessWidget {
  const CmdClusterRow({super.key, required this.load});

  final CmdClusterLoad load;

  @override
  Widget build(BuildContext context) {
    final color = load.load > .55
        ? EcColors.amber800
        : load.load > .4
        ? EcColors.blue800
        : EcColors.emerald700;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: load.cluster.soft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(load.cluster.icon, size: 13, color: load.cluster.color),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      load.cluster.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                    ),
                  ),
                  Text(
                    '${load.total}',
                    style: EcTheme.number.copyWith(
                      fontSize: 12,
                      color: EcColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: load.load,
                  minHeight: 5,
                  backgroundColor: EcColors.mint,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    load.unack == 0
                        ? 'All acknowledged'
                        : '${load.unack} unacked',
                    style: EcTheme.tiny.copyWith(fontSize: 7.5),
                  ),
                  const Spacer(),
                  Text(
                    load.median,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 7.5,
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CmdEscalationPanel extends StatelessWidget {
  const CmdEscalationPanel({super.key, required this.onAction});

  final ValueChanged<CmdEscalation> onAction;

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Escalation desk',
      subtitle: 'Backup desk is already named',
      trailing: const LguWebChip(
        label: '2 ACTIVE',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 8,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.escalationQueue.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.escalationQueue.length - 1 ? 0 : 8,
              ),
              child: _EscalationRow(
                escalation: CmdSample.escalationQueue[i],
                onTap: () => onAction(CmdSample.escalationQueue[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _EscalationRow extends StatelessWidget {
  const _EscalationRow({required this.escalation, required this.onTap});

  final CmdEscalation escalation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = escalation.critical ? EcColors.sos : EcColors.amber800;
    final soft = escalation.critical ? EcColors.sosSoft : EcColors.amberSoft;
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: soft.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: .14)),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                escalation.cluster.icon,
                size: 14,
                color: escalation.cluster.color,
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
                          '${escalation.title} · ${escalation.place}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          escalation.timer,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 7,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    escalation.missed,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 8),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.alt_route_rounded,
                        size: 10,
                        color: EcColors.muted,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          'Next: ${escalation.nextDesk}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 8,
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Open',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 7.5,
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 12, color: color),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CmdMergePanel extends StatelessWidget {
  const CmdMergePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Duplicate merge suggestions',
      subtitle: 'Same cluster or landmark',
      trailing: const Icon(
        Icons.copy_all_rounded,
        size: 16,
        color: EcColors.blue800,
      ),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.merges.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == CmdSample.merges.length - 1 ? 0 : 8,
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: EcColors.blueSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 13,
                      color: EcColors.blue800,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${CmdSample.merges[i].title} · ${CmdSample.merges[i].place}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                        ),
                        Text(
                          '${CmdSample.merges[i].reports} reports · ${CmdSample.merges[i].window} · ${CmdSample.merges[i].confidence}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 8),
                        ),
                      ],
                    ),
                  ),
                  LguWebAction(label: 'Merge'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CmdMultiOfficeCard extends StatelessWidget {
  const CmdMultiOfficeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF052E1C), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, size: 15, color: EcColors.lime),
              const SizedBox(width: 5),
              Text(
                'MULTI-OFFICE INCIDENT',
                style: EcTheme.eyebrow.copyWith(
                  fontSize: 8,
                  color: EcColors.lime,
                ),
              ),
              const Spacer(),
              const LguWebChip(
                label: '4 OFFICES',
                color: EcColors.emerald900,
                soft: EcColors.lime,
                fontSize: 7,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Building fire · Poblacion 2',
            style: EcTheme.h3.copyWith(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 2),
          Text(
            'BFP + PNP + City Health + CDRRMO · sample coordination',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              color: EcColors.heroMuted,
              fontSize: 8.5,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Incident commander',
                      style: EcTheme.tiny.copyWith(
                        color: EcColors.heroMuted,
                        fontSize: 8,
                      ),
                    ),
                    Text(
                      'Unassigned',
                      style: EcTheme.smallStrong.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              LguWebAction(label: 'Assign', primary: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: EcTheme.tiny.copyWith(fontSize: 8.5),
                      ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
          const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: const EdgeInsets.all(12), child: child),
        ],
      ),
    );
  }
}
