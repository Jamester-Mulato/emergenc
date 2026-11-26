import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_mapbox.dart';
import '../care/care_data.dart';
import '../care/care_models.dart';
import 'home_painters.dart';
import 'home_top_bar.dart';

/// The top of Home: the medical map, the greeting, the search and the city
/// counters. This follows the arrangement of the reference app - map first,
/// actions floating over it - while keeping the EmergenC material.
class HomeMapBand extends StatelessWidget {
  const HomeMapBand({
    super.key,
    required this.state,
    required this.onAlerts,
    required this.onProfile,
    required this.searchController,
    required this.onQueryChanged,
    required this.onFilter,
    required this.puck,
    required this.controller,
  });

  final EcAppState state;
  final VoidCallback onAlerts;
  final VoidCallback onProfile;
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onFilter;
  final ValueListenable<EcMapPuck?> puck;
  final EcMapboxController controller;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height * .47).clamp(
      320.0,
      430.0,
    );
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          EcMapboxView(
            center: const EcMapLatLng(9.1224, 125.5347),
            zoom: 13.1,
            points: [
              for (final facility in CareData.facilities)
                EcGeoPoint(
                  facility.lat,
                  facility.lng,
                  facility.kind.color,
                  icon: facility.kind.icon,
                ),
            ],
            radius: 0,
            puck: puck,
            controller: controller,
            fallback: const CustomPaint(painter: _HomeBandMapPainter()),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 150,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: .95),
                      Colors.white.withValues(alpha: .62),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 150,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      EcColors.bg.withValues(alpha: .92),
                      EcColors.bg.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 8,
              20,
              34,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeTopBar(
                  state: state,
                  onAlerts: onAlerts,
                  onProfile: onProfile,
                ),
                const SizedBox(height: 12),
                _SearchField(
                  controller: searchController,
                  onChanged: onQueryChanged,
                  onFilter: onFilter,
                ),
                const Spacer(),
                const _CityInfoPills(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onFilter,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .96),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.border),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 18,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: EcTheme.small.copyWith(fontSize: 11, height: 1.2),
              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Search hospital, ER or EMS',
                hintStyle: EcTheme.small.copyWith(
                  fontSize: 11,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return EcPressable(
                onTap: () {
                  controller.clear();
                  onChanged('');
                },
                child: const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: EcColors.muted,
                  ),
                ),
              );
            },
          ),
          EcPressable(
            onTap: onFilter,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: EcColors.mint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 14,
                color: EcColors.emerald700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBandMapPainter extends CustomPainter {
  const _HomeBandMapPainter();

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
          colors: [Color(0xFFF2FAF4), Color(0xFFE3F3E9)],
        ).createShader(Offset.zero & size),
    );
    final block = Paint()..color = const Color(0xFFD7EEE0);
    for (final rect in <Rect>[
      Rect.fromLTWH(w * .05, h * .16, w * .22, h * .14),
      Rect.fromLTWH(w * .33, h * .12, w * .20, h * .15),
      Rect.fromLTWH(w * .62, h * .18, w * .24, h * .16),
      Rect.fromLTWH(w * .08, h * .42, w * .20, h * .14),
      Rect.fromLTWH(w * .36, h * .40, w * .24, h * .16),
      Rect.fromLTWH(w * .68, h * .44, w * .20, h * .14),
      Rect.fromLTWH(w * .06, h * .66, w * .24, h * .14),
      Rect.fromLTWH(w * .38, h * .68, w * .22, h * .14),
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
      ..moveTo(-8, h * .90)
      ..cubicTo(w * .26, h * .74, w * .50, h * .98, w * .78, h * .78)
      ..cubicTo(w * .90, h * .70, w + 8, h * .82, w + 8, h * .82);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = const Color(0xFFBDE5F4).withValues(alpha: .70),
    );

    final radar = HomeRadarPainter(sweep: .22, showLabels: false);
    radar.paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _HomeBandMapPainter oldDelegate) => false;
}

class _CityInfoPills extends StatelessWidget {
  const _CityInfoPills();

  @override
  Widget build(BuildContext context) {
    final open = CareData.facilities
        .where((facility) => facility.open24)
        .length;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              EcPill(
                label: '${CareData.facilities.length} facilities',
                icon: Icons.local_hospital_rounded,
                color: EcColors.emerald800,
                soft: Colors.white,
                fontSize: 10.5,
              ),
              EcPill(
                label: '$open open 24/7',
                icon: Icons.schedule_rounded,
                color: EcColors.emerald800,
                soft: EcColors.lime,
                fontSize: 10.5,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
