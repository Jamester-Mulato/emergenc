import 'package:flutter/material.dart';

import '../../../state/ec_app_state.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import 'command_activity.dart';
import 'command_analytics.dart';
import 'command_escalation.dart';
import 'command_hero.dart';
import 'command_kpis.dart';
import 'command_map.dart';
import 'command_models.dart';
import 'command_queue.dart';

class LguWebCommandCenterScreen extends StatefulWidget {
  const LguWebCommandCenterScreen({super.key});

  @override
  State<LguWebCommandCenterScreen> createState() =>
      _LguWebCommandCenterScreenState();
}

class _LguWebCommandCenterScreenState extends State<LguWebCommandCenterScreen> {
  CmdTab _tab = CmdTab.overview;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      children: [
        CmdHero(
          tab: _tab,
          onTab: (tab) {
            EcHaptics.tap();
            setState(() => _tab = tab);
            if (_scroll.hasClients) {
              _scroll.animateTo(
                (_scroll.offset + 180).clamp(
                  0,
                  _scroll.position.maxScrollExtent,
                ),
                duration: EcMotion.standard,
                curve: EcCurves.enter,
              );
            }
          },
          onEscalate: () => _showEscalation(context, state),
          onActivate: () {
            state.setDisasterMode(true);
            ecSnack(context, 'EOC / emergency mode activated in this demo.');
          },
          onExport: () => _showExport(context),
        ),
        const SizedBox(height: 14),
        CmdMetricGrid(),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          transitionBuilder: (child, animation) {
            final offset = Tween<Offset>(
              begin: const Offset(0.02, 0),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offset, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: _tabBody(context, state),
          ),
        ),
        const SizedBox(height: 14),
        _bottomRow(context),
      ],
    );
  }

  Widget _tabBody(BuildContext context, EcAppState state) {
    switch (_tab) {
      case CmdTab.overview:
        return _OverviewBody(
          onFocus: (incident) => _focusIncident(state, incident),
        );
      case CmdTab.response:
        return const CmdResponseView();
      case CmdTab.escalation:
        return const CmdEscalationView();
      case CmdTab.map:
        return Column(
          children: [
            CmdMapCard(onFocus: (incident) => _focusIncident(state, incident)),
            const SizedBox(height: 10),
            CmdMapSideList(
              onFocus: (incident) => _focusIncident(state, incident),
            ),
          ],
        );
    }
  }

  Widget _bottomRow(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 1040;
        final activity = const CmdActivityFeed();
        final shift = const CmdShiftCard();
        final right = Column(
          children: const [
            CmdAuditCard(),
            SizedBox(height: 10),
            CmdAdvisoryCard(),
          ],
        );
        if (narrow) {
          return Column(
            children: [
              activity,
              const SizedBox(height: 10),
              shift,
              const SizedBox(height: 10),
              right,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: activity),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                children: [shift, const SizedBox(height: 10), right],
              ),
            ),
          ],
        );
      },
    );
  }

  void _focusIncident(EcAppState state, CmdIncident incident) {
    if (state.inboxReports.isNotEmpty) {
      state.setSelectedInbox(state.inboxReports.first);
    }
    ecSnack(context, 'Opening ${incident.title} · sample case.');
  }

  Future<void> _showEscalation(BuildContext context, EcAppState state) async {
    final report = state.inboxReports.isNotEmpty
        ? state.inboxReports.first
        : state.reports.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.amberSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.alt_route_rounded, color: EcColors.amber800),
        ),
        title: const Text('Escalation queue'),
        content: Text(
          '${report.primary} is the primary desk for this sample case. '
          'If the acknowledgment window is missed, the named backup is ${report.backup}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              state.escalate(report);
              Navigator.pop(dialogContext);
              ecSnack(context, 'Escalated to ${report.backup} (demo).');
            },
            child: const Text('Escalate now'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExport(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: EcColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: EcShadows.floating,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: const [
                  EcLottie('flow', size: 48),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Export operations brief',
                          style: TextStyle(
                            fontFamily: EcTheme.headingFamily,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: EcColors.ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Demo only — no PDF or spreadsheet is created.',
                          style: TextStyle(
                            fontFamily: EcTheme.bodyFamily,
                            fontSize: 9.5,
                            color: EcColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ExportRow(
                icon: Icons.picture_as_pdf_rounded,
                label: 'Command Center PDF',
                detail: 'Hero, KPIs, map and queue',
                color: EcColors.sos,
                soft: EcColors.sosSoft,
              ),
              const SizedBox(height: 7),
              _ExportRow(
                icon: Icons.table_chart_rounded,
                label: 'Queue spreadsheet',
                detail: 'One row per sample incident',
                color: EcColors.emerald700,
                soft: EcColors.mint,
              ),
              const SizedBox(height: 12),
              EcSheenButton(
                label: 'Close',
                tone: EcButtonTone.ghost,
                height: 44,
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({required this.onFocus});

  final ValueChanged<CmdIncident> onFocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1040;
            final map = CmdMapCard(onFocus: onFocus);
            final queue = CmdPriorityQueue(onFocus: onFocus);
            final clusters = CmdClusterPanel();
            final escalations = CmdEscalationPanel(onAction: (_) {});
            if (narrow) {
              return Column(
                children: [
                  map,
                  const SizedBox(height: 10),
                  queue,
                  const SizedBox(height: 10),
                  clusters,
                  const SizedBox(height: 10),
                  escalations,
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: map),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: queue),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: clusters),
                    const SizedBox(width: 10),
                    Expanded(flex: 3, child: escalations),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        CmdHealthRow(),
        const SizedBox(height: 10),
        CmdQueuePulse(),
      ],
    );
  }
}

class _ExportRow extends StatelessWidget {
  const _ExportRow({
    required this.icon,
    required this.label,
    required this.detail,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String label;
  final String detail;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.hairline),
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
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: EcTheme.smallStrong.copyWith(fontSize: 10)),
                Text(detail, style: EcTheme.tiny.copyWith(fontSize: 8)),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 15,
            color: EcColors.mutedSoft,
          ),
        ],
      ),
    );
  }
}
