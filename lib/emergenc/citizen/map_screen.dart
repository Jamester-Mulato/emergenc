import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_mapbox.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'care/care_data.dart';
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'care/route_service.dart';
import 'facility_screen.dart';
import 'location/puck_engine.dart';
import 'map/map_carousel.dart';
import 'map/map_controls.dart';
import 'map/map_filter_sheet.dart';
import 'map/map_models.dart';

/// The Map tab: a full-screen, live Cabadbaran care map.
///
/// Only verified facilities are pinned. The top deck owns semantic search,
/// categories, verified/24-hour layers and radius; the bottom carousel owns
/// preview, real Mapbox route distance and drive time, calling, saving and
/// opening the full facility file. Tapping empty map clears the selection.
class CitizenMapScreen extends StatefulWidget {
  const CitizenMapScreen({super.key});

  @override
  State<CitizenMapScreen> createState() => _CitizenMapScreenState();
}

class _CitizenMapScreenState extends State<CitizenMapScreen> {
  final EcMapboxController _mapController = EcMapboxController();
  final ValueNotifier<EcMapPuck?> _puck = ValueNotifier<EcMapPuck?>(null);
  final TextEditingController _search = TextEditingController();
  final PageController _pageController = PageController(viewportFraction: .88);

  CareMapFilters _filters = const CareMapFilters();
  String _query = '';
  String? _selectedId;
  bool _carouselVisible = true;
  bool _autoFocusPending = false;
  bool _followingPuck = true;

  final Map<String, CareRoutePath?> _routes = <String, CareRoutePath?>{};
  final Set<String> _routeLoading = <String>{};
  double? _deviceLat;
  double? _deviceLng;
  DateTime? _lastRouteRefresh;

  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    PuckEngine.instance.point.addListener(_onPuck);
    PuckEngine.instance.start();
    _onPuck();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    PuckEngine.instance.point.removeListener(_onPuck);
    _search.clear();
    _pageController.dispose();
    _puck.dispose();
    super.dispose();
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
    if (point == null) return;
    final firstFix = _deviceLat == null || _deviceLng == null;
    final moved =
        !firstFix &&
        haversineKm(_deviceLat!, _deviceLng!, point.lat, point.lng) > .06;
    final puckMoved =
        !firstFix &&
        haversineKm(_deviceLat!, _deviceLng!, point.lat, point.lng) > .003;
    _deviceLat = point.lat;
    _deviceLng = point.lng;

    // Follow mode: the camera travels with the Kalman-smoothed puck, using a
    // small dead band (FareFair-style) so stationary jitter never restarts an
    // ease animation. Selecting a facility or panning the map stops it.
    if (_followingPuck && _selectedId == null) {
      if (firstFix) {
        _mapController.focus(point.lat, point.lng, zoom: 14.6);
      } else if (puckMoved) {
        unawaited(_mapController.followTo(point.lat, point.lng));
      }
    }

