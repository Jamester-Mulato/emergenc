import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';

// ---------------------------------------------------------------------------
// Shared curve helpers
// ---------------------------------------------------------------------------

Path _smoothPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  for (var i = 1; i < points.length; i++) {
    final previous = points[i - 1];
    final current = points[i];
    final midX = (previous.dx + current.dx) / 2;
    path.cubicTo(midX, previous.dy, midX, current.dy, current.dx, current.dy);
  }
  return path;
}

List<Offset> _normalize(
  List<double> values,
  Size size, {
  double top = 3,
  double bottom = 3,
}) {
  if (values.isEmpty) return const [];
  var min = values.first;
  var max = values.first;
  for (final value in values) {
    if (value < min) min = value;
    if (value > max) max = value;
  }
  final span = (max - min).abs() < .001 ? 1.0 : max - min;
  return [
    for (var i = 0; i < values.length; i++)
      Offset(
        values.length == 1
            ? size.width / 2
            : size.width * i / (values.length - 1),
        size.height -
            bottom -
            ((values[i] - min) / span) * (size.height - top - bottom),
      ),
  ];
}

// ---------------------------------------------------------------------------
// Sparkline with a soft area
// ---------------------------------------------------------------------------

class AnalyticsSparkPainter extends CustomPainter {
  AnalyticsSparkPainter({
    required this.values,
    required this.color,
    this.strokeWidth = 1.8,
    this.fill = true,
    this.target,
    this.lastDot = true,
  });

