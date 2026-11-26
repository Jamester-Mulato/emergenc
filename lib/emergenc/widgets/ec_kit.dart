import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';

import '../models/ec_models.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import 'ec_lottie.dart';

// ---------------------------------------------------------------------------
// Page scaffold
// ---------------------------------------------------------------------------

class EcPageScaffold extends StatelessWidget {
  const EcPageScaffold({
    super.key,
    required this.child,
    this.bottomBar,
    this.padding = EdgeInsets.zero,
    this.maxWidth = 620,
  });

  final Widget child;
  final Widget? bottomBar;
  final EdgeInsets padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const EcAmbient(),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(padding: padding, child: child),
              ),
            ),
            bottomNavigationBar: bottomBar,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Interaction
// ---------------------------------------------------------------------------

class EcHaptics {
  const EcHaptics._();

  static void tap() => HapticFeedback.selectionClick();
  static void pressed() => HapticFeedback.lightImpact();
  static void success() => HapticFeedback.mediumImpact();
  static void warning() => HapticFeedback.heavyImpact();
}

/// Scale-on-press with a single, snappy tempo. No ripples, no bounce.
class EcPressable extends StatefulWidget {
  const EcPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = EcMotion.cardPressScale,
    this.haptics = true,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptics;
  final BorderRadius? borderRadius;

  @override
  State<EcPressable> createState() => _EcPressableState();
}

class _EcPressableState extends State<EcPressable> {
  bool _down = false;

  void _set(bool value) {
    if (!mounted || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: enabled
            ? () {
                if (widget.haptics) EcHaptics.tap();
                widget.onTap?.call();
              }
            : null,
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                if (widget.haptics) EcHaptics.pressed();
                widget.onLongPress!.call();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: EcMotion.fast,
          curve: EcCurves.enter,
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ambient background
// ---------------------------------------------------------------------------

/// Deep-mint paper with three drifting aurora orbs and a whisper of grain.
class EcAmbient extends StatefulWidget {
  const EcAmbient({super.key, this.child});

  final Widget? child;

  @override
  State<EcAmbient> createState() => _EcAmbientState();
}

class _EcAmbientState extends State<EcAmbient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: EcMotion.ambient,
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [EcColors.bgTopMint, EcColors.bg, EcColors.bgBottom],
                stops: [0, 0.48, 1],
              ),
            ),
          ),
          if (reduce)
            CustomPaint(painter: _OrbPainter(0))
          else
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) =>
                  CustomPaint(painter: _OrbPainter(_controller.value)),
            ),
          const IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _GrainPainter()),
            ),
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  const _OrbPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset.zero & size;
    canvas.drawRect(
      base,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [EcColors.bgTopMint, EcColors.bg, EcColors.bgBottom],
          stops: [0, 0.48, 1],
        ).createShader(base),
    );

    final a = t * math.pi * 2;
    _orb(
      canvas,
      size,
      Offset(
        size.width * (0.10 + 0.06 * math.sin(a)),
        size.height * (0.04 + 0.03 * math.cos(a)),
      ),
      size.width * 0.62,
      EcColors.emerald600,
      0.22,
    );
    _orb(
      canvas,
      size,
      Offset(size.width * 0.94, size.height * 0.015),
      size.width * 0.44,
      EcColors.limeDeep,
      0.11,
    );
    _orb(
      canvas,
      size,
      Offset(
        size.width * (0.96 + 0.05 * math.cos(a * 0.8)),
        size.height * (0.34 + 0.04 * math.sin(a * 0.7)),
      ),
      size.width * 0.58,
      EcColors.limeDeep,
      0.14,
    );
    _orb(
      canvas,
      size,
      Offset(
        size.width * (0.22 + 0.05 * math.cos(a * 0.6)),
        size.height * (0.92 + 0.03 * math.sin(a * 0.9)),
      ),
      size.width * 0.72,
      EcColors.teal,
      0.06,
    );
  }

  void _orb(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => oldDelegate.t != t;
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(19);
    final paint = Paint()..color = EcColors.ink.withValues(alpha: 0.022);
    for (var i = 0; i < 240; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        random.nextDouble() * 0.75 + 0.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Surfaces
// ---------------------------------------------------------------------------

class EcGlass extends StatelessWidget {
  const EcGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = EcRadius.lg,
    this.onTap,
    this.tint,
    this.blur = 18,
    this.shadow,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? tint;
  final double blur;
  final List<BoxShadow>? shadow;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: tint ?? Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.72),
            ),
            boxShadow: shadow ?? EcShadows.panel,
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
    return onTap == null ? content : EcPressable(onTap: onTap, child: content);
  }
}

