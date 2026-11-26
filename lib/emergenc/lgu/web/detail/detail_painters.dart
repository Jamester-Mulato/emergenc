import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';

// ---------------------------------------------------------------------------
// Ambient page backdrop
// ---------------------------------------------------------------------------

/// A paper-mint backdrop with two very quiet orbs and a dotted map grid.
/// Static on purpose: the detail screen already carries live timers.
class DetailPageBackdropPainter extends CustomPainter {
  const DetailPageBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F9F5), Color(0xFFF9FCFA), Color(0xFFEAF6EE)],
          stops: [0, .48, 1],
        ).createShader(rect),
    );

    _orb(
      canvas,
      Offset(size.width * .94, size.height * -.06),
      size.width * .42,
      EcColors.emerald300,
      .13,
    );
    _orb(
      canvas,
      Offset(size.width * .06, size.height * .82),
      size.width * .36,
      EcColors.limeDeep,
      .06,
    );

    final dot = Paint()..color = EcColors.emerald700.withValues(alpha: .035);
    for (var x = 0.0; x < size.width; x += 26) {
      for (var y = 0.0; y < size.height; y += 26) {
        canvas.drawCircle(Offset(x, y), .8, dot);
      }
    }
  }

  void _orb(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant DetailPageBackdropPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Hero texture
// ---------------------------------------------------------------------------

class DetailHeroPatternPainter extends CustomPainter {
  const DetailHeroPatternPainter({
    this.color = Colors.white,
    this.accent = EcColors.lime,
    this.opacity = .10,
  });

  final Color color;
  final Color accent;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: opacity);

    final center = Offset(size.width * .88, size.height * .04);
    for (var i = 1; i <= 8; i++) {
      canvas.drawCircle(center, 24.0 * i, line);
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = color.withValues(alpha: opacity * .48);
    for (var i = 0; i < 6; i++) {
      final y = size.height * .62 + i * 14;
      canvas.drawLine(
        Offset(size.width * .02, y),
        Offset(size.width * .42, y),
        grid,
      );
    }
    for (var i = 0; i < 7; i++) {
      final x = size.width * .02 + i * 24;
      canvas.drawLine(
        Offset(x, size.height * .62),
        Offset(x, size.height * .86),
        grid,
      );
    }

    final route = Path()
      ..moveTo(-8, size.height * .84)
      ..cubicTo(
        size.width * .18,
        size.height * .66,
        size.width * .34,
        size.height * .96,
        size.width * .52,
        size.height * .74,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .55,
        size.width * .8,
        size.height * .7,
        size.width + 12,
        size.height * .52,
      );
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = accent.withValues(alpha: .16),
    );

    final block = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: opacity * .5);
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .64 + i * 17,
            size.height * .76 + (i.isEven ? 0 : 12),
            10,
            10,
          ),
          const Radius.circular(3),
        ),
        block,
      );
    }

    final dot = Paint()..color = accent.withValues(alpha: .24);
    canvas.drawCircle(Offset(size.width * .74, size.height * .2), 3, dot);
    canvas.drawCircle(Offset(size.width * .8, size.height * .3), 2, dot);
    canvas.drawCircle(Offset(size.width * .9, size.height * .16), 2.4, dot);
  }

  @override
  bool shouldRepaint(covariant DetailHeroPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.accent != accent ||
        oldDelegate.opacity != opacity;
  }
}

// ---------------------------------------------------------------------------
// Approximate location map
// ---------------------------------------------------------------------------

class DetailMiniMapPainter extends CustomPainter {
  const DetailMiniMapPainter({
    this.accent = EcColors.emerald700,
    this.showRoute = true,
    this.showPin = true,
    this.showLabels = true,
    this.compact = false,
  });

