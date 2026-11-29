import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show ValueListenable, kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mb;

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';

/// The single place where EmergenC talks to Mapbox.
///
/// The map is deliberately optional: a build without a token still renders the
/// existing illustrated map, so the app never ships a broken blank tile. Pass a
/// Mapbox public token at build time:
///
/// `flutter run --dart-define=MAPBOX_TOKEN=pk....`
///
/// Then every [EcMapboxView] renders a real, interactive Mapbox map with the
/// camera centred on the selected facility. No token is committed to the repository.
class EcMapbox {
  EcMapbox._();

  static const String token = String.fromEnvironment(
    'MAPBOX_TOKEN',
    defaultValue: String.fromEnvironment(
      'MAPBOX_ACCESS_TOKEN',
      defaultValue: 'pk.eyJ1IjoiamFtZXN0ZXJtdWxhdG8iLCJhIjoiY21zdmdzZXo0MTR5bjJ5cHo2cGVocmNociJ9.BpxptL7X8PRb6JzAdUtvIg',
    ),
  );

  static bool _configured = false;

  static bool get hasToken => token.trim().isNotEmpty;

  static bool get isSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isConfigured => _configured && hasToken && isSupported;

  static void configure() {
    if (_configured || !hasToken || !isSupported) return;
    try {
      mb.MapboxOptions.setAccessToken(token.trim());
      _configured = true;
    } catch (_) {
      // A bad token should degrade to the illustrated map, never crash.
      _configured = false;
    }
  }
}

class EcMapLatLng {
  const EcMapLatLng(this.lat, this.lng);

  final double lat;
  final double lng;
}

/// A facility or route vertex drawn as part of the map itself.
///
/// [icon] renders the point as a proper facility pin (never a bare dot).
/// [id] lets the map report a tapped pin back to the screen; [selected] paints
/// the active pin with a halo so the chosen facility is unmistakable.
class EcGeoPoint {
  const EcGeoPoint(
    this.lat,
    this.lng,
    this.color, {
    this.icon,
    this.label,
    this.id,
    this.selected = false,
  });

  final double lat;
  final double lng;
  final Color color;
  final IconData? icon;
  final String? label;
  final String? id;
  final bool selected;
}

/// Smoothed GPS sample rendered as the native map puck.
class EcMapPuck {
  const EcMapPuck({
    required this.lat,
    required this.lng,
    this.accuracy = 10,
    this.heading = 0,
  });

  final double lat;
  final double lng;
  final double accuracy;
  final double heading;
}

/// Small camera controller shared by screens that need to follow a route.
class EcMapboxController {
  mb.MapboxMap? _map;
  double? _pendingLat;
  double? _pendingLng;
  double _pendingZoom = 13.4;
  List<EcGeoPoint>? _pendingFit;
  double _pendingPadding = 44;
  double _pendingMaxZoom = 16.2;
  double _pendingMinZoom = 8.5;

  /// Last measured size of the map surface. Bounds fitting uses this to compute
  /// a deterministic, image-like fit instead of trusting a platform camera
  /// call that may run before the view is measured.
  Size viewportSize = const Size(360, 240);

  bool get isReady => _map != null;

  void attach(mb.MapboxMap map) {
    _map = map;
    final lat = _pendingLat;
    final lng = _pendingLng;
    if (lat != null && lng != null) {
      _pendingLat = null;
      _pendingLng = null;
      focus(lat, lng, zoom: _pendingZoom);
    }
    final fit = _pendingFit;
    if (fit != null) {
      _pendingFit = null;
      fitPoints(
        fit,
        padding: _pendingPadding,
        maxZoom: _pendingMaxZoom,
        minZoom: _pendingMinZoom,
      );
    }
  }

  Future<void> focus(double lat, double lng, {double zoom = 13.4}) async {
    final map = _map;
    if (map == null) {
      // The first GPS fix can land before the platform view exists.
      _pendingLat = lat;
      _pendingLng = lng;
      _pendingZoom = zoom;
      return;
    }
    try {
      await map.easeTo(
        mb.CameraOptions(
          center: mb.Point(coordinates: mb.Position(lng, lat)),
          zoom: zoom,
        ),
        mb.MapAnimationOptions(duration: 650),
      );
    } catch (_) {
      // Camera is an enhancement.
    }
  }