class EcPanel extends StatelessWidget {
  const EcPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = EcRadius.lg,
    this.onTap,
    this.color,
    this.border = false,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final bool border;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: shadow ?? EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class EcIconTile extends StatelessWidget {
  const EcIconTile({
    super.key,
    required this.icon,
    required this.color,
    required this.soft,
    this.size = 44,
    this.radius,
    this.iconSize,
    this.border = true,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final double size;
  final double? radius;
  final double? iconSize;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.34;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(r),
        border: border
            ? Border.all(color: color.withValues(alpha: 0.12))
            : null,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: iconSize ?? size * 0.48),
    );
  }
}

/// A white pulse for deep-red SOS panels. The bundled Lottie pulse is green,
/// which reads as "safe"; this keeps the emergency language unmistakable.
class EcSosPulse extends StatefulWidget {
  const EcSosPulse({
    super.key,
    this.size = 54,
    this.icon = Icons.phone_in_talk_rounded,
  });

  final double size;
  final IconData icon;

  @override
  State<EcSosPulse> createState() => _EcSosPulseState();
}

class _EcSosPulseState extends State<EcSosPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.size * 0.62;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Container(
                width: center + (widget.size - center) * t,
                height: center + (widget.size - center) * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5 * (1 - t)),
                    width: 1.5,
                  ),
                  color: Colors.white.withValues(alpha: 0.14 * (1 - t)),
                ),
              );
            },
          ),
          Container(
            width: center,
            height: center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
            ),
            child: Icon(
              widget.icon,
              size: widget.size * 0.26,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pills and tags
// ---------------------------------------------------------------------------

class EcPill extends StatelessWidget {
  const EcPill({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.icon,
    this.fontSize = 10.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    this.bold = true,
    this.dot = false,
  });

  final String label;
  final Color color;
  final Color soft;
  final IconData? icon;
  final double fontSize;
  final EdgeInsets padding;
  final bool bold;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(EcRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: fontSize,
              height: 1.2,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.1,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class EcStatusPill extends StatelessWidget {
  const EcStatusPill(this.status, {super.key, this.fontSize = 10.5});

  final EcReportStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return EcPill(
      label: status.label,
      color: status.color,
      soft: status.soft,
      fontSize: fontSize,
      dot: true,
    );
  }
}

class EcSeverityPill extends StatelessWidget {
  const EcSeverityPill(this.severity, {super.key, this.fontSize = 10.5});

  final EcSeverity severity;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return EcPill(
      label: severity.label,
      color: severity.color,
      soft: severity.soft,
      fontSize: fontSize,
    );
  }
}

class EcClusterPill extends StatelessWidget {
  const EcClusterPill(this.cluster, {super.key, this.fontSize = 10.5});

  final EcCluster cluster;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return EcPill(
      label: cluster.shortLabel,
      color: cluster.color,
      soft: cluster.soft,
      icon: cluster.icon,
      fontSize: fontSize,
    );
  }
}

// ---------------------------------------------------------------------------
// Section heading
// ---------------------------------------------------------------------------

class EcSectionHeading extends StatelessWidget {
  const EcSectionHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: 12),
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(eyebrow!.toUpperCase(), style: EcTheme.eyebrow),
                  const SizedBox(height: 5),
                ],
                Text(title, style: EcTheme.h2),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: EcTheme.small),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum EcButtonTone { primary, danger, lime, ghost }

class EcSheenButton extends StatefulWidget {
  const EcSheenButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.tone = EcButtonTone.primary,
    this.height = 54,
    this.expand = true,
    this.trailing,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EcButtonTone tone;
  final double height;
  final bool expand;
  final Widget? trailing;
  final bool enabled;

  @override
  State<EcSheenButton> createState() => _EcSheenButtonState();
}