  final Color accent;
  final bool showRoute;
  final bool showPin;
  final bool showLabels;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0FAF3), Color(0xFFDDEFE4)],
        ).createShader(rect),
    );

    final river = Path()
      ..moveTo(0, h * .8)
      ..cubicTo(w * .18, h * .7, w * .3, h * .94, w * .48, h * .84)
      ..cubicTo(w * .66, h * .73, w * .8, h * .88, w, h * .76)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFFCBEAE2));
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFB5DCD2),
    );

    final blockFill = Paint()..color = const Color(0xFFF8FCF9);
    final blockLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = const Color(0xFFD5E6DB);
    final blocks = <Rect>[
      Rect.fromLTWH(w * .05, h * .1, w * .15, h * .17),
      Rect.fromLTWH(w * .24, h * .07, w * .15, h * .2),
      Rect.fromLTWH(w * .44, h * .1, w * .12, h * .15),
      Rect.fromLTWH(w * .62, h * .07, w * .14, h * .2),
      Rect.fromLTWH(w * .81, h * .1, w * .14, h * .15),
      Rect.fromLTWH(w * .06, h * .38, w * .14, h * .16),
      Rect.fromLTWH(w * .25, h * .36, w * .11, h * .18),
      Rect.fromLTWH(w * .43, h * .34, w * .14, h * .18),
      Rect.fromLTWH(w * .63, h * .34, w * .13, h * .16),
      Rect.fromLTWH(w * .82, h * .36, w * .12, h * .16),
      Rect.fromLTWH(w * .08, h * .64, w * .11, h * .12),
      Rect.fromLTWH(w * .26, h * .62, w * .13, h * .13),
      Rect.fromLTWH(w * .44, h * .62, w * .11, h * .12),
    ];
    for (final block in blocks) {
      final rr = RRect.fromRectAndRadius(block, const Radius.circular(3));
      canvas.drawRRect(rr, blockFill);
      canvas.drawRRect(rr, blockLine);
    }

    final park = Paint()..color = const Color(0xFFD5EDD8);
    canvas.drawCircle(Offset(w * .36, h * .55), math.min(w, h) * .035, park);
    canvas.drawCircle(Offset(w * .72, h * .55), math.min(w, h) * .025, park);

    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void roadLine(double x1, double y1, double x2, double y2, double width) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        road..strokeWidth = width,
      );
    }

    roadLine(0, .3, 1, .3, compact ? 7 : 9);
    roadLine(.2, 0, .2, 1, compact ? 6 : 8);
    roadLine(.58, 0, .58, 1, compact ? 6 : 7);
    roadLine(0, .55, 1, .55, compact ? 5 : 6);
    roadLine(.78, 0, .78, 1, 4.5);
    roadLine(.37, 0, .37, 1, 3.4);

    final boundary = Path()
      ..moveTo(w * .04, h * .86)
      ..cubicTo(w * .2, h * .68, w * .42, h * .86, w * .58, h * .7)
      ..cubicTo(w * .74, h * .54, w * .86, h * .66, w * .98, h * .5);
    final dash = Paint()
      ..color = const Color(0xFF74A98B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final metric in boundary.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + 5.5, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dash);
        distance += 10;
      }
    }

    if (showRoute) {
      final route = Path()
        ..moveTo(w * .13, h * .86)
        ..cubicTo(w * .28, h * .66, w * .38, h * .72, w * .46, h * .55)
        ..cubicTo(w * .52, h * .42, w * .55, h * .44, w * .6, h * .35);
      final routePaint = Paint()
        ..color = accent.withValues(alpha: .62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (final metric in route.computeMetrics()) {
        var distance = 0.0;
        while (distance < metric.length) {
          final end = math.min(distance + 6, metric.length);
          canvas.drawPath(metric.extractPath(distance, end), routePaint);
          distance += 11;
        }
      }
      canvas.drawCircle(
        Offset(w * .13, h * .86),
        compact ? 3 : 3.8,
        Paint()..color = const Color(0xFF1D4ED8),
      );
    }

    if (showPin) {
      final pin = Offset(w * .6, h * .35);
      canvas.drawCircle(
        pin,
        compact ? 15 : 20,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  accent.withValues(alpha: .32),
                  accent.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: pin, radius: compact ? 15 : 20),
              ),
      );
      canvas.drawCircle(pin, compact ? 5.5 : 7, Paint()..color = accent);
      canvas.drawCircle(
        pin,
        compact ? 5.5 : 7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = Colors.white,
      );
    }

    if (showLabels) {
      _label(canvas, 'POBLACION 2', w * .06, h * .23, compact: compact);
      _label(canvas, 'SANGHAN', w * .63, h * .21, compact: compact);
      _label(canvas, 'BARANGAY HALL', w * .41, h * .48, compact: compact);
      _label(canvas, 'AGUSAN RIVER', w * .73, h * .92, compact: compact);
    }

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = EcColors.emerald700.withValues(alpha: .07);
    canvas.drawRect(rect, frame);
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    bool compact = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: EcTheme.bodyFamily,
          fontSize: compact ? 6.5 : 8,
          fontWeight: FontWeight.w700,
          letterSpacing: .8,
          color: const Color(0xFF7C9888),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant DetailMiniMapPainter oldDelegate) {
    return oldDelegate.accent != accent ||
        oldDelegate.showRoute != showRoute ||
        oldDelegate.showPin != showPin ||
        oldDelegate.showLabels != showLabels ||
        oldDelegate.compact != compact;
  }
}

