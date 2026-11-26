import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show showCall911Dialog;
import 'report/report_flow_sheets.dart';
import 'report/report_flow_widgets.dart';
import 'report/report_steps.dart';
import 'tracking_screen.dart';

class ReportFlowScreen extends StatefulWidget {
  const ReportFlowScreen({super.key, this.initialCluster = EcCluster.fire});

  final EcCluster initialCluster;

  @override
  State<ReportFlowScreen> createState() => _ReportFlowScreenState();
}

class _ReportFlowScreenState extends State<ReportFlowScreen> {
  static const _steps = ['Symptom', 'Where', 'Patient', 'Send'];

  late EcCluster _cluster = widget.initialCluster;
  late String _type = widget.initialCluster.incidentTypes.first;
  int _step = 0;
  EcSeverity _severity = EcSeverity.major;
  String _barangay = 'Poblacion 2';
  final Set<String> _helpers = {'Ambulance'};
  final TextEditingController _landmark = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late bool _anonymous = true;
  late bool _shareLocation = false;
  bool _seeded = false;
  bool _media = false;
  bool _confirmed = false;
  bool _sending = false;
  EcReport? _sent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final state = EcScope.of(context);
    _anonymous = state.anonymousDefault;
    _shareLocation = state.shareLiveLocation;
  }

  @override
  void dispose() {
    _landmark.dispose();
    _note.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0 && _type.isEmpty) return;
    if (_step == 3) {
      _send();
      return;
    }
    setState(() => _step++);
  }

  Future<void> _back() async {
    if (_step == 0) {
      final discard = await showFlowDiscardDialog(context);
      if (discard == true && mounted) {
        Navigator.of(context).maybePop();
      }
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _send() async {
    if (!_confirmed) {
      setState(() => _confirmed = true);
      return;
    }
    setState(() => _sending = true);
    final state = EcScope.of(context);
    final report = EcReport(
      id: 'EMC-${DateTime.now().millisecondsSinceEpoch % 10000}',
      cluster: _cluster,
      type: _type,
      barangay: _barangay,
      landmark: _landmark.text.trim().isEmpty
          ? 'landmark not specified'
          : _landmark.text.trim(),
      severity: _severity,
      status: EcReportStatus.sent,
      sentAt: DateTime.now(),
      channel: EcChannel.app,
      note: _note.text.trim(),
      helperNeeded: _helpers.toList(),
      anonymous: _anonymous,
      mediaCount: _media ? 2 : 0,
      offices: [_cluster.primaryOffice, ..._cluster.supportOffices.take(2)],
      updates: const [],
    );
    EcHaptics.success();
    state.sendReport(report);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = report;
    });
  }

  EcReport get _draftReport => EcReport(
    id: 'DRAFT',
    cluster: _cluster,
    type: _type,
    barangay: _barangay,
    landmark: _landmark.text.trim().isEmpty
        ? 'landmark not specified'
        : _landmark.text.trim(),
    severity: _severity,
    status: EcReportStatus.sent,
    sentAt: DateTime.now(),
    channel: EcChannel.app,
    note: _note.text.trim(),
    helperNeeded: _helpers.toList(),
    anonymous: _anonymous,
    mediaCount: _media ? 2 : 0,
    offices: [_cluster.primaryOffice, ..._cluster.supportOffices.take(2)],
  );

  @override
  Widget build(BuildContext context) {
    if (_sent != null) {
      return _SuccessView(
        report: _sent!,
        onCall: () => showCall911Dialog(context),
      );
    }

    return EcPageScaffold(
      bottomBar: _FlowBar(
        step: _step,
        sending: _sending,
        onBack: _back,
        onNext: _next,
        canContinue: _step != 3 || _confirmed,
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          134,
        ),
        children: [
          EcTopBar(
            eyebrow: 'Step ${_step + 1} of 4 · ${_steps[_step]}',
            title: 'Request medical help',
            subtitle: 'Demo EMS request · 911 first',
            showBack: true,
            onBack: _back,
            actions: [
              EcPressable(
                onTap: () => showCall911Dialog(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.sos,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: EcShadows.sosGlow,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.call_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '911',
                        style: EcTheme.label.copyWith(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          FlowStepRail(step: _step, labels: _steps),
          const SizedBox(height: 15),
          AnimatedSwitcher(
            duration: EcMotion.page,
            switchInCurve: EcCurves.enter,
            switchOutCurve: EcCurves.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: switch (_step) {
              0 => ReportWhatStep(
                key: const ValueKey(0),
                cluster: _cluster,
                type: _type,
                onCluster: (cluster) => setState(() {
                  _cluster = cluster;
                  _type = cluster.incidentTypes.first;
                }),
                onType: (type) => setState(() => _type = type),
              ),
              1 => ReportWhereStep(
                key: const ValueKey(1),
                barangay: _barangay,
                landmark: _landmark,
                severity: _severity,
                onBarangay: (b) => setState(() => _barangay = b),
                onSeverity: (s) => setState(() => _severity = s),
                onPrivacy: () => showFlowPrivacySheet(context),
              ),
              2 => ReportDetailsStep(
                key: const ValueKey(2),
                note: _note,
                helpers: _helpers,
                anonymous: _anonymous,
                shareLocation: _shareLocation,
                media: _media,
                onHelper: (helper) => setState(() {
                  if (_helpers.contains(helper)) {
                    _helpers.remove(helper);
                  } else {
                    _helpers.add(helper);
                  }
                }),
                onAnonymous: (v) => setState(() => _anonymous = v),
                onLocation: (v) => setState(() => _shareLocation = v),
                onMedia: () {
                  showFlowMediaSheet(context);
                  setState(() => _media = !_media);
                },
              ),
              _ => ReportReviewStep(
                key: const ValueKey(3),
                report: _draftReport,
                confirmed: _confirmed,
                onConfirm: () => setState(() => _confirmed = !_confirmed),
                onSafety: () => showFlowSafetySheet(context),
              ),
            },
          ),
          if (_step < 3) ...[
            const SizedBox(height: 15),
            FlowSafetyBanner(onCall: () => showCall911Dialog(context)),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.report, required this.onCall});

  final EcReport report;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return EcPageScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 18,
          20,
          32,
        ),
        children: [
          ReportSuccessHeader(report: report),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: EcGradients.surface,
              borderRadius: BorderRadius.circular(EcRadius.lg),
              border: Border.all(color: EcColors.hairline),
              boxShadow: EcShadows.panel,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    EcIconTile(
                      icon: report.cluster.icon,
                      color: report.cluster.color,
                      soft: report.cluster.soft,
                      size: 40,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.type,
                            style: EcTheme.smallStrong.copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${report.id} · ${report.place}',
                            style: EcTheme.caption.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    EcStatusPill(report.status, fontSize: 10.5),
                  ],
                ),
                const SizedBox(height: 11),
                const EcSoftDivider(),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_rounded,
                      size: 13,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Routed to ${report.primary}',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ),
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 13,
                      color: EcColors.emerald500,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const ReportSuccessSteps(),
          const SizedBox(height: 12),
          ReportSuccessSafety(onCall: onCall),
          const SizedBox(height: 14),
          EcSheenButton(
            label: 'Track this request',
            icon: Icons.timeline_rounded,
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => TrackingScreen(report: report),
              ),
            ),
          ),
          const SizedBox(height: 7),
          EcSheenButton(
            label: 'Back to home',
            tone: EcButtonTone.ghost,
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          const SizedBox(height: 16),
          Text(
            'Demo only. No real EMS team was contacted.',
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.mutedSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowBar extends StatelessWidget {
  const _FlowBar({
    required this.step,
    required this.sending,
    required this.onBack,
    required this.onNext,
    required this.canContinue,
  });

  final int step;
  final bool sending;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool canContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .95),
        border: const Border(top: BorderSide(color: EcColors.hairline)),
        boxShadow: EcShadows.floatNav,
      ),
      child: Row(
        children: [
          if (step > 0) ...[
            EcPressable(
              onTap: onBack,
              child: Container(
                width: 50,
                height: 52,
                decoration: BoxDecoration(
                  color: EcColors.surface2,
                  borderRadius: BorderRadius.circular(EcRadius.sm),
                  border: Border.all(color: EcColors.border),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: EcColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: EcSheenButton(
              label: sending
                  ? 'Sending…'
                  : step == 3
                  ? 'Send request'
                  : 'Continue',
              icon: step == 3
                  ? Icons.send_rounded
                  : Icons.arrow_forward_rounded,
              tone: step == 3 ? EcButtonTone.danger : EcButtonTone.primary,
              onPressed: sending || !canContinue ? null : onNext,
              height: 52,
            ),
          ),
        ],
      ),
    );
  }
}
