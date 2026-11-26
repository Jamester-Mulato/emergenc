import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/ec_colors.dart';
import 'inbox_actions.dart';
import 'inbox_detail_panel.dart';
import 'inbox_filters.dart';
import 'inbox_hero.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';
import 'inbox_queue.dart';

// ---------------------------------------------------------------------------
// LGU web Office Inbox
//
// Desktop-first queue + report file. The screen owns its own demo queue so it
// can be reviewed independently of the LGU shell, then dropped into the
// shell's content area. Narrow widths turn the report file into a full-height
// sheet instead of squeezing a third column.
// ---------------------------------------------------------------------------

class LguWebInboxScreen extends StatefulWidget {
  const LguWebInboxScreen({super.key});

  @override
  State<LguWebInboxScreen> createState() => _LguWebInboxScreenState();
}

class _LguWebInboxScreenState extends State<LguWebInboxScreen> {
  late final List<WebInboxReport> _reports;
  late final TextEditingController _search;
  late final FocusNode _searchFocus;
  late final FocusNode _rootFocus;

  WebInboxFilter _filter = const WebInboxFilter();
  WebDensity _density = WebDensity.comfortable;
  String? _selectedId;
  bool _loading = true;
  Timer? _bootTimer;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _reports = WebInboxSeed.reports();
    _selectedId = _reports.isEmpty ? null : _reports.first.id;
    _search = TextEditingController();
    _searchFocus = FocusNode(debugLabel: 'inbox-search');
    _rootFocus = FocusNode(debugLabel: 'inbox-root');
    _bootTimer = Timer(const Duration(milliseconds: 620), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _bootTimer?.cancel();
    _refreshTimer?.cancel();
    _search.dispose();
    _searchFocus.dispose();
    _rootFocus.dispose();
    super.dispose();
  }

  List<WebInboxReport> get _visible => _filter.apply(_reports);

  WebQueueStats get _stats => WebQueueStats.of(_reports);

  WebInboxReport? get _selected {
    for (final report in _reports) {
      if (report.id == _selectedId) return report;
    }
    return null;
  }

