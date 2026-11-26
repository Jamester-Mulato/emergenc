import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

/// A soft topographic pattern for the emerald hero. Concentric rings plus a
/// sparse field of survey dots keep the panel from feeling like a flat block.
class HomeTopographicPainter extends CustomPainter {
  const HomeTopographicPainter({
    required this.color,
    this.opacity = 0.12,
    this.offset = 0,
  });

  final Color color;
  final double opacity;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: opacity);
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = color.withValues(alpha: opacity * 0.6);

    final center = Offset(size.width * 0.84, size.height * 0.16 - offset);
    for (var i = 1; i <= 11; i++) {
      final radius = 22.0 * i;
      final path = Path();
      for (var a = 0; a <= 48; a++) {
        final angle = (a / 48) * math.pi * 2;
        final wobble = 1 + 0.055 * math.sin(angle * 3 + i * 0.5);
        final point =
            center +
            Offset(
              math.cos(angle) * radius * wobble,
              math.sin(angle) * radius * wobble,
            );
        if (a == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, i.isEven ? line : thin);
    }

    final dots = Paint()..color = color.withValues(alpha: opacity * 0.8);
    for (var i = 0; i < 24; i++) {
      final x = (i * 47.0 + 17) % size.width;
      final y = (i * 61.0 + 23) % (size.height * 0.6);
      canvas.drawCircle(Offset(x, y), i % 4 == 0 ? 1.8 : 1.1, dots);
    }

    final wedge = Path()
      ..moveTo(size.width * 0.05, size.height)
      ..lineTo(size.width * 0.32, size.height * 0.74)
      ..lineTo(size.width * 0.5, size.height)
      ..close();
    canvas.drawPath(
      wedge,
      Paint()..color = color.withValues(alpha: opacity * 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant HomeTopographicPainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity;
}

/// Expanding rings behind the 911 panel. Three offset waves create a pulse
/// without drawing a blurred shadow or a full-screen animation.
class HomeEmergencyPulsePainter extends CustomPainter {
  const HomeEmergencyPulsePainter({
    required this.animation,
    this.color = Colors.white,
  });

  final Animation<double> animation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.12, size.height * 0.5);
    final maxRadius = size.width * 0.32;
    for (var i = 0; i < 3; i++) {
      final t = (animation.value + i / 3) % 1;
      final radius = 18 + maxRadius * t;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: 0.22 * (1 - t)),
      );
    }
    canvas.drawCircle(
      center,
      16,
      Paint()..color = color.withValues(alpha: 0.15),
    );
  }

  @override
  bool shouldRepaint(covariant HomeEmergencyPulsePainter oldDelegate) => true;
}

/// A map-like radar with a rotating sweep. Roads, river, blocks and pins are
/// drawn at phone scale; pins are separate widgets so they can pulse and be
/// hit-tested.
class HomeRadarPainter extends CustomPainter {
  const HomeRadarPainter({
    required this.sweep,
    required this.showLabels,
    this.boardColor = const Color(0xFFF1FAF4),
  });

