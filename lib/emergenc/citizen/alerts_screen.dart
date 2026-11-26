import 'package:flutter/material.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack;
import 'alerts/alerts_header.dart';
import 'alerts/alerts_map.dart';
import 'alerts/alerts_models.dart';
import 'alerts/alerts_panels.dart';
import 'alerts/alerts_sheets.dart';
import 'alerts/alerts_widgets.dart';
import 'report_flow.dart';

class CitizenAlertsScreen extends StatefulWidget {
  const CitizenAlertsScreen({super.key});

  @override
  State<CitizenAlertsScreen> createState() => _CitizenAlertsScreenState();
}

class _CitizenAlertsScreenState extends State<CitizenAlertsScreen> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();

  AlertsFilter _filter = AlertsFilter.all;
  AlertsSort _sort = AlertsSort.newest;
  AlertFilterDraft _draft = AlertFilterDraft();
  final Set<String> _saved = {'ADV-2409'};
  final Set<String> _read = {};

  bool _officialPush = true;
  bool _nearbyPush = true;
  bool _quietHours = false;
  bool _criticalAlways = true;
  bool _sound = true;
  bool _locationSharing = true;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<AlertItem> get _visibleOfficial {
    final q = _search.text.trim().toLowerCase();
    final items = AlertsSample.official.where((alert) {
      if (_filter == AlertsFilter.nearby) return false;
      if (_filter == AlertsFilter.saved && !_saved.contains(alert.id)) {
        return false;
      }
      if (_draft.levels.isNotEmpty && !_draft.levels.contains(alert.level)) {
        return false;
      }
      if (_draft.sources.isNotEmpty && !_draft.sources.contains(alert.source)) {
        return false;
      }
      if (_draft.officialOnly && !alert.official) return false;
      if (_draft.savedOnly && !_saved.contains(alert.id)) return false;
      if (_draft.unreadOnly && _read.contains(alert.id)) return false;
      if (q.isEmpty) return true;
      return alert.title.toLowerCase().contains(q) ||
          alert.summary.toLowerCase().contains(q) ||
          alert.location.toLowerCase().contains(q) ||
          alert.source.short.toLowerCase().contains(q);
    }).toList();

    items.sort((a, b) {
      switch (_sort) {
        case AlertsSort.newest:
          return a.id.compareTo(b.id) * -1;
        case AlertsSort.severity:
          return b.level.index.compareTo(a.level.index);
        case AlertsSort.nearest:
          return a.location.compareTo(b.location);
      }
    });
    return items;
  }

  int get _unread =>
      AlertsSample.official.where((alert) => !_read.contains(alert.id)).length;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final official = _visibleOfficial;
    final featured = official.isNotEmpty ? official.first : null;
    final rest = official.length > 1 ? official.sublist(1) : <AlertItem>[];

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
        AlertsTopBar(
          unread: _unread,
          onPreferences: () => _openNotificationSettings(context),
        ),
        const SizedBox(height: 14),
        EcReveal(
          child: AlertsCityWatchHero(
            level: AlertLevel.watch,
            onAdvisories: _focusFeed,
            onMap: _scrollToMap,
          ),
        ),
        if (state.disasterMode) ...[
          const SizedBox(height: 10),
          _DisasterAlertBanner(onOpen: () => showAlertSourcesSheet(context)),
        ],
        const SizedBox(height: 16),
        AlertsFilterChips(
          selected: _filter,
          onChanged: (filter) {
            setState(() => _filter = filter);
          },
          counts: {
            AlertsFilter.all: AlertsSample.official.length,
            AlertsFilter.official: AlertsSample.official
                .where((a) => a.official)
                .length,
            AlertsFilter.nearby: AlertsSample.nearby.length,
            AlertsFilter.saved: _saved.length,
          },
        ),
        const SizedBox(height: 8),
        AlertsSearchBar(
          controller: _search,
          onChanged: (_) => setState(() {}),
          onFilter: () => _openFilters(context),
          filterCount: _draft.activeCount,
        ),
        if (_draft.activeCount > 0) ...[
          const SizedBox(height: 7),
          _DraftFilterStrip(
            draft: _draft,
            onClear: () => setState(() => _draft = AlertFilterDraft()),
            onEdit: () => _openFilters(context),
          ),
        ],
        if (_filter != AlertsFilter.nearby) ...[
          const SizedBox(height: 17),
          AlertsSectionTitle(
            eyebrow: 'Verified sources',
            title: 'Official advisories',
            subtitle: 'LGU desks, PAGASA and NDRRMC relayed by CDRRMO.',
            trailing: EcPill(
              label: '${official.length} active',
              color: EcColors.emerald700,
              soft: EcColors.mint,
              fontSize: 10.5,
              dot: true,
            ),
            bottom: 8,
          ),
          if (featured == null)
            _EmptyAlerts(
              onClear: () {
                _search.clear();
                setState(() {
                  _draft = AlertFilterDraft();
                  _filter = AlertsFilter.all;
                });
              },
            )
          else ...[
            AlertsFeaturedCard(
              alert: featured,
              onTap: () => _openAdvisory(context, featured),
              onAction: () {
                _markRead(featured.id);
                ecSnack(
                  context,
                  'Demo action: ${featured.action ?? 'follow the advisory'}.',
                );
              },
            ),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: 7),
              for (var i = 0; i < rest.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == rest.length - 1 ? 0 : 6,
                  ),
                  child: AlertsCard(
                    alert: rest[i],
                    onTap: () => _openAdvisory(context, rest[i]),
                    onSave: () => _toggleSaved(rest[i]),
                  ),
                ),
            ],
          ],
          const SizedBox(height: 9),
          Row(
            children: [
              AlertsLevelLegend(),
              const Spacer(),
              EcPressable(
                onTap: _cycleSort,
                child: Row(
                  children: [
                    const Icon(
                      Icons.swap_vert_rounded,
                      size: 13,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      _sort.label,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.emerald700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (_filter != AlertsFilter.official) ...[
          const SizedBox(height: 19),
          AlertsMapPanel(
            onOpenIncident: (alert) => showNearbyAlertSheet(
              context,
              alert: alert,
              onReport: () => _openReport(context),
            ),
            onPrivacy: () => _showMapPrivacy(context),
          ),
          const SizedBox(height: 9),
          AlertsLocationCard(
            sharing: _locationSharing,
            onChanged: (value) {
              setState(() => _locationSharing = value);
              state.setShareLiveLocation(value);
            },
          ),
        ],
        const SizedBox(height: 17),
        AlertsSectionTitle(
          eyebrow: 'Preferences',
          title: 'Stay in the loop',
          subtitle: 'Demo switches — no real notifications are sent.',
          bottom: 8,
        ),
        AlertsPreferencesPanel(
          officialPush: _officialPush,
          nearbyPush: _nearbyPush,
          quietHours: _quietHours,
          criticalAlways: _criticalAlways,
          sound: _sound,
          onOfficial: (value) => setState(() => _officialPush = value),
          onNearby: (value) => setState(() => _nearbyPush = value),
          onQuiet: (value) => setState(() => _quietHours = value),
          onCritical: (value) => setState(() => _criticalAlways = value),
          onSound: (value) => setState(() => _sound = value),
          onMore: () => _openNotificationSettings(context),
        ),
        const SizedBox(height: 10),
        AlertsSafetyPanel(onOpen: () => showAlertSafetySheet(context)),
        const SizedBox(height: 12),
        AlertsFooter(),
      ],
    );
  }

  void _focusFeed() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        (_scroll.offset + 380).clamp(0, _scroll.position.maxScrollExtent),
        duration: EcMotion.standard,
        curve: EcCurves.enter,
      );
    }
  }

  void _scrollToMap() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        (_scroll.offset + 980).clamp(0, _scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 420),
        curve: EcCurves.enter,
      );
    }
  }

  void _cycleSort() {
    EcHaptics.tap();
    final next = switch (_sort) {
      AlertsSort.newest => AlertsSort.severity,
      AlertsSort.severity => AlertsSort.nearest,
      AlertsSort.nearest => AlertsSort.newest,
    };
    setState(() => _sort = next);
  }

  void _markRead(String id) {
    if (_read.add(id)) setState(() {});
  }

  void _toggleSaved(AlertItem alert) {
    EcHaptics.tap();
    setState(() {
      if (!_saved.remove(alert.id)) _saved.add(alert.id);
    });
    ecSnack(
      context,
      _saved.contains(alert.id)
          ? 'Advisory saved locally.'
          : 'Advisory removed from saved.',
    );
  }

  Future<void> _openAdvisory(BuildContext context, AlertItem alert) async {
    _markRead(alert.id);
    await showAdvisorySheet(
      context,
      alert: alert,
      onSave: () => _toggleSaved(alert),
      onShare: () => showAlertShareSheet(context, alert: alert),
    );
  }

  Future<void> _openFilters(BuildContext context) async {
    final result = await showAlertFilterSheet(context, draft: _draft);
    if (result == null || !mounted) return;
    setState(() => _draft = result);
  }

  Future<void> _openNotificationSettings(BuildContext context) async {
    await showAlertNotificationSheet(
      context,
      official: _officialPush,
      nearby: _nearbyPush,
      quiet: _quietHours,
      critical: _criticalAlways,
      sound: _sound,
      onOfficial: (value) => setState(() => _officialPush = value),
      onNearby: (value) => setState(() => _nearbyPush = value),
      onQuiet: (value) => setState(() => _quietHours = value),
      onCritical: (value) => setState(() => _criticalAlways = value),
      onSound: (value) => setState(() => _sound = value),
    );
  }

  void _showMapPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AlertsSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Text('How nearby alerts work', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Approximate areas, no names, no exact addresses.',
              style: EcTheme.caption.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: 10),
            const AlertsPrivacySheetBody(),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(context),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  void _openReport(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ReportFlowScreen()));
  }
}

