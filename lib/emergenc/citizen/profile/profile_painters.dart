import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';

class ProfileCompletenessPainter extends CustomPainter {
  const ProfileCompletenessPainter({
    required this.value,
    this.color = EcColors.lime,
    this.track = const Color(0x22FFFFFF),
    this.stroke = 8,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final sweep = math.pi * 2 * value.clamp(0.0, 1.0);
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final angle = -math.pi / 2 + sweep;
    final dot = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(dot, stroke * .55, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant ProfileCompletenessPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class ProfileStoragePainter extends CustomPainter {
  const ProfileStoragePainter({
    required this.slices,
    this.thickness = 14,
    this.gap = .045,
  });

  final List<ProfileStorageSlice> slices;
  final double thickness;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - thickness / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = math.pi * 2 * slice.amount - gap;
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
          ..color = slice.color,
      );
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant ProfileStoragePainter oldDelegate) =>
      oldDelegate.slices != slices;
}

class ProfileStorageSlice {
  const ProfileStorageSlice({required this.amount, required this.color});
  final double amount;
  final Color color;
}

class ProfileShieldPainter extends CustomPainter {
  const ProfileShieldPainter({
    required this.value,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
  });

  final double value;
  final Color color;
  final Color soft;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 2)
      ..lineTo(size.width - 6, size.height * .22)
      ..lineTo(size.width - 10, size.height * .58)
      ..cubicTo(
        size.width - 14,
        size.height * .78,
        size.width * .70,
        size.height * .92,
        size.width / 2,
        size.height - 2,
      )
      ..cubicTo(
        size.width * .30,
        size.height * .92,
        size.width * .14,
        size.height * .78,
        size.width * .10,
        size.height * .58,
      )
      ..lineTo(size.width * .06, size.height * .22)
      ..close();
    canvas.drawPath(path, Paint()..color = soft);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: .22),
    );
    canvas.save();
    canvas.clipPath(path);
    final fillHeight = size.height * value;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - fillHeight, size.width, fillHeight),
      Paint()..color = color.withValues(alpha: .18),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ProfileShieldPainter oldDelegate) =>
      oldDelegate.value != value;
}

class ProfilePatternPainter extends CustomPainter {
  const ProfilePatternPainter({this.color = Colors.white});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = color.withValues(alpha: .05)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: .10);
    final center = Offset(size.width * .88, size.height * .20);
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(center, i * 22.0, ring);
    }
    final blocks = Paint()..color = color.withValues(alpha: .06);
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .05 + i * 17,
            size.height * .80 + (i.isEven ? 0 : 9),
            12,
            12,
          ),
          const Radius.circular(3),
        ),
        blocks,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProfilePatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

class ProfileSparkPainter extends CustomPainter {
  const ProfileSparkPainter({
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
  bool shouldRepaint(covariant ProfileSparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class ProfileBadgePainter extends CustomPainter {
  const ProfileBadgePainter({
    required this.earned,
    this.color = EcColors.emerald700,
  });

  final bool earned;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2;
    final paint = Paint()..color = color.withValues(alpha: earned ? .12 : .04);
    canvas.drawCircle(center, radius, paint);
    final tick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: earned ? .28 : .12);
    canvas.drawCircle(center, radius - 4, tick);
    for (var i = 0; i < 12; i++) {
      final angle = math.pi * 2 * i / 12;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * (radius + 3),
        1.4,
        Paint()..color = color.withValues(alpha: earned ? .30 : .10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProfileBadgePainter oldDelegate) =>
      oldDelegate.earned != earned || oldDelegate.color != color;
}

class ProfileDataBarsPainter extends CustomPainter {
  const ProfileDataBarsPainter({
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
      final h = values[i] / safeMax * (size.height - 3);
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
            colors: [color.withValues(alpha: .30), color],
          ).createShader(rect.outerRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProfileDataBarsPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class ProfileLockPainter extends CustomPainter {
  const ProfileLockPainter({this.color = EcColors.emerald700});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: .14);
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, ring);
    }
    final cross = Paint()
      ..color = color.withValues(alpha: .10)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      cross,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      cross,
    );
    final text = TextPainter(
      text: TextSpan(
        text: 'LOCAL',
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: color.withValues(alpha: .35),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(covariant ProfileLockPainter oldDelegate) =>
      oldDelegate.color != color;
}

class ProfileContourPainter extends CustomPainter {
  const ProfileContourPainter({this.color = Colors.white});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(-8, size.height * .74)
      ..cubicTo(
        size.width * .18,
        size.height * .52,
        size.width * .38,
        size.height * .86,
        size.width * .56,
        size.height * .62,
      )
      ..cubicTo(
        size.width * .74,
        size.height * .38,
        size.width * .88,
        size.height * .54,
        size.width + 8,
        size.height * .30,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: .14),
    );
  }

  @override
  bool shouldRepaint(covariant ProfileContourPainter oldDelegate) =>
      oldDelegate.color != color;
}
