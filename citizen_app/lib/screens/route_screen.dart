import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_tokens.dart';
import 'map_screen.dart';

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key, required this.facility});

  final Facility facility;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: EcMapPainter()),
                    ),
                  ),
                  const Positioned.fill(
                    child: CustomPaint(painter: _RoutePainter()),
                  ),
                  Positioned(
                    left: 12,
                    top: top + 8,
                    child: EcRoundButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                      semanticLabel: 'Back',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      EcPill(label: '1.2 km', tone: EcTone.green, icon: Icons.near_me_rounded),
                      EcPill(label: '6 min drive', tone: EcTone.gray, icon: Icons.directions_car_rounded),
                      EcPill(label: 'Entrance route', tone: EcTone.lime, icon: Icons.flag_rounded),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text('To the entrance', style: EcTheme.title),
                  const SizedBox(height: 4),
                  Text(
                    '${facility.name} · ${facility.address}',
                    style: EcTheme.small.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 12),
                  const _RouteStep(
                    icon: Icons.north_rounded,
                    title: 'Head north on Rizal Street',
                    detail: '450 m · continue past the plaza',
                  ),
                  const _RouteStep(
                    icon: Icons.turn_right_rounded,
                    title: 'Turn right at the north gate',
                    detail: '220 m · follow the green canopy',
                  ),
                  const _RouteStep(
                    icon: Icons.local_parking_rounded,
                    title: 'Park at the ER drop-off',
                    detail: 'Use the short-stay bay, not the main lot',
                  ),
                  _RouteStep(
                    icon: Icons.emergency_rounded,
                    title: 'Enter the emergency door',
                    detail: facility.entrance,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: EcColors.amberSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 14, color: EcColors.amber),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Route is illustrative. Follow traffic signs and the dispatcher.',
                            style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  EcPrimaryButton(
                    label: 'Start route',
                    icon: Icons.navigation_rounded,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Route started in the map.', style: EcTheme.small.copyWith(color: Colors.white)),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: EcColors.forest,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.82)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.7,
        size.width * 0.36,
        size.height * 0.55,
        size.width * 0.5,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 0.64,
        size.height * 0.45,
        size.width * 0.72,
        size.height * 0.46,
        size.width * 0.82,
        size.height * 0.4,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = EcColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.82),
      7,
      Paint()..color = EcColors.emerald,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.4),
      8,
      Paint()..color = EcColors.lime,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.4),
      8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RouteStep extends StatelessWidget {
  const _RouteStep({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: EcColors.emeraldSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: EcColors.emerald),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 9)),
                const SizedBox(height: 1),
                Text(detail, style: EcTheme.small.copyWith(fontSize: 7.5, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

