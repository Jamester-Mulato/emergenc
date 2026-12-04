import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

enum EcMapVariant { hero, full, route }

class EcMapArt extends StatelessWidget {
  const EcMapArt({super.key, required this.variant});

  final EcMapVariant variant;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EcMapPainter(variant),
      isComplex: true,
      child: const SizedBox.expand(),
    );
  }
}

class _EcMapPainter extends CustomPainter {
  const _EcMapPainter(this.variant);

  final EcMapVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFE2F2E6));

    final park = Paint()..color = const Color(0xFFD2EBD8);
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.26), size.width * 0.12, park);
    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.72), size.width * 0.09, park);

    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final casing = Paint()
      ..color = EcColors.outlineVariant.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final main = Path()
      ..moveTo(-size.width * 0.06, size.height * 0.2)
      ..cubicTo(size.width * 0.2, size.height * 0.16, size.width * 0.32, size.height * 0.34, size.width * 0.52, size.height * 0.34)
      ..cubicTo(size.width * 0.74, size.height * 0.34, size.width * 0.82, size.height * 0.24, size.width * 1.06, size.height * 0.28);
    road.strokeWidth = size.width * 0.06;
    casing.strokeWidth = size.width * 0.066;
    canvas.drawPath(main, casing);
    canvas.drawPath(main, road);

    final vertical = Path()
      ..moveTo(size.width * 0.14, -size.height * 0.05)
      ..cubicTo(size.width * 0.18, size.height * 0.2, size.width * 0.28, size.height * 0.46, size.width * 0.24, size.height * 0.66)
      ..cubicTo(size.width * 0.2, size.height * 0.84, size.width * 0.16, size.height * 0.94, size.width * 0.2, size.height * 1.05);
    canvas.drawPath(
      vertical,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.045
        ..strokeCap = StrokeCap.round,
    );

    final vertical2 = Path()
      ..moveTo(size.width * 0.78, -size.height * 0.05)
      ..cubicTo(size.width * 0.72, size.height * 0.2, size.width * 0.8, size.height * 0.44, size.width * 0.74, size.height * 0.66)
      ..cubicTo(size.width * 0.68, size.height * 0.84, size.width * 0.68, size.height * 0.94, size.width * 0.7, size.height * 1.05);
    canvas.drawPath(
      vertical2,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.036
        ..strokeCap = StrokeCap.round,
    );

    final cross = Path()
      ..moveTo(-size.width * 0.04, size.height * 0.68)
      ..cubicTo(size.width * 0.22, size.height * 0.64, size.width * 0.36, size.height * 0.73, size.width * 0.54, size.height * 0.71)
      ..cubicTo(size.width * 0.74, size.height * 0.69, size.width * 0.84, size.height * 0.62, size.width * 1.04, size.height * 0.66);
    canvas.drawPath(
      cross,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.05
        ..strokeCap = StrokeCap.round,
    );

    final river = Path()
      ..moveTo(-size.width * 0.02, size.height * 0.1)
      ..cubicTo(size.width * 0.22, size.height * 0.08, size.width * 0.32, size.height * 0.02, size.width * 0.52, size.height * 0.08)
      ..cubicTo(size.width * 0.72, size.height * 0.14, size.width * 0.84, size.height * 0.1, size.width * 1.02, size.height * 0.1);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFBFD9E8).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.026
        ..strokeCap = StrokeCap.round,
    );

    if (variant == EcMapVariant.hero) {
      final route = Path()
        ..moveTo(size.width * 0.18, size.height * 0.82)
        ..cubicTo(size.width * 0.3, size.height * 0.72, size.width * 0.42, size.height * 0.62, size.width * 0.62, size.height * 0.48);
      _dash(canvas, route, EcColors.primaryContainer, 3, 6, 5);
      canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.36),
        6,
        Paint()..color = EcColors.errorContainer,
      );
    }

    if (variant == EcMapVariant.route) {
      final route = Path()
        ..moveTo(size.width * 0.12, size.height * 0.86)
        ..cubicTo(size.width * 0.28, size.height * 0.74, size.width * 0.36, size.height * 0.5, size.width * 0.54, size.height * 0.46)
        ..cubicTo(size.width * 0.7, size.height * 0.42, size.width * 0.78, size.height * 0.3, size.width * 0.9, size.height * 0.2);
      _dash(canvas, route, EcColors.primaryContainer, 5, 8, 5);
      canvas.drawCircle(
        Offset(size.width * 0.12, size.height * 0.86),
        7,
        Paint()..color = EcColors.primaryContainer,
      );
      canvas.drawCircle(
        Offset(size.width * 0.12, size.height * 0.86),
        7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        Offset(size.width * 0.9, size.height * 0.2),
        8,
        Paint()..color = EcColors.tertiaryFixed,
      );
      canvas.drawCircle(
        Offset(size.width * 0.9, size.height * 0.2),
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    final random = math.Random(4);
    final speck = Paint()..color = EcColors.primary.withValues(alpha: 0.035);
    for (var i = 0; i < 420; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
        random.nextDouble() * 0.8,
        speck,
      );
    }
  }

  void _dash(Canvas canvas, Path path, Color color, double width, double dash, double gap) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EcMapPainter oldDelegate) => oldDelegate.variant != variant;
}