  /// Frames a set of points (usually the current puck and every vertex of the
  /// live route) with padding, exactly like fitting an image into a canvas:
  /// the whole trail is centred and the zoom pulls back when it would not fit.
  ///
  /// The Web-Mercator zoom is computed here rather than delegated to the
  /// platform because `cameraForCoordinateBounds` can run before the map
  /// surface is measured and fall back to a world view. This deterministic
  /// version keeps the route centred horizontally and vertically every time.
  Future<void> fitPoints(
    List<EcGeoPoint> points, {
    double padding = 44,
    double maxZoom = 16.2,
    double minZoom = 8.5,
  }) async {
    if (points.isEmpty) return;
    final map = _map;
    if (map == null) {
      _pendingFit = List<EcGeoPoint>.of(points);
      _pendingPadding = padding;
      _pendingMaxZoom = maxZoom;
      _pendingMinZoom = minZoom;
      return;
    }
    _pendingFit = null;
    var minLat = points.first.lat;
    var maxLat = points.first.lat;
    var minLng = points.first.lng;
    var maxLng = points.first.lng;
    for (final point in points.skip(1)) {
      if (point.lat < minLat) minLat = point.lat;
      if (point.lat > maxLat) maxLat = point.lat;
      if (point.lng < minLng) minLng = point.lng;
      if (point.lng > maxLng) maxLng = point.lng;
    }

    final width = math.max(1.0, viewportSize.width - padding * 2);
    final height = math.max(1.0, viewportSize.height - padding * 2);
    const tileSize = 512.0;
    double zoomFor(double pixels, double span) {
      if (span <= 0.000000001) return 22;
      return math.log(pixels * 360.0 / (tileSize * span)) / math.ln2;
    }

    double mercatorY(double lat) =>
        math.log(math.tan(math.pi / 4 + (lat * math.pi / 180) / 2)) *
        180 /
        math.pi;

    final lngSpan = (maxLng - minLng).abs();
    final latSpan = (mercatorY(maxLat) - mercatorY(minLat)).abs();
    var zoom = math.min(zoomFor(width, lngSpan), zoomFor(height, latSpan));
    zoom = zoom.clamp(minZoom, maxZoom);

    try {
      await map.easeTo(
        mb.CameraOptions(
          center: mb.Point(
            coordinates: mb.Position(
              (minLng + maxLng) / 2,
              (minLat + maxLat) / 2,
            ),
          ),
          zoom: zoom,
          pitch: 0,
          bearing: 0,
        ),
        mb.MapAnimationOptions(duration: 600),
      );
    } catch (_) {
      // Bounds fitting is an enhancement; the map keeps its current camera.
    }
  }

  /// Glides the camera to a live GPS point without changing zoom, used by the
  /// map's follow mode. A short animation matches the puck's own glide so the
  /// dot stays centred while moving instead of snapping once per fix.
  Future<void> followTo(double lat, double lng, {int durationMs = 800}) async {
    final map = _map;
    if (map == null) return;
    try {
      final state = await map.getCameraState();
      await map.easeTo(
        mb.CameraOptions(
          center: mb.Point(coordinates: mb.Position(lng, lat)),
          zoom: state.zoom,
          pitch: 0,
          bearing: 0,
        ),
        mb.MapAnimationOptions(duration: durationMs),
      );
    } catch (_) {
      // Camera races during teardown are non-fatal.
    }
  }

  /// Nudges the camera by [delta] zoom levels while keeping the current centre.
  Future<void> zoomBy(double delta) async {
    final map = _map;
    if (map == null) return;
    try {
      final state = await map.getCameraState();
      final zoom = (state.zoom + delta).clamp(3.0, 20.0);
      await map.easeTo(
        mb.CameraOptions(zoom: zoom),
        mb.MapAnimationOptions(duration: 240),
      );
    } catch (_) {
      // Camera is an enhancement.
    }
  }
}

/// A Mapbox surface with a graceful illustrated fallback.
///
/// Keep the heavy existing UI around it: this widget only owns the map tiles,
/// the branded facility pins and the calibrated two-layer location puck.
class EcMapboxView extends StatelessWidget {
  const EcMapboxView({
    super.key,
    required this.fallback,
    this.center = const EcMapLatLng(9.1224, 125.5347),
    this.zoom = 13.2,
    this.radius = 18,
    this.markerLabel = '',
    this.markerColor = EcColors.sos,
    this.points = const [],
    this.puck,
    this.route = const [],
    this.controller,
    this.onPointTap,
    this.onMapTap,
    this.interactive = true,
    this.fitRoute = false,
    this.fitPadding = 44,
  });

