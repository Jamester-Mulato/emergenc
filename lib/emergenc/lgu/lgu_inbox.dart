import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../utils/ec_formatters.dart';
import '../widgets/ec_widgets.dart';
import 'lgu_common.dart';

class LguInboxScreen extends StatefulWidget {
  const LguInboxScreen({super.key});

  @override
  State<LguInboxScreen> createState() => _LguInboxScreenState();
}

class _LguInboxScreenState extends State<LguInboxScreen> {
  String _tab = 'All';
  String _cluster = 'All clusters';
  String _severity = 'All severity';
  String _channel = 'All channels';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final reports = state.inboxReports
        .where(_roleVisible)
        .where(_filtered)
        .toList();
    final newCount = reports
        .where((r) => r.status == EcReportStatus.sent)
        .length;
    final ackCount = reports
        .where((r) => r.status == EcReportStatus.acknowledged)
        .length;
    final progressCount = reports
        .where((r) => r.status == EcReportStatus.inProgress)
        .length;
    final resolvedCount = reports
        .where((r) => r.status == EcReportStatus.resolved)
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 880;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          children: [
            LguWebHero(
              eyebrow: 'Operations · ${_officeName(state.role)}',
              title: 'Office inbox',
              description:
                  '${reports.length} reports in this view · sample data · timers set by the LGU',
              metrics: [
                LguHeroMetric(value: '$newCount', label: 'New'),
                LguHeroMetric(value: '$ackCount', label: 'Ack.'),
                LguHeroMetric(value: '$progressCount', label: 'In progress'),
                LguHeroMetric(value: '$resolvedCount', label: 'Resolved'),
              ],
              actions: [
                LguSmallButton(
                  label: 'Log caller report',
                  icon: Icons.phone_in_talk_rounded,
                  onPressed: () => state.setLguSection(EcLguSection.intake),
                ),
                LguSmallButton(
                  label: 'Acknowledge next',
                  icon: Icons.check_rounded,
                  primary: true,
                  onPressed: () {
                    EcReport? next;
                    for (final report in reports) {
                      if (report.status == EcReportStatus.sent) {
                        next = report;
                        break;
                      }
                    }
                    if (next == null) {
                      ecSnack(
                        context,
                        'No unacknowledged reports in this view.',
                      );
                    } else {
                      state.acknowledge(next);
                      ecSnack(context, '${next.id} acknowledged (Demo).');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            LguTabBar(
              tabs: {
                'All': '${reports.length}',
                'New': '$newCount',
                'Acknowledged': '$ackCount',
                'In Progress': '$progressCount',
                'Resolved': '$resolvedCount',
              },
              selected: _tab,
              onSelected: (value) => setState(() => _tab = value),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 6,
              children: [
                LguFilterDropdown(
                  value: _cluster,
                  items: const [
                    'All clusters',
                    'Fire & Rescue',
                    'Medical',
                    'Peace & Order',
                    'Disaster & Weather',
                    'Road & Hazards',
                    'Welfare & Protection',
                  ],
                  onChanged: (value) => setState(() => _cluster = value!),
                ),
                LguFilterDropdown(
                  value: _severity,
                  items: const ['All severity', 'Critical', 'Major', 'Minor'],
                  onChanged: (value) => setState(() => _severity = value!),
                ),
                LguFilterDropdown(
                  value: _channel,
                  items: const [
                    'All channels',
                    'App',
                    'Web',
                    'SMS',
                    'Messenger',
                    'Phone',
                    'Barangay',
                  ],
                  onChanged: (value) => setState(() => _channel = value!),
                ),
                LguSearchField(
                  hint: 'Search this inbox…',
                  width: narrow ? 180 : 220,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ],
            ),
            const SizedBox(height: 9),
            if (newCount > 0)
              Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: EcColors.amberLine),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE9BF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        size: 12,
                        color: EcColors.amber800,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text:
                              '$newCount reports are awaiting acknowledgment. ',
                          style: TextStyle(
                            fontFamily: EcTheme.bodyFamily,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: EcColors.amber800,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  'Oldest unacknowledged report is now ${ecTimer(reports.where((r) => r.status == EcReportStatus.sent).first.sentAt)} old.',
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ecSnack(
                        context,
                        'Timers are configured in the Routing Matrix · [set by LGU].',
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: EcColors.amber800,
                        textStyle: const TextStyle(fontSize: 10),
                      ),
                      child: const Text('Timer settings'),
                    ),
                  ],
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EcColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (!narrow) _tableHeader(),
                  if (reports.isEmpty)
                    const EcEmptyState(
                      icon: Icons.description_outlined,
                      title: 'No reports in this view',
                      message: 'Try another tab, clear the filters, or switch roles to see another office queue.',
                    )
                  else
                    for (var i = 0; i < reports.length; i++) ...[
                      _reportRow(context, state, reports[i], narrow: narrow),
                      if (i != reports.length - 1)
                        const Divider(height: 1, color: EcColors.line2),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  'Showing ${reports.length} of ${state.inboxReports.length} sample reports · timers configured by the LGU',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () =>
                      ecSnack(context, 'Export is a design placeholder.'),
                  icon: const Icon(Icons.download_rounded, size: 12),
                  label: const Text(
                    'Export list',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            EcBanner(
              kind: EcBannerKind.info,
              icon: Icons.info_outline_rounded,
              child: const Text(
                'Demo: acknowledgments, timers, and office routing are sample data. Countdown values are illustrative and would be set by the LGU.',
              ),
            ),
          ],
        );
      },
    );
  }

  String _officeName(EcRole role) => switch (role) {
    EcRole.bfp => 'BFP Cabadbaran Fire Station',
    EcRole.cswdo => 'CSWDO Cabadbaran · restricted desk',
    EcRole.eoc => 'Command Center · all clusters',
    EcRole.admin => 'LGU Admin · all offices',
    EcRole.barangay => 'Barangay Sanghan · Lite inbox',
  };

  bool _roleVisible(EcReport report) {
    final state = EcScope.of(context);
    return switch (state.role) {
      EcRole.bfp => report.cluster != EcCluster.welfare,
      EcRole.cswdo => report.cluster == EcCluster.welfare,
      EcRole.barangay =>
        report.barangay == 'Sanghan' || report.cluster == EcCluster.peace,
      _ => true,
    };
  }

  bool _filtered(EcReport report) {
    if (_tab != 'All') {
      final matches = switch (_tab) {
        'New' => report.status == EcReportStatus.sent,
        'Acknowledged' => report.status == EcReportStatus.acknowledged,
        'In Progress' => report.status == EcReportStatus.inProgress,
        'Resolved' => report.status == EcReportStatus.resolved,
        _ => true,
      };
      if (!matches) return false;
    }
    if (_cluster != 'All clusters' && report.cluster.label != _cluster) {
      return false;
    }
    if (_severity != 'All severity' && report.severity.label != _severity) {
      return false;
    }
    if (_channel != 'All channels' && report.channel.label != _channel) {
      return false;
    }
    if (_query.isNotEmpty) {
      final haystack =
          '${report.id} ${report.type} ${report.barangay} ${report.primary}'
              .toLowerCase();
      if (!haystack.contains(_query.toLowerCase())) return false;
    }
    return true;
  }

  Widget _tableHeader() {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      color: const Color(0xFFF8FBF9),
      child: Row(
        children: [
          const Expanded(
            flex: 24,
            child: _HeaderLabel('Incident / office role'),
          ),
          const Expanded(flex: 11, child: _HeaderLabel('Barangay')),
          const SizedBox(width: 70, child: _HeaderLabel('Channel')),
          const SizedBox(width: 74, child: _HeaderLabel('Received')),
          const SizedBox(width: 58, child: _HeaderLabel('Severity')),
          const SizedBox(width: 92, child: _HeaderLabel('Status')),
          const SizedBox(width: 76, child: _HeaderLabel('Ack timer')),
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _reportRow(
    BuildContext context,
    EcAppState state,
    EcReport report, {
    required bool narrow,
  }) {
    final role = _reportRole(state.role, report.cluster);
    final isNew = report.status == EcReportStatus.sent;
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => state.setSelectedInbox(report),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isNew ? EcColors.red : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: narrow
              ? _narrowRow(report, role, isNew)
              : Row(
                  children: [
                    Expanded(
                      flex: 24,
                      child: Row(
                        children: [
                          EcClusterIcon(report.cluster, size: 31),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        report.type,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: EcTheme.title.copyWith(
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    _roleTag(role),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '${report.cluster.label} · ${report.id}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.tiny.copyWith(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.barangay,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.smallStrong.copyWith(fontSize: 9),
                          ),
                          Text(
                            report.landmark,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.tiny.copyWith(fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: EcChannelTag(report.channel, fontSize: 8.5),
                      ),
                    ),
                    SizedBox(
                      width: 74,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ecRelative(report.sentAt),
                            style: EcTheme.smallStrong.copyWith(fontSize: 8.8),
                          ),
                          Text(
                            ecClock(report.sentAt),
                            style: EcTheme.tiny.copyWith(fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 58,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: EcSeverityBadge(report.severity, fontSize: 9),
                      ),
                    ),
                    SizedBox(
                      width: 92,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: EcStatusChip(
                          report.status,
                          fontSize: report.status == EcReportStatus.inProgress
                              ? 7.5
                              : 8,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 76,
                      child: isNew
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                EcTimerChip(label: ecTimer(report.sentAt)),
                                Text(
                                  'UNACK',
                                  style: EcTheme.tiny.copyWith(fontSize: 8),
                                ),
                              ],
                            )
                          : report.escalated
                          ? const EcTag(
                              label: 'Backup',
                              color: EcColors.red700,
                              soft: EcColors.redSoft,
                              fontSize: 8.5,
                              padding: EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                            )
                          : Text(
                              report.acknowledged ? 'Ack 00:42' : '—',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 9.5,
                                color: EcColors.emerald700,
                              ),
                            ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 13,
                      color: Color(0xFFB4C5BA),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _narrowRow(EcReport report, String role, bool isNew) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            EcClusterIcon(report.cluster, size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.type,
                    style: EcTheme.title.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${report.id} · ${report.barangay} · via ${report.channel.label}',
                    style: EcTheme.tiny.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
            _roleTag(role),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EcSeverityBadge(report.severity, fontSize: 9.5),
            EcStatusChip(report.status, fontSize: 9.5),
            if (isNew) EcTimerChip(label: ecTimer(report.sentAt)),
            Text(
              '${ecRelative(report.sentAt)} · ${report.primary}',
              style: EcTheme.tiny.copyWith(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  String _reportRole(EcRole role, EcCluster cluster) {
    final isPrimary = switch (role) {
      EcRole.bfp => cluster == EcCluster.fire,
      EcRole.cswdo => cluster == EcCluster.welfare,
      EcRole.barangay => cluster == EcCluster.peace,
      _ => true,
    };
    return isPrimary ? 'Primary' : 'Supporting';
  }

  Widget _roleTag(String role) {
    final primary = role == 'Primary';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
      decoration: BoxDecoration(
        color: primary ? EcColors.emerald50 : EcColors.blueSoft,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: primary ? EcColors.emerald200 : EcColors.blueLine,
        ),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 8,
          fontWeight: FontWeight.w600,
          letterSpacing: .4,
          color: primary ? EcColors.emerald700 : EcColors.blue800,
        ),
      ),
    );
  }
}

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontFamily: EcTheme.buttonFamily,
        fontSize: 8,
        fontWeight: FontWeight.w600,
        letterSpacing: .5,
        color: EcColors.muted2,
      ),
    );
  }
}
