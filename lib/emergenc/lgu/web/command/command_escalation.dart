import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart' show EcSosPulse;
import '../lgu_web_kit.dart';
import 'command_painters.dart';
import 'command_queue.dart';

class CmdEscalationView extends StatelessWidget {
  const CmdEscalationView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 1040;
        final left = Column(
          children: [
            CmdEscalationPanel(onAction: (_) {}),
            const SizedBox(height: 10),
            CmdMergePanel(),
          ],
        );
        final right = Column(
          children: [
            CmdMultiOfficeCard(),
            const SizedBox(height: 10),
            const _BackupDeskCard(),
            const SizedBox(height: 10),
            const _RouteCard(),
          ],
        );
        if (narrow) {
          return Column(children: [left, const SizedBox(height: 10), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: left),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: right),
          ],
        );
      },
    );
  }
}

class _BackupDeskCard extends StatelessWidget {
  const _BackupDeskCard();

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Backup desks',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            'Ready to receive a missed case',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const LguWebChip(
        label: 'ALL NAMED',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        fontSize: 8,
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: const [
          _BackupRow(
            cluster: EcCluster.fire,
            primary: 'BFP Cabadbaran',
            backup: 'CDRRMO Cabadbaran',
            state: 'Ready',
          ),
          SizedBox(height: 8),
          _BackupRow(
            cluster: EcCluster.disaster,
            primary: 'CDRRMO Cabadbaran',
            backup: 'Barangay DRRM',
            state: 'Ready',
          ),
          SizedBox(height: 8),
          _BackupRow(
            cluster: EcCluster.medical,
            primary: 'City Health Office',
            backup: 'RHU Cabadbaran',
            state: 'On call',
          ),
          SizedBox(height: 8),
          _BackupRow(
            cluster: EcCluster.road,
            primary: 'City Engineering',
            backup: 'Traffic Management',
            state: 'Ready',
          ),
        ],
      ),
    );
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow({
    required this.cluster,
    required this.primary,
    required this.backup,
    required this.state,
  });

  final EcCluster cluster;
  final String primary;
  final String backup;
  final String state;

  @override
  Widget build(BuildContext context) {
    final ready = state == 'Ready';
    final color = ready ? EcColors.emerald700 : EcColors.amber800;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: cluster.soft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(cluster.icon, size: 14, color: cluster.color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                backup,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
              ),
              Text(
                'Backup for $primary',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(fontSize: 7.5),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: ready ? EcColors.mint : EcColors.amberSoft,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            state,
            style: EcTheme.tiny.copyWith(
              fontSize: 7,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard();

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Case route', style: EcTheme.smallStrong.copyWith(fontSize: 12)),
          Text(
            'Citizen → intake → primary → backup',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const LguWebChip(
        label: 'SAMPLE',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 8,
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        children: [
          SizedBox(
            height: 22,
            child: CustomPaint(
              painter: CmdRoutePainter(
                progress: .58,
                color: EcColors.emerald600,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final item in const [
                ('Citizen', 'Report'),
                ('Intake', 'Triage'),
                ('Primary', 'BFP'),
                ('Backup', 'CDRRMO'),
              ])
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 7.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'The selected route is sample data. The LGU sets the real acknowledgment windows and backup order.',
            style: EcTheme.tiny.copyWith(fontSize: 8, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class CmdEscalationHero extends StatelessWidget {
  const CmdEscalationHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3D1B05), Color(0xFF7A3A0A), Color(0xFFB45309)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: [
          BoxShadow(
            color: EcColors.amber.withValues(alpha: .22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          const EcSosPulse(size: 40),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Two cases are ready for the backup desk',
                  style: TextStyle(
                    fontFamily: EcTheme.headingFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'No case is unassigned. The next desk and timer are already named in this sample.',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 9,
                    height: 1.4,
                    color: Color(0xFFFDE8C8),
                  ),
                ),
              ],
            ),
          ),
          LguWebAction(label: 'Open queue', primary: true),
        ],
      ),
    );
  }
}