  WebInboxReport? _byId(String id) {
    for (final report in _reports) {
      if (report.id == id) return report;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: InboxPalette.page,
      child: Focus(
        focusNode: _rootFocus,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= 990 && constraints.maxHeight >= 820;
            final visible = _visible;
            final stats = _stats;
            if (wide) {
              return _wideLayout(
                context,
                visible: visible,
                stats: stats,
                width: constraints.maxWidth,
              );
            }
            return _narrowLayout(context, visible: visible, stats: stats);
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Wide layout
  // -------------------------------------------------------------------------

  Widget _wideLayout(
    BuildContext context, {
    required List<WebInboxReport> visible,
    required WebQueueStats stats,
    required double width,
  }) {
    final detailWidth = width >= 1120 ? 414.0 : 374.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfficeTopBar(
            stats: stats,
            onCall911: _call911,
            onOpenPrivacy: _showPrivacySheet,
          ),
          const SizedBox(height: 9),
          InboxQueueHero(
            stats: stats,
            office: 'BFP Cabadbaran Fire Station',
            deskLabel: 'Fire & Rescue · Office desk',
            onAcknowledgeNext: _acknowledgeNext,
            onCall911: _call911,
            onLogCall: _logCallerReport,
            onOpenSla: _showSlaSheet,
          ),
          const SizedBox(height: 9),
          InboxFilterBar(
            controller: _search,
            focusNode: _searchFocus,
            filter: _filter,
            stats: stats,
            resultCount: visible.length,
            totalCount: _reports.length,
            density: _density,
            onChanged: _setFilter,
            onPreset: _applyPreset,
            onDensityChanged: (value) => setState(() => _density = value),
            onClear: _clearFilters,
            onExport: _exportQueue,
            onNewReport: _newReport,
          ),
          const SizedBox(height: 9),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: InboxQueuePanel(
                    reports: visible,
                    totalReports: _reports.length,
                    selectedId: _selectedId,
                    loading: _loading,
                    filter: _filter,
                    stats: stats,
                    density: _density,
                    onSelect: (report) => _select(report, openSheet: false),
                    onAcknowledge: _acknowledge,
                    onEscalate: _escalate,
                    onClearFilters: _clearFilters,
                    onRefresh: _refresh,
                    onOpenSla: _showSlaSheet,
                    onSelectNext: _selectNext,
                  ),
                ),
                const SizedBox(width: 11),
                SizedBox(
                  width: detailWidth,
                  child: InboxDetailPanel(
                    report: _selected,
                    onClose: () => setState(() => _selectedId = null),
                    onAcknowledge: _acknowledgeSelected,
                    onEscalate: _escalateSelected,
                    onResolve: _resolveSelected,
                    onAssign: _assignSelected,
                    onReply: _replySelected,
                    onMore: _handleMore,
                    onOpen911: _call911,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _DemoPrivacyNote(compact: true, onOpenPrivacy: _showPrivacySheet),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Narrow layout
  // -------------------------------------------------------------------------

  Widget _narrowLayout(
    BuildContext context, {
    required List<WebInboxReport> visible,
    required WebQueueStats stats,
  }) {
    return ScrollConfiguration(
      behavior: const MaterialScrollBehavior().copyWith(
        scrollbars: true,
        overscroll: false,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OfficeTopBar(
              stats: stats,
              narrow: true,
              onCall911: _call911,
              onOpenPrivacy: _showPrivacySheet,
            ),
            const SizedBox(height: 9),
            InboxQueueHero(
              stats: stats,
              office: 'BFP Cabadbaran Fire Station',
              deskLabel: 'Fire & Rescue · Office desk',
              onAcknowledgeNext: _acknowledgeNext,
              onCall911: _call911,
              onLogCall: _logCallerReport,
              onOpenSla: _showSlaSheet,
            ),
            const SizedBox(height: 9),
            InboxFilterBar(
              controller: _search,
              focusNode: _searchFocus,
              filter: _filter,
              stats: stats,
              resultCount: visible.length,
              totalCount: _reports.length,
              density: _density,
              onChanged: _setFilter,
              onPreset: _applyPreset,
              onDensityChanged: (value) => setState(() => _density = value),
              onClear: _clearFilters,
              onExport: _exportQueue,
              onNewReport: _newReport,
            ),
            const SizedBox(height: 9),
            InboxQueuePanel(
              reports: visible,
              totalReports: _reports.length,
              selectedId: _selectedId,
              loading: _loading,
              filter: _filter,
              stats: stats,
              density: _density,
              onSelect: (report) => _select(report, openSheet: true),
              onAcknowledge: _acknowledge,
              onEscalate: _escalate,
              onClearFilters: _clearFilters,
              onRefresh: _refresh,
              onOpenSla: _showSlaSheet,
              onSelectNext: _selectNext,
              fill: false,
            ),
            const SizedBox(height: 9),
            _PhoneDetailHint(
              report: _selected,
              onOpen: _selected == null
                  ? null
                  : () => _openDetailSheet(_selected!.id),
            ),
            const SizedBox(height: 9),
            _DemoPrivacyNote(compact: false, onOpenPrivacy: _showPrivacySheet),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Keyboard
  // -------------------------------------------------------------------------

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final primary = keyboard.isControlPressed || keyboard.isMetaPressed;

    if (primary && key == LogicalKeyboardKey.keyK) {
      _searchFocus.requestFocus();
      return KeyEventResult.handled;
    }
    if (_searchFocus.hasFocus) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.slash) {
      _searchFocus.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyJ) {
      _moveSelection(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyK) {
      _moveSelection(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyA) {
      final report = _selected;
      if (report != null) _acknowledge(report);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_selectedId != null) setState(() => _selectedId = null);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _moveSelection(int direction) {
    final visible = _visible;
    if (visible.isEmpty) return;
    var index = visible.indexWhere((report) => report.id == _selectedId);
    if (index < 0) index = 0;
    final next = (index + direction).clamp(0, visible.length - 1);
    setState(() {
      visible[next].unread = false;
      _selectedId = visible[next].id;
    });
  }

  void _selectNext() {
    final visible = _visible;
    if (visible.isEmpty) return;
    var index = visible.indexWhere((report) => report.id == _selectedId);
    if (index < 0) index = -1;
    final next = visible[(index + 1) % visible.length];
    _select(next, openSheet: false);
  }

  // -------------------------------------------------------------------------
  // Queue state
  // -------------------------------------------------------------------------

  void _setFilter(WebInboxFilter value) {
    setState(() {
      _filter = value;
      final visible = value.apply(_reports);
      if (_selectedId == null && visible.isNotEmpty) {
        _selectedId = visible.first.id;
      } else if (_selectedId != null &&
          !visible.any((report) => report.id == _selectedId)) {
        _selectedId = visible.isEmpty ? null : visible.first.id;
      }
    });
  }

  void _clearFilters() {
    _search.clear();
    setState(() {
      _filter = WebInboxFilter(sort: _filter.sort);
    });
  }

  void _applyPreset(WebInboxPreset preset) {
    final value = switch (preset) {
      WebInboxPreset.nextUp => const WebInboxFilter(
        tab: WebTab.fresh,
        sort: WebSort.priority,
      ),
      WebInboxPreset.criticalNow => const WebInboxFilter(
        priority: WebPriority.critical,
        sort: WebSort.priority,
      ),
      WebInboxPreset.slaRisk => const WebInboxFilter(
        tab: WebTab.fresh,
        sort: WebSort.sla,
      ),
      WebInboxPreset.restricted => const WebInboxFilter(
        cluster: WebCluster.welfare,
        sort: WebSort.newest,
      ),
      WebInboxPreset.closedToday => const WebInboxFilter(
        tab: WebTab.resolved,
        sort: WebSort.newest,
      ),
    };
    _search.clear();
    _setFilter(value);
    showInboxToast(
      context,
      InboxToastData(
        title: '${preset.label} applied',
        message: preset.caption,
        tone: InboxToastTone.info,
        icon: preset.icon,
      ),
    );
  }

  void _refresh() {
    _refreshTimer?.cancel();
    setState(() => _loading = true);
    _refreshTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() => _loading = false);
        showInboxToast(
          context,
          const InboxToastData(
            title: 'Queue refreshed',
            message: 'Sample reports only. No live feed is connected.',
            tone: InboxToastTone.info,
            icon: Icons.refresh_rounded,
          ),
        );
      }
    });
  }

  void _select(WebInboxReport report, {required bool openSheet}) {
    setState(() {
      report.unread = false;
      _selectedId = report.id;
    });
    if (openSheet) _openDetailSheet(report.id);
  }

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  void _acknowledge(WebInboxReport report) {
    if (!report.isFresh) {
      setState(() {
        report.unread = false;
        _selectedId = report.id;
      });
      return;
    }
    setState(() {
      report.markAcknowledged();
      _selectedId = report.id;
    });
    showInboxToast(
      context,
      InboxToastData(
        title: '${report.id} acknowledged',
        message: 'The resident would now see that the BFP desk owns the next step. Demo action.',
        tone: InboxToastTone.success,
        icon: Icons.mark_email_read_rounded,
      ),
    );
  }

  Future<void> _acknowledgeSelected() async {
    final report = _selected;
    if (report == null) return;
    _acknowledge(report);
  }

  void _acknowledgeNext() {
    final visible = _visible;
    WebInboxReport? next;
    for (final report in visible) {
      if (report.isFresh) {
        next = report;
        break;
      }
    }
    if (next == null) {
      showInboxToast(
        context,
        const InboxToastData(
          title: 'Nothing waiting',
          message: 'Every report in this view has already been acknowledged.',
          tone: InboxToastTone.info,
          icon: Icons.task_alt_rounded,
        ),
      );
      return;
    }
    _acknowledge(next);
    _select(next, openSheet: false);
  }

  Future<void> _escalate(WebInboxReport report) async {
    final result = await showInboxEscalateDialog(context, report: report);
    if (result == null || !mounted) return;
    setState(() {
      report.markEscalated(result.reason);
      _selectedId = report.id;
    });
    showInboxToast(
      context,
      InboxToastData(
        title: 'Escalated to ${result.office}',
        message: 'Reason recorded in the timeline. Demo action only.',
        tone: InboxToastTone.danger,
        icon: Icons.escalator_warning_rounded,
      ),
    );
  }

  Future<void> _escalateSelected() async {
    final report = _selected;
    if (report == null) return;
    await _escalate(report);
  }

  Future<void> _resolve(WebInboxReport report) async {
    final result = await showInboxResolveDialog(context, report: report);
    if (result == null || !mounted) return;
    setState(() {
      report.markResolved(
        result.note.isEmpty
            ? result.outcome
            : '${result.outcome}. ${result.note}',
      );
      _selectedId = report.id;
    });
    showInboxToast(
      context,
      InboxToastData(
        title: '${report.id} resolved',
        message: 'A resident-visible closure was added. Demo action only.',
        tone: InboxToastTone.success,
        icon: Icons.task_alt_rounded,
      ),
    );
  }

  Future<void> _resolveSelected() async {
    final report = _selected;
    if (report == null) return;
    await _resolve(report);
  }

  Future<void> _assign(WebInboxReport report) async {
    final office = await showInboxAssignSheet(context, report: report);
    if (office == null || !mounted) return;
    setState(() {
      report.assign(office);
      _selectedId = report.id;
    });
    showInboxToast(
      context,
      InboxToastData(
        title: 'Assigned to $office',
        message: 'The routing chain now shows the new owner. Demo action.',
        tone: InboxToastTone.info,
        icon: Icons.person_add_alt_1_rounded,
      ),
    );
  }

  Future<void> _assignSelected() async {
    final report = _selected;
    if (report == null) return;
    await _assign(report);
  }

  void _replySelected(String text) {
    final report = _selected;
    if (report == null) return;
    setState(() => report.addReply(text));
    showInboxToast(
      context,
      const InboxToastData(
        title: 'Update added',
        message: 'The reply is visible to the reporter in this demo.',
        tone: InboxToastTone.success,
        icon: Icons.chat_bubble_rounded,
      ),
    );
  }

  Future<void> _handleMore(InboxMoreAction action) async {
    final report = _selected;
    switch (action) {
      case InboxMoreAction.assign:
        if (report != null) await _assign(report);
      case InboxMoreAction.copyId:
        if (report != null) {
          await Clipboard.setData(ClipboardData(text: report.id));
          if (!mounted) return;
          showInboxToast(
            context,
            InboxToastData(
              title: 'Report ID copied',
              message: report.id,
              tone: InboxToastTone.info,
              icon: Icons.content_copy_rounded,
            ),
          );
        }
      case InboxMoreAction.privacy:
        _showPrivacySheet();
      case InboxMoreAction.call911:
        _call911();
      case InboxMoreAction.merge:
        showInboxToast(
          context,
          const InboxToastData(
            title: 'Merge is a demo placeholder',
            message: 'Duplicate detection would be configured by the LGU routing matrix.',
            tone: InboxToastTone.warning,
            icon: Icons.merge_rounded,
          ),
        );
      case InboxMoreAction.mute:
        showInboxToast(
          context,
          const InboxToastData(
            title: 'Thread muted for this session',
            message: 'Demo only. No notification settings were changed.',
            tone: InboxToastTone.info,
            icon: Icons.notifications_off_outlined,
          ),
        );
    }
  }

  // -------------------------------------------------------------------------
  // Secondary surfaces
  // -------------------------------------------------------------------------

  Future<void> _openDetailSheet(String id) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: EcColors.deepOverlay.withValues(alpha: .30),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final report = _byId(id);
            if (report == null) return const SizedBox.shrink();
            final height = MediaQuery.sizeOf(sheetContext).height * .94;
            return Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
              child: SizedBox(
                height: height,
                child: InboxDetailPanel(
                  report: report,
                  isSheet: true,
                  onClose: () => Navigator.of(sheetContext).pop(),
                  onAcknowledge: () {
                    _acknowledge(report);
                    setSheetState(() {});
                  },
                  onEscalate: () async {
                    await _escalate(report);
                    if (mounted) setSheetState(() {});
                  },
                  onResolve: () async {
                    await _resolve(report);
                    if (mounted) setSheetState(() {});
                  },
                  onAssign: () async {
                    await _assign(report);
                    if (mounted) setSheetState(() {});
                  },
                  onReply: (text) {
                    setState(() => report.addReply(text));
                    setSheetState(() {});
                    showInboxToast(
                      context,
                      const InboxToastData(
                        title: 'Update added',
                        message: 'The reply is visible to the reporter in this demo.',
                        tone: InboxToastTone.success,
                        icon: Icons.chat_bubble_rounded,
                      ),
                    );
                  },
                  onMore: (action) async {
                    setState(() => _selectedId = report.id);
                    await _handleMore(action);
                    if (mounted) setSheetState(() {});
                  },
                  onOpen911: _call911,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _call911() => showInbox911Dialog(context);

  void _logCallerReport() {
    showInboxToast(
      context,
      const InboxToastData(
        title: 'Operator intake lives beside this inbox',
        message: 'The LGU shell opens a caller-assisted intake screen. This demo keeps the queue untouched.',
        tone: InboxToastTone.info,
        icon: Icons.phone_in_talk_rounded,
      ),
    );
  }

  void _newReport() {
    showInboxToast(
      context,
      const InboxToastData(
        title: 'New report is a demo placeholder',
        message: 'A real office would log a caller-assisted report. Sample data is unchanged.',
        tone: InboxToastTone.info,
        icon: Icons.add_comment_rounded,
      ),
    );
  }

  void _exportQueue() {
    showInboxToast(
      context,
      const InboxToastData(
        title: 'Export prepared (demo)',
        message: 'A CSV would include only the columns this office is allowed to see. No file was written.',
        tone: InboxToastTone.info,
        icon: Icons.ios_share_rounded,
      ),
    );
  }

  Future<void> _showSlaSheet() {
    final rows = <_SlaRowData>[
      _SlaRowData(
        cluster: WebCluster.fire,
        target: '5 min',
        backup: 'CDRRMO Cabadbaran',
        note: 'Immediate danger to life or property',
      ),
      _SlaRowData(
        cluster: WebCluster.medical,
        target: '12 min',
        backup: 'RHU Cabadbaran',
        note: 'Caller-assisted and app reports',
      ),
      _SlaRowData(
        cluster: WebCluster.road,
        target: '15 min',
        backup: 'Traffic Management',
        note: 'Hazards that can block a lane',
      ),
      _SlaRowData(
        cluster: WebCluster.disaster,
        target: '15 min',
        backup: 'Barangay DRRM',
        note: 'Water, wind and evacuation signals',
      ),
      _SlaRowData(
        cluster: WebCluster.peace,
        target: '20 min',
        backup: 'Barangay Peacekeepers',
        note: 'Prevention and suspicious activity',
      ),
      _SlaRowData(
        cluster: WebCluster.welfare,
        target: '10 min',
        backup: 'PNP Women & Children Desk',
        note: 'Restricted cases, quiet response',
      ),
    ];
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: EcColors.deepOverlay.withValues(alpha: .28),
      builder: (context) {
        return Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: EcColors.hairline),
            boxShadow: InboxShadows.floating,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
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
                      InboxIconTile(
                        icon: Icons.timer_outlined,
                        size: 40,
                        color: EcColors.amber800,
                        soft: EcColors.amberSoft,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Acknowledgment rules',
                              style: InboxText.heading.copyWith(fontSize: 19),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Set by the LGU routing matrix · sample values',
                              style: InboxText.tiny.copyWith(fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                      const InboxDemoChip(label: 'Sample'),
                    ],
                  ),
                  const SizedBox(height: 13),
                  InboxNotice(
                    title: '911 is always first.',
                    message: 'These clocks start when a report reaches the office inbox. They never delay a 911 call for a life-threatening emergency.',
                    icon: Icons.emergency_share_rounded,
                    color: EcColors.sosDeep,
                    soft: EcColors.sosSoft,
                    border: EcColors.sosLine,
                  ),
                  const SizedBox(height: 10),
                  for (final row in rows)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: EcColors.hairline),
                      ),
                      child: Row(
                        children: [
                          InboxIconTile(
                            icon: row.cluster.icon,
                            size: 30,
                            color: row.cluster.color,
                            soft: row.cluster.soft,
                            radius: 9,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.cluster.label,
                                  style: InboxText.bodyStrong.copyWith(
                                    fontSize: 10.5,
                                  ),
                                ),
                                Text(
                                  '${row.note} · backup: ${row.backup}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: InboxText.tiny.copyWith(fontSize: 9.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: EcColors.amberSoft,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: EcColors.amberLine),
                            ),
                            child: Text(
                              row.target,
                              style: InboxText.labelStrong.copyWith(
                                fontSize: 9,
                                color: EcColors.amber800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.science_outlined,
                        size: 12,
                        color: EcColors.muted2,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Demo sheet. Timers would be configured by each LGU, not by this app.',
                          style: InboxText.tiny.copyWith(fontSize: 9.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPrivacySheet() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: EcColors.deepOverlay.withValues(alpha: .28),
      builder: (context) {
        return Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: EcColors.hairline),
            boxShadow: InboxShadows.floating,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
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
                    InboxIconTile(
                      icon: Icons.shield_outlined,
                      size: 40,
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Privacy in this inbox',
                            style: InboxText.heading.copyWith(fontSize: 19),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'How the demo handles resident data',
                            style: InboxText.tiny.copyWith(fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                _PrivacyPoint(
                  icon: Icons.visibility_off_outlined,
                  title: 'Anonymous by default',
                  body: 'The queue shows an alias, not a name. Contact details are only visible to the assigned desk when the reporter chose to share them.',
                  color: EcColors.emerald700,
                  soft: EcColors.mint,
                ),
                _PrivacyPoint(
                  icon: Icons.lock_outline_rounded,
                  title: 'Restricted welfare cases',
                  body: 'Welfare and protection cases are limited to CSWDO and the PNP Women & Children Desk. Access is logged and the shared queue sees a redacted card.',
                  color: EcColors.violet,
                  soft: EcColors.violetSoft,
                ),
                _PrivacyPoint(
                  icon: Icons.location_off_outlined,
                  title: 'Approximate pins',
                  body: 'The map is a stylised barangay sketch. Exact coordinates are withheld in the queue and shown only inside an authorized case file.',
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                ),
                _PrivacyPoint(
                  icon: Icons.science_outlined,
                  title: 'Sample data only',
                  body: 'Every name, timer, office and location here is demo material. No real resident, dispatcher or LGU record is represented.',
                  color: EcColors.amber800,
                  soft: EcColors.amberSoft,
                ),
                const SizedBox(height: 4),
                InboxButton(
                  label: 'Back to the queue',
                  icon: Icons.arrow_back_rounded,
                  tone: InboxButtonTone.primary,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Screen chrome
// ---------------------------------------------------------------------------

class _OfficeTopBar extends StatelessWidget {
  const _OfficeTopBar({
    required this.stats,
    required this.onCall911,
    required this.onOpenPrivacy,
    this.narrow = false,
  });

  final WebQueueStats stats;
  final VoidCallback onCall911;
  final VoidCallback onOpenPrivacy;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final crumbs = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: EcColors.mint,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: EcColors.emerald100),
          ),
          child: const Icon(
            Icons.inbox_rounded,
            size: 14,
            color: EcColors.emerald700,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (narrow)
                Text(
                  'OFFICE INBOX',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InboxText.label.copyWith(
                    fontSize: 9.5,
                    letterSpacing: .8,
                    color: EcColors.emerald700,
                  ),
                )
              else
                Row(
                  children: [
                    Text(
                      'OPERATIONS',
                      style: InboxText.label.copyWith(
                        fontSize: 9.5,
                        letterSpacing: .8,
                        color: EcColors.muted2,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 10,
                        color: EcColors.muted2,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        'OFFICE INBOX',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InboxText.label.copyWith(
                          fontSize: 9.5,
                          letterSpacing: .8,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                  ],
                ),
              Text(
                'BFP Cabadbaran Fire Station',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InboxText.labelStrong.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ],
    );
    final status = Wrap(
      spacing: 5,
      runSpacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: EcColors.mint,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: EcColors.emerald100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const InboxLiveDot(size: 5),
              const SizedBox(width: 4),
              Text(
                'Desk open · 24/7',
                style: InboxText.label.copyWith(
                  fontSize: 9.5,
                  color: EcColors.emerald700,
                ),
              ),
            ],
          ),
        ),
        InboxPill(
          label: webTodayLabel(),
          icon: Icons.calendar_today_outlined,
          color: EcColors.muted,
          soft: EcColors.canvasAlt,
          border: EcColors.hairline,
          fontSize: 9.5,
        ),
        if (!narrow)
          InboxPill(
            label: '${stats.criticalOpen} critical open',
            icon: Icons.priority_high_rounded,
            color: stats.criticalOpen > 0
                ? EcColors.red700
                : EcColors.emerald700,
            soft: stats.criticalOpen > 0 ? EcColors.redSoft : EcColors.mint,
            border: stats.criticalOpen > 0
                ? EcColors.redLine
                : EcColors.emerald200,
            fontSize: 9.5,
          ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InboxIconButton(
          icon: Icons.shield_outlined,
          tooltip: 'Privacy in this inbox',
          size: 32,
          iconSize: 15,
          onPressed: onOpenPrivacy,
        ),
        const SizedBox(width: 5),
        InboxButton(
          label: '911 first',
          icon: Icons.call_rounded,
          tone: InboxButtonTone.danger,
          height: 32,
          fontSize: 9.5,
          onPressed: onCall911,
        ),
        const SizedBox(width: 7),
        const InboxAvatar(
          label: 'JD',
          size: 30,
          ring: true,
          color: EcColors.emerald700,
          soft: EcColors.emerald100,
        ),
      ],
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: crumbs),
              actions,
            ],
          ),
          const SizedBox(height: 7),
          status,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: crumbs),
        status,
        const SizedBox(width: 9),
        actions,
      ],
    );
  }
}

class _DemoPrivacyNote extends StatelessWidget {
  const _DemoPrivacyNote({required this.compact, required this.onOpenPrivacy});

  final bool compact;
  final VoidCallback onOpenPrivacy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 5 : 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 11,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              compact
                  ? 'Demo data only · sample reports, timers and offices · 911 is the first line for anything life-threatening'
                  : 'Demo only. Every report, timer and office here is sample material. No real resident data is shown. 911 remains the first line for life-threatening emergencies.',
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: InboxText.tiny.copyWith(
                fontSize: compact ? 9 : 9,
                height: 1.4,
                color: EcColors.muted,
              ),
            ),
          ),
          if (compact) ...[
            const SizedBox(width: 6),
            InboxPressable(
              onTap: onOpenPrivacy,
              child: Text(
                'Privacy',
                style: InboxText.label.copyWith(
                  fontSize: 9,
                  color: EcColors.emerald700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhoneDetailHint extends StatelessWidget {
  const _PhoneDetailHint({required this.report, required this.onOpen});

  final WebInboxReport? report;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final report = this.report;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
        boxShadow: InboxShadows.card,
      ),
      child: Row(
        children: [
          InboxIconTile(
            icon: report?.cluster.icon ?? Icons.description_outlined,
            size: 34,
            color: report?.cluster.color ?? EcColors.emerald700,
            soft: report?.cluster.soft ?? EcColors.mint,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report == null
                      ? 'Open a report file'
                      : 'Continue with ${report.id}',
                  style: InboxText.labelStrong.copyWith(fontSize: 10),
                ),
                Text(
                  report == null
                      ? 'Tap any card to open the full file as a sheet.'
                      : '${report.title} · ${report.place}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InboxText.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InboxButton(
            label: 'Open file',
            icon: Icons.open_in_new_rounded,
            tone: InboxButtonTone.soft,
            height: 30,
            fontSize: 9,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InboxIconTile(
            icon: icon,
            size: 32,
            color: color,
            soft: soft,
            radius: 9,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: InboxText.labelStrong.copyWith(
                    fontSize: 10,
                    color: color,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  body,
                  style: InboxText.tiny.copyWith(fontSize: 9, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlaRowData {
  const _SlaRowData({
    required this.cluster,
    required this.target,
    required this.backup,
    required this.note,
  });

  final WebCluster cluster;
  final String target;
  final String backup;
  final String note;
}