    final due =
        _lastRouteRefresh == null ||
        DateTime.now().difference(_lastRouteRefresh!) >
            const Duration(seconds: 5);
    if (firstFix || (moved && due)) {
      _lastRouteRefresh = DateTime.now();
      setState(() {});
      // Keep the previous route values visible while the new origin resolves,
      // then replace each card's distance as its fresh route arrives.
      _fetchRoutes(_entries(), force: moved);
      if (_autoFocusPending) {
        _maybeFinishAutoFocus();
      }
    }
  }

  List<CareMapItem> _entries() {
    final facilities = CareData.facilities.where(
      (facility) =>
          _filters.accepts(
            facility,
            fromLat: _deviceLat,
            fromLng: _deviceLng,
          ) &&
          _filters.matchesQuery(facility, _query),
    );
    return rankCareMap(
      facilities: facilities,
      routes: _routes,
      need: _filters.need,
      nearestFirst: _filters.nearestFirst,
      fromLat: _deviceLat,
      fromLng: _deviceLng,
    );
  }

  CareMapItem? _selectedItemFrom(List<CareMapItem> entries) {
    final id = _selectedId;
    if (id == null) return null;
    for (final item in entries) {
      if (item.facility.id == id) return item;
    }
    return null;
  }

  // ── Route fetching ───────────────────────────────────────────────────────

  void _fetchRoutes(Iterable<CareMapItem> items, {bool force = false}) {
    if (_deviceLat == null || _deviceLng == null) return;
    for (final item in items) {
      _ensureRoute(item.facility, force: force);
    }
  }

  void _ensureRoute(CareFacility facility, {bool force = false}) {
    final lat = _deviceLat;
    final lng = _deviceLng;
    if (lat == null || lng == null) return;
    if (_routeLoading.contains(facility.id)) return;
    if (!force && _routes.containsKey(facility.id)) return;
    _routeLoading.add(facility.id);
    unawaited(_loadRoute(facility, lat, lng));
  }

  Future<void> _loadRoute(
    CareFacility facility,
    double fromLat,
    double fromLng,
  ) async {
    final path = await CareRouteService.fetch(
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: facility.routeLat,
      toLng: facility.routeLng,
    );
    if (!mounted) return;
    // The device moved meaningfully while routing: discard and let the next
    // GPS tick request fresh distances from the new origin.
    final latMoved = _deviceLat != null && (_deviceLat! - fromLat).abs() > .002;
    final lngMoved = _deviceLng != null && (_deviceLng! - fromLng).abs() > .002;
    if (latMoved || lngMoved) {
      _routeLoading.remove(facility.id);
      return;
    }
    setState(() {
      _routes[facility.id] = path;
      _routeLoading.remove(facility.id);
    });
    if (facility.id == _selectedId && path != null) {
      final first = path.points.first;
      final last = path.points.last;
      _mapController.fitPoints(
        [
          EcGeoPoint(first.lat, first.lng, EcColors.emerald600),
          EcGeoPoint(
            last.lat,
            last.lng,
            facility.kind.color,
            icon: facility.kind.icon,
          ),
        ],
        padding: 88,
        maxZoom: 15.8,
      );
    }
    _maybeFinishAutoFocus();
    final pending = _entries().any(
      (item) => _routeLoading.contains(item.facility.id),
    );
    if (!pending) _syncPageToSelection();
  }

  /// Real routes can reorder the ranking. Keep the selected card under the
  /// thumb instead of letting it slide to a different page index.
  void _syncPageToSelection() {
    if (!mounted || !_pageController.hasClients) return;
    final entries = _entries();
    final index = entries.indexWhere((item) => item.facility.id == _selectedId);
    if (index < 0) return;
    final current = _pageController.page?.round();
    if (current == index) return;
    _pageController.animateToPage(
      index,
      duration: EcMotion.standard,
      curve: EcCurves.enter,
    );
  }

  // ── Selection / preview ──────────────────────────────────────────────────

  void _select(
    CareMapItem item, {
    bool focus = true,
    bool syncPage = true,
    double zoom = 15.1,
  }) {
    if (_selectedId != item.facility.id || _followingPuck) {
      setState(() {
        _selectedId = item.facility.id;
        _followingPuck = false;
      });
    }
    if (focus) {
      _mapController.focus(item.facility.lat, item.facility.lng, zoom: zoom);
    }
    _ensureRoute(item.facility);
    if (syncPage) {
      final entries = _entries();
      final index = entries.indexWhere(
        (entry) => entry.facility.id == item.facility.id,
      );
      if (index >= 0) _animateToPage(index);
    }
  }

  void _animateToPage(int index) {
    if (!_pageController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pageController.hasClients) return;
        _pageController.animateToPage(
          index,
          duration: EcMotion.page,
          curve: EcCurves.enter,
        );
      });
      return;
    }
    _pageController.animateToPage(
      index,
      duration: EcMotion.page,
      curve: EcCurves.enter,
    );
  }

  void _onPageChanged(int index) {
    final entries = _entries();
    if (index < 0 || index >= entries.length) return;
    final item = entries[index];
    if (_selectedId == item.facility.id) return;
    _select(item, syncPage: false);
  }

  void _onPinTap(String id) {
    final entries = _entries();
    for (final item in entries) {
      if (item.facility.id == id) {
        _select(item);
        return;
      }
    }
  }

  void _deselect() {
    if (_selectedId == null && !_followingPuck) return;
    setState(() {
      _selectedId = null;
      _followingPuck = false;
    });
  }

  void _previewBestMatch() {
    final entries = _entries();
    if (entries.isEmpty) {
      if (_selectedId != null) setState(() => _selectedId = null);
      return;
    }
    if (_query.trim().isEmpty && _filters.need == null) return;
    _autoFocusPending = _deviceLat != null;
    _select(entries.first, zoom: 15.3);
  }

  /// Once the real road routes land, re-rank by real distance and refocus once
  /// so the automatic preview really is the best match, not just the nearest
  /// straight line while routing was still in flight.
  void _maybeFinishAutoFocus() {
    if (!_autoFocusPending) return;
    final entries = _entries();
    if (entries.isEmpty) {
      _autoFocusPending = false;
      return;
    }
    final stillLoading = entries.any(
      (item) => _routeLoading.contains(item.facility.id),
    );
    if (stillLoading) return;
    _autoFocusPending = false;
    final best = entries.first;
    if (best.facility.id != _selectedId) {
      _select(best, zoom: 15.3);
    }
  }

  // ── Search and filters ───────────────────────────────────────────────────

  void _onQueryChanged(String value) {
    final inferred = CareRanking.inferNeed(value);
    setState(() {
      if (value.trim().isEmpty) {
        _query = '';
        _filters = _filters.copyWith(clearNeed: true);
      } else if (inferred != null) {
        // A care phrase ("gamot", "sakit dughan") selects a care type; it is
        // never treated as a facility-name string.
        _query = '';
        _filters = _filters.copyWith(need: inferred);
      } else {
        // Free text searches names, services, kind and address.
        _query = value;
        _filters = _filters.copyWith(clearNeed: true);
      }
    });
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 420), () {
      if (!mounted) return;
      _previewBestMatch();
      _fetchRoutes(_entries());
    });
  }

  void _clearNeed() {
    _search.clear();
    _searchDebounce?.cancel();
    setState(() {
      _query = '';
      _filters = _filters.copyWith(clearNeed: true);
    });
    _resetPage();
  }

  void _updateFilters(CareMapFilters next) {
    setState(() {
      _filters = next;
      final selected = _selectedId;
      if (selected != null) {
        final stillVisible = CareData.facilities.any(
          (facility) =>
              facility.id == selected &&
              next.accepts(
                facility,
                fromLat: _deviceLat,
                fromLng: _deviceLng,
              ) &&
              next.matchesQuery(facility, _query),
        );
        if (!stillVisible) _selectedId = null;
      }
    });
    _resetPage();
    _fetchRoutes(_entries());
  }

  void _resetPage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      final entries = _entries();
      if (entries.isEmpty) return;
      final index = entries.indexWhere(
        (item) => item.facility.id == _selectedId,
      );
      _pageController.jumpToPage(index >= 0 ? index : 0);
    });
  }

  void _resetMap() {
    _search.clear();
    _searchDebounce?.cancel();
    setState(() {
      _query = '';
      _filters = const CareMapFilters();
      _selectedId = null;
      _autoFocusPending = false;
    });
    _mapController.focus(CareData.centerLat, CareData.centerLng, zoom: 12.9);
    _resetPage();
  }

  Future<void> _openFilterSheet() async {
    final result = await showCareMapFilterSheet(context, current: _filters);
    if (!mounted || result == null) return;
    _updateFilters(result);
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  void _openFacility(CareMapItem item) {
    EcScope.of(context).selectFacility(item.facility.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareFacilityScreen(facility: item.facility),
      ),
    );
  }

  void _openDirections(CareMapItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CareRouteScreen(facility: item.facility, route: item.route),
      ),
    );
  }

  void _callFacility(CareMapItem item) {
    if (!item.facility.hasPhone) {
      ecSnack(context, 'No verified number is published for this facility.');
      return;
    }
    ecSnack(
      context,
      'Calling ${item.facility.name} · ${item.facility.phone} (sample).',
    );
  }

  void _saveFacility(CareMapItem item) {
    final state = EcScope.of(context);
    state.toggleFacilitySaved(item.facility.id);
    ecSnack(
      context,
      state.isFacilitySaved(item.facility.id)
          ? '${item.facility.name} saved.'
          : '${item.facility.name} removed from saved.',
    );
  }

  Future<void> _toggleFollow() async {
    EcHaptics.tap();
    if (_followingPuck) {
      setState(() => _followingPuck = false);
      ecSnack(context, 'Free map — drag or pinch to explore.');
      return;
    }
    setState(() {
      _followingPuck = true;
      _selectedId = null;
    });
    final point = PuckEngine.instance.point.value;
    if (point != null) {
      _deviceLat = point.lat;
      _deviceLng = point.lng;
      _mapController.focus(point.lat, point.lng, zoom: 15.2);
      _fetchRoutes(_entries());
      ecSnack(context, 'Following your live location.');
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 8));
      if (!mounted) return;
      setState(() {
        _deviceLat = position.latitude;
        _deviceLng = position.longitude;
      });
      _mapController.focus(position.latitude, position.longitude, zoom: 15.2);
      _fetchRoutes(_entries());
      ecSnack(context, 'Following your live location.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _followingPuck = false);
      _mapController.focus(CareData.centerLat, CareData.centerLng, zoom: 13.2);
      ecSnack(context, 'GPS unavailable — centred on Cabadbaran City.');
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final entries = _entries();
    final selected = _selectedItemFrom(entries);
    final bottomInset = MediaQuery.paddingOf(context).bottom + 92;
    final carouselShown = _carouselVisible && entries.isNotEmpty;
    final controlsBottom = carouselShown
        ? bottomInset + 238
        : entries.isEmpty
        ? bottomInset + 166
        : bottomInset + 48;

    return Stack(
      fit: StackFit.expand,
      children: [
        EcMapboxView(
          center: const EcMapLatLng(CareData.centerLat, CareData.centerLng),
          zoom: 12.9,
          points: [
            for (final item in entries)
              EcGeoPoint(
                item.facility.lat,
                item.facility.lng,
                item.facility.kind.color,
                icon: item.facility.kind.icon,
                id: item.facility.id,
                selected: item.facility.id == _selectedId,
              ),
          ],
          radius: 0,
          puck: _puck,
          route: selected?.route?.points ?? const <EcGeoPoint>[],
          controller: _mapController,
          onPointTap: _onPinTap,
          onMapTap: _deselect,
          fallback: const CustomPaint(painter: _CareMapPainter()),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 230,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: .96),
                    Colors.white.withValues(alpha: .72),
                    Colors.white.withValues(alpha: 0),
                  ],
                  stops: const [0, .58, 1],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 300,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    EcColors.bg.withValues(alpha: .78),
                    EcColors.bg.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: CareMapTopPanel(
                searchController: _search,
                onQueryChanged: _onQueryChanged,
                filters: _filters,
                resultCount: entries.length,
                onFilter: _openFilterSheet,
                onClearNeed: _clearNeed,
                onEmergencyCall: () => showCall911Dialog(context),
              ),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: EcMotion.standard,
          curve: EcCurves.enter,
          right: 14,
          bottom: controlsBottom,
          child: CareMapZoomControls(
            onZoomIn: () => _mapController.zoomBy(1),
            onZoomOut: () => _mapController.zoomBy(-1),
            onRecenter: _toggleFollow,
            following: _followingPuck,
          ),
        ),
        if (entries.isEmpty)
          Positioned(
            left: 24,
            right: 24,
            bottom: bottomInset,
            child: CareMapEmptyCard(
              onReset: _resetMap,
              onFilter: _openFilterSheet,
            ),
          )
        else if (carouselShown)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset,
            child: CareMapCarousel(
              items: entries,
              selectedId: _selectedId,
              savedIds: state.savedFacilityIds,
              pageController: _pageController,
              onPageChanged: _onPageChanged,
              onSelect: (item) => _select(item),
              onOpen: _openFacility,
              onCall: _callFacility,
              onSave: _saveFacility,
              onDirections: _openDirections,
              onHide: () => setState(() => _carouselVisible = false),
            ),
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset,
            child: Center(
              child: CareMapListToggle(
                count: entries.length,
                onTap: () => setState(() => _carouselVisible = true),
              ),
            ),
          ),
      ],
    );
  }
}