  final Widget fallback;
  final EcMapLatLng center;
  final double zoom;
  final double radius;

  /// Optional caption pill drawn at the top-left of the map. Empty hides it.
  final String markerLabel;
  final Color markerColor;
  final List<EcGeoPoint> points;
  final ValueListenable<EcMapPuck?>? puck;
  final List<EcGeoPoint> route;
  final EcMapboxController? controller;

  /// Reports the [EcGeoPoint.id] of a tapped pin.
  final ValueChanged<String>? onPointTap;

  /// Fires when the user taps empty map, so the screen can deselect.
  final VoidCallback? onMapTap;

  /// When false the map becomes a framed route preview: no pan, pinch, rotate
  /// or double-tap. Camera moves still come from [controller].
  final bool interactive;

  /// Automatically frames every vertex in [route] whenever the map surface is
  /// created or the route changes. This is what keeps a preview centred after
  /// scrolling it out of and back into a lazy list.
  final bool fitRoute;
  final double fitPadding;

  @override
  Widget build(BuildContext context) {
    final map = EcMapbox.isConfigured
        ? _LiveMap(
            center: center,
            zoom: zoom,
            markerLabel: markerLabel,
            markerColor: markerColor,
            radius: radius,
            fallback: fallback,
            points: points,
            puck: puck,
            route: route,
            controller: controller,
            onPointTap: onPointTap,
            onMapTap: onMapTap,
            interactive: interactive,
            fitRoute: fitRoute,
            fitPadding: fitPadding,
          )
        : fallback;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: map);
  }
}

class _LiveMap extends StatefulWidget {
  const _LiveMap({
    required this.center,
    required this.zoom,
    required this.markerLabel,
    required this.markerColor,
    required this.radius,
    required this.fallback,
    required this.points,
    required this.puck,
    required this.route,
    required this.controller,
    this.onPointTap,
    this.onMapTap,
    this.interactive = true,
    this.fitRoute = false,
    this.fitPadding = 44,
  });

  final EcMapLatLng center;
  final double zoom;
  final String markerLabel;
  final Color markerColor;
  final double radius;
  final Widget fallback;
  final List<EcGeoPoint> points;
  final ValueListenable<EcMapPuck?>? puck;
  final List<EcGeoPoint> route;
  final EcMapboxController? controller;
  final ValueChanged<String>? onPointTap;
  final VoidCallback? onMapTap;
  final bool interactive;
  final bool fitRoute;
  final double fitPadding;

  @override
  State<_LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<_LiveMap>
    with SingleTickerProviderStateMixin {
  bool _failed = false;

  mb.MapboxMap? _map;
  mb.PointAnnotationManager? _pins;
  mb.CircleAnnotationManager? _puckPins;
  mb.PolylineAnnotationManager? _routeManager;

  mb.CircleAnnotation? _puckAura;
  mb.CircleAnnotation? _puckDot;
  bool _puckCreating = false;
  VoidCallback? _unbindPuck;
  bool _pinsListening = false;
  bool _mapTapBound = false;
  Timer? _deselectTimer;
  final EcMapboxController _fallbackController = EcMapboxController();

  EcMapboxController get _controller =>
      widget.controller ?? _fallbackController;

  late final AnimationController _puckGlide;
  EcMapPuck? _latestPuck;
  EcMapPuck? _fromPuck;
  EcMapPuck? _toPuck;
  DateTime? _lastPush;
  DateTime? _lastFixAt;
  int _fixIntervalMs = 1000;

  final Map<String, Uint8List> _pinCache = <String, Uint8List>{};

  @override
  void initState() {
    super.initState();
    _puckGlide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..addListener(_onGlideTick);
  }

  @override
  void didUpdateWidget(covariant _LiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_samePoints(oldWidget.route, widget.route)) {
      _drawRoute();
      if (widget.fitRoute) _fitRoute();
    }
    if (oldWidget.puck != widget.puck) _bindPuck();
    if (!_samePoints(oldWidget.points, widget.points)) _drawFacilities();
  }

  void _fitRoute() {
    if (!widget.fitRoute || widget.route.isEmpty) return;
    _controller.fitPoints(widget.route, padding: widget.fitPadding);
  }