// ---------------------------------------------------------------------------
// Spark line
// ---------------------------------------------------------------------------

class DetailSparkAreaPainter extends CustomPainter {
  const DetailSparkAreaPainter({
    required this.values,
    required this.color,
    this.fill = true,
    this.strokeWidth = 2,
  });

  final List<double> values;
  final Color color;
  final bool fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final span = (maxValue - minValue).abs() < .001 ? 1.0 : maxValue - minValue;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - minValue) / span) * (size.height - 4) - 2;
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
              color.withValues(alpha: .22),
              color.withValues(alpha: .02),
            ],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );

    final lastX = size.width;
    final lastY =
        size.height - ((values.last - minValue) / span) * (size.height - 4) - 2;
    canvas.drawCircle(Offset(lastX, lastY), 3.2, Paint()..color = color);
    canvas.drawCircle(Offset(lastX, lastY), 1.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant DetailSparkAreaPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.fill != fill ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

// ---------------------------------------------------------------------------
// Rings and dials
// ---------------------------------------------------------------------------

class DetailRingPainter extends CustomPainter {
  const DetailRingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
    this.ticks = 0,
    this.startAngle = -math.pi / 2,
    this.sweep = math.pi * 2,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;
  final int ticks;
  final double startAngle;
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = track,
    );

    final clamped = value.clamp(0.0, 1.0);
    if (clamped > 0) {
      canvas.drawArc(
        rect,
        startAngle,
        sweep * clamped,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    if (ticks > 0) {
      for (var i = 0; i <= ticks; i++) {
        final angle = startAngle + sweep * i / ticks;
        final inner = Offset(
          center.dx + math.cos(angle) * (radius + stroke * .82),
          center.dy + math.sin(angle) * (radius + stroke * .82),
        );
        final outer = Offset(
          center.dx + math.cos(angle) * (radius + stroke * 1.18),
          center.dy + math.sin(angle) * (radius + stroke * 1.18),
        );
        canvas.drawLine(
          inner,
          outer,
          Paint()
            ..strokeWidth = i <= (ticks * clamped) ? 1.6 : 1
            ..strokeCap = StrokeCap.round
            ..color = i <= (ticks * clamped)
                ? color.withValues(alpha: .55)
                : track.withValues(alpha: .9),
        );
      }
    }

    if (clamped > 0.001) {
      final angle = startAngle + sweep * clamped;
      final dot = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawCircle(dot, stroke * .42, Paint()..color = Colors.white);
      canvas.drawCircle(dot, stroke * .24, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant DetailRingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.stroke != stroke ||
        oldDelegate.ticks != ticks;
  }
}

class DetailGaugePainter extends CustomPainter {
  const DetailGaugePainter({
    required this.value,
    required this.color,
    required this.track,
    this.stroke = 8,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .92);
    final radius = math.min(size.width / 2, size.height * .86) - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = track,
    );

    final clamped = value.clamp(0.0, 1.0);
    if (clamped > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * clamped,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    for (var i = 0; i <= 8; i++) {
      final angle = math.pi + math.pi * i / 8;
      final r1 = radius - stroke * 1.15;
      final r2 = radius - stroke * 1.7;
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * r1,
          center.dy + math.sin(angle) * r1,
        ),
        Offset(
          center.dx + math.cos(angle) * r2,
          center.dy + math.sin(angle) * r2,
        ),
        Paint()
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round
          ..color = EcColors.borderStrong.withValues(alpha: .74),
      );
    }
  }

  @override
  bool shouldRepaint(covariant DetailGaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.stroke != stroke;
  }
}

// ---------------------------------------------------------------------------
// Audio waveform
// ---------------------------------------------------------------------------

class DetailWaveformPainter extends CustomPainter {
  const DetailWaveformPainter({
    required this.seed,
    required this.color,
    required this.soft,
    this.progress = .36,
    this.bars = 52,
  });

  final int seed;
  final Color color;
  final Color soft;
  final double progress;
  final int bars;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final gap = 3.0;
    final barWidth = (size.width - gap * (bars - 1)) / bars;
    final centerY = size.height / 2;

    for (var i = 0; i < bars; i++) {
      final noise = random.nextDouble();
      final envelope = math.sin(math.pi * i / (bars - 1));
      final height =
          (size.height * (.18 + noise * .82) * (.35 + envelope * .65)).clamp(
            2.5,
            size.height,
          );
      final x = i * (barWidth + gap);
      final played = i / bars <= progress;
      final paint = Paint()
        ..color = played ? color : soft
        ..strokeWidth = barWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x + barWidth / 2, centerY - height / 2),
        Offset(x + barWidth / 2, centerY + height / 2),
        paint,
      );
    }

    final playheadX = size.width * progress.clamp(0.0, 1.0);
    canvas.drawLine(
      Offset(playheadX, 2),
      Offset(playheadX, size.height - 2),
      Paint()
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: .75),
    );
    canvas.drawCircle(
      Offset(playheadX, centerY),
      3,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(playheadX, centerY),
      3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant DetailWaveformPainter oldDelegate) {
    return oldDelegate.seed != seed ||
        oldDelegate.color != color ||
        oldDelegate.soft != soft ||
        oldDelegate.progress != progress ||
        oldDelegate.bars != bars;
  }
}

