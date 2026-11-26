import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack;
import 'report_flow.dart';
import 'reports/reports_feed.dart';
import 'reports/reports_header.dart';
import 'reports/reports_insights.dart';
import 'reports/reports_models.dart';
import 'reports/reports_sheets.dart';
import 'reports/reports_widgets.dart';
import 'tracking_screen.dart';

class CitizenReportsScreen extends StatefulWidget {
  const CitizenReportsScreen({super.key});

  @override
  State<CitizenReportsScreen> createState() => _CitizenReportsScreenState();
}

class _CitizenReportsScreenState extends State<CitizenReportsScreen> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ScrollController _scroll = ScrollController();

  ReportFilters _filters = const ReportFilters();
  final ReportInsightRange _range = ReportInsightRange.week;
  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final all = state.reports;
    final metrics = ReportMetrics.from(all);
    final visible = all.where(_filters.matches).toList()
      ..sort(_filters.compare);
    final groups = groupReports(visible);
    final filtered = !_filters.isDefault;

    return ListView(
      controller: _scroll,
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        118,
      ),
      children: [
        ReportsTopBar(
          total: metrics.total,
          active: metrics.active,
          resolved: metrics.resolved,
          onExport: () => showReportsExportSheet(context, total: metrics.total),
          onFilter: () => _openFilters(context),
        ),
        const SizedBox(height: 14),
        EcReveal(
          child: ReportsHero(
            metrics: metrics,
            range: _range,
            onReport: () => _openReport(context),
            onFilter: () => _openFilters(context),
          ),
        ),
        if (state.disasterMode) ...[
          const SizedBox(height: 10),
          const ReportsDisasterNote(active: true),
        ],
        const SizedBox(height: 16),
        EcReveal(index: 1, child: ReportsInsights(metrics: metrics)),
        const SizedBox(height: 19),
        ReportsSectionTitle(
          eyebrow: 'All requests',
          title: 'Your medical requests',
          subtitle: 'Tap a card to see the ambulance and hospital updates.',
          trailing: EcPill(
            label: filtered
                ? '${visible.length} shown'
                : '${metrics.total} total',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            fontSize: 10.5,
            dot: true,
          ),
          bottom: 10,
        ),
        ReportsResultBar(
          visible: visible.length,
          total: metrics.total,
          onClear: _clearFilters,
        ),
        const SizedBox(height: 7),
        ReportsSearchRow(
          controller: _search,
          focusNode: _searchFocus,
          onChanged: (value) =>
              setState(() => _filters = _filters.copyWith(query: value)),
          onFilter: () => _openFilters(context),
          onSort: () => _openSort(context),
          filterCount: _filters.activeCount,
          sortLabel: _filters.sort.label,
        ),
        const SizedBox(height: 8),
        ReportsStatusChips(
          selected: _filters.status,
          onChanged: (value) =>
              setState(() => _filters = _filters.copyWith(status: value)),
        ),
        if (_filters.activeCount > 0) ...[
          const SizedBox(height: 7),
          ReportsActiveFilters(
            filters: _filters,
            onClear: _clearFilters,
            onEdit: () => _openFilters(context),
          ),
        ],
        if (_filters.query.trim().isNotEmpty) ...[
          const SizedBox(height: 7),
          ReportsSearchSummary(
            query: _filters.query.trim(),
            onClear: () {
              _search.clear();
              setState(() => _filters = _filters.copyWith(query: ''));
            },
          ),
        ],
        const SizedBox(height: 10),
        if (visible.isEmpty)
          ReportsFeedEmpty(
            filtered: filtered,
            onClear: _clearFilters,
            onReport: () => _openReport(context),
          )
        else
          ReportsGroupedFeed(
            groups: groups,
            onTrack: (report) => _openTracking(context, report),
            onMenu: (report) => _openMenu(context, report),
            onUpdate: (report) => _openUpdate(context, report),
          ),
        const SizedBox(height: 16),
        ReportsFeedFooter(total: metrics.total),
      ],
    );
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filters = const ReportFilters());
  }

  Future<void> _openFilters(BuildContext context) async {
    final result = await showReportsFilterSheet(context, filters: _filters);
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    if (result.query.trim().isEmpty) _search.clear();
  }

  Future<void> _openSort(BuildContext context) async {
    final result = await showReportsSortSheet(context, sort: _filters.sort);
    if (result == null || !mounted) return;
    setState(() => _filters = _filters.copyWith(sort: result));
  }

  Future<void> _openMenu(BuildContext context, EcReport report) async {
    await showReportMenuSheet(
      context,
      report: report,
      onTrack: () => _openTracking(context, report),
      onUpdate: () => _openUpdate(context, report),
    );
  }

  Future<void> _openUpdate(BuildContext context, EcReport report) async {
    final text = await showReportUpdateSheet(context, report: report);
    if (text == null || !mounted) return;
    EcScope.of(this.context).addUpdate(report, text);
    ecSnack(this.context, 'Update saved to ${report.id}.');
  }

  void _openTracking(BuildContext context, EcReport report) {
    _push(context, TrackingScreen(report: report));
  }

  void _openReport(BuildContext context) {
    _push(context, const ReportFlowScreen());
  }

  void _push(BuildContext context, Widget screen) {
    EcHaptics.tap();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