class _EcSheenButtonState extends State<EcSheenButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.tone;
    final gradient = switch (tone) {
      EcButtonTone.primary => EcGradients.hero,
      EcButtonTone.danger => EcGradients.sos,
      EcButtonTone.lime => EcGradients.lime,
      EcButtonTone.ghost => null,
    };
    final foreground = switch (tone) {
      EcButtonTone.lime => EcColors.emerald900,
      EcButtonTone.ghost => EcColors.ink,
      _ => Colors.white,
    };
    final shadow = switch (tone) {
      EcButtonTone.primary => EcShadows.greenGlow,
      EcButtonTone.danger => EcShadows.sosGlow,
      EcButtonTone.lime => [
        BoxShadow(
          color: EcColors.limeDeep.withValues(alpha: 0.35),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
      EcButtonTone.ghost => EcShadows.soft,
    };

    final enabled = widget.enabled && widget.onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: EcPressable(
        onTap: enabled ? widget.onPressed : null,
        scale: EcMotion.pressScale,
        child: AnimatedContainer(
          duration: EcMotion.standard,
          height: widget.height,
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            gradient: gradient,
            color: tone == EcButtonTone.ghost ? EcColors.surface : null,
            borderRadius: BorderRadius.circular(EcRadius.pill),
            border: tone == EcButtonTone.ghost
                ? Border.all(color: EcColors.borderStrong)
                : null,
            boxShadow: enabled ? shadow : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(EcRadius.pill),
            child: Stack(
              fit: StackFit.loose,
              alignment: Alignment.center,
              children: [
                if (gradient != null)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _sheen,
                      builder: (context, _) {
                        final t = _sheen.value;
                        return IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(-1.4 + 2.8 * t, -1),
                                end: Alignment(-0.6 + 2.8 * t, 1),
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.20),
                                  Colors.white.withValues(alpha: 0),
                                ],
                                stops: const [0.35, 0.5, 0.65],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: widget.expand
                      ? SizedBox(
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (widget.trailing != null)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: widget.trailing!,
                                )
                              else if (widget.icon != null)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Icon(
                                    widget.icon,
                                    size: 22,
                                    color: foreground,
                                  ),
                                ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      widget.icon != null ||
                                          widget.trailing != null
                                      ? 26
                                      : 0,
                                ),
                                child: Text(
                                  widget.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.button.copyWith(
                                    color: foreground,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.icon != null) const SizedBox(width: 30),
                            Text(
                              widget.label,
                              maxLines: 1,
                              style: EcTheme.button.copyWith(color: foreground),
                            ),
                            if (widget.icon != null) ...[
                              const SizedBox(width: 8),
                              Icon(widget.icon, size: 22, color: foreground),
                            ],
                            if (widget.trailing != null) ...[
                              const SizedBox(width: 10),
                              widget.trailing!,
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Metrics
// ---------------------------------------------------------------------------

class EcMetricCard extends StatelessWidget {
  const EcMetricCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.accent = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.footnote,
    this.spark,
    this.compact = false,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color accent;
  final Color soft;
  final String? footnote;
  final List<double>? spark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        gradient: EcGradients.surface,
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null)
                EcIconTile(
                  icon: icon!,
                  color: accent,
                  soft: soft,
                  size: compact ? 26 : 30,
                ),
              const Spacer(),
              if (spark != null)
                EcSparkline(
                  values: spark!,
                  color: accent,
                  width: compact ? 30 : 54,
                  height: compact ? 18 : 24,
                ),
            ],
          ),
          SizedBox(height: compact ? 10 : 14),
          Text(
            value,
            style: EcTheme.number.copyWith(
              fontSize: compact ? 22 : 27,
              color: EcColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: EcTheme.caption.copyWith(color: EcColors.muted)),
          if (footnote != null) ...[
            const SizedBox(height: 6),
            Text(
              footnote!,
              style: EcTheme.tiny.copyWith(color: accent),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class EcRing extends StatelessWidget {
  const EcRing({
    super.key,
    required this.value,
    this.size = 76,
    this.stroke = 8,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 900),
        curve: EcCurves.enter,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(
            value: v,
            color: color,
            track: track,
            stroke: stroke,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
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
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.stroke != stroke;
}

class EcSparkline extends StatelessWidget {
  const EcSparkline({
    super.key,
    required this.values,
    this.color = EcColors.emerald600,
    this.width = 54,
    this.height = 24,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparkPainter(values: values, color: color),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({required this.values, required this.color});
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - minV) / span) * (size.height - 3) - 1.5;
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
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class EcCountUp extends StatelessWidget {
  const EcCountUp(
    this.value, {
    super.key,
    this.style,
    this.prefix = '',
    this.suffix = '',
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: EcCurves.enter,
      builder: (context, v, _) =>
          Text('$prefix${v.round()}$suffix', style: style ?? EcTheme.number),
    );
  }
}

// ---------------------------------------------------------------------------
// Reveal + shimmer
// ---------------------------------------------------------------------------

class EcReveal extends StatefulWidget {
  const EcReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 18,
    this.scale = 0.99,
  });

  final Widget child;
  final int index;
  final double offset;
  final double scale;

  @override
  State<EcReveal> createState() => _EcRevealState();
}

class _EcRevealState extends State<EcReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: EcMotion.entrance,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(milliseconds: 45 * widget.index + 40), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final curved = CurvedAnimation(parent: _controller, curve: EcCurves.enter);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        return Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - curved.value)),
            child: Transform.scale(
              scale: widget.scale + (1 - widget.scale) * curved.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class EcShimmerBox extends StatelessWidget {
  const EcShimmerBox({
    super.key,
    this.height = 16,
    this.width,
    this.radius = 10,
    this.child,
  });

  final double height;
  final double? width;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: EcColors.mint,
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 1600),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header, avatar, search
// ---------------------------------------------------------------------------

class EcAvatar extends StatelessWidget {
  const EcAvatar({
    super.key,
    this.label = 'KA',
    this.size = 46,
    this.color = EcColors.emerald700,
    this.badge,
  });

  final String label;
  final double size;
  final Color color;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, EcColors.emerald900],
            ),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: EcTheme.headingFamily,
                fontSize: size * 0.3,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        if (badge != null) Positioned(right: -2, bottom: -2, child: badge!),
      ],
    );
  }
}

class EcTopBar extends StatelessWidget {
  const EcTopBar({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBack,
    this.avatar,
    this.actions = const [],
  });

  final String? eyebrow;
  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? avatar;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBack)
            _RoundButton(
              icon: Icons.arrow_back_rounded,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            )
          else
            ?avatar,
          if (showBack || avatar != null) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(eyebrow!.toUpperCase(), style: EcTheme.eyebrow),
                  const SizedBox(height: 3),
                ],
                Text(
                  title,
                  style: EcTheme.h2.copyWith(fontSize: 24),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: EcTheme.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 8), action],
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap, this.badge});
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.86),
          shape: BoxShape.circle,
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: Icon(icon, size: 20, color: EcColors.ink)),
            if (badge != null) Positioned(right: 10, top: 10, child: badge!),
          ],
        ),
      ),
    );
  }
}

