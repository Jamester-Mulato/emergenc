import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';

// ---------------------------------------------------------------------------
// Hand-painted textures for the inbox. Everything is drawn from EmergenC
// colour tokens so the web surface stays in the same material family as the
// citizen app: no photography, no generic stock maps.
// ---------------------------------------------------------------------------

class InboxTopographyPainter extends CustomPainter {
  const InboxTopographyPainter({
    this.color = Colors.white,
    this.opacity = .10,
    this.offset = 0,
    this.lines = 7,
  });

  final Color color;
  final double opacity;
  final double offset;
  final int lines;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = color.withValues(alpha: opacity);
    final center = Offset(size.width * .82, size.height * .18 + offset * .03);
    for (var i = 0; i < lines; i++) {
      final radius = 42.0 + i * 30;
      final rect = Rect.fromCenter(
        center: center,
        width: radius * 1.65,
        height: radius,
      );
      canvas.drawOval(rect, paint);
    }
    final second = Offset(size.width * .18, size.height * 1.08);
    for (var i = 0; i < 5; i++) {
      final radius = 50.0 + i * 36;
      canvas.drawOval(
        Rect.fromCenter(
          center: second,
          width: radius * 1.9,
          height: radius * .9,
        ),
        paint..color = color.withValues(alpha: opacity * .62),
      );
    }
  }

  @override
  bool shouldRepaint(covariant InboxTopographyPainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity;
}