// ---------------------------------------------------------------------------
// Audit hash strip
// ---------------------------------------------------------------------------

class DetailHashPainter extends CustomPainter {
  const DetailHashPainter({required this.seed, required this.color});

  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    var x = 0.0;
    final baseline = size.height * .5;
    while (x < size.width) {
      final width = 1.0 + random.nextDouble() * 2.6;
      final height = size.height * (.28 + random.nextDouble() * .72);
      canvas.drawRect(
        Rect.fromLTWH(x, baseline - height / 2, width, height),
        Paint()
          ..color = color.withValues(alpha: .32 + random.nextDouble() * .38),
      );
      x += width + 1.5 + random.nextDouble() * 2.4;
    }
  }

  @override
  bool shouldRepaint(covariant DetailHashPainter oldDelegate) {
    return oldDelegate.seed != seed || oldDelegate.color != color;
  }
}

// ---------------------------------------------------------------------------
// Small decorative rail
// ---------------------------------------------------------------------------

class DetailDottedRailPainter extends CustomPainter {
  const DetailDottedRailPainter({
    this.color = EcColors.borderStrong,
    this.spacing = 7,
    this.radius = 1.5,
  });

  final Color color;
  final double spacing;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = radius; y < size.height; y += spacing) {
      canvas.drawCircle(Offset(size.width / 2, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DetailDottedRailPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.radius != radius;
  }
}
