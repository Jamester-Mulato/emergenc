import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

abstract final class EcCurves {
  static const enter = Cubic(0.16, 1, 0.3, 1);
  static const exit = Cubic(0.4, 0, 1, 1);
  static const press = Cubic(0.2, 0.8, 0.2, 1);
}

abstract final class EcMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.of(context).disableAnimations;

  static bool accessible(BuildContext context) =>
      MediaQuery.of(context).accessibleNavigation;

  static Duration duration(
    BuildContext context, [
    Duration normal = const Duration(milliseconds: 320),
  ]) =>
      reduced(context) ? const Duration(milliseconds: 1) : normal;
}

/// A spring-driven controller target. Use for gestures and anything that can
/// be interrupted; do not use fixed durations for those.
abstract final class EcSpring {
  static Future<void> to(
    AnimationController controller,
    double target, {
    double velocity = 0,
    double stiffness = 220,
    double dampingRatio = 1,
  }) async {
    controller.animateWith(
      SpringSimulation(
        SpringDescription.withDampingRatio(
          mass: 1,
          stiffness: stiffness,
          ratio: dampingRatio,
        ),
        controller.value,
        target,
        velocity,
      ),
    );
    try {
      await controller.forward().orCancel;
    } on TickerCanceled {
      // A new target interrupted this one; that is expected.
    }
  }
}

class EcPageRoute<T> extends PageRouteBuilder<T> {
  EcPageRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 360),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final reduced = EcMotion.reduced(context);
            final curved = CurvedAnimation(
              parent: animation,
              curve: EcCurves.enter,
              reverseCurve: EcCurves.exit,
            );
            if (reduced) return FadeTransition(opacity: curved, child: child);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.045),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// A whole-screen reveal used once per screen, not on every card.
class EcReveal extends StatelessWidget {
  const EcReveal({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final reduced = EcMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
      curve: EcCurves.enter,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class EcPressable extends StatefulWidget {
  const EcPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.975,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  @override
  State<EcPressable> createState() => _EcPressableState();
}

class _EcPressableState extends State<EcPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = EcMotion.reduced(context);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed && !reduced ? widget.scale : 1,
          duration: const Duration(milliseconds: 110),
          curve: EcCurves.press,
          child: widget.child,
        ),
      ),
    );
  }
}
