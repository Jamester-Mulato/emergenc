import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';

/// A layered area chart used behind the reports hero. Two series: reports
/// (solid emerald) and resolved (lime). The painter is deliberately quiet so
/// the numbers in front of it stay readable.
class ReportsTrendPainter extends CustomPainter {
  const ReportsTrendPainter({
    required this.reports,
    required this.resolved,
    this.grid = true,
    this.color = EcColors.lime,
  });

  final List<double> reports;
  final List<double> resolved;
  final bool grid;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (reports.length < 2) return;
    final maxValue = <double>[...reports, ...resolved].reduce(math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    if (grid) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: .08)
        ..strokeWidth = 1;
      for (var i = 1; i <= 3; i++) {
        final y = size.height * i / 4;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    final reportPath = _path(reports, size, safeMax);
    final resolvedPath = _path(resolved, size, safeMax);

    final fill = Path.from(reportPath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .30), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      reportPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.drawPath(
      resolvedPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: .48),
    );

    final last = _point(resolved.length - 1, resolved.last, size, safeMax);
    canvas.drawCircle(
      last,
      3.2,
      Paint()..color = Colors.white.withValues(alpha: .9),
    );
    canvas.drawCircle(
      last,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: .24),
    );
  }

  Path _path(List<double> values, Size size, double maxValue) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = _point(i, values[i], size, maxValue);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path;
  }

  Offset _point(int index, double value, Size size, double maxValue) {
    final x = size.width * index / (reports.length - 1);
    final y = size.height - (value / maxValue) * (size.height - 8) - 4;
    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant ReportsTrendPainter oldDelegate) =>
      oldDelegate.reports != reports ||
      oldDelegate.resolved != resolved ||
      oldDelegate.color != color;
}

/// Weekly activity heatmap. The six rows are time bands; seven columns are
/// weekdays. Values run 0..1 and are tinted toward the emerald family.
class ReportsHeatmapPainter extends CustomPainter {
  const ReportsHeatmapPainter({required this.values});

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
        final color = Color.lerp(EcColors.mint, EcColors.emerald600, value)!;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(c * (cellW + gap), r * (cellH + gap), cellW, cellH),
          Radius.circular(math.min(8, cellH * .32)),
        );
        canvas.drawRRect(rect, Paint()..color = color);
        if (value > .62) {
          canvas.drawCircle(
            rect.center,
            1.6,
            Paint()..color = Colors.white.withValues(alpha: .55),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant ReportsHeatmapPainter oldDelegate) =>
      oldDelegate.values != values;
}

/// A 240-degree gauge with tick marks, used for acknowledgment rate.
class ReportsGaugePainter extends CustomPainter {
  const ReportsGaugePainter({
    required this.value,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.ticks = 24,
  });

  final double value;
  final Color color;
  final Color track;
  final int ticks;

  static const startAngle = math.pi * .75;
  static const sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .62);
    final radius = math.min(size.width, size.height) * .40;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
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
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            startAngle: startAngle,
            endAngle: startAngle + sweep,
            colors: [color.withValues(alpha: .45), color],
          ).createShader(rect),
      );
    }

    final tickPaint = Paint()
      ..strokeWidth = 1
      ..color = EcColors.borderStrong;
    for (var i = 0; i <= ticks; i++) {
      final angle = startAngle + sweep * i / ticks;
      final inner =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 18);
      final outer =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 14);
      canvas.drawLine(inner, outer, tickPaint);
    }

    final knobAngle = startAngle + sweep * clamped;
    final knob =
        center + Offset(math.cos(knobAngle), math.sin(knobAngle)) * radius;
    canvas.drawCircle(knob, 7, Paint()..color = Colors.white);
    canvas.drawCircle(
      knob,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant ReportsGaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

/// Donut for the status mix. Each slice is separated by a paper gap so the
/// chart reads as five distinct statuses rather than a gradient.
class ReportsDonutPainter extends CustomPainter {
  const ReportsDonutPainter({
    required this.segments,
    this.thickness = 18,
    this.gap = .035,
  });

  final List<ReportsDonutSegment> segments;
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
      radius - thickness * .72,
      Paint()..color = EcColors.surface,
    );
  }

  @override
  bool shouldRepaint(covariant ReportsDonutPainter oldDelegate) =>
      oldDelegate.segments != segments;
}

class ReportsDonutSegment {
  const ReportsDonutSegment({required this.value, required this.color});
  final double value;
  final Color color;
}

/// Compact vertical bars for status buckets or response-time bands.
class ReportsBarsPainter extends CustomPainter {
  const ReportsBarsPainter({
    required this.values,
    required this.colors,
    this.radius = 5,
    this.gap = .32,
  });