  final List<double> values;
  final Color color;
  final double strokeWidth;
  final bool fill;
  final double? target;
  final bool lastDot;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final points = _normalize(values, size);
    if (points.isEmpty) return;
    final areaPath = _smoothPath(points)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    if (fill) {
      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .22), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }
    if (target != null) {
      final min = values.reduce(math.min);
      final max = values.reduce(math.max);
      final span = (max - min).abs() < .001 ? 1.0 : max - min;
      final y = size.height - ((target! - min) / span) * (size.height - 6) - 3;
      if (y >= 0 && y <= size.height) {
        _dashedLine(
          canvas,
          Offset(0, y),
          Offset(size.width, y),
          Paint()
            ..color = EcColors.ink.withValues(alpha: .14)
            ..strokeWidth = 1,
          dash: 3,
          gap: 3,
        );
      }
    }
    canvas.drawPath(
      _smoothPath(points),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    if (lastDot) {
      final last = points.last;
      canvas.drawCircle(last, 3.2, Paint()..color = Colors.white);
      canvas.drawCircle(last, 2.1, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsSparkPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.target != target ||
        oldDelegate.fill != fill ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

// ---------------------------------------------------------------------------
// Ring / dial
// ---------------------------------------------------------------------------

class AnalyticsRingPainter extends CustomPainter {
  AnalyticsRingPainter({
    required this.progress,
    required this.color,
    this.track = EcColors.mintDeep,
    this.strokeWidth = 6,
    this.startAngle = -math.pi / 2,
    this.cap = StrokeCap.round,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;
  final double startAngle;
  final StrokeCap cap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      startAngle,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        startAngle,
        math.pi * 2 * progress.clamp(0, 1),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = cap
          ..shader = SweepGradient(
            startAngle: startAngle,
            endAngle: startAngle + math.pi * 2,
            colors: [color.withValues(alpha: .56), color],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

// ---------------------------------------------------------------------------
// Hero texture
// ---------------------------------------------------------------------------

class AnalyticsDotGridPainter extends CustomPainter {
  AnalyticsDotGridPainter({
    this.spacing = 22,
    this.dotColor = const Color(0x16FFFFFF),
    this.orbColor = const Color(0x12C7F26A),
  });

  final double spacing;
  final Color dotColor;
  final Color orbColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = dotColor;
    for (var x = spacing / 2; x < size.width; x += spacing) {
      for (var y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), .85, dotPaint);
      }
    }
    final orbCenter = Offset(size.width * .82, size.height * .18);
    final orbPaint = Paint()
      ..shader =
          RadialGradient(colors: [orbColor, orbColor.withValues(alpha: 0)])
              .createShader(
                Rect.fromCircle(center: orbCenter, radius: size.width * .45),
              );
    canvas.drawCircle(orbCenter, size.width * .45, orbPaint);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: .055);
    canvas.drawCircle(
      Offset(size.width * .93, -size.height * .2),
      size.height * .8,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * .93, -size.height * .2),
      size.height * .55,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant AnalyticsDotGridPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Heatmap
// ---------------------------------------------------------------------------

class AnalyticsHeatmapPainter extends CustomPainter {
  AnalyticsHeatmapPainter({
    required this.values,
    required this.peak,
    required this.selected,
    required this.columns,
    required this.rows,
    this.gap = 4,
    this.radius = 5,
    this.emptyColor = EcColors.surface2,
    this.gradientColors = _scaleColors,
  });

  final List<int> values;
  final int peak;
  final int selected;
  final int columns;
  final int rows;
  final double gap;
  final double radius;
  final Color emptyColor;
  final List<Color> gradientColors;

  static const _scaleColors = <Color>[
    Color(0xFFF1FAF4),
    Color(0xFFDDF3E4),
    Color(0xFFB9E8CA),
    Color(0xFF7FD3A1),
    Color(0xFF3FB875),
    Color(0xFF15984F),
    Color(0xFF0E7A3E),
    Color(0xFF0A5B2F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || columns <= 0 || rows <= 0) return;
    final cellWidth = (size.width - gap * (columns - 1)) / columns;
    final cellHeight = (size.height - gap * (rows - 1)) / rows;
    final maxValue = math.max(1, peak);
    for (var index = 0; index < values.length; index++) {
      final row = index ~/ columns;
      final column = index % columns;
      if (row >= rows) break;
      final rect = Rect.fromLTWH(
        column * (cellWidth + gap),
        row * (cellHeight + gap),
        cellWidth,
        cellHeight,
      );
      final ratio = (values[index] / maxValue).clamp(0.0, 1.0);
      final color = values[index] == 0
          ? emptyColor
          : gradientColors[(ratio * (gradientColors.length - 1)).round().clamp(
              0,
              gradientColors.length - 1,
            )];
      final rounded = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      canvas.drawRRect(rounded, Paint()..color = color);
      if (values[index] >= maxValue * .82 && values[index] > 0) {
        canvas.drawRRect(
          rounded.deflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Colors.white.withValues(alpha: .7),
        );
      }
      if (index == selected) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.inflate(1.5),
            Radius.circular(radius + 1),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = EcColors.ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsHeatmapPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.peak != peak ||
        oldDelegate.selected != selected ||
        oldDelegate.columns != columns ||
        oldDelegate.rows != rows ||
        oldDelegate.gradientColors != gradientColors;
  }
}

/// Maps a local tap to a heatmap cell index.
int? analyticsHeatCellAt({
  required Offset localPosition,
  required Size size,
  required int columns,
  required int rows,
  double gap = 4,
}) {
  if (columns <= 0 || rows <= 0) return null;
  final cellWidth = (size.width - gap * (columns - 1)) / columns;
  final cellHeight = (size.height - gap * (rows - 1)) / rows;
  if (cellWidth <= 0 || cellHeight <= 0) return null;
  final column = (localPosition.dx / (cellWidth + gap)).floor();
  final row = (localPosition.dy / (cellHeight + gap)).floor();
  if (column < 0 || column >= columns || row < 0 || row >= rows) return null;
  return row * columns + column;
}

// ---------------------------------------------------------------------------
// Acknowledgment histogram
// ---------------------------------------------------------------------------

class AnalyticsHistogramPainter extends CustomPainter {
  AnalyticsHistogramPainter({
    required this.counts,
    required this.colors,
    required this.maxCount,
    required this.medianRatio,
    this.targetRatio = .42,
    this.baseline = EcColors.border,
    this.selected = -1,
  });

  final List<int> counts;
  final List<Color> colors;
  final int maxCount;
  final double medianRatio;
  final double targetRatio;
  final Color baseline;
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (counts.isEmpty) return;
    final topPadding = 8.0;
    final usableHeight = size.height - topPadding - 1;
    final bandWidth = size.width * targetRatio;
    final band = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          EcColors.emerald500.withValues(alpha: .08),
          EcColors.emerald500.withValues(alpha: .015),
        ],
      ).createShader(Rect.fromLTWH(0, 0, bandWidth, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, bandWidth, size.height), band);
    canvas.drawLine(
      Offset(bandWidth, 0),
      Offset(bandWidth, size.height),
      Paint()
        ..color = EcColors.emerald500.withValues(alpha: .38)
        ..strokeWidth = 1,
    );

    final slot = size.width / counts.length;
    final barWidth = math.min(34.0, slot * .52);
    for (var i = 0; i < counts.length; i++) {
      final ratio = maxCount == 0 ? 0.0 : counts[i] / maxCount;
      final height = usableHeight * ratio.clamp(0.0, 1.0);
      final left = slot * i + (slot - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, size.height - height, barWidth, height),
        const Radius.circular(5),
      );
      final color = i < colors.length ? colors[i] : EcColors.emerald500;
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color.withValues(alpha: .66)],
          ).createShader(rect.outerRect),
      );
      if (i == selected) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.outerRect.inflate(2),
            const Radius.circular(7),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = EcColors.ink,
        );
      }
    }
    canvas.drawLine(
      Offset(0, size.height - .5),
      Offset(size.width, size.height - .5),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    final medianX = medianRatio.clamp(0.0, 1.0) * size.width;
    _dashedLine(
      canvas,
      Offset(medianX, 0),
      Offset(medianX, size.height),
      Paint()
        ..color = EcColors.ink.withValues(alpha: .42)
        ..strokeWidth = 1.2,
      dash: 4,
      gap: 3,
    );
    canvas.drawCircle(Offset(medianX, 4), 2.8, Paint()..color = EcColors.ink);
  }

  @override
  bool shouldRepaint(covariant AnalyticsHistogramPainter oldDelegate) {
    return oldDelegate.counts != counts ||
        oldDelegate.maxCount != maxCount ||
        oldDelegate.medianRatio != medianRatio ||
        oldDelegate.targetRatio != targetRatio ||
        oldDelegate.selected != selected;
  }
}

