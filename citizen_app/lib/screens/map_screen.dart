import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_icons.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.onOpenFacility,
    required this.onOpenRoute,
  });

  final ValueChanged<Facility> onOpenFacility;
  final ValueChanged<Facility> onOpenRoute;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _selectedId = 'cdh';

  Facility get _selected => CareData.facilityById(_selectedId);

  static const _pins = [
    ('cdh', 0.57, 0.34),
    ('duay', 0.39, 0.47),
    ('cho', 0.51, 0.61),
    ('santiago', 0.68, 0.54),
    ('rhu', 0.22, 0.71),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: EcMapPainter()),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: top + 12,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xF2FFFFFF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: EcColors.line),
                    boxShadow: EcShadows.soft,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, size: 17, color: EcColors.emerald),
                      const SizedBox(width: 7),
                      Text('Search this area', style: EcTheme.small.copyWith(fontSize: 9.5)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 7),
              _MapSquareButton(
                icon: Icons.tune_rounded,
                onTap: () {},
                semanticLabel: 'Map filters',
              ),
            ],
          ),
        ),
        for (final pin in _pins)
          Positioned(
            left: size.width * pin.$2 - 14,
            top: size.height * pin.$3 - 14,
            child: _MapPin(
              facility: CareData.facilityById(pin.$1),
              selected: _selectedId == pin.$1,
              onTap: () => setState(() => _selectedId = pin.$1),
            ),
          ),
        Positioned(
          right: 12,
          bottom: 190,
          child: Column(
            children: [
              _MapSquareButton(
                icon: Icons.my_location_rounded,
                onTap: () {},
                semanticLabel: 'Recentre map',
              ),
              const SizedBox(height: 6),
              _MapSquareButton(
                icon: Icons.layers_rounded,
                onTap: () {},
                semanticLabel: 'Map layers',
              ),
            ],
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 145,
          child: _SelectedFacilityCard(
            facility: _selected,
            onDirections: () => widget.onOpenRoute(_selected),
            onDetails: () => widget.onOpenFacility(_selected),
          ),
        ),
      ],
    );
  }
}

class EcMapPainter extends CustomPainter {
  const EcMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320, size.height / 620);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 320, 620),
      Paint()..color = const Color(0xFFE8EFE8),
    );

    final park = Paint()..color = const Color(0xFFDDF0DF);
    canvas.drawCircle(const Offset(228, 212), 34, park);
    canvas.drawCircle(const Offset(70, 300), 26, park..color = const Color(0xFFE5F2E3));

    final roadBorder = Paint()
      ..color = const Color(0xFFD7E5D9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;

    final mainRoad = Path()
      ..moveTo(-20, 130)
      ..cubicTo(60, 120, 90, 190, 150, 190)
      ..cubicTo(210, 190, 250, 150, 340, 175);
    canvas.drawPath(mainRoad, road);
    canvas.drawPath(mainRoad, roadBorder);

    final vertical = Path()
      ..moveTo(40, -20)
      ..cubicTo(50, 100, 90, 220, 80, 360)
      ..cubicTo(70, 500, 50, 520, 70, 660);
    canvas.drawPath(
      vertical,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );

    final vertical2 = Path()
      ..moveTo(250, -20)
      ..cubicTo(230, 120, 260, 250, 240, 380)
      ..cubicTo(220, 520, 220, 520, 230, 660);
    canvas.drawPath(
      vertical2,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );

    final cross = Path()
      ..moveTo(-20, 420)
      ..cubicTo(70, 400, 110, 450, 180, 440)
      ..cubicTo(250, 430, 280, 400, 340, 430);
    canvas.drawPath(
      cross,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );

    final river = Path()
      ..moveTo(-10, 90)
      ..cubicTo(90, 80, 110, 60, 180, 80)
      ..cubicTo(250, 100, 280, 110, 330, 95);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFBFD9E8).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.facility,
    required this.selected,
    required this.onTap,
  });

  final Facility facility;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = facility.erTone == EcTone.amber ? EcColors.amber : EcColors.emerald;
    return Semantics(
      button: true,
      label: facility.name,
      child: EcPressable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.16 : 1,
          duration: const Duration(milliseconds: 180),
          curve: EcCurves.enter,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(14),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4708251A),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            transform: Matrix4.rotationZ(-0.785398),
            child: Transform.rotate(
              angle: 0.785398,
              child: Icon(
                ecFacilityIcon(facility.type),
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapSquareButton extends StatelessWidget {
  const _MapSquareButton({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xF2FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: EcColors.line),
          boxShadow: EcShadows.soft,
        ),
        child: Icon(icon, size: 18, color: EcColors.ink2),
      ),
    );
  }
}

class _SelectedFacilityCard extends StatelessWidget {
  const _SelectedFacilityCard({
    required this.facility,
    required this.onDirections,
    required this.onDetails,
  });

  final Facility facility;
  final VoidCallback onDirections;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EcColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E0B1F16),
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Row(
        children: [
          EcIconBubble(icon: ecFacilityIcon(facility.type), tone: facility.accent, size: 38, iconSize: 18),
          const SizedBox(width: 9),
          Expanded(
            child: GestureDetector(
              onTap: onDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    facility.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.h3.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${facility.type} · ${facility.distance} · ${facility.drive}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.small.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 4,
                    children: [
                      EcPill(label: facility.er, tone: facility.erTone, icon: Icons.schedule_rounded),
                      EcPill(label: 'Verified', tone: EcTone.lime, icon: Icons.verified_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          EcRoundButton(
            icon: Icons.directions_rounded,
            onTap: onDirections,
            semanticLabel: 'Directions',
          ),
        ],
      ),
    );
  }
}