  final List<double> values;
  final List<Color> colors;
  final double radius;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = values.reduce(math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final slot = size.width / values.length;
    final barWidth = slot * (1 - gap);

    for (var i = 0; i < values.length; i++) {
      final h = (values[i] / safeMax) * (size.height - 4);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          slot * i + (slot - barWidth) / 2,
          size.height - h,
          barWidth,
          h,
        ),
        Radius.circular(radius),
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
  bool shouldRepaint(covariant ReportsBarsPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

/// A route line with a moving bead. Used for the "how this report travels"
/// strip. Progress is 0..1.
class ReportsRoutePainter extends CustomPainter {
  const ReportsRoutePainter({
    required this.progress,
    this.color = EcColors.emerald600,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final start = Offset(12, y);
    final end = Offset(size.width - 12, y);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint..color = EcColors.border);
    final clamped = progress.clamp(0.0, 1.0);
    final bead = Offset(start.dx + (end.dx - start.dx) * clamped, y);
    canvas.drawLine(start, bead, paint..color = color);
    canvas.drawCircle(bead, 6, Paint()..color = Colors.white);
    canvas.drawCircle(
      bead,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color,
    );
    for (var i = 0; i <= 3; i++) {
      final x = start.dx + (end.dx - start.dx) * i / 3;
      canvas.drawCircle(
        Offset(x, y),
        3,
        Paint()..color = EcColors.borderStrong,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ReportsRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// A faint coordinate grid with a highlighted contour. It gives the hero a
/// quiet "operations" texture without using an image asset.
class ReportsContourPainter extends CustomPainter {
  const ReportsContourPainter({this.color = Colors.white});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = color.withValues(alpha: .05)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final contour = Path()
      ..moveTo(size.width * .02, size.height * .78)
      ..cubicTo(
        size.width * .18,
        size.height * .54,
        size.width * .34,
        size.height * .88,
        size.width * .52,
        size.height * .62,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .40,
        size.width * .82,
        size.height * .58,
        size.width * 1.02,
        size.height * .28,
      );
    canvas.drawPath(
      contour,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: .16),
    );
    final mirror = Path()
      ..moveTo(size.width * .02, size.height * .86)
      ..cubicTo(
        size.width * .22,
        size.height * .66,
        size.width * .38,
        size.height * .96,
        size.width * .58,
        size.height * .72,
      )
      ..cubicTo(
        size.width * .76,
        size.height * .50,
        size.width * .86,
        size.height * .66,
        size.width * 1.02,
        size.height * .40,
      );
    canvas.drawPath(
      mirror,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: .09),
    );

    final dot = Paint()..color = EcColors.lime.withValues(alpha: .7);
    for (final offset in const [
      Offset(.22, .42),
      Offset(.52, .30),
      Offset(.78, .52),
      Offset(.36, .70),
    ]) {
      canvas.drawCircle(
        Offset(size.width * offset.dx, size.height * offset.dy),
        2,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ReportsContourPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A soft radar sweep for the "nearby history" tile.
class ReportsRadarPainter extends CustomPainter {
  const ReportsRadarPainter({
    required this.sweep,
    this.color = EcColors.emerald600,
  });

  final double sweep;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 4;
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        center,
        radius * i / 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = EcColors.border,
      );
    }
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      Paint()
        ..color = EcColors.hairline
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      Paint()
        ..color = EcColors.hairline
        ..strokeWidth = 1,
    );

    final angle = sweep * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle - .55,
      1.1,
      true,
      Paint()
        ..shader = SweepGradient(
          startAngle: angle - .55,
          endAngle: angle + .55,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .18)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final points = <Offset>[
      Offset(center.dx - radius * .36, center.dy - radius * .18),
      Offset(center.dx + radius * .24, center.dy - radius * .40),
      Offset(center.dx + radius * .42, center.dy + radius * .22),
      Offset(center.dx - radius * .18, center.dy + radius * .46),
    ];
    for (var i = 0; i < points.length; i++) {
      final colorValue = i.isEven ? EcColors.fire : EcColors.blue800;
      canvas.drawCircle(points[i], 3.4, Paint()..color = colorValue);
      canvas.drawCircle(
        points[i],
        7,
        Paint()..color = colorValue.withValues(alpha: .12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ReportsRadarPainter oldDelegate) =>
      oldDelegate.sweep != sweep;
}

/// A tiny "stamp" texture used in the privacy/trust card.
class ReportsStampPainter extends CustomPainter {
  const ReportsStampPainter({this.color = EcColors.emerald700});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: .16);
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius - 6, paint);
    final random = math.Random(4);
    for (var i = 0; i < 36; i++) {
      final angle = math.pi * 2 * i / 36;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * (radius - 3),
        1.2 + random.nextDouble(),
        Paint()..color = color.withValues(alpha: .22),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ReportsStampPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A small text label helper shared by the bar painter's host widgets.
TextPainter reportsLabel(String text, {double size = 8, Color? color}) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: EcTheme.bodyFamily,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? EcColors.mutedSoft,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}
