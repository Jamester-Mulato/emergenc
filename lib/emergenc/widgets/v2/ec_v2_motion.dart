import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_v2_tokens.dart';
import '../ec_kit.dart' show EcHaptics;

/// A normalised damped-spring response for page and chrome transitions.
///
/// The curve always reports exactly 0 at t=0 and 1 at t=1, so a transition
/// never settles short. With `ratio >= 1` the response is monotonic; a lower
/// ratio adds a small, intentional overshoot for momentum-driven surfaces.
class EcV2SpringCurve extends Curve {
  const EcV2SpringCurve({this.ratio = 1, this.frequency = 1.1});

  final double ratio;
  final double frequency;

  @override
  double transformInternal(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;

    final omega = frequency * 2 * math.pi;
    late final double raw;
    late final double end;

    if (ratio >= 1) {
      raw = 1 - (1 + omega * t) * math.exp(-omega * t);
      end = 1 - (1 + omega) * math.exp(-omega);
    } else {
      final damped = omega * math.sqrt(1 - ratio * ratio);
      raw =
          1 -
          math.exp(-ratio * omega * t) *
              (math.cos(damped * t) +
                  (ratio * omega / damped) * math.sin(damped * t));
      end =
          1 -
          math.exp(-ratio * omega) *
              (math.cos(damped) + (ratio * omega / damped) * math.sin(damped));
    }

    if (end.abs() < 1e-9) return 1;
    return (raw / end).clamp(0.0, 1.04);
  }
}

/// Press feedback on touch-down, spring back on release.
class EcV2Pressable extends StatefulWidget {
  const EcV2Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.haptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptics;

  @override
  State<EcV2Pressable> createState() => _EcV2PressableState();
}

class _EcV2PressableState extends State<EcV2Pressable> {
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
          duration: EcV2Motion.fast,
          curve: const EcV2SpringCurve(),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A spring-led replacement for the current fixed-curve page transition.
class EcV2PageTransitionsBuilder extends PageTransitionsBuilder {
  const EcV2PageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final incoming = CurvedAnimation(
      parent: animation,
      curve: const EcV2SpringCurve(),
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: .82).animate(outgoing),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(.055, 0),
          end: Offset.zero,
        ).animate(incoming),
        child: FadeTransition(opacity: incoming, child: child),
      ),
    );
  }
}