  final double sweep;
  final bool showLabels;
  final Color boardColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2FBF5), Color(0xFFE2F3E8)],
        ).createShader(rect),
    );

    final blockPaint = Paint()..color = const Color(0xFFD5EDE0);
    final blockAccent = Paint()..color = const Color(0xFFC9E7D7);
    final blocks = <Rect>[
      Rect.fromLTWH(
        size.width * .06,
        size.height * .12,
        size.width * .24,
        size.height * .18,
      ),
      Rect.fromLTWH(
        size.width * .62,
        size.height * .08,
        size.width * .26,
        size.height * .16,
      ),
      Rect.fromLTWH(
        size.width * .10,
        size.height * .60,
        size.width * .22,
        size.height * .22,
      ),
      Rect.fromLTWH(
        size.width * .68,
        size.height * .68,
        size.width * .22,
        size.height * .18,
      ),
      Rect.fromLTWH(
        size.width * .38,
        size.height * .42,
        size.width * .14,
        size.height * .12,
      ),
      Rect.fromLTWH(
        size.width * .42,
        size.height * .82,
        size.width * .18,
        size.height * .12,
      ),
    ];
    for (var i = 0; i < blocks.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(blocks[i], const Radius.circular(8)),
        i.isEven ? blockPaint : blockAccent,
      );
    }

    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    final roadThin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.9);

    final main = Path()
      ..moveTo(-12, size.height * .76)
      ..cubicTo(
        size.width * .28,
        size.height * .55,
        size.width * .55,
        size.height * .94,
        size.width + 12,
        size.height * .46,
      );
    canvas.drawPath(main, road);

    final cross = Path()
      ..moveTo(size.width * .34, -10)
      ..cubicTo(
        size.width * .4,
        size.height * .34,
        size.width * .3,
        size.height * .7,
        size.width * .45,
        size.height + 10,
      );
    canvas.drawPath(cross, roadThin);

    final river = Path()
      ..moveTo(-10, size.height * .28)
      ..cubicTo(
        size.width * .3,
        size.height * .34,
        size.width * .48,
        size.height * .16,
        size.width + 10,
        size.height * .30,
      );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = const Color(0xFFBFE6F5).withValues(alpha: 0.78),
    );

    final center = Offset(size.width * .52, size.height * .5);
    final radius = size.width * .42;
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          EcColors.emerald600.withValues(alpha: 0.18),
          Colors.transparent,
        ],
        stops: const [0, 0.16, 0.32],
        transform: GradientRotation(sweep * math.pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sweepPaint);

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        center,
        radius * i / 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = EcColors.emerald700.withValues(alpha: 0.11),
      );
    }

    if (showLabels) {
      _label(canvas, 'POBLACION', Offset(size.width * .08, size.height * .4));
      _label(
        canvas,
        'AGUSAN RIVER',
        Offset(size.width * .56, size.height * .22),
      );
      _label(canvas, 'SANGHAN', Offset(size.width * .68, size.height * .84));
      _label(canvas, 'BAY-ANG', Offset(size.width * .10, size.height * .84));
    }
  }

  void _label(Canvas canvas, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Color(0xFF88A596),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant HomeRadarPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.showLabels != showLabels ||
      oldDelegate.boardColor != boardColor;
}

/// A thin map grid used behind the nearby card's summary strip.
class HomeMiniGridPainter extends CustomPainter {
  const HomeMiniGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = EcColors.emerald700.withValues(alpha: 0.10);
    for (var x = 0.0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant HomeMiniGridPainter oldDelegate) => false;
}

/// A circular gauge used by the preparedness card. It is deliberately drawn
/// here rather than with a chart package so the card can animate at 60fps.
class HomeGaugePainter extends CustomPainter {
  const HomeGaugePainter({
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
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (size.shortestSide - stroke) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = track,
    );
    if (value <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant HomeGaugePainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.stroke != stroke;
}

/// A quiet halftone pattern for large light cards. The pattern is static; the
/// cards themselves do the moving.
class HomeDotFieldPainter extends CustomPainter {
  const HomeDotFieldPainter({
    this.color = EcColors.emerald700,
    this.opacity = .07,
  });

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: opacity);
    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 12; col++) {
        final offset = Offset(col * 30.0 + (row.isEven ? 0 : 15), row * 22.0);
        if (offset.dx < size.width && offset.dy < size.height) {
          canvas.drawCircle(offset, 1.2, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant HomeDotFieldPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}

/// A compact area chart fallback for cards that do not use fl_chart.
class HomeAreaSparkPainter extends CustomPainter {
  const HomeAreaSparkPainter({
    required this.values,
    required this.color,
    this.fill = true,
  });

  final List<double> values;
  final Color color;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < .001 ? 1.0 : maxV - minV;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - minV) / span) * (size.height - 4) - 2;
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
            colors: [color.withValues(alpha: .22), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant HomeAreaSparkPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.fill != fill;
}
