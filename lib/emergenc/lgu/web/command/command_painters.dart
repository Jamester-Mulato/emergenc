import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';

class CmdHeroContourPainter extends CustomPainter {
  const CmdHeroContourPainter({this.color = Colors.white});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = color.withValues(alpha: .045)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final contour = Path()
      ..moveTo(-10, size.height * .76)
      ..cubicTo(
        size.width * .20,
        size.height * .50,
        size.width * .38,
        size.height * .90,
        size.width * .58,
        size.height * .60,
      )
      ..cubicTo(
        size.width * .76,
        size.height * .34,
        size.width * .90,
        size.height * .52,
        size.width + 10,
        size.height * .22,
      );
    canvas.drawPath(
      contour,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: .14),
    );
    final contour2 = Path()
      ..moveTo(-10, size.height * .88)
      ..cubicTo(
        size.width * .24,
        size.height * .66,
        size.width * .44,
        size.height * 1.02,
        size.width * .64,
        size.height * .74,
      )
      ..cubicTo(
        size.width * .80,
        size.height * .52,
        size.width * .94,
        size.height * .66,
        size.width + 10,
        size.height * .40,
      );
    canvas.drawPath(
      contour2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: .08),
    );
    final dot = Paint()..color = EcColors.lime.withValues(alpha: .55);
    for (final offset in const [
      Offset(.16, .40),
      Offset(.48, .28),
      Offset(.72, .56),
      Offset(.34, .70),
    ]) {
      canvas.drawCircle(
        Offset(size.width * offset.dx, size.height * offset.dy),
        2,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CmdHeroContourPainter oldDelegate) =>
      oldDelegate.color != color;
}

class CmdRadarPainter extends CustomPainter {
  const CmdRadarPainter({
    required this.sweep,
    this.color = EcColors.emerald600,
    this.points = const [],
    this.showCrosshair = true,
  });

  final double sweep;
  final Color color;
  final List<Offset> points;
  final bool showCrosshair;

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
          ..color = EcColors.border.withValues(alpha: .7),
      );
    }
    if (showCrosshair) {
      final axis = Paint()
        ..color = EcColors.hairline
        ..strokeWidth = 1;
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
      angle - .52,
      1.04,
      true,
      Paint()
        ..shader = SweepGradient(
          startAngle: angle - .52,
          endAngle: angle + .52,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .20)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    for (final point in points) {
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
        ..color = color.withValues(alpha: .30),
    );
  }

  @override
  bool shouldRepaint(covariant CmdRadarPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.points != points ||
      oldDelegate.color != color ||
      oldDelegate.showCrosshair != showCrosshair;
}

class CmdPulsePainter extends CustomPainter {
  const CmdPulsePainter({required this.value, required this.color});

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
      maxRadius * .34,
      Paint()..color = color.withValues(alpha: .13),
    );
    canvas.drawCircle(center, maxRadius * .18, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CmdPulsePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class CmdGaugePainter extends CustomPainter {
  const CmdGaugePainter({
    required this.value,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .72);
    final radius = math.min(size.width, size.height) * .50;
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
        ..strokeWidth = 8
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
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    for (var i = 0; i <= 10; i++) {
      final angle = start + sweep * i / 10;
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
  bool shouldRepaint(covariant CmdGaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class CmdSparkPainter extends CustomPainter {
  const CmdSparkPainter({required this.values, required this.color});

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
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final last = Offset(
      size.width,
      size.height - ((values.last - min) / span) * (size.height - 2) - 1,
    );
    canvas.drawCircle(last, 2.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CmdSparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class CmdMapPainter extends CustomPainter {
  const CmdMapPainter({this.showLabels = true});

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
          colors: [Color(0xFFF2FAF4), Color(0xFFE4F4EA)],
        ).createShader(Offset.zero & size),
    );

    final block = Paint()..color = const Color(0xFFD9EEE2);
    final blocks = <Rect>[
      Rect.fromLTWH(w * .05, h * .10, w * .22, h * .18),
      Rect.fromLTWH(w * .33, h * .06, w * .18, h * .20),
      Rect.fromLTWH(w * .58, h * .08, w * .15, h * .17),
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
              fontSize: 6.5,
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
  bool shouldRepaint(covariant CmdMapPainter oldDelegate) =>
      oldDelegate.showLabels != showLabels;
}

class CmdHeatmapPainter extends CustomPainter {
  const CmdHeatmapPainter({required this.values});

  final List<List<double>> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final rows = values.length;
    final cols = values.first.length;
    const gap = 4.0;
    final cellW = (size.width - gap * (cols - 1)) / cols;
    final cellH = (size.height - gap * (rows - 1)) / rows;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final value = values[r][c].clamp(0.0, 1.0);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(c * (cellW + gap), r * (cellH + gap), cellW, cellH),
          Radius.circular(math.min(8, cellH * .30)),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..color = Color.lerp(EcColors.mint, EcColors.emerald600, value)!,
        );
        if (value > .62) {
          canvas.drawCircle(
            rect.center,
            1.5,
            Paint()..color = Colors.white.withValues(alpha: .55),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CmdHeatmapPainter oldDelegate) =>
      oldDelegate.values != values;
}

class CmdDonutPainter extends CustomPainter {
  const CmdDonutPainter({
    required this.segments,
    this.thickness = 18,
    this.gap = .035,
  });

  final List<CmdDonutSlice> segments;
  final double thickness;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - thickness / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    var start = -math.pi / 2;
    for (final segment in segments) {
      final sweep = math.pi * 2 * segment.value - gap;
      if (sweep <= 0) continue;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness
          ..strokeCap = StrokeCap.round
          ..color = segment.color,
      );
      start += sweep + gap;
    }
    canvas.drawCircle(
      center,
      radius - thickness * .75,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CmdDonutPainter oldDelegate) =>
      oldDelegate.segments != segments;
}

class CmdDonutSlice {
  const CmdDonutSlice({required this.value, required this.color});
  final double value;
  final Color color;
}

class CmdRoutePainter extends CustomPainter {
  const CmdRoutePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final start = Offset(8, y);
    final end = Offset(size.width - 8, y);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = EcColors.border;
    canvas.drawLine(start, end, base);
    final bead = Offset(
      start.dx + (end.dx - start.dx) * progress.clamp(0.0, 1.0),
      y,
    );
    canvas.drawLine(
      start,
      bead,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawCircle(bead, 6, Paint()..color = Colors.white);
    canvas.drawCircle(
      bead,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant CmdRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
