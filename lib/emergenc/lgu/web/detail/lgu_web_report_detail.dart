import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_widgets.dart' show showCall911Dialog;
import 'detail_actions.dart';
import 'detail_audit.dart';
import 'detail_evidence.dart';
import 'detail_hero.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_notes.dart';
import 'detail_painters.dart';
import 'detail_privacy.dart';
import 'detail_risk.dart';
import 'detail_routing.dart';
import 'detail_timeline.dart';

// ---------------------------------------------------------------------------
// LGU web Report Detail
// ---------------------------------------------------------------------------

class LguWebReportDetailScreen extends StatefulWidget {
  const LguWebReportDetailScreen({super.key, required this.report});

  final EcReport report;

  @override
  State<LguWebReportDetailScreen> createState() =>
      _LguWebReportDetailScreenState();
}

class _LguWebReportDetailScreenState extends State<LguWebReportDetailScreen> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _routingKey = GlobalKey();
  final GlobalKey _evidenceKey = GlobalKey();
  final GlobalKey _timelineKey = GlobalKey();
  final GlobalKey _notesKey = GlobalKey();
  final GlobalKey _actionsKey = GlobalKey();
  final GlobalKey _resolutionKey = GlobalKey();
  final GlobalKey _privacyKey = GlobalKey();
  final GlobalKey _riskKey = GlobalKey();
  final GlobalKey _duplicatesKey = GlobalKey();
  final GlobalKey _auditKey = GlobalKey();

  late bool _acknowledged;
  late bool _enRoute;
  late bool _resolved;
  late bool _escalated;

  @override
  void initState() {
    super.initState();
    _syncFromReport(widget.report);
  }

  @override
  void didUpdateWidget(covariant LguWebReportDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.id != widget.report.id) {
      _syncFromReport(widget.report);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _syncFromReport(EcReport report) {
    _acknowledged =
        report.acknowledged ||
        report.status == EcReportStatus.acknowledged ||
        report.status == EcReportStatus.inProgress ||
        report.status == EcReportStatus.resolved ||
        report.escalated;
    _enRoute = report.status == EcReportStatus.inProgress;
    _resolved = report.status == EcReportStatus.resolved;
    _escalated = report.escalated || report.status == EcReportStatus.escalated;
  }

  EcReport get _viewReport {
    final base = widget.report;
    final status = _resolved
        ? EcReportStatus.resolved
        : _escalated
        ? EcReportStatus.escalated
        : _enRoute
        ? EcReportStatus.inProgress
        : _acknowledged
        ? EcReportStatus.acknowledged
        : base.status;
    return EcReport(
      id: base.id,
      cluster: base.cluster,
      type: base.type,
      barangay: base.barangay,
      landmark: base.landmark,
      severity: base.severity,
      status: status,
      sentAt: base.sentAt,
      channel: base.channel,
      note: base.note,
      helperNeeded: base.helperNeeded,
      anonymous: base.anonymous,
      escalated: _escalated,
      acknowledged: _acknowledged,
      reporterName: base.reporterName,
      mediaCount: base.mediaCount,
      offices: base.offices,
      updates: base.updates,
      primaryOffice: base.primaryOffice,
      backupOffice: base.backupOffice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _viewReport;
    final media = MediaQuery.of(context);
    final narrow = media.size.width < 1080;
    final gutter = media.size.width >= 1200 ? 24.0 : 20.0;
    final bottomInset = media.padding.bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(color: EcColors.bg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: DetailPageBackdropPainter()),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      14,
                      gutter,
                      narrow ? 104 + bottomInset : 34,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1500),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DetailBreadcrumbBar(
                              report: report,
                              onBack: _back,
                              onShare: _share,
                              onOverflow: _overflow,
                            ),
                            const SizedBox(height: 11),
                            if (narrow) ...[
                              _QuickNav(
                                items: const [
                                  ('Case', Icons.bolt_rounded),
                                  ('Routing', Icons.alt_route_rounded),
                                  ('Evidence', Icons.inventory_2_rounded),
                                  ('Timeline', Icons.timeline_rounded),
                                  ('Notes', Icons.edit_note_rounded),
                                  ('Privacy', Icons.shield_rounded),
                                  ('Risk', Icons.gpp_maybe_rounded),
                                  ('Audit', Icons.receipt_long_rounded),
                                ],
                                onTap: _jumpLabel,
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (narrow)
                              _narrowLayout(report)
                            else
                              _wideLayout(report),
                            const SizedBox(height: 18),
                            const _CaseFooter(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (narrow)
                  _MobileActionBar(
                    report: report,
                    acknowledged: _acknowledged,
                    resolved: _resolved,
                    escalated: _escalated,
                    onAcknowledge: _acknowledge,
                    onResolve: () => _jump(_resolutionKey),
                    onCall: () => showCall911Dialog(context),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _wideLayout(EcReport report) {
    final width = MediaQuery.sizeOf(context).width;
    final railWidth = width >= 1360 ? 372.0 : 348.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _mainColumn(report)),
        const SizedBox(width: 20),
        SizedBox(width: railWidth, child: _rail(report)),
      ],
    );
  }

  Widget _narrowLayout(EcReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailCaseHero(
          report: report,
          acknowledged: _acknowledged,
          escalated: _escalated,
          onAcknowledge: _acknowledge,
          onEscalate: _escalate,
          onShare: _share,
          onCall911: () => showCall911Dialog(context),
        ),
        const SizedBox(height: 12),
        DetailSummaryStrip(
          report: report,
          onOpenEvidence: () => _jump(_evidenceKey),
        ),
        const SizedBox(height: 14),
        KeyedSubtree(key: _actionsKey, child: _actionRail(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _routingKey, child: _routing(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _evidenceKey, child: _evidence(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _timelineKey, child: _timeline(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _notesKey, child: _notes(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _resolutionKey, child: _resolution(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _privacyKey, child: _privacy(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _riskKey, child: _risk(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _duplicatesKey, child: _duplicates(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _auditKey, child: _audit(report)),
        const SizedBox(height: 14),
        DetailDemoDisclosure(
          onOpenDisclosure: _disclosure,
          onReportProblem: _reportProblem,
        ),
      ],
    );
  }

  Widget _mainColumn(EcReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailCaseHero(
          report: report,
          acknowledged: _acknowledged,
          escalated: _escalated,
          onAcknowledge: _acknowledge,
          onEscalate: _escalate,
          onShare: _share,
          onCall911: () => showCall911Dialog(context),
        ),
        const SizedBox(height: 12),
        DetailSummaryStrip(
          report: report,
          onOpenEvidence: () => _jump(_evidenceKey),
        ),
        const SizedBox(height: 14),
        KeyedSubtree(key: _routingKey, child: _routing(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _evidenceKey, child: _evidence(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _timelineKey, child: _timeline(report)),
        const SizedBox(height: 14),
        KeyedSubtree(key: _notesKey, child: _notes(report)),
      ],
    );
  }

  Widget _rail(EcReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(key: _actionsKey, child: _actionRail(report)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _resolutionKey, child: _resolution(report)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _privacyKey, child: _privacy(report)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _riskKey, child: _risk(report)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _duplicatesKey, child: _duplicates(report)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _auditKey, child: _audit(report)),
        const SizedBox(height: 12),
        DetailDemoDisclosure(
          onOpenDisclosure: _disclosure,
          onReportProblem: _reportProblem,
        ),
      ],
    );
  }

  Widget _actionRail(EcReport report) {
    return DetailActionRail(
      report: report,
      acknowledged: _acknowledged,
      escalated: _escalated,
      resolved: _resolved,
      onAcknowledge: _acknowledge,
      onEnRoute: _enRouteAction,
      onScene: _onScene,
      onResolve: () => _jump(_resolutionKey),
      onEscalate: _escalate,
      onDuplicate: _duplicate,
      onFalseReport: _falseReport,
      onShare: _share,
      onCall911: () => showCall911Dialog(context),
      onRequestAssistance: _assistance,
      onMessageOffice: _messageOffice,
    );
  }

  Widget _routing(EcReport report) {
    return DetailRoutingPanel(
      report: report,
      acknowledged: _acknowledged,
      escalated: _escalated,
      onRequestBackup: _escalate,
      onMessageOffices: _messageOffice,
      onEditRule: _routingRule,
      onCallOffice: (_) =>
          _snack('Demo only — the office number is [set by LGU].'),
      onOpenOffice: _openOffice,
    );
  }

  Widget _evidence(EcReport report) {
    return DetailEvidencePanel(
      report: report,
      onOpenItem: _openEvidence,
      onOpenMap: () =>
          _snack('Map preview only — exact coordinates are restricted.'),
      onViewChain: _chain,
      onCopyLocation: () => _copy(
        'Barangay ${report.barangay} · ${report.landmark} · approximate pin (demo)',
      ),
    );
  }

  Widget _timeline(EcReport report) {
    return DetailTimelinePanel(
      report: report,
      onAddUpdate: (text) => _snack('Update added to this demo case.'),
      onOpenAudit: () => _jump(_auditKey),
      onAttach: () => _snack('Attachment picker is a design placeholder.'),
      onEventAction: (event) => _snack('${event.title} · demo event action.'),
    );
  }

  Widget _notes(EcReport report) {
    return DetailNotesPanel(
      report: report,
      onNoteAdded: (note) => _snack('Note added for handling offices (demo).'),
      onPin: (note) =>
          _snack(note.pinned ? 'Note unpinned (demo).' : 'Note pinned (demo).'),
      onReply: (note) => _snack('Replying to ${note.author} (demo).'),
      onOpenMentions: _mentions,
      onAttach: () => _snack('Attachment picker is a design placeholder.'),
    );
  }

  Widget _resolution(EcReport report) {
    return DetailResolutionCard(
      report: report,
      acknowledged: _acknowledged,
      resolved: _resolved,
      onResolve: _confirmResolve,
      onSaveDraft: () => _snack('Resolution draft saved locally (demo).'),
      onReopen: _reopen,
      onDownload: _download,
      onAttachEvidence: () =>
          _snack('Evidence attachment is a design placeholder.'),
    );
  }

  Widget _privacy(EcReport report) {
    return DetailPrivacyPanel(
      report: report,
      onUnlock: () =>
          _snack('Contact unlock is demo-only and would be audited.'),
      onCopyCaseId: () => _copy(report.id),
      onOpenAccessLog: () => _jump(_auditKey),
      onRequestRedaction: _redaction,
    );
  }

  Widget _risk(EcReport report) {
    return DetailRiskPanel(
      report: report,
      onAddFlag: _addFlag,
      onOpenPolicy: _riskPolicy,
      onFlagAction: (flag) => _snack('${flag.title} review toggled (demo).'),
    );
  }

  Widget _duplicates(EcReport report) {
    return DetailDuplicatesPanel(
      report: report,
      onOpenCase: (duplicate) => _snack(
        '${duplicate.id} · ${duplicate.confidence * 100 ~/ 1}% match (demo).',
      ),
      onSearch: _searchRelated,
    );
  }

  Widget _audit(EcReport report) {
    return DetailAuditPanel(
      report: report,
      onExport: _exportAudit,
      onVerify: () => _snack('Audit chain verified locally (demo).'),
      onOpenEntry: (entry) => _snack('${entry.action} · ${entry.hash}'),
    );
  }

  // -------------------------------------------------------------------------
  // Case actions
  // -------------------------------------------------------------------------

  Future<void> _acknowledge() async {
    if (_resolved) {
      _snack('This case is already resolved.');
      return;
    }
    if (_acknowledged) {
      _snack('This case is already acknowledged.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _AcknowledgeDialog(
        report: _viewReport,
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        onCancel: () => Navigator.of(dialogContext).pop(false),
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _acknowledged = true);
      _snack('Case acknowledged by the duty desk (demo).');
    }
  }

  Future<void> _escalate() async {
    if (_resolved) {
      _snack('This case is closed. Reopen it before escalating.');
      return;
    }
    final result = await showDialog<_EscalationResult>(
      context: context,
      builder: (dialogContext) => _EscalationDialog(
        report: _viewReport,
        onConfirm: (result) => Navigator.of(dialogContext).pop(result),
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _escalated = true;
        _acknowledged = true;
        _enRoute = false;
      });
      _snack('Escalated to ${_viewReport.backup} · ${result.reason} (demo).');
    }
  }

  void _enRouteAction() {
    if (_resolved) {
      _snack('This case is already closed.');
      return;
    }
    setState(() {
      _acknowledged = true;
      _enRoute = true;
    });
    _snack('Status set to responding · en route (demo).');
  }

  void _onScene() {
    if (_resolved) {
      _snack('This case is already closed.');
      return;
    }
    setState(() {
      _acknowledged = true;
      _enRoute = true;
    });
    _snack('On-scene confirmation recorded (demo).');
  }

  Future<void> _confirmResolve(String disposition, String summary) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _ResolveDialog(
        report: _viewReport,
        disposition: disposition,
        summary: summary,
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        onCancel: () => Navigator.of(dialogContext).pop(false),
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _resolved = true;
        _enRoute = false;
        _acknowledged = true;
      });
      _snack('Case resolved and closed with “$disposition” (demo).');
    }
  }

  void _reopen() {
    setState(() {
      _resolved = false;
      _enRoute = false;
      _acknowledged = true;
    });
    _snack('Reopen request created (demo).');
  }

  // -------------------------------------------------------------------------
  // Secondary actions and sheets
  // -------------------------------------------------------------------------

  Future<void> _duplicate() async {
    final report = _viewReport;
    final candidates = DetailSample.duplicates(report);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Related cases',
        title: 'Mark as duplicate',
        subtitle: 'Link this case to a matching report. No merge occurs in this preview.',
        icon: Icons.copy_all_rounded,
        color: EcColors.amber800,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Open duplicate panel',
        onPrimary: () {
          Navigator.of(dialogContext).pop();
          _jump(_duplicatesKey);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in candidates.take(2))
              Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: EcColors.surface2,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: EcColors.hairline),
                ),
                child: Row(
                  children: [
                    DetailIconTile(
                      icon: Icons.content_copy_rounded,
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                      size: 30,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.id} · ${item.type}',
                            style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                          ),
                          Text(
                            '${item.place} · ${item.confidence * 100 ~/ 1}% match',
                            style: EcTheme.tiny.copyWith(fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const DetailBanner(
              tone: DetailBannerTone.demo,
              icon: Icons.info_outline_rounded,
              message: 'Linking is a design placeholder. Cases are never merged automatically.',
              compact: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _falseReport() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _FalseReportDialog(
        report: _viewReport,
        onConfirm: (reason) => Navigator.of(dialogContext).pop(reason),
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
    if (reason != null && mounted) {
      _snack('False-report flag recorded: $reason (demo).');
    }
  }

  Future<void> _assistance() async {
    final level = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _AssistanceDialog(
        report: _viewReport,
        onConfirm: (level) => Navigator.of(dialogContext).pop(level),
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
    if (level != null && mounted) {
      _snack('$level assistance request prepared (demo).');
    }
  }

  Future<void> _share() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _ShareDialog(
        report: _viewReport,
        onClose: () => Navigator.of(dialogContext).pop(),
        onSnack: _snack,
      ),
    );
  }

  void _overflow() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Text('Case actions', style: EcTheme.h2.copyWith(fontSize: 22)),
              const SizedBox(height: 3),
              Text(
                '${_viewReport.id} · sample record',
                style: EcTheme.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 12),
              for (final action in [
                (Icons.copy_rounded, 'Copy case ID', 'Copy to clipboard'),
                (
                  Icons.print_rounded,
                  'Print case sheet',
                  'Browser print preview',
                ),
                (
                  Icons.download_rounded,
                  'Export case PDF',
                  'Supervisor approval',
                ),
                (
                  Icons.person_add_alt_rounded,
                  'Assign incident commander',
                  'Demo workflow',
                ),
                (
                  Icons.restart_alt_rounded,
                  'Create follow-up case',
                  'Keeps the original link',
                ),
                (
                  Icons.visibility_rounded,
                  'View raw intake',
                  'Restricted · audited',
                ),
              ])
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: DetailIconTile(
                    icon: action.$1,
                    color: EcColors.emerald700,
                    soft: EcColors.mint,
                    size: 34,
                  ),
                  title: Text(
                    action.$2,
                    style: EcTheme.smallStrong.copyWith(fontSize: 12),
                  ),
                  subtitle: Text(
                    action.$3,
                    style: EcTheme.tiny.copyWith(fontSize: 9.5),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: EcColors.mutedSoft,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    if (action.$2 == 'Copy case ID') {
                      _copy(_viewReport.id);
                    } else {
                      _snack('${action.$2} is a design placeholder.');
                    }
                  },
                ),
              const SizedBox(height: 8),
              const DetailBanner(
                tone: DetailBannerTone.demo,
                icon: Icons.science_rounded,
                message: 'All case actions are inert in this preview. No dispatch, call or export occurs.',
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openOffice(DetailOffice office) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                children: [
                  DetailIconTile(
                    icon: office.role.icon,
                    color: office.role.color,
                    soft: office.role.soft,
                    size: 42,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DetailChip(
                          label: office.role.label.toUpperCase(),
                          color: office.role.color,
                          soft: office.role.soft,
                          fontSize: 9,
                          dense: true,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          office.name,
                          style: EcTheme.h3.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _OfficeDetailRow(label: 'Desk', value: office.desk),
              _OfficeDetailRow(label: 'Coverage', value: office.coverage),
              _OfficeDetailRow(label: 'Lead', value: office.lead),
              _OfficeDetailRow(label: 'Phone', value: office.phone),
              _OfficeDetailRow(label: 'Status', value: office.state.label),
              const SizedBox(height: 10),
              Text(
                office.note,
                style: EcTheme.small.copyWith(fontSize: 11.5, height: 1.5),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DetailButton(
                      label: 'Call desk',
                      icon: Icons.phone_in_talk_rounded,
                      tone: DetailButtonTone.secondary,
                      size: DetailButtonSize.medium,
                      expand: true,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _snack(
                          'Demo only — the office number is [set by LGU].',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: DetailButton(
                      label: 'Message',
                      icon: Icons.forum_rounded,
                      tone: DetailButtonTone.primary,
                      size: DetailButtonSize.medium,
                      expand: true,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _messageOffice();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEvidence(DetailEvidenceItem item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: item.kind.label,
        title: item.title,
        subtitle: item.caption,
        icon: item.kind.icon,
        color: item.kind.color,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close preview',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 130,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: item.colors,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: DetailHeroPatternPainter(opacity: .14),
                    ),
                  ),
                  Center(
                    child: Icon(
                      item.kind.icon,
                      size: 38,
                      color: Colors.white.withValues(alpha: .68),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: DetailChip(
                      label: 'SAMPLE',
                      color: Colors.white,
                      soft: Colors.black.withValues(alpha: .3),
                      fontSize: 9,
                      dense: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11),
            Text(
              item.detail,
              style: EcTheme.small.copyWith(fontSize: 11.5, height: 1.5),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                DetailChip(
                  label: item.size,
                  color: EcColors.muted,
                  soft: EcColors.surface2,
                  fontSize: 9,
                  dense: true,
                ),
                DetailChip(
                  label: item.meta,
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                  fontSize: 9,
                  dense: true,
                ),
                if (item.restricted)
                  const DetailChip(
                    label: 'Restricted',
                    color: EcColors.violet,
                    soft: EcColors.violetSoft,
                    fontSize: 9,
                    dense: true,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const DetailBanner(
              tone: DetailBannerTone.demo,
              icon: Icons.photo_library_outlined,
              message: 'Placeholder media only. No resident photo is used in this preview.',
              compact: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _routingRule() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Routing matrix',
        title: 'Why this case went here',
        subtitle: DetailSample.routingRule(_viewReport),
        icon: Icons.alt_route_rounded,
        color: EcColors.emerald700,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Got it',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final office in DetailSample.offices(_viewReport))
              _OfficeDetailRow(label: office.role.label, value: office.name),
            const SizedBox(height: 8),
            const DetailBanner(
              tone: DetailBannerTone.demo,
              icon: Icons.rule_rounded,
              message: 'Routing rules are configured by the LGU. This preview does not send anything.',
              compact: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _redaction() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Privacy',
        title: 'Request a redaction',
        subtitle:
            'Privacy review is a demo workflow. No record is changed here.',
        icon: Icons.auto_fix_high_rounded,
        color: EcColors.violet,
        onClose: () => Navigator.of(dialogContext).pop(false),
        primaryLabel: 'Request review',
        onPrimary: () => Navigator.of(dialogContext).pop(true),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailBanner(
              tone: DetailBannerTone.restricted,
              icon: Icons.lock_outline_rounded,
              message: 'Redaction requests are limited to the privacy desk and create an audit entry.',
            ),
            SizedBox(height: 8),
            Text(
              'Use this when a narrative, media item or location needs to be hidden from a wider desk view. The original record remains available to the authorized privacy officers.',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 11.5,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      _snack('Redaction review requested (demo).');
    }
  }

  Future<void> _addFlag() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _FlagDialog(
        report: _viewReport,
        onConfirm: (reason) => Navigator.of(dialogContext).pop(reason),
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
    if (reason != null && mounted) {
      _snack('Risk flag added: $reason (demo).');
    }
  }

  void _disclosure() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Preview',
        title: 'Demo disclosure',
        subtitle: 'What this screen does — and does not do.',
        icon: Icons.science_rounded,
        color: EcColors.amber800,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailBanner(
              tone: DetailBannerTone.danger,
              icon: Icons.call_rounded,
              message: 'In immediate danger, call 911. This preview never places a call.',
            ),
            SizedBox(height: 9),
            Text(
              'Case numbers, people, offices, timers, media and acknowledgments are samples. Actions on this screen are inert: nothing is dispatched, messaged, exported or written to a real LGU system.',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 11.5,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
            SizedBox(height: 9),
            Text(
              'The screen is intended to review layout, hierarchy, responsive behaviour and the privacy language used by the LGU workspace.',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 11.5,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _reportProblem() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Preview',
        title: 'Report a problem',
        subtitle: 'Design feedback is not sent from this screen.',
        icon: Icons.flag_outlined,
        color: EcColors.blue800,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailBanner(
              tone: DetailBannerTone.info,
              icon: Icons.forum_rounded,
              message: 'Note what looked wrong, the screen width and the case number in the design review.',
            ),
            SizedBox(height: 8),
            Text(
              'This placeholder keeps the preview self-contained. A production build would route feedback to the workspace team with a screenshot and an audit-safe note.',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 11.5,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _riskPolicy() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Risk',
        title: 'How flags are used',
        subtitle: 'Advisory only. They never block an emergency response.',
        icon: Icons.gpp_maybe_rounded,
        color: EcColors.red700,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Flags help a duty officer notice missing verification, privacy constraints and SLA risk. They are generated from sample rules in this preview.',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 11.5,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
            SizedBox(height: 10),
            DetailBanner(
              tone: DetailBannerTone.danger,
              icon: Icons.call_rounded,
              message: '911 remains the first action in any life-threatening situation. No flag should delay that call.',
            ),
          ],
        ),
      ),
    );
  }

  void _searchRelated() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Related cases',
        title: 'Search duplicate links',
        subtitle:
            'Matches are suggested by address, incident type and time window.',
        icon: Icons.search_rounded,
        color: EcColors.amber800,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final duplicate in DetailSample.duplicates(_viewReport))
              _OfficeDetailRow(
                label: duplicate.id,
                value:
                    '${duplicate.type} · ${detailPercent(duplicate.confidence)} match',
              ),
            const SizedBox(height: 8),
            const DetailBanner(
              tone: DetailBannerTone.info,
              icon: Icons.person_search_rounded,
              message: 'A reviewer decides whether to link a case. Nothing is merged automatically.',
              compact: true,
            ),
          ],
        ),
      ),
    );
  }

  void _mentions() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Internal notes',
        title: 'People on this case',
        subtitle:
            'Mentioning a desk adds an internal notification in production.',
        icon: Icons.alternate_email_rounded,
        color: EcColors.road,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final office in DetailSample.offices(_viewReport))
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    DetailAvatar(
                      label: detailInitials(office.name),
                      size: 30,
                      background: office.role.soft,
                      color: office.role.color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            office.name,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                          Text(
                            '${office.role.label} · ${office.lead}',
                            style: EcTheme.tiny.copyWith(fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    DetailChip(
                      label: office.state.label,
                      color: office.state.color,
                      soft: office.state.soft,
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _chain() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Evidence',
        title: 'Chain of custody',
        subtitle: 'Who received, opened and locked the sample media.',
        icon: Icons.history_rounded,
        color: EcColors.road,
        onClose: () => Navigator.of(dialogContext).pop(),
        primaryLabel: 'Close',
        onPrimary: () => Navigator.of(dialogContext).pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OfficeDetailRow(
              label: 'Received',
              value: '${detailClock(_viewReport.sentAt)} · intake service',
            ),
            _OfficeDetailRow(
              label: 'Stored',
              value: 'Encrypted sample bucket · 11:42 AM',
            ),
            _OfficeDetailRow(
              label: 'Metadata',
              value: 'EXIF stripped · device identifier removed',
            ),
            _OfficeDetailRow(
              label: 'Accessed',
              value: 'R. Santos · BFP duty officer · audited',
            ),
            _OfficeDetailRow(
              label: 'Locked',
              value: 'After resolution · sample rule',
            ),
          ],
        ),
      ),
    );
  }

  void _messageOffice() {
    _snack('Messaging handling offices is a design placeholder.');
  }

  Future<void> _exportAudit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _CaseDialog(
        eyebrow: 'Audit',
        title: 'Export audit log?',
        subtitle: 'Exports require supervisor approval in production.',
        icon: Icons.download_rounded,
        color: EcColors.violet,
        onClose: () => Navigator.of(dialogContext).pop(false),
        primaryLabel: 'Request export',
        onPrimary: () => Navigator.of(dialogContext).pop(true),
        child: const DetailBanner(
          tone: DetailBannerTone.warn,
          icon: Icons.lock_clock_rounded,
          message: 'This preview does not create a file. The request would be logged and reviewed.',
        ),
      ),
    );
    if (confirmed == true && mounted) {
      _snack('Audit export requested (demo).');
    }
  }

  Future<void> _download() async {
    _snack('Case summary download is a design placeholder.');
  }

  Future<void> _back() async {
    final popped = await Navigator.of(context).maybePop();
    if (!popped && mounted) {
      _snack('Back: Office Inbox is handled by the LGU web shell.');
    }
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _snack('Copied: $text');
  }

  void _snack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _jump(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 420),
      curve: EcCurves.enter,
      alignment: .02,
    );
  }

  void _jumpLabel(String label) {
    switch (label) {
      case 'Routing':
        _jump(_routingKey);
      case 'Evidence':
        _jump(_evidenceKey);
      case 'Timeline':
        _jump(_timelineKey);
      case 'Notes':
        _jump(_notesKey);
      case 'Privacy':
        _jump(_privacyKey);
      case 'Risk':
        _jump(_riskKey);
      case 'Audit':
        _jump(_auditKey);
      default:
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 420),
          curve: EcCurves.enter,
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Quick navigation
// ---------------------------------------------------------------------------

class _QuickNav extends StatelessWidget {
  const _QuickNav({required this.items, required this.onTap});

  final List<(String, IconData)> items;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: DetailChip(
                label: item.$1,
                color: EcColors.inkSoft,
                soft: Colors.white,
                icon: item.$2,
                fontSize: 9.5,
                dense: true,
                onTap: () => onTap(item.$1),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile action bar
// ---------------------------------------------------------------------------

class _MobileActionBar extends StatelessWidget {
  const _MobileActionBar({
    required this.report,
    required this.acknowledged,
    required this.resolved,
    required this.escalated,
    required this.onAcknowledge,
    required this.onResolve,
    required this.onCall,
  });

  final EcReport report;
  final bool acknowledged;
  final bool resolved;
  final bool escalated;
  final VoidCallback onAcknowledge;
  final VoidCallback onResolve;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 9, 14, 9 + bottom),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .96),
        border: const Border(top: BorderSide(color: EcColors.hairline)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160B1F14),
            blurRadius: 28,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: resolved
                  ? EcColors.mint
                  : escalated
                  ? EcColors.redSoft
                  : EcColors.amberSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              resolved
                  ? Icons.check_circle_rounded
                  : escalated
                  ? Icons.sync_rounded
                  : Icons.bolt_rounded,
              size: 17,
              color: resolved
                  ? EcColors.emerald700
                  : escalated
                  ? EcColors.red700
                  : EcColors.amber800,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resolved
                      ? 'Case closed'
                      : escalated
                      ? 'Backup handling'
                      : acknowledged
                      ? 'Acknowledged'
                      : 'Awaiting ack',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                Text(
                  '${report.id} · demo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          DetailButton(
            label: resolved
                ? 'Summary'
                : acknowledged
                ? 'Resolve'
                : 'Acknowledge',
            icon: resolved ? Icons.fact_check_rounded : Icons.check_rounded,
            tone: DetailButtonTone.primary,
            size: DetailButtonSize.small,
            onPressed: resolved
                ? onResolve
                : acknowledged
                ? onResolve
                : onAcknowledge,
          ),
          const SizedBox(width: 6),
          DetailIconButton(
            icon: Icons.call_rounded,
            size: 36,
            soft: EcColors.redSoft,
            border: EcColors.redLine,
            color: EcColors.red700,
            tooltip: 'Call 911',
            onPressed: onCall,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared dialog frame
// ---------------------------------------------------------------------------

class _CaseDialog extends StatelessWidget {
  const _CaseDialog({
    required this.eyebrow,
    required this.title,
    required this.child,
    required this.onClose,
    this.subtitle,
    this.icon = Icons.info_outline_rounded,
    this.color = EcColors.emerald700,
    this.primaryLabel = 'Close',
    this.onPrimary,
    this.danger = false,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback onClose;
  final IconData icon;
  final Color color;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * .84,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: EcColors.hairline),
            boxShadow: const [
              BoxShadow(
                color: Color(0x260B1F14),
                blurRadius: 44,
                offset: Offset(0, 22),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 14, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailIconTile(
                      icon: icon,
                      color: color,
                      soft: color.withValues(alpha: .09),
                      size: 42,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DetailMicroLabel(eyebrow, color: color, fontSize: 9),
                          const SizedBox(height: 3),
                          Text(title, style: EcTheme.h3.copyWith(fontSize: 18)),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle!,
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    DetailIconButton(
                      icon: Icons.close_rounded,
                      size: 30,
                      soft: EcColors.surface2,
                      border: EcColors.hairline,
                      color: EcColors.muted,
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: EcColors.hairline),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: child,
                ),
              ),
              const Divider(height: 1, color: EcColors.hairline),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: DetailButton(
                        label: 'Cancel',
                        tone: DetailButtonTone.secondary,
                        size: DetailButtonSize.medium,
                        expand: true,
                        onPressed: onClose,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DetailButton(
                        label: primaryLabel,
                        icon: danger
                            ? Icons.warning_rounded
                            : Icons.check_rounded,
                        tone: danger
                            ? DetailButtonTone.danger
                            : DetailButtonTone.primary,
                        size: DetailButtonSize.medium,
                        expand: true,
                        onPressed: onPrimary ?? onClose,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Acknowledge dialog
// ---------------------------------------------------------------------------

class _AcknowledgeDialog extends StatelessWidget {
  const _AcknowledgeDialog({
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Acknowledgment',
      title: 'Acknowledge this case?',
      subtitle:
          '${report.primary} will be recorded as the handling desk in this demo.',
      icon: Icons.mark_email_read_rounded,
      color: EcColors.emerald700,
      onClose: onCancel,
      primaryLabel: 'Acknowledge',
      onPrimary: onConfirm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfficeDetailRow(
            label: 'Case',
            value: '${report.id} · ${report.type}',
          ),
          _OfficeDetailRow(
            label: 'Ack target',
            value:
                '${DetailSample.ackTargetLabel(report)} · ${DetailSample.ackWindowLabel(report)}',
          ),
          _OfficeDetailRow(label: 'Primary', value: report.primary),
          _OfficeDetailRow(label: 'Backup', value: report.backup),
          const SizedBox(height: 8),
          const DetailBanner(
            tone: DetailBannerTone.demo,
            icon: Icons.bolt_rounded,
            message: 'This records a sample acknowledgment. No office receives a notification.',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escalation dialog
// ---------------------------------------------------------------------------

class _EscalationResult {
  const _EscalationResult({required this.reason, required this.note});

  final String reason;
  final String note;
}

class _EscalationDialog extends StatefulWidget {
  const _EscalationDialog({
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final ValueChanged<_EscalationResult> onConfirm;
  final VoidCallback onCancel;

  @override
  State<_EscalationDialog> createState() => _EscalationDialogState();
}

class _EscalationDialogState extends State<_EscalationDialog> {
  static const _reasons = [
    'Acknowledgment window missed',
    'No unit available',
    'Needs a higher-level response',
    'Safety risk to responders',
  ];
  String _reason = _reasons.first;
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Escalation',
      title: 'Escalate to backup?',
      subtitle:
          '${widget.report.backup} becomes the handling office in this demo.',
      icon: Icons.sync_rounded,
      color: EcColors.red700,
      danger: true,
      onClose: widget.onCancel,
      primaryLabel: 'Escalate now',
      onPrimary: () => widget.onConfirm(
        _EscalationResult(reason: _reason, note: _note.text.trim()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfficeDetailRow(label: 'From', value: widget.report.primary),
          _OfficeDetailRow(label: 'To', value: widget.report.backup),
          _OfficeDetailRow(
            label: 'Window',
            value:
                '${DetailSample.ackTargetLabel(widget.report)} · LGU-set sample',
          ),
          const SizedBox(height: 10),
          const DetailMicroLabel('Reason'),
          const SizedBox(height: 6),
          for (final reason in _reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: DetailTap(
                onTap: () => setState(() => _reason = reason),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                  decoration: BoxDecoration(
                    color: _reason == reason
                        ? EcColors.redSoft
                        : EcColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _reason == reason
                          ? EcColors.redLine
                          : EcColors.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _reason == reason
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 15,
                        color: _reason == reason
                            ? EcColors.red700
                            : EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          reason,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _reason == reason
                                ? EcColors.red700
                                : EcColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 5),
          TextField(
            controller: _note,
            maxLines: 2,
            style: EcTheme.small.copyWith(fontSize: 11),
            decoration: InputDecoration(
              hintText: 'Optional note for the backup desk…',
              hintStyle: EcTheme.tiny.copyWith(fontSize: 10),
              filled: true,
              fillColor: EcColors.surface2,
              contentPadding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.red),
              ),
            ),
          ),
          const SizedBox(height: 9),
          const DetailBanner(
            tone: DetailBannerTone.danger,
            icon: Icons.science_rounded,
            message: 'Demo only. No call, SMS or radio message is sent.',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Resolve dialog
// ---------------------------------------------------------------------------

class _ResolveDialog extends StatelessWidget {
  const _ResolveDialog({
    required this.report,
    required this.disposition,
    required this.summary,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final String disposition;
  final String summary;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Resolution',
      title: 'Close this case?',
      subtitle: 'The resolution summary and disposition are recorded in the demo audit trail.',
      icon: Icons.check_circle_rounded,
      color: EcColors.emerald700,
      onClose: onCancel,
      primaryLabel: 'Resolve & close',
      onPrimary: onConfirm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfficeDetailRow(label: 'Case', value: report.id),
          _OfficeDetailRow(label: 'Disposition', value: disposition),
          const SizedBox(height: 7),
          const DetailMicroLabel('Closing summary'),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Text(
              summary,
              style: EcTheme.small.copyWith(fontSize: 11, height: 1.5),
            ),
          ),
          const SizedBox(height: 9),
          const DetailBanner(
            tone: DetailBannerTone.success,
            icon: Icons.verified_user_rounded,
            message:
                'All required resolution checks are complete in this view.',
          ),
          const SizedBox(height: 8),
          const DetailBanner(
            tone: DetailBannerTone.demo,
            icon: Icons.science_rounded,
            message: 'Closing is inert. No real case status changes outside this preview.',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Share dialog
// ---------------------------------------------------------------------------

class _ShareDialog extends StatefulWidget {
  const _ShareDialog({
    required this.report,
    required this.onClose,
    required this.onSnack,
  });

  final EcReport report;
  final VoidCallback onClose;
  final ValueChanged<String> onSnack;

  @override
  State<_ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<_ShareDialog> {
  bool _copied = false;

  String get _shareText =>
      '${widget.report.id} · ${widget.report.type} · ${widget.report.barangay} (sample case)';

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Share',
      title: 'Share this case',
      subtitle: 'Only share with authorized LGU offices in production.',
      icon: Icons.ios_share_rounded,
      color: EcColors.emerald700,
      onClose: widget.onClose,
      primaryLabel: _copied ? 'Copied' : 'Copy case link',
      onPrimary: _copy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DetailMicroLabel('Case summary'),
                const SizedBox(height: 3),
                Text(
                  _shareText,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 3),
                Text(
                  'Includes case number, type and barangay only. No reporter identity.',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          for (final option in [
            (Icons.link_rounded, 'Copy case link', 'Sample link'),
            (Icons.sms_rounded, 'SMS to duty officer', 'Placeholder'),
            (Icons.chat_bubble_rounded, 'Messenger', 'Placeholder'),
            (Icons.print_rounded, 'Print case sheet', 'Browser print'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: DetailTap(
                onTap: () {
                  if (option.$2 == 'Copy case link') {
                    _copy();
                  } else {
                    widget.onSnack('${option.$2} is a design placeholder.');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Row(
                    children: [
                      DetailIconTile(
                        icon: option.$1,
                        color: EcColors.emerald700,
                        soft: EcColors.mint,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option.$2,
                          style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                        ),
                      ),
                      Text(
                        option.$3,
                        style: EcTheme.tiny.copyWith(fontSize: 9),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: EcColors.mutedSoft,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          const DetailBanner(
            tone: DetailBannerTone.warn,
            icon: Icons.lock_outline_rounded,
            message: 'This preview copies sample text only. It does not send a message.',
            compact: true,
          ),
        ],
      ),
    );
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _shareText));
    setState(() => _copied = true);
    widget.onSnack('Sample case summary copied.');
  }
}

// ---------------------------------------------------------------------------
// False report + assistance + flag dialogs
// ---------------------------------------------------------------------------

class _FalseReportDialog extends StatefulWidget {
  const _FalseReportDialog({
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final ValueChanged<String> onConfirm;
  final VoidCallback onCancel;

  @override
  State<_FalseReportDialog> createState() => _FalseReportDialogState();
}

class _FalseReportDialogState extends State<_FalseReportDialog> {
  static const _reasons = [
    'No emergency found at the location',
    'Duplicate of an existing case',
    'Prank or test submission',
    'Unsafe to verify',
  ];
  String _reason = _reasons.first;
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Abuse review',
      title: 'Flag as false report?',
      subtitle: 'This is a demo. No reporter penalty is applied.',
      icon: Icons.flag_rounded,
      color: EcColors.red700,
      danger: true,
      onClose: widget.onCancel,
      primaryLabel: 'Flag report',
      onPrimary: () => widget.onConfirm(_reason),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final reason in _reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: DetailTap(
                onTap: () => setState(() => _reason = reason),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                  decoration: BoxDecoration(
                    color: _reason == reason
                        ? EcColors.redSoft
                        : EcColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _reason == reason
                          ? EcColors.redLine
                          : EcColors.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _reason == reason
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 15,
                        color: _reason == reason
                            ? EcColors.red700
                            : EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          reason,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _reason == reason
                                ? EcColors.red700
                                : EcColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 5),
          TextField(
            controller: _note,
            maxLines: 2,
            style: EcTheme.small.copyWith(fontSize: 11),
            decoration: InputDecoration(
              hintText: 'Internal reason (optional)…',
              hintStyle: EcTheme.tiny.copyWith(fontSize: 10),
              filled: true,
              fillColor: EcColors.surface2,
              contentPadding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.red),
              ),
            ),
          ),
          const SizedBox(height: 9),
          const DetailBanner(
            tone: DetailBannerTone.warn,
            icon: Icons.balance_rounded,
            message: 'False-report review is a supervised workflow. This preview does not record a flag.',
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _AssistanceDialog extends StatefulWidget {
  const _AssistanceDialog({
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final ValueChanged<String> onConfirm;
  final VoidCallback onCancel;

  @override
  State<_AssistanceDialog> createState() => _AssistanceDialogState();
}

class _AssistanceDialogState extends State<_AssistanceDialog> {
  String _level = 'Provincial';

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Assistance',
      title: 'Request higher-level help',
      subtitle: 'This is a design placeholder. No request is transmitted.',
      icon: Icons.campaign_rounded,
      color: EcColors.violet,
      onClose: widget.onCancel,
      primaryLabel: 'Prepare request',
      onPrimary: () => widget.onConfirm(_level),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final level in ['Provincial', 'Regional', 'National'])
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: DetailTap(
                onTap: () => setState(() => _level = level),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                  decoration: BoxDecoration(
                    color: _level == level
                        ? EcColors.violetSoft
                        : EcColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _level == level
                          ? EcColors.violetLine
                          : EcColors.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _level == level
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 15,
                        color: _level == level
                            ? EcColors.violet
                            : EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$level assistance',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _level == level
                                ? EcColors.violet
                                : EcColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 7),
          const DetailBanner(
            tone: DetailBannerTone.info,
            icon: Icons.account_balance_rounded,
            message: 'In production this would open a pre-filled request with the case number and a supervisor approval step.',
          ),
        ],
      ),
    );
  }
}

class _FlagDialog extends StatefulWidget {
  const _FlagDialog({
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final EcReport report;
  final ValueChanged<String> onConfirm;
  final VoidCallback onCancel;

  @override
  State<_FlagDialog> createState() => _FlagDialogState();
}

class _FlagDialogState extends State<_FlagDialog> {
  static const _flags = [
    'Location needs verification',
    'Reporter follow-up needed',
    'Access or safety concern',
    'Privacy exposure risk',
  ];
  String _flag = _flags.first;

  @override
  Widget build(BuildContext context) {
    return _CaseDialog(
      eyebrow: 'Risk',
      title: 'Add a risk flag',
      subtitle: 'Flags help the desk notice something that needs review.',
      icon: Icons.gpp_maybe_rounded,
      color: EcColors.red700,
      onClose: widget.onCancel,
      primaryLabel: 'Add flag',
      onPrimary: () => widget.onConfirm(_flag),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final flag in _flags)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: DetailTap(
                onTap: () => setState(() => _flag = flag),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                  decoration: BoxDecoration(
                    color: _flag == flag ? EcColors.redSoft : EcColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _flag == flag
                          ? EcColors.redLine
                          : EcColors.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _flag == flag
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 15,
                        color: _flag == flag
                            ? EcColors.red700
                            : EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          flag,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _flag == flag
                                ? EcColors.red700
                                : EcColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          const DetailBanner(
            tone: DetailBannerTone.warn,
            icon: Icons.rule_rounded,
            message: 'Flags never block 911. They are advisory for the handling desk.',
            compact: true,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small shared pieces
// ---------------------------------------------------------------------------

class _OfficeDetailRow extends StatelessWidget {
  const _OfficeDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 78, child: DetailMicroLabel(label, fontSize: 9)),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              value,
              style: EcTheme.tiny.copyWith(
                fontSize: 10,
                height: 1.4,
                color: EcColors.inkSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaseFooter extends StatelessWidget {
  const _CaseFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .62),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          DetailIconTile(
            icon: Icons.add_location_alt_rounded,
            color: EcColors.emerald700,
            soft: EcColors.mint,
            size: 28,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'EmergenC for LGUs · Case detail preview · Sample data only',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 9.5,
                height: 1.3,
                color: EcColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'v0.2 · DEMO',
            style: EcTheme.tiny.copyWith(
              fontSize: 9,
              color: EcColors.mutedSoft,
              letterSpacing: .6,
            ),
          ),
        ],
      ),
    );
  }
}