class EcIconCircleButton extends StatelessWidget {
  const EcIconCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.badgeCount = 0,
    this.color = EcColors.ink,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int badgeCount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _RoundButton(
      icon: icon,
      onTap: onTap,
      badge: badgeCount > 0
          ? Container(
              constraints: const BoxConstraints(minWidth: 16),
              height: 16,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: EcColors.sos,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Text(
                  badgeCount > 9 ? '9+' : '$badgeCount',
                  style: const TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: 10.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class EcSearchField extends StatelessWidget {
  const EcSearchField({
    super.key,
    this.hint = 'Search reports, offices, barangays',
    this.controller,
    this.onChanged,
    this.onFilter,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(EcRadius.sm),
              border: Border.all(color: EcColors.hairline),
              boxShadow: EcShadows.soft,
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: EcTheme.body.copyWith(color: EcColors.ink),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: EcColors.muted,
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 42),
              ),
            ),
          ),
        ),
        if (onFilter != null) ...[
          const SizedBox(width: 8),
          EcPressable(
            onTap: onFilter,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: EcGradients.hero,
                borderRadius: BorderRadius.circular(EcRadius.sm),
                boxShadow: EcShadows.greenGlow,
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class EcEmpty extends StatelessWidget {
  const EcEmpty({
    super.key,
    required this.title,
    required this.message,
    this.art = 'empty',
    this.action,
  });

  final String title;
  final String message;
  final String art;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        gradient: EcGradients.mint,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        border: Border.all(color: EcColors.border),
      ),
      child: Column(
        children: [
          EcLottie(art, size: 112, repeat: false),
          const SizedBox(height: 12),
          Text(title, style: EcTheme.h3, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: EcTheme.small, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation
// ---------------------------------------------------------------------------

class EcNavDestination {
  const EcNavDestination({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
}

class EcBottomNav extends StatelessWidget {
  const EcBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    required this.onSos,
    required this.destinations,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onSos;
  final List<EcNavDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final items = <Widget>[];
    for (var i = 0; i < destinations.length; i++) {
      if (i == 2) {
        items.add(_SosNavItem(onTap: onSos));
      }
      items.add(
        Expanded(
          child: _NavItem(
            destination: destinations[i],
            selected: index == i,
            onTap: () => onChanged(i),
          ),
        ),
      );
    }

    // Exact Tahanan bottom-nav geometry: one transparent Padding, one pill.
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + bottom),
      child: RepaintBoundary(
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            gradient: EcGradients.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: EcColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F08170F),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
              BoxShadow(
                color: Color(0x1408170F),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final EcNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: EcMotion.standard,
                curve: EcCurves.enter,
                width: selected ? 48 : 36,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? EcColors.mintDeep : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 21,
                  color: selected ? EcColors.emerald700 : EcColors.mutedSoft,
                ),
              ),
              if (destination.badge > 0)
                Positioned(
                  right: selected ? 7 : 2,
                  top: -2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 15),
                    height: 15,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: EcColors.sos,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        destination.badge > 9 ? '9+' : '${destination.badge}',
                        style: const TextStyle(
                          fontFamily: EcTheme.buttonFamily,
                          fontSize: 10.5,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: EcMotion.fast,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 10.5,
              height: 1.1,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? EcColors.emerald700 : EcColors.mutedSoft,
            ),
            child: Text(destination.label),
          ),
        ],
      ),
    );
  }
}

class _SosNavItem extends StatelessWidget {
  const _SosNavItem({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: -12,
            child: EcPressable(
              onTap: onTap,
              scale: 0.94,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.32, -0.44),
                    radius: 0.95,
                    colors: [
                      Color(0xFFF04438),
                      Color(0xFFD92D20),
                      Color(0xFFB42318),
                    ],
                    stops: [0, 0.6, 1],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: EcColors.sos.withValues(alpha: .36),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: .22),
                      blurRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 5,
            child: Text(
              'SOS',
              textAlign: TextAlign.center,
              style: EcTheme.tiny.copyWith(
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: .3,
                color: EcColors.sos,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EcTabStage extends StatefulWidget {
  const EcTabStage({
    super.key,
    required this.index,
    required this.children,
    this.duration = EcMotion.page,
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<EcTabStage> createState() => _EcTabStageState();
}

class _EcTabStageState extends State<EcTabStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  int _direction = 1;

  @override
  void didUpdateWidget(covariant EcTabStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _direction = widget.index > oldWidget.index ? 1 : -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stack = IndexedStack(
      index: widget.index,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          TickerMode(enabled: i == widget.index, child: widget.children[i]),
      ],
    );
    if (MediaQuery.disableAnimationsOf(context)) return stack;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          final dx = (1 - t) * 22 * _direction;
          final dy = (1 - t) * 6;
          final scale = 0.988 + 0.012 * t;
          return Opacity(
            opacity: t.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
        child: stack,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Map preview
// ---------------------------------------------------------------------------

class EcMapPoint {
  const EcMapPoint({
    required this.x,
    required this.y,
    required this.color,
    this.label,
    this.pulse = true,
  });

  final double x;
  final double y;
  final Color color;
  final String? label;
  final bool pulse;
}

class EcMapPreview extends StatelessWidget {
  const EcMapPreview({
    super.key,
    this.height = 220,
    this.radius = EcRadius.lg,
    this.points = const [],
    this.topLeft,
    this.topRight,
    this.bottomLeft,
  });

  final double height;
  final double radius;
  final List<EcMapPoint> points;
  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: EcColors.border),
        boxShadow: EcShadows.soft,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _MapPainter()),
            for (final point in points)
              Positioned(
                left: 0,
                right: 0,
                top: height * point.y - 9,
                child: _MapPin(point: point),
              ),
            if (topLeft != null) Positioned(left: 12, top: 12, child: topLeft!),
            if (topRight != null)
              Positioned(right: 12, top: 12, child: topRight!),
            if (bottomLeft != null)
              Positioned(left: 12, bottom: 12, child: bottomLeft!),
          ],
        ),
      ),
    );
  }
}

class _MapPin extends StatefulWidget {
  const _MapPin({required this.point});
  final EcMapPoint point;

  @override
  State<_MapPin> createState() => _MapPinState();
}

class _MapPinState extends State<_MapPin> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(widget.point.x * 2 - 1, 0),
      child: SizedBox(
        width: 26,
        height: 26,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.point.pulse)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  return Container(
                    width: 12 + 16 * t,
                    height: 12 + 16 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.point.color.withValues(
                        alpha: 0.22 * (1 - t),
                      ),
                    ),
                  );
                },
              ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.point.color,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: widget.point.color.withValues(alpha: 0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF1FAF4), Color(0xFFE4F4EA)],
        ).createShader(rect),
    );

    final block = Paint()..color = const Color(0xFFD9EEE2);
    final blocks = [
      Rect.fromLTWH(
        size.width * .05,
        size.height * .12,
        size.width * .26,
        size.height * .2,
      ),
      Rect.fromLTWH(
        size.width * .62,
        size.height * .08,
        size.width * .3,
        size.height * .16,
      ),
      Rect.fromLTWH(
        size.width * .1,
        size.height * .62,
        size.width * .24,
        size.height * .24,
      ),
      Rect.fromLTWH(
        size.width * .66,
        size.height * .7,
        size.width * .26,
        size.height * .18,
      ),
    ];
    for (final b in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(b, const Radius.circular(8)),
        block,
      );
    }

    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final roadThin = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final main = Path()
      ..moveTo(-10, size.height * .75)
      ..cubicTo(
        size.width * .28,
        size.height * .55,
        size.width * .55,
        size.height * .9,
        size.width + 10,
        size.height * .48,
      );
    canvas.drawPath(main, road);

    final cross = Path()
      ..moveTo(size.width * .34, -10)
      ..cubicTo(
        size.width * .4,
        size.height * .35,
        size.width * .3,
        size.height * .7,
        size.width * .44,
        size.height + 10,
      );
    canvas.drawPath(cross, roadThin);

    final river = Path()
      ..moveTo(-10, size.height * .28)
      ..cubicTo(
        size.width * .3,
        size.height * .34,
        size.width * .48,
        size.height * .18,
        size.width + 10,
        size.height * .3,
      );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..color = const Color(0xFFBFE6F5).withValues(alpha: 0.8),
    );

    final labelStyle = TextStyle(
      fontFamily: EcTheme.bodyFamily,
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
      color: EcColors.mutedSoft,
    );
    _label(
      canvas,
      'POBLACION',
      Offset(size.width * .08, size.height * .4),
      labelStyle,
    );
    _label(
      canvas,
      'AGUSAN RIVER',
      Offset(size.width * .58, size.height * .22),
      labelStyle,
    );
    _label(
      canvas,
      'SANGHAN',
      Offset(size.width * .68, size.height * .82),
      labelStyle,
    );
  }

  void _label(Canvas canvas, String text, Offset at, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Status rail + timeline
// ---------------------------------------------------------------------------

class EcStatusRail extends StatelessWidget {
  const EcStatusRail({super.key, required this.status, this.compact = false});

  final EcReportStatus status;
  final bool compact;

  int get _index => switch (status) {
    EcReportStatus.sent => 0,
    EcReportStatus.acknowledged => 1,
    EcReportStatus.inProgress => 2,
    EcReportStatus.escalated => 2,
    EcReportStatus.resolved => 3,
  };

  static const _steps = ['Requested', 'Assigned', 'En route', 'Closed'];

  @override
  Widget build(BuildContext context) {
    final accent = status == EcReportStatus.escalated
        ? EcColors.sos
        : EcColors.emerald600;
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          Column(
            children: [
              AnimatedContainer(
                duration: EcMotion.standard,
                width: compact ? 20 : 24,
                height: compact ? 20 : 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= _index ? accent : EcColors.mint,
                  border: Border.all(
                    color: i <= _index ? accent : EcColors.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  i < _index
                      ? Icons.check_rounded
                      : i == _index
                      ? Icons.radio_button_checked_rounded
                      : Icons.circle,
                  size: compact ? 11 : 13,
                  color: i <= _index ? Colors.white : EcColors.mutedSoft,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _steps[i],
                style: EcTheme.tiny.copyWith(
                  fontSize: compact ? 7.5 : 8.5,
                  color: i <= _index ? accent : EcColors.mutedSoft,
                  fontWeight: i == _index ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
          if (i != _steps.length - 1)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: compact ? 16 : 18),
                child: AnimatedContainer(
                  duration: EcMotion.standard,
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: i < _index ? accent : EcColors.mint,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class EcTimeline extends StatelessWidget {
  const EcTimeline({super.key, required this.report, this.maxItems = 6});

  final EcReport report;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final entries = <_TimelineEntry>[
      _TimelineEntry(
        time: report.sentAt,
        title: 'Report sent',
        body: '${report.channel.label} · ${report.place}',
        icon: Icons.send_rounded,
        color: EcColors.emerald700,
      ),
      for (final update in report.updates.take(maxItems))
        _TimelineEntry(
          time: update.at,
          title: update.demo ? '${update.by} · demo update' : update.by,
          body: update.text,
          icon: update.by == 'You'
              ? Icons.chat_bubble_rounded
              : Icons.campaign_rounded,
          color: update.demo ? EcColors.amber800 : EcColors.blue800,
        ),
    ];
    entries.sort((a, b) => b.time.compareTo(a.time));

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          _TimelineRow(entry: entries[i], last: i == entries.length - 1),
      ],
    );
  }
}

class _TimelineEntry {
  const _TimelineEntry({
    required this.time,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });

  final DateTime time;
  final String title;
  final String body;
  final IconData icon;
  final Color color;
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.entry, required this.last});
  final _TimelineEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: entry.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: entry.color.withValues(alpha: 0.18)),
              ),
              child: Icon(entry.icon, size: 14, color: entry.color),
            ),
            if (!last)
              Container(
                width: 2,
                height: 46,
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: EcColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _clock(entry.time),
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(entry.body, style: EcTheme.small.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour >= 12 ? 'PM' : 'AM'}';
  }
}