class InboxRoutePainter extends CustomPainter {
  const InboxRoutePainter({this.progress = 1, this.color = EcColors.lime});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .02, size.height * .82)
      ..cubicTo(
        size.width * .22,
        size.height * .58,
        size.width * .38,
        size.height * .96,
        size.width * .56,
        size.height * .66,
      )
      ..cubicTo(
        size.width * .72,
        size.height * .40,
        size.width * .84,
        size.height * .54,
        size.width * .98,
        size.height * .28,
      );
    final metric = path.computeMetrics().first;
    final extract = metric.extractPath(0, metric.length * progress.clamp(0, 1));
    canvas.drawPath(
      extract,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: .38),
    );
    for (var i = 0; i < 4; i++) {
      final distance = metric.length * (i / 3);
      final tangent = metric.getTangentForOffset(distance);
      if (tangent == null) continue;
      canvas.drawCircle(
        tangent.position,
        i == 3 ? 4.2 : 2.6,
        Paint()
          ..color = (i == 3 ? color : Colors.white).withValues(
            alpha: i == 3 ? .9 : .55,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant InboxRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class InboxAreaChartPainter extends CustomPainter {
  const InboxAreaChartPainter({
    required this.values,
    this.color = EcColors.lime,
    this.secondary,
    this.showDots = true,
    this.grid = true,
  });

  final List<double> values;
  final Color color;
  final List<double>? secondary;
  final bool showDots;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    if (grid) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: .09)
        ..strokeWidth = .7;
      for (var i = 1; i < 4; i++) {
        final y = size.height * i / 4;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
      for (var i = 1; i < 6; i++) {
        final x = size.width * i / 6;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
    }

    _drawLine(canvas, size, values, color, true);
    if (secondary != null && secondary!.length >= 2) {
      _drawLine(
        canvas,
        size,
        secondary!,
        Colors.white.withValues(alpha: .55),
        false,
      );
    }
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> data,
    Color lineColor,
    bool fill,
  ) {
    final min = data.reduce(math.min);
    final max = data.reduce(math.max);
    final span = (max - min).abs() < .01 ? 1.0 : max - min;
    final path = Path();
    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final x = size.width * i / (data.length - 1);
      final y = size.height - ((data[i] - min) / span) * (size.height - 12) - 6;
      points.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    if (fill) {
      final area = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lineColor.withValues(alpha: .30),
              lineColor.withValues(alpha: .02),
            ],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = lineColor,
    );
    if (showDots) {
      final last = points.last;
      canvas.drawCircle(
        last,
        4.2,
        Paint()..color = lineColor.withValues(alpha: .24),
      );
      canvas.drawCircle(last, 2.2, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant InboxAreaChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class InboxGaugePainter extends CustomPainter {
  const InboxGaugePainter({
    required this.value,
    this.color = EcColors.lime,
    this.track = const Color(0x22FFFFFF),
    this.start = math.pi * .78,
    this.sweep = math.pi * 1.44,
    this.stroke = 7,
    this.ticks = 9,
  });

  final double value;
  final Color color;
  final Color track;
  final double start;
  final double sweep;
  final double stroke;
  final int ticks;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = math.min(size.width, size.height) / 2 - stroke / 2 - 3;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      base,
    );

    final active = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep * value.clamp(0, 1),
      false,
      active,
    );

    final tickPaint = Paint()
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: .17);
    for (var i = 0; i <= ticks; i++) {
      final angle = start + sweep * i / ticks;
      final outer = Offset(
        center.dx + math.cos(angle) * (radius - stroke - 1),
        center.dy + math.sin(angle) * (radius - stroke - 1),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - stroke - 5),
        center.dy + math.sin(angle) * (radius - stroke - 5),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InboxGaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class InboxDonutPainter extends CustomPainter {
  const InboxDonutPainter({
    required this.segments,
    this.stroke = 9,
    this.gap = .045,
  });

  final List<InboxDonutSegment> segments;
  final double stroke;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (sum, item) => sum + item.value);
    if (total <= 0) return;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - stroke / 2 - 1;
    var angle = -math.pi / 2;
    for (final segment in segments) {
      final sweep = (segment.value / total) * math.pi * 2;
      final drawSweep = math.max(0.0, sweep - gap);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        drawSweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = segment.color,
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant InboxDonutPainter oldDelegate) =>
      oldDelegate.segments != segments;
}

class InboxDonutSegment {
  const InboxDonutSegment({
    required this.value,
    required this.color,
    required this.label,
  });

  final double value;
  final Color color;
  final String label;
}

class InboxMiniMapPainter extends CustomPainter {
  const InboxMiniMapPainter({
    this.pinX = .5,
    this.pinY = .5,
    this.pinColor = EcColors.emerald700,
    this.reveal = 1,
  });

  final double pinX;
  final double pinY;
  final Color pinColor;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF1FAF4), Color(0xFFE5F4EA)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    final blockPaint = Paint()..color = Colors.white.withValues(alpha: .72);
    final blocks = [
      Rect.fromLTWH(
        size.width * .08,
        size.height * .12,
        size.width * .20,
        size.height * .17,
      ),
      Rect.fromLTWH(
        size.width * .33,
        size.height * .08,
        size.width * .15,
        size.height * .23,
      ),
      Rect.fromLTWH(
        size.width * .55,
        size.height * .14,
        size.width * .25,
        size.height * .14,
      ),
      Rect.fromLTWH(
        size.width * .11,
        size.height * .40,
        size.width * .14,
        size.height * .20,
      ),
      Rect.fromLTWH(
        size.width * .34,
        size.height * .42,
        size.width * .22,
        size.height * .14,
      ),
      Rect.fromLTWH(
        size.width * .67,
        size.height * .40,
        size.width * .19,
        size.height * .22,
      ),
      Rect.fromLTWH(
        size.width * .14,
        size.height * .74,
        size.width * .25,
        size.height * .16,
      ),
      Rect.fromLTWH(
        size.width * .48,
        size.height * .70,
        size.width * .15,
        size.height * .19,
      ),
      Rect.fromLTWH(
        size.width * .72,
        size.height * .71,
        size.width * .18,
        size.height * .15,
      ),
    ];
    for (final block in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(block, const Radius.circular(2.5)),
        blockPaint,
      );
    }

    final roadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: .88);
    final thinRoad = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: .72);

    final road = Path()
      ..moveTo(0, size.height * .34)
      ..cubicTo(
        size.width * .26,
        size.height * .31,
        size.width * .38,
        size.height * .38,
        size.width * .55,
        size.height * .35,
      )
      ..cubicTo(
        size.width * .70,
        size.height * .32,
        size.width * .82,
        size.height * .36,
        size.width,
        size.height * .32,
      );
    canvas.drawPath(road, roadPaint);

    final cross = Path()
      ..moveTo(size.width * .30, 0)
      ..lineTo(size.width * .32, size.height * .42)
      ..lineTo(size.width * .29, size.height);
    canvas.drawPath(cross, roadPaint);

    final side = Path()
      ..moveTo(size.width * .62, size.height * .05)
      ..cubicTo(
        size.width * .58,
        size.height * .30,
        size.width * .64,
        size.height * .56,
        size.width * .61,
        size.height,
      );
    canvas.drawPath(side, thinRoad);

    final river = Path()
      ..moveTo(size.width * .92, 0)
      ..cubicTo(
        size.width * .84,
        size.height * .22,
        size.width * .94,
        size.height * .44,
        size.width * .86,
        size.height * .62,
      )
      ..cubicTo(
        size.width * .80,
        size.height * .76,
        size.width * .88,
        size.height * .90,
        size.width * .83,
        size.height,
      );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFBEE7DA).withValues(alpha: .9),
    );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFDDF4EC),
    );

    // Barangay labels.
    _label(canvas, 'POBLACION', Offset(size.width * .08, size.height * .06));
    _label(canvas, 'SANGHAN', Offset(size.width * .68, size.height * .60));
    _label(canvas, 'BAY-ANG', Offset(size.width * .10, size.height * .62));

    // Accuracy halo + pin.
    final pin = Offset(
      size.width * pinX.clamp(.08, .92),
      size.height * pinY.clamp(.10, .9),
    );
    canvas.drawCircle(
      pin,
      26 * reveal,
      Paint()..color = pinColor.withValues(alpha: .08),
    );
    canvas.drawCircle(
      pin,
      15 * reveal,
      Paint()..color = pinColor.withValues(alpha: .12),
    );
    final pinPath = Path()
      ..moveTo(pin.dx, pin.dy + 8)
      ..cubicTo(
        pin.dx - 9,
        pin.dy - 3,
        pin.dx - 7,
        pin.dy - 14,
        pin.dx,
        pin.dy - 14,
      )
      ..cubicTo(
        pin.dx + 7,
        pin.dy - 14,
        pin.dx + 9,
        pin.dy - 3,
        pin.dx,
        pin.dy + 8,
      )
      ..close();
    canvas.drawPath(pinPath, Paint()..color = pinColor.withValues(alpha: .95));
    canvas.drawCircle(
      Offset(pin.dx, pin.dy - 7),
      3,
      Paint()..color = Colors.white,
    );
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: .7,
          color: EcColors.emerald800.withValues(alpha: .35),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant InboxMiniMapPainter oldDelegate) =>
      oldDelegate.pinX != pinX ||
      oldDelegate.pinY != pinY ||
      oldDelegate.pinColor != pinColor ||
      oldDelegate.reveal != reveal;
}