class _DraftFilterStrip extends StatelessWidget {
  const _DraftFilterStrip({
    required this.draft,
    required this.onClear,
    required this.onEdit,
  });

  final AlertFilterDraft draft;
  final VoidCallback onClear;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 5, 7),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.filter_alt_rounded,
            size: 12,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 3,
              children: [
                for (final level in draft.levels)
                  AlertsMiniTag(
                    label: level.short,
                    color: level.color,
                    soft: Colors.white,
                  ),
                for (final source in draft.sources)
                  AlertsMiniTag(
                    label: source.short,
                    color: source.color,
                    soft: Colors.white,
                  ),
                if (draft.officialOnly)
                  const AlertsMiniTag(
                    label: 'Official',
                    color: EcColors.emerald700,
                    soft: Colors.white,
                  ),
                if (draft.savedOnly)
                  const AlertsMiniTag(
                    label: 'Saved',
                    color: EcColors.violet,
                    soft: Colors.white,
                  ),
                if (draft.unreadOnly)
                  const AlertsMiniTag(
                    label: 'Unread',
                    color: EcColors.blue800,
                    soft: Colors.white,
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              minimumSize: const Size(0, 24),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Edit',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: EcColors.emerald700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          EcPressable(
            onTap: onClear,
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, size: 13, color: EcColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsMiniTag extends StatelessWidget {
  const AlertsMiniTag({
    super.key,
    required this.label,
    required this.color,
    required this.soft,
  });

  final String label;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Text(
        label,
        style: EcTheme.tiny.copyWith(
          fontSize: 10.5,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(
            Icons.notifications_off_outlined,
            size: 28,
            color: EcColors.mutedSoft,
          ),
          const SizedBox(height: 6),
          Text(
            'No advisories in this view',
            style: EcTheme.h3.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            'Clear the search or filters to see the sample feed.',
            textAlign: TextAlign.center,
            style: EcTheme.caption.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: 'Clear filters',
            icon: Icons.filter_alt_off_rounded,
            tone: EcButtonTone.ghost,
            height: 40,
            expand: false,
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _DisasterAlertBanner extends StatelessWidget {
  const _DisasterAlertBanner({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B2C5A), Color(0xFF123D76)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: [
          BoxShadow(
            color: EcColors.blue.withValues(alpha: .22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.campaign_rounded, size: 20, color: Colors.white),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Operations center is active',
                  style: EcTheme.smallStrong.copyWith(
                    color: Colors.white,
                    fontSize: 10.5,
                  ),
                ),
                Text(
                  'Demo mode: advisory status changes are local only.',
                  style: EcTheme.tiny.copyWith(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onOpen,
            child: Text(
              'Sources',
              style: EcTheme.label.copyWith(
                fontSize: 10.5,
                color: EcColors.lime,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