// ---------------------------------------------------------------------------
// Settings + notices
// ---------------------------------------------------------------------------

class EcSettingRow extends StatelessWidget {
  const EcSettingRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final Color soft;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            EcIconTile(icon: icon, color: color, soft: soft, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 13),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ] else if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: EcColors.mutedSoft,
              ),
          ],
        ),
      ),
    );
  }
}

class EcNotice extends StatelessWidget {
  const EcNotice({
    super.key,
    required this.message,
    this.icon = Icons.info_rounded,
    this.color = EcColors.blue800,
    this.soft = EcColors.blueSoft,
    this.title,
    this.trailing,
  });

  final String message;
  final IconData icon;
  final Color color;
  final Color soft;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: EcTheme.smallStrong.copyWith(color: color),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: EcTheme.caption.copyWith(
                    color: color.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class EcSoftDivider extends StatelessWidget {
  const EcSoftDivider({super.key, this.inset = 0});
  final double inset;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: inset),
      color: EcColors.hairline,
    );
  }
}

// ---------------------------------------------------------------------------
// Domain cards
// ---------------------------------------------------------------------------

class EcClusterCard extends StatelessWidget {
  const EcClusterCard({
    super.key,
    required this.cluster,
    required this.onTap,
    this.count,
    this.compact = false,
  });