class InboxWaveformPainter extends CustomPainter {
  const InboxWaveformPainter({
    this.color = EcColors.emerald600,
    this.progress = .55,
    this.bars = 26,
    this.seed = 7,
  });

  final Color color;
  final double progress;
  final int bars;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final gap = size.width / bars;
    final width = math.max(1.6, gap * .42);
    for (var i = 0; i < bars; i++) {
      final factor = .22 + random.nextDouble() * .78;
      final height = math.max(3.0, size.height * factor);
      final x = i * gap + gap / 2;
      final played = i / bars <= progress;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, size.height / 2),
            width: width,
            height: height,
          ),
          Radius.circular(width),
        ),
        Paint()
          ..color = played
              ? color.withValues(alpha: .9)
              : color.withValues(alpha: .24),
      );
    }
  }

  @override
  bool shouldRepaint(covariant InboxWaveformPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class InboxHeatPainter extends CustomPainter {
  const InboxHeatPainter({this.color = EcColors.emerald600, this.seed = 4});

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    const columns = 14;
    const rows = 4;
    final cellW = size.width / columns;
    final cellH = size.height / rows;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final intensity = random.nextDouble();
        final rect = Rect.fromLTWH(
          column * cellW + 1.4,
          row * cellH + 1.4,
          cellW - 2.8,
          cellH - 2.8,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(2)),
          Paint()
            ..color = Color.lerp(
              const Color(0xFFEDF5F0),
              color,
              intensity * .75,
            )!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant InboxHeatPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.seed != seed;
}

class InboxGridPainter extends CustomPainter {
  const InboxGridPainter({
    this.color = EcColors.emerald700,
    this.opacity = .035,
    this.step = 24,
  });

  final Color color;
  final double opacity;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = .8;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant InboxGridPainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.step != step;
}

class InboxPulseRingsPainter extends CustomPainter {
  const InboxPulseRingsPainter({
    required this.value,
    this.color = EcColors.lime,
    this.rings = 3,
  });

  final double value;
  final Color color;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = math.min(size.width, size.height) / 2;
    for (var i = 0; i < rings; i++) {
      final phase = (value + i / rings) % 1;
      final radius = maxRadius * phase;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: (1 - phase) * .32),
      );
    }
    canvas.drawCircle(
      center,
      3.2,
      Paint()..color = color.withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(covariant InboxPulseRingsPainter oldDelegate) =>
      oldDelegate.value != value;
}

class InboxDashedLinePainter extends CustomPainter {
  const InboxDashedLinePainter({
    this.color = EcColors.borderStrong,
    this.dash = 4,
    this.gap = 4,
    this.stroke = 1,
  });

  final Color color;
  final double dash;
  final double gap;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + dash, size.height / 2),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant InboxDashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class InboxHourglassPainter extends CustomPainter {
  const InboxHourglassPainter({
    required this.progress,
    this.color = EcColors.amber800,
    this.track = const Color(0xFFF0E3C2),
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .16, size.height * .10)
      ..lineTo(size.width * .84, size.height * .10)
      ..lineTo(size.width * .54, size.height * .50)
      ..lineTo(size.width * .84, size.height * .90)
      ..lineTo(size.width * .16, size.height * .90)
      ..lineTo(size.width * .46, size.height * .50)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = color.withValues(alpha: .35),
    );
    final fill = Path()
      ..moveTo(size.width * .20, size.height * .14)
      ..lineTo(size.width * .80, size.height * .14)
      ..lineTo(size.width * .52, size.height * .47)
      ..lineTo(size.width * .48, size.height * .47)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = color.withValues(alpha: .18 + progress * .35),
    );
    canvas.drawLine(
      Offset(size.width * .20, size.height * .86),
      Offset(size.width * .80, size.height * .86),
      Paint()
        ..strokeWidth = 1
        ..color = track,
    );
  }

  @override
  bool shouldRepaint(covariant InboxHourglassPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