// ---------------------------------------------------------------------------
// Channel stacked bar
// ---------------------------------------------------------------------------

class AnalyticsStackedBarPainter extends CustomPainter {
  AnalyticsStackedBarPainter({
    required this.values,
    required this.colors,
    this.gap = 2,
    this.height = 18,
  });

  final List<int> values;
  final List<Color> colors;
  final double gap;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total <= 0) return;
    final available = size.width - gap * math.max(0, values.length - 1);
    var x = 0.0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, (size.height - height) / 2, size.width, height),
      const Radius.circular(99),
    );
    canvas.save();
    canvas.clipRRect(rect);
    for (var i = 0; i < values.length; i++) {
      final width = available * values[i] / total;
      final color = colors.length > i ? colors[i] : EcColors.emerald500;
      canvas.drawRect(
        Rect.fromLTWH(x, (size.height - height) / 2, width, height),
        Paint()..color = color,
      );
      x += width + gap;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AnalyticsStackedBarPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}

// ---------------------------------------------------------------------------
// Radar / balance polygon
// ---------------------------------------------------------------------------

class AnalyticsRadarPainter extends CustomPainter {
  AnalyticsRadarPainter({
    required this.values,
    required this.color,
    this.fillOpacity = .15,
    this.rings = 4,
    this.axisColor = EcColors.border,
    this.gridColor = EcColors.hairline,
  });