  final EcCluster cluster;
  final VoidCallback onTap;
  final int? count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(compact ? 12 : 14),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EcIconTile(
                  icon: cluster.icon,
                  color: cluster.color,
                  soft: cluster.soft,
                  size: compact ? 34 : 38,
                ),
                const Spacer(),
                if (count != null)
                  Text(
                    '$count',
                    style: EcTheme.number.copyWith(
                      fontSize: 16,
                      color: cluster.color,
                    ),
                  )
                else
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 15,
                    color: cluster.color.withValues(alpha: 0.7),
                  ),
              ],
            ),
            SizedBox(height: compact ? 9 : 12),
            Text(
              cluster.cardLabel,
              style: EcTheme.title.copyWith(fontSize: compact ? 12.5 : 13.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              cluster.subtitle,
              style: EcTheme.tiny.copyWith(fontSize: compact ? 8.5 : 9.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class EcReportCard extends StatelessWidget {
  const EcReportCard({
    super.key,
    required this.report,
    required this.onTap,
    this.dense = false,
  });

  final EcReport report;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(dense ? 14 : 16),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.lg),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EcIconTile(
                  icon: report.cluster.icon,
                  color: report.cluster.color,
                  soft: report.cluster.soft,
                  size: dense ? 40 : 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.type,
                              style: EcTheme.title.copyWith(fontSize: 14.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          EcStatusPill(report.status, fontSize: 10.5),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${report.id} · ${report.place}',
                        style: EcTheme.caption.copyWith(fontSize: 10.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          EcSeverityPill(report.severity, fontSize: 10.5),
                          EcPill(
                            label: _relative(report.sentAt),
                            color: EcColors.muted,
                            soft: EcColors.surface2,
                            fontSize: 10.5,
                            icon: Icons.schedule_rounded,
                          ),
                          if (report.escalated)
                            EcPill(
                              label: 'Backup',
                              color: EcColors.sos,
                              soft: EcColors.sosSoft,
                              fontSize: 10.5,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!dense) ...[
              const SizedBox(height: 13),
              EcStatusRail(status: report.status, compact: true),
              const SizedBox(height: 12),
              EcSoftDivider(),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    size: 13,
                    color: EcColors.mutedSoft,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      report.escalated
                          ? '${report.backup} · backup'
                          : report.primary,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.inkSoft,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'Track',
                    style: EcTheme.label.copyWith(
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: EcColors.emerald700,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _relative(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'yesterday';
    return '${diff.inDays}d ago';
  }
}

class EcAlertCard extends StatelessWidget {
  const EcAlertCard({
    super.key,
    required this.alert,
    this.onTap,
    this.featured = false,
  });

  final EcAlertItem alert;
  final VoidCallback? onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    if (featured) {
      return EcPressable(
        onTap: onTap,
        child: Container(
          width: 292,
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF083A22), Color(0xFF0A4B30), Color(0xFF0F7A44)],
            ),
            borderRadius: BorderRadius.circular(EcRadius.lg),
            boxShadow: EcShadows.greenGlow,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.30,
                    child: EcLottie(
                      alert.kind == EcCluster.disaster ? 'aurora' : 'halo',
                      fill: true,
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      EcPill(
                        label: alert.official ? 'Official' : 'Citizen',
                        color: EcColors.emerald900,
                        soft: EcColors.lime,
                        fontSize: 10.5,
                        icon: alert.official
                            ? Icons.verified_rounded
                            : Icons.people_rounded,
                      ),
                      const Spacer(),
                      Text(
                        alert.time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          color: EcColors.heroMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    alert.title,
                    style: EcTheme.h3.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    alert.body,
                    style: EcTheme.caption.copyWith(
                      color: EcColors.heroMuted,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(alert.kind.icon, size: 13, color: EcColors.lime),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          alert.source,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            color: EcColors.lime,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EcIconTile(
              icon: alert.kind.icon,
              color: alert.kind.color,
              soft: alert.kind.soft,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (alert.official)
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: EcColors.emerald600,
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    alert.body,
                    style: EcTheme.caption.copyWith(fontSize: 11),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.source,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        alert.time,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcQuickTile extends StatelessWidget {
  const EcQuickTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.color,
    required this.soft,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final Color soft;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            EcIconTile(icon: icon, color: color, soft: soft, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: EcColors.mutedSoft,
                ),
          ],
        ),
      ),
    );
  }
}

class EcSegmented extends StatelessWidget {
  const EcSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(EcRadius.pill),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: EcPressable(
                onTap: () => onChanged(option),
                child: AnimatedContainer(
                  duration: EcMotion.standard,
                  curve: EcCurves.enter,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == option
                        ? EcColors.emerald700
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(EcRadius.pill),
                    boxShadow: selected == option
                        ? [
                            BoxShadow(
                              color: EcColors.emerald700.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    option,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.label.copyWith(
                      fontSize: 10.5,
                      color: selected == option
                          ? Colors.white
                          : EcColors.inkSoft,
                      fontWeight: selected == option
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EcChoiceChip extends StatelessWidget {
  const EcChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.standard,
        curve: EcCurves.enter,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? EcColors.emerald700
              : Colors.white.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(99),
          boxShadow: selected ? EcShadows.greenGlow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: selected ? Colors.white : EcColors.muted,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: EcTheme.label.copyWith(
                fontSize: 11,
                color: selected ? Colors.white : EcColors.inkSoft,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero pattern
// ---------------------------------------------------------------------------

class EcHeroPattern extends StatelessWidget {
  const EcHeroPattern({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.10,
  });

  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _HeroPatternPainter(color: color, opacity: opacity),
      ),
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  const _HeroPatternPainter({required this.color, required this.opacity});
  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: opacity);
    final center = Offset(size.width * 0.86, size.height * 0.12);
    for (var i = 1; i <= 7; i++) {
      canvas.drawCircle(center, 26.0 * i, paint);
    }
    final block = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: opacity * 0.55);
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.06 + i * 22,
            size.height * 0.78 + (i.isEven ? 0 : 10),
            14,
            14,
          ),
          const Radius.circular(4),
        ),
        block,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}
