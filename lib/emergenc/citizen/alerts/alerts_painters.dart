import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

class AlertRadarPainter extends CustomPainter {
  const AlertRadarPainter({
    required this.sweep,
    this.color = EcColors.emerald600,
    this.points = const [],
    this.showCrosshair = true,
    this.showPoints = true,
  });

  final double sweep;
  final Color color;
  final List<Offset> points;
  final bool showCrosshair;
  final bool showPoints;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 4;

    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(
        center,
        radius * i / 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = EcColors.border.withValues(alpha: .8),
      );
    }
    final axis = Paint()
      ..color = EcColors.hairline
      ..strokeWidth = 1;
    if (showCrosshair) {
      canvas.drawLine(
        Offset(center.dx - radius, center.dy),
        Offset(center.dx + radius, center.dy),
        axis,
      );
      canvas.drawLine(
        Offset(center.dx, center.dy - radius),
        Offset(center.dx, center.dy + radius),
        axis,
      );
    }

    final angle = sweep * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle - .48,
      .96,
      true,
      Paint()
        ..shader = SweepGradient(
          startAngle: angle - .48,
          endAngle: angle + .48,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .20)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    for (final point in points) {
      if (!showPoints) break;
      final position = Offset(
        center.dx + (point.dx * 2 - 1) * radius * .82,
        center.dy + (point.dy * 2 - 1) * radius * .82,
      );
      canvas.drawCircle(
        position,
        8,
        Paint()..color = EcColors.sos.withValues(alpha: .08),
      );
      canvas.drawCircle(position, 3.2, Paint()..color = EcColors.sos);
    }
    canvas.drawCircle(center, 3.5, Paint()..color = color);
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: .32),
    );
  }

  @override
  bool shouldRepaint(covariant AlertRadarPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.points != points ||
      oldDelegate.color != color ||
      oldDelegate.showCrosshair != showCrosshair ||
      oldDelegate.showPoints != showPoints;
}

class AlertWavePainter extends CustomPainter {
  const AlertWavePainter({
    required this.value,
    this.color = EcColors.lime,
    this.layers = 3,
  });

  final double value;
  final Color color;
  final int layers;