  final List<double> values;
  final Color color;
  final double fillOpacity;
  final int rings;
  final Color axisColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 3) return;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 2;
    for (var ring = 1; ring <= rings; ring++) {
      final ringRadius = radius * ring / rings;
      final path = Path();
      for (var i = 0; i < values.length; i++) {
        final angle = -math.pi / 2 + math.pi * 2 * i / values.length;
        final point =
            center + Offset(math.cos(angle), math.sin(angle)) * ringRadius;
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = ring == rings
              ? axisColor.withValues(alpha: .65)
              : gridColor,
      );
    }
    for (var i = 0; i < values.length; i++) {
      final angle = -math.pi / 2 + math.pi * 2 * i / values.length;
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        Paint()
          ..color = gridColor
          ..strokeWidth = .8,
      );
    }
    final polygon = Path();
    for (var i = 0; i < values.length; i++) {
      final angle = -math.pi / 2 + math.pi * 2 * i / values.length;
      final ratio = values[i].clamp(0.06, 1.0);
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * ratio;
      if (i == 0) {
        polygon.moveTo(point.dx, point.dy);
      } else {
        polygon.lineTo(point.dx, point.dy);
      }
    }
    polygon.close();
    canvas.drawPath(
      polygon,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: fillOpacity + .08),
            color.withValues(alpha: fillOpacity),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      polygon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    for (var i = 0; i < values.length; i++) {
      final angle = -math.pi / 2 + math.pi * 2 * i / values.length;
      final ratio = values[i].clamp(0.06, 1.0);
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * ratio;
      canvas.drawCircle(point, 2.8, Paint()..color = Colors.white);
      canvas.drawCircle(point, 1.8, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsRadarPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}

// ---------------------------------------------------------------------------
// Gauge
// ---------------------------------------------------------------------------

class AnalyticsGaugePainter extends CustomPainter {
  AnalyticsGaugePainter({
    required this.progress,
    required this.color,
    this.track = EcColors.mintDeep,
    this.strokeWidth = 9,
    this.ticks = 10,
    this.tickColor = EcColors.borderStrong,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;
  final int ticks;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .82);
    final radius =
        math.min(size.width / 2, size.height * .82) - strokeWidth / 2;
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
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = track,
    );
    final valueSweep = sweep * progress.clamp(0.0, 1.0);
    if (valueSweep > 0) {
      canvas.drawArc(
        rect,
        start,
        valueSweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            startAngle: start,
            endAngle: start + sweep,
            colors: [color.withValues(alpha: .55), color],
          ).createShader(rect),
      );
    }
    for (var i = 0; i <= ticks; i++) {
      final angle = start + sweep * i / ticks;
      final inner =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (radius + strokeWidth * .78);
      final outer =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (radius + strokeWidth * 1.35);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = tickColor
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

// ---------------------------------------------------------------------------
// Mini bars / weekday rhythm
// ---------------------------------------------------------------------------

class AnalyticsMiniBarsPainter extends CustomPainter {
  AnalyticsMiniBarsPainter({
    required this.values,
    required this.color,
    this.gap = 3,
    this.radius = 2,
    this.highlight = -1,
    this.highlightColor = EcColors.limeDeep,
  });

  final List<double> values;
  final Color color;
  final double gap;
  final double radius;
  final int highlight;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final width = (size.width - gap * (values.length - 1)) / values.length;
    final maxValue = values.reduce(math.max);
    final span = maxValue <= 0 ? 1.0 : maxValue;
    for (var i = 0; i < values.length; i++) {
      final height = size.height * (values[i] / span).clamp(.04, 1.0);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * (width + gap), size.height - height, width, height),
        Radius.circular(radius),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = i == highlight ? highlightColor : color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AnalyticsMiniBarsPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.highlight != highlight;
  }
}

// ---------------------------------------------------------------------------
// Dashed helpers
// ---------------------------------------------------------------------------

void _dashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  double dash = 4,
  double gap = 4,
}) {
  final total = (end - start).distance;
  if (total <= 0) return;
  final direction = (end - start) / total;
  var distance = 0.0;
  while (distance < total) {
    final segmentEnd = math.min(distance + dash, total);
    canvas.drawLine(
      start + direction * distance,
      start + direction * segmentEnd,
      paint,
    );
    distance += dash + gap;
  }
}

/// A painted scale used behind the acknowledgment card: target band, minute
/// ticks and the median marker. Kept separate from the bars so the widget can
/// place labels in real text.
class AnalyticsScalePainter extends CustomPainter {
  AnalyticsScalePainter({
    required this.targetRatio,
    required this.medianRatio,
    this.color = EcColors.emerald500,
  });

  final double targetRatio;
  final double medianRatio;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final targetWidth = size.width * targetRatio.clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, targetWidth, size.height),
        const Radius.circular(4),
      ),
      Paint()..color = color.withValues(alpha: .07),
    );
    final ticks = 5;
    for (var i = 0; i <= ticks; i++) {
      final x = size.width * i / ticks;
      canvas.drawLine(
        Offset(x, size.height - 5),
        Offset(x, size.height),
        Paint()
          ..color = EcColors.borderStrong
          ..strokeWidth = 1,
      );
    }
    final medianX = size.width * medianRatio.clamp(0.0, 1.0);
    _dashedLine(
      canvas,
      Offset(medianX, 0),
      Offset(medianX, size.height),
      Paint()
        ..color = EcColors.ink.withValues(alpha: .38)
        ..strokeWidth = 1.1,
      dash: 3,
      gap: 3,
    );
    canvas.drawCircle(Offset(medianX, 2.5), 2.5, Paint()..color = EcColors.ink);
  }

  @override
  bool shouldRepaint(covariant AnalyticsScalePainter oldDelegate) {
    return oldDelegate.targetRatio != targetRatio ||
        oldDelegate.medianRatio != medianRatio ||
        oldDelegate.color != color;
  }
}

/// Thin target arc for the outcome card. The widget supplies the number.
class AnalyticsTargetArcPainter extends CustomPainter {
  AnalyticsTargetArcPainter({
    required this.value,
    required this.target,
    this.color = EcColors.emerald600,
    this.targetColor = EcColors.ink,
  });

  final double value;
  final double target;
  final Color color;
  final Color targetColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2 - 3;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = EcColors.mintDeep,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final angle = math.pi + math.pi * target.clamp(0.0, 1.0);
    final point = Offset(
      size.width / 2 + math.cos(angle) * radius,
      size.height / 2 + math.sin(angle) * radius,
    );
    canvas.drawCircle(point, 2.8, Paint()..color = targetColor);
  }

  @override
  bool shouldRepaint(covariant AnalyticsTargetArcPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.target != target;
  }
}
