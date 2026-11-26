import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../utils/ec_formatters.dart';
import '../widgets/ec_widgets.dart';
import 'lgu_common.dart';

class LguReportDetailScreen extends StatelessWidget {
  const LguReportDetailScreen({super.key, required this.report});
  final EcReport report;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final restricted = report.cluster == EcCluster.welfare;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${report.type} · ${report.barangay}',
                        style: EcTheme.h1.copyWith(fontSize: 21),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${report.id} · received ${ecClock(report.sentAt)} · via ${report.channel.label} · ${report.anonymous ? 'anonymous reporter' : 'contact added'} · sample data',
                        style: EcTheme.small.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    LguSmallButton(
                      label: 'Inbox',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => state.setLguSection(EcLguSection.inbox),
                    ),
                    LguSmallButton(
                      label: 'Escalation',
                      icon: Icons.sync_rounded,
                      onPressed: () => _showEscalation(context, state),
                    ),
                    LguSmallButton(
                      label: 'Acknowledge',
                      icon: Icons.check_rounded,
                      primary: true,
                      onPressed: () {
                        state.acknowledge(report);
                        ecSnack(context, 'Report acknowledged (Demo).');
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (restricted) ...[
              EcBanner(
                kind: EcBannerKind.violet,
                icon: Icons.lock_outline_rounded,
                child: const Text(
                  'Restricted access · Welfare & Protection. Only authorized CSWDO and PNP Women & Children Desk users can view this report. Access is logged.',
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (narrow)
              Column(
                children: [
                  _mainColumn(context, state, restricted),
                  const SizedBox(height: 10),
                  _sideColumn(context, state),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _mainColumn(context, state, restricted)),
                  const SizedBox(width: 12),
                  SizedBox(width: 330, child: _sideColumn(context, state)),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _mainColumn(BuildContext context, EcAppState state, bool restricted) {
    return Column(
      children: [
        EcCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EcStatusChip(report.status),
                  const SizedBox(width: 5),
                  EcSeverityBadge(report.severity),
                  const SizedBox(width: 5),
                  _roleTag(state.role, report.cluster),
                  const Spacer(),
                  const EcDemoChip(),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EcClusterIcon(report.cluster, size: 38),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.type,
                          style: EcTheme.h2.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${report.cluster.label} · ${report.barangay} · ${report.landmark}',
                          style: EcTheme.tiny,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  _kv('Barangay', report.barangay, 'near ${report.landmark}'),
                  _kv('People affected', '2–5 people', 'Danger: not sure'),
                  _kv(
                    'Help needed',
                    report.helperNeeded.isEmpty
                        ? 'Not specified'
                        : report.helperNeeded.join(' · '),
                    'Reporter note attached',
                  ),
                  _kv(
                    'Auto severity',
                    report.severity.label,
                    'Manual override: no',
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: EcColors.canvasAlt,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: EcColors.line2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restricted ? 'RESTRICTED NOTE' : 'REPORTER NOTE',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      restricted
                          ? 'Details redacted in the general view. Authorized users can open the case with a logged reason.'
                          : '“${report.note}”',
                      style: EcTheme.small.copyWith(fontSize: 9.5, height: 1.5),
                    ),
                  ],
                ),
              ),
              if (report.mediaCount > 0) ...[
                const SizedBox(height: 9),
                Row(
                  children: [
                    for (var i = 0; i < report.mediaCount; i++) ...[
                      Container(
                        width: 64,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: i == 0
                                ? const [Color(0xFF7A4E3B), Color(0xFF3E2720)]
                                : const [Color(0xFF6B5A50), Color(0xFF342B26)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.photo_camera_rounded,
                          size: 17,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      'Media is sample only.\nNo real resident photos.',
                      style: EcTheme.tiny.copyWith(fontSize: 7.5, height: 1.35),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        EcCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      size: 14,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Location & nearby boundary',
                      style: EcTheme.h3.copyWith(fontSize: 11.5),
                    ),
                    const Spacer(),
                    const EcTag(
                      label: 'Approximate pin · sample',
                      color: EcColors.muted,
                      soft: EcColors.canvasAlt,
                      fontSize: 7,
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    ),
                  ],
                ),
              ),
              EcMap(
                height: 208,
                radius: 0,
                pinColor: report.cluster.color,
                pinIcon: report.cluster.icon,
                topLeft: EcMapPill(
                  label: '${report.barangay} · Cabadbaran City',
                  icon: Icons.pin_drop_rounded,
                  color: EcColors.emerald700,
                ),
                topRight: const EcMapPill(label: 'GPS accuracy: good'),
                bottomLeft: const EcMapPill(
                  label: 'Reported for 2–5 people',
                  icon: Icons.people_alt_rounded,
                ),
                bottomRight: const EcMapPill(label: 'Barangay boundary shown'),
              ),
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Pins are approximate in this preview. Exact locations are visible only inside a report.',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 7.5,
                    color: EcColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LguPanel(
          title: 'Timeline',
          icon: Icons.schedule_rounded,
          meta: const Text(
            'Times are sample · acknowledgments Demo',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7.5,
              color: EcColors.muted,
            ),
          ),
          child: EcTimeline(
            steps: [
              EcTimelineStep(
                title: 'Report sent',
                subtitle:
                    '${report.channel.label} channel · ${report.anonymous ? 'anonymous' : 'contact added'}',
                time: ecClock(report.sentAt),
                state: EcStepState.done,
              ),
              EcTimelineStep(
                title: 'Routed to ${report.primary}',
                subtitle: 'Primary office · supporting offices copied',
                time: ecClock(report.sentAt),
                state: EcStepState.done,
                demo: true,
              ),
              EcTimelineStep(
                title: 'Acknowledged by ${report.primary}',
                subtitle: report.acknowledged
                    ? 'Duty officer · acknowledgment in 00:42 (sample)'
                    : 'Waiting for acknowledgment',
                time: report.acknowledged
                    ? ecClock(report.sentAt.add(const Duration(minutes: 1)))
                    : '—',
                state: report.acknowledged ? EcStepState.done : EcStepState.now,
                demo: report.acknowledged,
              ),
              EcTimelineStep(
                title: 'Responding · En route',
                subtitle: report.status == EcReportStatus.inProgress
                    ? 'Unit assignment is sample data'
                    : 'Waiting for an office update',
                state: report.status == EcReportStatus.inProgress
                    ? EcStepState.now
                    : EcStepState.pending,
                time: report.status == EcReportStatus.inProgress
                    ? ecClock(report.sentAt.add(const Duration(minutes: 4)))
                    : '—',
              ),
              EcTimelineStep(
                title: 'On scene',
                subtitle: 'Office confirms arrival',
                state: report.status == EcReportStatus.resolved
                    ? EcStepState.done
                    : EcStepState.pending,
              ),
              EcTimelineStep(
                title: 'Resolved',
                subtitle: 'Office closes the report with a summary',
                state: report.status == EcReportStatus.resolved
                    ? EcStepState.done
                    : EcStepState.pending,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LguPanel(
          title: 'Coordinator notes',
          icon: Icons.edit_note_rounded,
          meta: const Text(
            'Visible to handling offices',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7.5,
              color: EcColors.muted,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                maxLines: 2,
                style: EcTheme.small.copyWith(fontSize: 9.5),
                decoration: const InputDecoration(
                  hintText: 'Add an internal note for the responding offices… (not visible to the public alerts map)',
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  LguSmallButton(
                    label: 'Attach',
                    icon: Icons.attach_file_rounded,
                    onPressed: () => ecSnack(
                      context,
                      'Attachment picker is a design placeholder.',
                    ),
                  ),
                  const SizedBox(width: 5),
                  LguSmallButton(
                    label: 'Add note',
                    icon: Icons.add_rounded,
                    primary: true,
                    onPressed: () => ecSnack(
                      context,
                      'Internal note added (demo). Visible to handling offices only.',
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

  Widget _sideColumn(BuildContext context, EcAppState state) {
    return Column(
      children: [
        LguPanel(
          title: 'Routed to',
          icon: Icons.alt_route_rounded,
          meta: const EcDemoChip(label: 'Demo ack'),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              _officeRoute(
                name: report.primary,
                subtitle: report.acknowledged
                    ? 'Acknowledged · Demo'
                    : 'Waiting for acknowledgment',
                role: 'Primary',
                ok: report.acknowledged,
              ),
              for (final office in report.cluster.supportOffices.take(2))
                _officeRoute(
                  name: office,
                  subtitle: office == report.cluster.supportOffices.first
                      ? 'Acknowledged · Demo'
                      : 'Waiting for acknowledgment',
                  role: 'Support',
                  ok: office == report.cluster.supportOffices.first,
                ),
              _officeRoute(
                name: report.backup,
                subtitle: 'Backup · timer [set by LGU]',
                role: 'Backup',
                ok: false,
                backup: true,
              ),
              const SizedBox(height: 3),
              EcBanner(
                kind: EcBannerKind.warn,
                icon: Icons.sync_rounded,
                child: Text(
                  'If ${report.cluster.shortLabel} does not acknowledge in [set by LGU], this report escalates to ${report.backup}.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LguPanel(
          title: 'Update status',
          icon: Icons.track_changes_rounded,
          meta: const Text(
            'Office actions',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 7.5,
              color: EcColors.muted,
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Acknowledge',
                      icon: Icons.check_rounded,
                      color: EcColors.emerald600,
                      bg: EcColors.emerald600,
                      fg: Colors.white,
                      onTap: () {
                        state.acknowledge(report);
                        ecSnack(context, 'Report acknowledged (Demo).');
                      },
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _ActionButton(
                      label: 'En route',
                      icon: Icons.local_shipping_rounded,
                      color: EcColors.blue,
                      bg: EcColors.blueSoft,
                      fg: EcColors.blue800,
                      onTap: () {
                        state.markEnRoute(report);
                        ecSnack(context, 'Status set to En route (Demo).');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'On scene',
                      icon: Icons.pin_drop_rounded,
                      color: EcColors.ink2,
                      bg: Colors.white,
                      fg: EcColors.ink2,
                      onTap: () =>
                          ecSnack(context, 'Status set to On scene (Demo).'),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _ActionButton(
                      label: 'Resolved',
                      icon: Icons.check_circle_rounded,
                      color: EcColors.emerald700,
                      bg: Colors.white,
                      fg: EcColors.emerald800,
                      onTap: () {
                        state.resolve(report);
                        ecSnack(context, 'Report marked resolved (Demo).');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: LguSmallButton(
                      label: 'Request backup',
                      icon: Icons.sync_rounded,
                      onPressed: () => _showEscalation(context, state),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: LguSmallButton(
                      label: 'Forward',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => ecSnack(
                        context,
                        'Forward-to-office flow is a design placeholder.',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: LguSmallButton(
                      label: 'Mark duplicate',
                      icon: Icons.copy_rounded,
                      onPressed: () => ecSnack(
                        context,
                        'Duplicate marking is a design placeholder.',
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: LguSmallButton(
                      label: 'False report',
                      icon: Icons.flag_rounded,
                      danger: true,
                      onPressed: () => ecSnack(
                        context,
                        'False-report flow opens a reason and abuse check in production.',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: LguSmallButton(
                  label: 'Request provincial / national assistance',
                  icon: Icons.campaign_rounded,
                  danger: true,
                  onPressed: () => ecSnack(
                    context,
                    'Provincial assistance request is a design placeholder.',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Status updates are labeled Demo in this prototype. No dispatch occurs.',
                style: EcTheme.tiny.copyWith(fontSize: 7.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LguPanel(
          title: 'Incident command',
          icon: Icons.groups_rounded,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: EcColors.emerald50,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: EcColors.emerald100),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 27,
                      height: 27,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: EcColors.emerald200),
                      ),
                      child: const Text(
                        'IC',
                        style: TextStyle(
                          fontFamily: EcTheme.buttonFamily,
                          fontSize: 7.5,
                          fontWeight: FontWeight.w600,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Incident Commander',
                            style: TextStyle(
                              fontFamily: EcTheme.bodyFamily,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Unassigned · multi-office incident',
                            style: TextStyle(
                              fontFamily: EcTheme.bodyFamily,
                              fontSize: 7,
                              color: EcColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    LguSmallButton(
                      label: 'Assign',
                      onPressed: () => ecSnack(
                        context,
                        'Incident Commander assignment is a design placeholder.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final office in report.cluster.supportOffices.take(3))
                    EcTag(
                      label: office,
                      color: EcColors.muted,
                      soft: EcColors.canvasAlt,
                      fontSize: 6.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        EcBanner(
          kind: EcBannerKind.offline,
          icon: Icons.lock_outline_rounded,
          child: Text(
            report.cluster == EcCluster.welfare
                ? 'Restricted access. Only CSWDO and PNP WCPD can view the full case. Every opening is logged.'
                : 'Access: standard report. Welfare & Protection reports show a restricted-access label and audit trail.',
          ),
        ),
      ],
    );
  }

  Widget _kv(String label, String value, String sub) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 6.5,
                fontWeight: FontWeight.w600,
                letterSpacing: .5,
                color: EcColors.muted2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.smallStrong.copyWith(fontSize: 9),
            ),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 7.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleTag(EcRole role, EcCluster cluster) {
    final primary = switch (role) {
      EcRole.bfp => cluster == EcCluster.fire,
      EcRole.cswdo => cluster == EcCluster.welfare,
      EcRole.barangay => cluster == EcCluster.peace,
      _ => true,
    };
    return EcTag(
      label: primary ? 'PRIMARY OFFICE' : 'SUPPORTING',
      color: primary ? EcColors.emerald700 : EcColors.blue800,
      soft: primary ? EcColors.emerald50 : EcColors.blueSoft,
      fontSize: 6.5,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }

  Widget _officeRoute({
    required String name,
    required String subtitle,
    required String role,
    required bool ok,
    bool backup = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: backup ? EcColors.amberSoft : EcColors.emerald50,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: backup ? EcColors.amberLine : EcColors.emerald100,
              ),
            ),
            child: Icon(
              backup ? Icons.sync_rounded : Icons.account_balance_rounded,
              size: 12,
              color: backup ? EcColors.amber800 : EcColors.emerald700,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Icon(
                      ok ? Icons.check_circle_rounded : Icons.schedule_rounded,
                      size: 9,
                      color: ok ? EcColors.emerald700 : EcColors.amber800,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        subtitle,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 7,
                          color: ok ? EcColors.emerald700 : EcColors.amber800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
            decoration: BoxDecoration(
              color: backup
                  ? EcColors.amberSoft
                  : role == 'Primary'
                  ? EcColors.emerald50
                  : const Color(0xFFF5F8F6),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: backup
                    ? EcColors.amberLine
                    : role == 'Primary'
                    ? EcColors.emerald200
                    : EcColors.line,
              ),
            ),
            child: Text(
              role.toUpperCase(),
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 5.8,
                fontWeight: FontWeight.w600,
                color: backup
                    ? EcColors.amber800
                    : role == 'Primary'
                    ? EcColors.emerald700
                    : EcColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEscalation(BuildContext context, EcAppState state) async {
    final pageContext = context;
    await showDialog<void>(
      context: pageContext,
      builder: (context) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.amberSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.sync_rounded, color: EcColors.amber800),
        ),
        title: const Text('Acknowledgment window missed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${report.primary} did not acknowledge within [set by LGU]. The next backup is ${report.backup}.',
              style: EcTheme.small,
            ),
            const SizedBox(height: 10),
            const EcBanner(
              kind: EcBannerKind.warn,
              icon: Icons.info_outline_rounded,
              child: Text(
                'Demo thread. No real alert or call is sent from this preview.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              ecSnack(
                pageContext,
                'Demo only — the office number is [set by LGU].',
              );
            },
            child: const Text('Call office'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EcColors.red,
              minimumSize: const Size(130, 42),
            ),
            onPressed: () {
              state.escalate(report);
              Navigator.pop(context);
              ecSnack(
                pageContext,
                'Escalated to backup ${report.backup} (Demo).',
              );
            },
            child: const Text('Escalate now'),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 35,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: .4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 11, color: fg),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
