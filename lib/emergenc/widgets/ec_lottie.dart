import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Theme-aware wrapper around the bundled Lottie art.
///
/// Motion is skipped when the OS asks for reduced animations, leaving the
/// first frame as a static illustration.
class EcLottie extends StatelessWidget {
  final String name;
  final double size;
  final bool repeat;
  final bool reverse;
  final bool animate;
  final String semanticsLabel;
  final BoxFit fit;
  final bool fill;

  const EcLottie(
    this.name, {
    super.key,
    this.size = 120,
    this.repeat = true,
    this.reverse = false,
    this.animate = true,
    this.semanticsLabel = '',
    this.fit = BoxFit.contain,
    this.fill = false,
  });

  static const paths = {
    'pulse': 'assets/lottie/pulse.json',
    'check': 'assets/lottie/check.json',
    'dots': 'assets/lottie/dots.json',
    'shield': 'assets/lottie/shield.json',
    'idle': 'assets/lottie/idle.json',
    'aurora': 'assets/lottie/aurora.json',
    'flow': 'assets/lottie/flow.json',
    'drift': 'assets/lottie/drift.json',
    'halo': 'assets/lottie/halo.json',
    'empty': 'assets/lottie/empty.json',
  };

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final art = Lottie.asset(
      paths[name] ?? paths['pulse']!,
      width: fill ? null : size,
      height: fill ? null : size,
      fit: fill ? BoxFit.cover : fit,
      repeat: repeat && !reduce,
      reverse: reverse,
      animate: animate && !reduce,
      frameRate: FrameRate(24),
    );

    return RepaintBoundary(
      child: ExcludeSemantics(
        excluding: semanticsLabel.isEmpty,
        child: Semantics(
          label: semanticsLabel.isEmpty ? null : semanticsLabel,
          image: true,
          child: art,
        ),
      ),
    );
  }
}
