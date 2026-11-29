import 'package:flutter/material.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_mapbox.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'care/care_data.dart';
import 'care/care_directory_screen.dart';
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'alerts_screen.dart';
import 'assistance/assistance_screen.dart';
import 'composition/app_manifest.dart';
import 'facility_screen.dart';
import 'home/home_care.dart';
import 'home/home_map_band.dart';
import 'location/puck_engine.dart';

/// Home is a care finder, not a report dashboard.
///
/// The map, search, SOS card, ranked facilities and browse-by-type grid mirror
/// the reference app's home. Everything here answers one question: where can I
/// get care right now?
class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController(keepScrollOffset: false);
  final ValueNotifier<EcMapPuck?> _puck = ValueNotifier<EcMapPuck?>(null);
  final EcMapboxController _mapController = EcMapboxController();
  int _lastTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    PuckEngine.instance.point.addListener(_onPuck);
    PuckEngine.instance.start();
  }

  void _onPuck() {
    final point = PuckEngine.instance.point.value;
    if (!mounted) return;
    _puck.value = point == null
        ? null
        : EcMapPuck(
            lat: point.lat,
            lng: point.lng,
            accuracy: point.accuracy,
            heading: point.heading,
          );
  }

  CareNeed _need = CareNeed.bestMatch;
  CareFilters _filters = const CareFilters();
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tab = EcScope.of(context).citizenTab;
    if (tab == 0 && _lastTab != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    _lastTab = tab;
  }

  @override
  void dispose() {
    PuckEngine.instance.point.removeListener(_onPuck);
    _puck.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<CareFacility> _facilitiesFor(Set<String> saved) => CareData.facilities
      .map((facility) => facility.copyWith(saved: saved.contains(facility.id)))
      .toList();

  List<RankedCare> _rankedFor(Set<String> saved) {
    final filtered = CareRanking.applyFilters(
      _facilitiesFor(saved),
      _filters,
      _query,
    );
    final base = _need == CareNeed.bestMatch
        ? filtered
        : filtered
              .where(
                (facility) =>
                    CareRanking.matchesNeed(facility, _need) ||
                    CareRanking.isRelated(facility, _need),
              )
              .toList();
    var ranked = CareRanking.rank(base, _need);
    if (_filters.nearestFirst) {
      ranked = [
        ...ranked,
      ]..sort((a, b) => a.facility.distanceKm.compareTo(b.facility.distanceKm));
    }
    return ranked;
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final saved = state.savedFacilityIds;
    final ranked = _rankedFor(saved);
    return Column(
      children: [
        RepaintBoundary(
          child: HomeMapBand(
            state: state,
            onAlerts: () => _openAlerts(context),
            onProfile: () => state.setCitizenTab(3),
            searchController: _search,
            onQueryChanged: _onQuery,
            onFilter: () => _openFilters(context),
            puck: _puck,
            controller: _mapController,
          ),
        ),
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -20),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: ColoredBox(
                color: EcColors.bg,
                child: NotificationListener<ScrollNotification>(
                  // The shell owns a RefreshIndicator too; stop home scroll
                  // notifications here so only the sheet's own spinner shows.
                  onNotification: (_) => true,
                  child: RefreshIndicator(
                    color: EcColors.emerald700,
                    backgroundColor: EcColors.surface,
                    displacement: 24,
                    onRefresh: () async {
                      EcHaptics.tap();
                      await Future<void>.delayed(
                        const Duration(milliseconds: 550),
                      );
                    },
                    child: ListView(
                      controller: _scroll,
                      primary: false,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 150),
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
                        HomeCareDeck(
                          need: _need,
                          ranked: ranked,
                          filters: _filters,
                          savedIds: saved,
                          onNeed: (need) => setState(() => _need = need),
                          onOpen: (facility) => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  CareFacilityScreen(facility: facility),
                            ),
                          ),
                          onSave: (facility) => _toggleSave(context, facility),
                          onCall: (facility) =>
                              _callFacility(context, facility),
                          onRoute: (facility) =>
                              _routeFacility(context, facility),
                          onFilter: () => _openFilters(context),
                          onHotline: () => _openHotlines(context),
                          onSeeAll: () => _openDirectory(context),
                          onKind: (kind) => setState(() {
                            _need = CareNeed.bestMatch;
                            _filters = _filters.copyWith(kind: kind);
                          }),
                        ),
                        const SizedBox(height: 14),
                        const AssistanceEntryCard(),
                        const SizedBox(height: 10),
                        const ManifestExtras(screenKey: 'care'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onQuery(String value) {
    final inferred = CareRanking.inferNeed(value);
    setState(() {
      if (value.trim().isEmpty) {
        _query = '';
        _need = CareNeed.bestMatch;
      } else if (inferred != null) {
        // A care phrase ("gamot", "chest pain") changes the need; it is not
        // matched as a facility name.
        _need = inferred;
        _query = '';
      } else {
        // Otherwise treat it as a name search.
        _query = value;
        _need = CareNeed.bestMatch;
      }
    });
  }

  void _openDirectory(BuildContext context) {
    EcHaptics.tap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CareDirectoryScreen()),
    );
  }

  void _openAlerts(BuildContext context) {
    EcHaptics.tap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CitizenAlertsScreen()),
    );
  }

  void _toggleSave(BuildContext context, CareFacility facility) {
    final state = EcScope.of(context);
    state.toggleFacilitySaved(facility.id);
    ecSnack(
      context,
      state.isFacilitySaved(facility.id)
          ? '${facility.name} saved.'
          : '${facility.name} removed from saved.',
    );
  }

  void _callFacility(BuildContext context, CareFacility facility) {
    if (!facility.hasPhone) {
      ecSnack(context, 'No verified number is published for this facility.');
      return;
    }
    ecSnack(context, 'Calling ${facility.name} · ${facility.phone} (sample).');
  }

  void _routeFacility(BuildContext context, CareFacility facility) {
    EcHaptics.tap();
    final state = EcScope.of(context);
    state.selectFacility(facility.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareRouteScreen(facility: facility),
      ),
    );
  }

  Future<void> _openFilters(BuildContext context) {
    var draftKind = _filters.kind;
    var draftOpen = _filters.openNow;
    var draftNearest = _filters.nearestFirst;
    final draftServices = Set<String>.from(_filters.services);

    return showModalBottomSheet<CareFilters>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setLocal) => Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          decoration: BoxDecoration(
            color: EcColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: EcShadows.floating,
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
                      Text(
                        'Filter care',
                        style: EcTheme.h3.copyWith(fontSize: 17),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setLocal(() {
                          draftKind = null;
                          draftOpen = false;
                          draftNearest = false;
                          draftServices.clear();
                        }),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Type', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _ChoicePill(
                        label: 'All',
                        selected: draftKind == null,
                        onTap: () => setLocal(() => draftKind = null),
                      ),
                      for (final kind in FacilityKind.values)
                        _ChoicePill(
                          label: kind.label,
                          selected: draftKind == kind,
                          onTap: () => setLocal(() => draftKind = kind),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ToggleRow(
                    title: 'Open now / 24 hours',
                    subtitle: 'Only facilities open around the clock.',
                    value: draftOpen,
                    onChanged: (value) => setLocal(() => draftOpen = value),
                  ),
                  _ToggleRow(
                    title: 'Sort by nearest',
                    subtitle: 'Distance before capability.',
                    value: draftNearest,
                    onChanged: (value) => setLocal(() => draftNearest = value),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Services',
                    style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final service in CareFilters.serviceChoices)
                        _ChoicePill(
                          label: service,
                          selected: draftServices.contains(service),
                          onTap: () => setLocal(() {
                            if (!draftServices.add(service)) {
                              draftServices.remove(service);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: EcSheenButton(
                      label: 'Apply filters',
                      height: 46,
                      onPressed: () {
                        Navigator.pop(
                          sheetContext,
                          CareFilters(
                            kind: draftKind,
                            openNow: draftOpen,
                            services: Set<String>.from(draftServices),
                            nearestFirst: draftNearest,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).then((value) {
      if (value != null && mounted) {
        setState(() => _filters = value);
      }
    });
  }

  Future<void> _openHotlines(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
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
              Text('Hotlines', style: EcTheme.h3.copyWith(fontSize: 17)),
              const SizedBox(height: 2),
              Text(
                'Sample numbers. 911 is the national emergency line.',
                style: EcTheme.caption,
              ),
              const SizedBox(height: 10),
              _HotlineRow(
                label: '911',
                detail: 'National emergency',
                color: EcColors.sos,
                soft: EcColors.sosSoft,
                icon: Icons.emergency_rounded,
                onTap: () => showCall911Dialog(context),
              ),
              const SizedBox(height: 8),
              _HotlineRow(
                label: 'City Health Office / EMS',
                detail: 'Ambulance desk · sample',
                color: EcColors.emerald700,
                soft: EcColors.mint,
                icon: Icons.emergency_share_rounded,
                onTap: () => ecSnack(context, 'Calling EMS desk (sample).'),
              ),
              const SizedBox(height: 8),
              _HotlineRow(
                label: 'Mental health desk',
                detail: 'Crisis line · sample',
                color: EcColors.violet,
                soft: EcColors.violetSoft,
                icon: Icons.psychology_rounded,
                onTap: () => ecSnack(context, 'Calling crisis line (sample).'),
              ),
              const SizedBox(height: 8),
              _HotlineRow(
                label: 'Cabadbaran District Hospital',
                detail: 'ER · 24/7 · sample',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                icon: Icons.local_hospital_rounded,
                onTap: () => ecSnack(context, 'Calling the ER (sample).'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotlineRow extends StatelessWidget {
  const _HotlineRow({
    required this.label,
    required this.detail,
    required this.color,
    required this.soft,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String detail;
  final Color color;
  final Color soft;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(detail, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                ],
              ),
            ),
            Icon(Icons.call_rounded, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 10.5)),
              Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            ],
          ),
        ),
        Transform.scale(
          scale: .72,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: EcColors.emerald600,
            inactiveTrackColor: EcColors.borderStrong,
          ),
        ),
      ],
    );
  }
}