class _CareMapPainter extends CustomPainter {
  const _CareMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2FAF4), Color(0xFFE2F3E8)],
        ).createShader(Offset.zero & size),
    );
    final block = Paint()..color = const Color(0xFFD7EEE0);
    for (final rect in <Rect>[
      Rect.fromLTWH(w * .05, h * .16, w * .22, h * .16),
      Rect.fromLTWH(w * .34, h * .12, w * .20, h * .15),
      Rect.fromLTWH(w * .62, h * .18, w * .24, h * .17),
      Rect.fromLTWH(w * .08, h * .42, w * .20, h * .14),
      Rect.fromLTWH(w * .36, h * .40, w * .24, h * .16),
      Rect.fromLTWH(w * .68, h * .44, w * .20, h * .14),
      Rect.fromLTWH(w * .06, h * .64, w * .24, h * .14),
      Rect.fromLTWH(w * .38, h * .66, w * .22, h * .14),
      Rect.fromLTWH(w * .68, h * .64, w * .22, h * .14),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        block,
      );
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    void line(double x1, double y1, double x2, double y2, double width) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        road..strokeWidth = width,
      );
    }

    line(0, .34, 1, .34, 10);
    line(0, .58, 1, .58, 8);
    line(0, .82, 1, .82, 6);
    line(.28, 0, .28, 1, 8);
    line(.60, 0, .60, 1, 9);

    final river = Path()
      ..moveTo(-8, h * .88)
      ..cubicTo(w * .26, h * .72, w * .50, h * .96, w * .78, h * .76)
      ..cubicTo(w * .90, h * .68, w + 8, h * .80, w + 8, h * .80);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = const Color(0xFFBDE5F4).withValues(alpha: .70),
    );
  }

  @override
  bool shouldRepaint(covariant _CareMapPainter oldDelegate) => false;
}