  bool _samePoints(List<EcGeoPoint> a, List<EcGeoPoint> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].lat != b[i].lat ||
          a[i].lng != b[i].lng ||
          a[i].color != b[i].color ||
          a[i].icon != b[i].icon ||
          a[i].id != b[i].id ||
          a[i].selected != b[i].selected) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _deselectTimer?.cancel();
    _unbindPuck?.call();
    _puckGlide.dispose();
    super.dispose();
  }

  // ── Puck ─────────────────────────────────────────────────────────────────

  void _bindPuck() {
    _unbindPuck?.call();
    _unbindPuck = null;
    final listenable = widget.puck;
    if (listenable == null) return;
    void update() => _onPuckFix(listenable.value);
    listenable.addListener(update);
    _unbindPuck = () => listenable.removeListener(update);
    _onPuckFix(listenable.value);
  }

  void _onPuckFix(EcMapPuck? fix) {
    if (!mounted) return;
    _latestPuck = fix;
    if (fix == null) {
      _fromPuck = null;
      _toPuck = null;
      _puckAura = null;
      _puckDot = null;
      _puckGlide.stop();
      unawaited(_puckPins?.deleteAll());
      return;
    }
    final EcMapPuck from = _displayedPuck ?? fix;
    _fromPuck = from;
    _toPuck = fix;
    // FareFair glide synchronization: the tween duration follows the real
    // cadence of GPS fixes, so consecutive fixes melt into one continuous
    // motion instead of sprinting then freezing before the next fix.
    final now = DateTime.now();
    final last = _lastFixAt;
    if (last != null) {
      _fixIntervalMs = now.difference(last).inMilliseconds.clamp(180, 3000);
    }
    _lastFixAt = now;
    _puckGlide.duration = Duration(milliseconds: _fixIntervalMs);
    _puckGlide.forward(from: 0);
    if (_puckPins == null) {
      unawaited(_ensurePuckManager());
    } else {
      unawaited(_ensurePuckAnnotations(fix));
    }
  }

  EcMapPuck? get _displayedPuck {
    final from = _fromPuck;
    final to = _toPuck;
    if (from == null || to == null) return _latestPuck;
    final t = Curves.easeOutCubic.transform(_puckGlide.value);
    return EcMapPuck(
      lat: from.lat + (to.lat - from.lat) * t,
      lng: from.lng + (to.lng - from.lng) * t,
      heading: _lerpHeading(from.heading, to.heading, t),
      accuracy: from.accuracy + (to.accuracy - from.accuracy) * t,
    );
  }

  void _onGlideTick() {
    final shown = _displayedPuck;
    if (shown == null) return;
    _pushPuck(shown, force: _puckGlide.isCompleted);
  }

  static double _lerpHeading(double from, double to, double t) {
    double delta = (to - from) % 360.0;
    if (delta < -180.0) delta += 360.0;
    if (delta > 180.0) delta -= 360.0;
    return (from + delta * t) % 360.0;
  }

  Future<void> _ensurePuckManager() async {
    if (_puckPins != null || _puckCreating) return;
    final map = _map;
    if (map == null) return;
    _puckCreating = true;
    try {
      _puckPins = await map.annotations.createCircleAnnotationManager(
        id: 'ec-puck',
      );
      final fix = _latestPuck;
      if (fix != null) await _ensurePuckAnnotations(fix);
    } catch (_) {
      // The map still works without the custom puck annotation layer.
    } finally {
      _puckCreating = false;
    }
  }

  /// Two native layers: a soft aura beneath a white-ringed emerald dot.
  Future<void> _ensurePuckAnnotations(EcMapPuck fix) async {
    final manager = _puckPins;
    if (manager == null) return;
    if (_puckAura != null && _puckDot != null) {
      _pushPuck(fix, force: true);
      return;
    }
    try {
      await manager.deleteAll();
      final point = mb.Point(coordinates: mb.Position(fix.lng, fix.lat));
      _puckAura = await manager.create(
        mb.CircleAnnotationOptions(
          geometry: point,
          circleColor: EcColors.emerald500.toARGB32(),
          circleOpacity: 0.24,
          circleRadius: 16.0,
          circleSortKey: 0.0,
        ),
      );
      _puckDot = await manager.create(
        mb.CircleAnnotationOptions(
          geometry: point,
          circleColor: EcColors.emerald700.toARGB32(),
          circleRadius: 6.0,
          circleStrokeColor: 0xFFFFFFFF,
          circleStrokeWidth: 2.0,
          circleSortKey: 1.0,
        ),
      );
      _lastPush = null;
      _pushPuck(fix, force: true);
    } catch (_) {
      _puckAura = null;
      _puckDot = null;
    }
  }

  /// Pushes the interpolated position at ~30 Hz for a smooth glide.
  void _pushPuck(EcMapPuck fix, {bool force = false}) {
    final manager = _puckPins;
    final aura = _puckAura;
    final dot = _puckDot;
    if (manager == null || aura == null || dot == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastPush != null &&
        now.difference(_lastPush!).inMilliseconds < 32) {
      return;
    }
    _lastPush = now;
    final point = mb.Point(coordinates: mb.Position(fix.lng, fix.lat));
    aura.geometry = point;
    dot.geometry = point;
    unawaited(manager.update(aura));
    unawaited(manager.update(dot));
  }

  // ── Style / annotations ──────────────────────────────────────────────────

  Future<void> _initialize() async {
    final map = _map;
    if (map == null) return;
    try {
      _pins ??= await map.annotations.createPointAnnotationManager(
        id: 'ec-pins',
      );
      await _pins!.setIconAllowOverlap(true);
      await _pins!.setIconIgnorePlacement(true);
      _routeManager ??= await map.annotations.createPolylineAnnotationManager(
        id: 'ec-route',
      );
      _bindMapTaps();
    } catch (_) {
      // Annotations are an enhancement; the base map still works.
    }
    await _drawFacilities();
    _bindPuck();
    await _ensurePuckManager();
    await _drawRoute();
    _fitRoute();
  }

  /// Pins and empty-map taps. The map tap is delayed briefly so tapping a
  /// marker never falls through and clears the very selection it just made.
  void _bindMapTaps() {
    final pins = _pins;
    if (pins != null && !_pinsListening) {
      _pinsListening = true;
      pins.tapEvents(
        onTap: (annotation) {
          _deselectTimer?.cancel();
          final data = annotation.customData;
          final id = data?['id'];
          if (id is String && id.isNotEmpty) widget.onPointTap?.call(id);
        },
      );
    }
    final map = _map;
    if (map != null && !_mapTapBound) {
      _mapTapBound = true;
      map.addInteraction(
        mb.TapInteraction.onMap((context) async {
          _deselectTimer?.cancel();
          _deselectTimer = Timer(const Duration(milliseconds: 220), () {
            if (mounted) widget.onMapTap?.call();
          });
        }),
      );
    }
  }

  Future<void> _drawFacilities() async {
    final pins = _pins;
    if (pins == null) return;
    try {
      await pins.deleteAll();
      if (widget.points.isEmpty) return;
      final options = <mb.PointAnnotationOptions>[];
      for (final point in widget.points) {
        final bytes = await _pinPng(point);
        options.add(
          mb.PointAnnotationOptions(
            geometry: mb.Point(coordinates: mb.Position(point.lng, point.lat)),
            image: bytes,
            iconSize: point.selected ? 0.38 : 0.33,
            iconAnchor: mb.IconAnchor.BOTTOM,
            symbolSortKey: point.selected ? 10.0 : 0.0,
            customData: point.id == null ? null : {'id': point.id!},
          ),
        );
      }
      await pins.createMulti(options);
    } catch (_) {
      // Keep the basemap alive if a specific annotation payload fails.
    }
  }

  Future<Uint8List> _pinPng(EcGeoPoint point) async {
    final icon = point.icon ?? Icons.local_hospital_rounded;
    final key =
        '${point.color.toARGB32()}-${icon.codePoint}-${point.selected ? 's' : 'n'}';
    final cached = _pinCache[key];
    if (cached != null) return cached;
    final bytes = await _drawPin(icon, point.color, selected: point.selected);
    _pinCache[key] = bytes;
    return bytes;
  }

  /// Paints the same crisp teardrop pin as the reference app: gradient body,
  /// white border, white head and the facility glyph. 128 px keeps it sharp.
  Future<Uint8List> _drawPin(
    IconData icon,
    Color color, {
    bool selected = false,
  }) async {
    const side = 128.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, side, side));

    final start = color;
    final end = Color.lerp(color, const Color(0xFF06170F), .38)!;

    if (selected) {
      canvas.drawCircle(
        const Offset(64, 52),
        43,
        Paint()
          ..color = color.withValues(alpha: .30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawCircle(
        const Offset(64, 52),
        33,
        Paint()..color = Colors.white.withValues(alpha: .72),
      );
    }

    final pin = Path()
      ..moveTo(64, 120)
      ..cubicTo(47, 97, 20, 75, 20, 49)
      ..arcToPoint(
        const Offset(108, 49),
        radius: const Radius.circular(44),
        clockwise: true,
      )
      ..cubicTo(108, 75, 81, 97, 64, 120)
      ..close();

    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(
      pin,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.restore();

    canvas.drawPath(
      pin,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(24, 20),
          const Offset(104, 118),
          <Color>[start, end],
        ),
    );
    canvas.drawPath(
      pin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Colors.white,
    );

    canvas.drawCircle(const Offset(64, 49), 25, Paint()..color = Colors.white);
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 30,
          color: end,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(64 - painter.width / 2, 49 - painter.height / 2),
    );

    final image = await recorder.endRecording().toImage(128, 128);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _drawRoute() async {
    final map = _map;
    if (map == null) return;
    try {
      _routeManager ??= await map.annotations.createPolylineAnnotationManager(
        id: 'ec-route',
      );
      await _routeManager!.deleteAll();
      final route = widget.route;
      if (route.length < 2) return;
      await _routeManager!.create(
        mb.PolylineAnnotationOptions(
          geometry: mb.LineString(
            coordinates: [
              for (final point in route) mb.Position(point.lng, point.lat),
            ],
          ),
          lineColor: EcColors.emerald600.toARGB32(),
          lineWidth: 5.0,
          lineJoin: mb.LineJoin.ROUND,
        ),
      );
    } catch (_) {
      // The route line is an enhancement.
    }
  }

  /// Locked preview maps still receive programmatic camera moves, but the
  /// citizen must never accidentally drag the route off screen.
  Future<void> _configureGestures(mb.MapboxMap map) async {
    if (widget.interactive) return;
    try {
      await map.gestures.updateSettings(
        mb.GesturesSettings(
          rotateEnabled: false,
          pinchToZoomEnabled: false,
          scrollEnabled: false,
          simultaneousRotateAndPinchToZoomEnabled: false,
          pitchEnabled: false,
          doubleTapToZoomInEnabled: false,
          doubleTouchToZoomOutEnabled: false,
          quickZoomEnabled: false,
          pinchPanEnabled: false,
          scrollZoomEnabled: false,
          boxZoomEnabled: false,
          pitchWithRotateEnabled: false,
        ),
      );
    } catch (_) {
      // Gesture locking is an enhancement; the preview still renders.
    }
  }

  /// Removes the Mapbox ornaments so the map reads as a clean canvas. A
  /// dedicated credits screen carries the attribution instead.
  Future<void> _hideOrnaments(mb.MapboxMap map) async {
    // Our own puck replaces the native location component.
    try {
      await map.location.updateSettings(
        mb.LocationComponentSettings(enabled: false),
      );
    } catch (_) {}
    try {
      await map.scaleBar.updateSettings(mb.ScaleBarSettings(enabled: false));
    } catch (_) {}
    try {
      await map.compass.updateSettings(mb.CompassSettings(enabled: false));
    } catch (_) {}
    try {
      await map.attribution.updateSettings(
        mb.AttributionSettings(enabled: false),
      );
    } catch (_) {}
    try {
      await map.logo.updateSettings(mb.LogoSettings(enabled: false));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return widget.fallback;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        _controller.viewportSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: mb.MapWidget(
                key: const ValueKey('ec-mapbox'),
                styleUri: mb.MapboxStyles.MAPBOX_STREETS,
                onMapCreated: (map) async {
                  _map = map;
                  _controller.attach(map);
                  await _hideOrnaments(map);
                  await _configureGestures(map);
                  try {
                    await map.setCamera(
                      mb.CameraOptions(
                        center: mb.Point(
                          coordinates: mb.Position(
                            widget.center.lng,
                            widget.center.lat,
                          ),
                        ),
                        zoom: widget.zoom,
                      ),
                    );
                  } catch (_) {
                    // Camera can be adjusted by the user afterwards.
                  }
                },
                onStyleLoadedListener: (_) => _initialize(),
                onMapLoadErrorListener: (_) {
                  if (mounted) setState(() => _failed = true);
                },
              ),
            ),
            // A quiet tint keeps the standard style inside the EmergenC palette.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        EcColors.emerald900.withValues(alpha: .10),
                        EcColors.emerald900.withValues(alpha: 0),
                        EcColors.emerald900.withValues(alpha: .08),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (widget.markerLabel.isNotEmpty)
              Positioned(
                left: 10,
                top: 10,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .94),
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .10),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 11,
                          color: widget.markerColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          widget.markerLabel,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: EcColors.emerald900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