  @override
  void paint(Canvas canvas, Size size) {
    for (var l = 0; l < layers; l++) {
      final path = Path();
      final amplitude = 8.0 + l * 3;
      final phase = value * math.pi * 2 + l * .9;
      for (var x = 0.0; x <= size.width; x += 3) {
        final y =
            size.height / 2 +
            math.sin((x / size.width) * math.pi * 4 + phase) * amplitude;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = l == 0 ? 2 : 1
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: (l == 0 ? .40 : .16) / (l + 1)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant AlertWavePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class AlertPulsePainter extends CustomPainter {
  const AlertPulsePainter({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = math.min(size.width, size.height) / 2;
    for (var i = 0; i < 3; i++) {
      final t = (value + i / 3) % 1;
      canvas.drawCircle(
        center,
        maxRadius * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: .5 * (1 - t)),
      );
    }
    canvas.drawCircle(
      center,
      maxRadius * .36,
      Paint()..color = color.withValues(alpha: .14),
    );
    canvas.drawCircle(center, maxRadius * .20, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant AlertPulsePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class AlertGaugePainter extends CustomPainter {
  const AlertGaugePainter({
    required this.value,
    this.color = EcColors.amber800,
    this.track = EcColors.mint,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .72);
    final radius = math.min(size.width, size.height) * .52;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi;
    const sweep = math.pi;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = track,
    );
    final clamped = value.clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      start,
      sweep * clamped,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    for (var i = 0; i <= 8; i++) {
      final angle = start + sweep * i / 8;
      final inner =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 14);
      final outer =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 8);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..strokeWidth = 1
          ..color = EcColors.borderStrong,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AlertGaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class AlertBarsPainter extends CustomPainter {
  const AlertBarsPainter({
    required this.values,
    required this.colors,
    this.gap = .34,
  });

  final List<double> values;
  final List<Color> colors;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = values.reduce(math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final slot = size.width / values.length;
    final width = slot * (1 - gap);
    for (var i = 0; i < values.length; i++) {
      final h = values[i] / safeMax * (size.height - 4);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(slot * i + (slot - width) / 2, size.height - h, width, h),
        const Radius.circular(4),
      );
      final color = colors[i % colors.length];
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color.withValues(alpha: .35), color],
          ).createShader(rect.outerRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant AlertBarsPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class AlertMapPainter extends CustomPainter {
  const AlertMapPainter({this.showLabels = true});

  final bool showLabels;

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
          colors: [Color(0xFFF2FAF4), Color(0xFFE6F4EA)],
        ).createShader(Offset.zero & size),
    );

    final block = Paint()..color = const Color(0xFFDCEFE2);
    final blocks = <Rect>[
      Rect.fromLTWH(w * .05, h * .10, w * .23, h * .18),
      Rect.fromLTWH(w * .33, h * .06, w * .18, h * .20),
      Rect.fromLTWH(w * .58, h * .09, w * .15, h * .17),
      Rect.fromLTWH(w * .78, h * .12, w * .17, h * .20),
      Rect.fromLTWH(w * .06, h * .38, w * .17, h * .16),
      Rect.fromLTWH(w * .30, h * .36, w * .14, h * .19),
      Rect.fromLTWH(w * .54, h * .40, w * .18, h * .17),
      Rect.fromLTWH(w * .78, h * .42, w * .15, h * .18),
      Rect.fromLTWH(w * .08, h * .66, w * .15, h * .17),
      Rect.fromLTWH(w * .33, h * .64, w * .17, h * .18),
      Rect.fromLTWH(w * .60, h * .66, w * .14, h * .16),
      Rect.fromLTWH(w * .80, h * .70, w * .14, h * .16),
    ];
    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        block,
      );
    }

    final river = Path()
      ..moveTo(-10, h * .30)
      ..cubicTo(w * .24, h * .38, w * .46, h * .20, w * .66, h * .30)
      ..cubicTo(w * .82, h * .38, w * .92, h * .26, w + 10, h * .32);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..color = const Color(0xFFBDE5F4).withValues(alpha: .72),
    );

    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void line(double x1, double y1, double x2, double y2, double width) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        road..strokeWidth = width,
      );
    }

    line(0, .26, 1, .26, 10);
    line(0, .56, 1, .56, 8);
    line(0, .84, 1, .84, 6);
    line(.24, 0, .24, 1, 8);
    line(.54, 0, .54, 1, 10);
    line(.74, 0, .74, 1, 6);
    line(.40, 0, .40, 1, 4);

    final boundary = Path()
      ..moveTo(w * .03, h * .86)
      ..cubicTo(w * .20, h * .66, w * .42, h * .88, w * .60, h * .70)
      ..cubicTo(w * .76, h * .54, w * .88, h * .66, w * .99, h * .50);
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = EcColors.emerald300.withValues(alpha: .8);
    for (final metric in boundary.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + 6, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dash);
        distance += 11;
      }
    }

    if (showLabels) {
      void label(String text, double x, double y) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: .5,
              color: Color(0xFF8CA095),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(canvas, Offset(w * x, h * y));
      }

      label('POBLACION', .06, .44);
      label('SANGHAN', .58, .24);
      label('BAY-ANG', .36, .77);
      label('AGUSAN RIVER', .70, .38);
      label('COMAGASCAS', .71, .88);
    }
  }

  @override
  bool shouldRepaint(covariant AlertMapPainter oldDelegate) =>
      oldDelegate.showLabels != showLabels;
}

class AlertSparkPainter extends CustomPainter {
  const AlertSparkPainter({
    required this.values,
    this.color = EcColors.emerald600,
  });

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final min = values.reduce(math.min);
    final max = values.reduce(math.max);
    final span = (max - min).abs() < .01 ? 1.0 : max - min;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - min) / span) * (size.height - 2) - 1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant AlertSparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class AlertContourPainter extends CustomPainter {
  const AlertContourPainter({this.color = Colors.white});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = color.withValues(alpha: .05)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final contour = Path()
      ..moveTo(-10, size.height * .70)
      ..cubicTo(
        size.width * .22,
        size.height * .48,
        size.width * .42,
        size.height * .84,
        size.width * .60,
        size.height * .60,
      )
      ..cubicTo(
        size.width * .76,
        size.height * .40,
        size.width * .88,
        size.height * .54,
        size.width + 10,
        size.height * .30,
      );
    canvas.drawPath(
      contour,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: .14),
    );
  }

  @override
  bool shouldRepaint(covariant AlertContourPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AlertWindPainter extends CustomPainter {
  const AlertWindPainter({required this.direction});

  final double direction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = EcColors.border,
    );
    for (var i = 0; i < 16; i++) {
      final angle = math.pi * 2 * i / 16;
      final inner =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 4);
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..strokeWidth = 1
          ..color = EcColors.borderStrong,
      );
    }
    final angle = direction * math.pi * 2 - math.pi / 2;
    final tip =
        center + Offset(math.cos(angle), math.sin(angle)) * (radius - 7);
    final left =
        center + Offset(math.cos(angle + 2.5), math.sin(angle + 2.5)) * 8;
    final right =
        center + Offset(math.cos(angle - 2.5), math.sin(angle - 2.5)) * 8;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = EcColors.emerald600);
    canvas.drawCircle(center, 2.5, Paint()..color = EcColors.emerald700);
  }

  @override
  bool shouldRepaint(covariant AlertWindPainter oldDelegate) =>
      oldDelegate.direction != direction;
}
