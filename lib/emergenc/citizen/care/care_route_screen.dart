import 'package:flutter/material.dart';

import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_mapbox.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'care_models.dart';
import 'route_service.dart';

/// Route preview in the EmergenC design: the facility, the road route, the
/// provider's distance and drive time, and its instructions when supplied.
///
/// When the map screen already resolved a live Mapbox route it is passed in, so
/// the hero distance, drive time and polyline are the real ones. Without a
/// route (or GPS) both values fall back to a dash instead of inventing data.
class CareRouteScreen extends StatelessWidget {
  const CareRouteScreen({super.key, required this.facility, this.route});

  final CareFacility facility;
  final CareRoutePath? route;

  double? get _distanceKm => route?.distanceKm;
  int? get _minutes => route?.minutes;

  String get _distanceLabel => _distanceKm == null
      ? '—'
      : (_distanceKm! < 10
            ? '${_distanceKm!.toStringAsFixed(1)} km'
            : '${_distanceKm!.round()} km');

  String get _driveLabel => _minutes == null ? '—' : '$_minutes min';

  List<String> get _steps => route?.steps ?? const [];

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Route preview',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    EcPill(
                      label: route == null ? 'NO ROUTE' : 'ROAD ROUTE',
                      color: route == null
                          ? EcColors.amber800
                          : EcColors.emerald700,
                      soft: route == null ? EcColors.amberSoft : EcColors.mint,
                      fontSize: 10.5,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF042416), Color(0xFF0A4B30)],
                    ),
                    borderRadius: BorderRadius.circular(EcRadius.xl),
                    boxShadow: EcShadows.greenGlow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facility.kind.label.toUpperCase(),
                        style: EcTheme.eyebrow.copyWith(
                          fontSize: 10.5,
                          color: EcColors.lime,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        facility.name,
                        style: EcTheme.h2.copyWith(
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        facility.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          height: 1.4,
                          color: EcColors.heroMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _RouteFact(
                            value: _distanceLabel,
                            label: 'route distance',
                          ),
                          const SizedBox(width: 20),
                          _RouteFact(value: _driveLabel, label: 'drive'),
                          const Spacer(),
                          EcPill(
                            label: facility.hoursLabel,
                            color: EcColors.emerald900,
                            soft: EcColors.lime,
                            fontSize: 10.5,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 260,
                  child: EcMapboxView(
                    center: EcMapLatLng(facility.routeLat, facility.routeLng),
                    zoom: 14.2,
                    markerLabel: facility.name,
                    markerColor: facility.kind.color,
                    radius: EcRadius.lg,
                    points: [
                      EcGeoPoint(
                        facility.lat,
                        facility.lng,
                        facility.kind.color,
                        icon: facility.kind.icon,
                        selected: !facility.hasEntrance,
                      ),
                      if (facility.hasEntrance)
                        EcGeoPoint(
                          facility.routeLat,
                          facility.routeLng,
                          EcColors.emerald700,
                          icon: Icons.login_rounded,
                          selected: true,
                        ),
                    ],
                    route: route?.points ?? const [],
                    fitRoute: true,
                    fitPadding: 44,
                    fallback: const CustomPaint(
                      painter: _RouteFallbackPainter(),
                      child: SizedBox.expand(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Directions', style: EcTheme.h3.copyWith(fontSize: 16)),
                const SizedBox(height: 8),
                if (_steps.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EcColors.surface2,
                      borderRadius: BorderRadius.circular(EcRadius.md),
                      border: Border.all(color: EcColors.hairline),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: EcColors.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            route == null
                                ? 'The road route is unavailable right now. '
                                      'Distance and drive time are not estimated. '
                                      'Try again with GPS and a network connection, '
                                      'or call the facility for directions.'
                                : 'The routing service returned a road route but '
                                      'no turn-by-turn instructions. Follow the '
                                      'route line and the entrance pin, or call the '
                                      'facility desk.',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < _steps.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == _steps.length - 1 ? 0 : 8,
                      ),
                      child: _StepCard(
                        index: '${i + 1}'.padLeft(2, '0'),
                        title: 'Step ${i + 1}',
                        detail: _steps[i],
                        last: i == _steps.length - 1,
                      ),
                    ),
                const SizedBox(height: 14),
                EcSheenButton(
                  label: 'Back to map',
                  icon: Icons.map_rounded,
                  height: 48,
                  onPressed: () {
                    state.selectFacility(facility.id);
                    Navigator.of(context).pop();
                    state.setCitizenTab(1);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: EcSheenButton(
                        label: 'Call facility',
                        icon: Icons.call_rounded,
                        tone: EcButtonTone.ghost,
                        height: 44,
                        onPressed: () => ecSnack(
                          context,
                          'Calling ${facility.name} (sample).',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: EcSheenButton(
                        label: 'Open file',
                        icon: Icons.description_rounded,
                        tone: EcButtonTone.ghost,
                        height: 44,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  route == null
                      ? 'No road route is available. Distance and drive time '
                            'stay as a dash; no straight-line estimate is shown '
                            'as road data.'
                      : 'Route, distance, drive time and instructions come from '
                            'Mapbox for this trip. The destination is the '
                            '${facility.hasEntrance ? 'published entrance pin' : 'building pin, because no entrance is published'}. '
                            'EmergenC does not track you or anyone else.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteFact extends StatelessWidget {
  const _RouteFact({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(fontSize: 19, color: Colors.white),
        ),
        Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.heroMuted,
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.index,
    required this.title,
    required this.detail,
    required this.last,
  });

  final String index;
  final String title;
  final String detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: EcColors.mint,
                shape: BoxShape.circle,
                border: Border.all(color: EcColors.emerald200),
              ),
              child: Text(
                index,
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: EcColors.emerald700,
                ),
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 26, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 10.5)),
                Text(
                  detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteFallbackPainter extends CustomPainter {
  const _RouteFallbackPainter();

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
      Rect.fromLTWH(w * .05, h * .16, w * .24, h * .22),
      Rect.fromLTWH(w * .38, h * .12, w * .18, h * .18),
      Rect.fromLTWH(w * .64, h * .18, w * .26, h * .20),
      Rect.fromLTWH(w * .08, h * .52, w * .22, h * .22),
      Rect.fromLTWH(w * .40, h * .50, w * .24, h * .22),
      Rect.fromLTWH(w * .70, h * .54, w * .22, h * .20),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        block,
      );
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, h * .42),
      Offset(w, h * .42),
      road..strokeWidth = 10,
    );
    canvas.drawLine(
      Offset(w * .34, 0),
      Offset(w * .34, h),
      road..strokeWidth = 8,
    );
    canvas.drawLine(
      Offset(w * .66, 0),
      Offset(w * .66, h),
      road..strokeWidth = 7,
    );
    final start = Offset(w * .18, h * .78);
    final end = Offset(w * .56, h * .42);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * .30, h * .60, w * .40, h * .56, end.dx, end.dy);
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = EcColors.emerald600.withValues(alpha: .30),
    );
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = EcColors.emerald600,
    );
    canvas.drawCircle(start, 9, Paint()..color = Colors.white);
    canvas.drawCircle(start, 6, Paint()..color = EcColors.sos);
    canvas.drawCircle(end, 10, Paint()..color = Colors.white);
    canvas.drawCircle(end, 7, Paint()..color = EcColors.emerald700);
  }

  @override
  bool shouldRepaint(covariant _RouteFallbackPainter oldDelegate) => false;
}
