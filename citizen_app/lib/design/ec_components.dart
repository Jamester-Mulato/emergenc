import 'package:flutter/material.dart';

import '../core/ec_tone.dart';
import 'ec_motion.dart';
import 'ec_tokens.dart';

class EcToneColors {
  const EcToneColors({required this.fg, required this.bg});

  final Color fg;
  final Color bg;

  static EcToneColors of(EcTone tone) => switch (tone) {
        EcTone.green => const EcToneColors(fg: EcColors.emerald, bg: EcColors.emeraldSoft),
        EcTone.lime => const EcToneColors(fg: EcColors.limeInk, bg: EcColors.lime),
        EcTone.amber => const EcToneColors(fg: EcColors.amber, bg: EcColors.amberSoft),
        EcTone.red => const EcToneColors(fg: EcColors.red, bg: EcColors.redSoft),
        EcTone.blue => const EcToneColors(fg: EcColors.blue, bg: EcColors.blueSoft),
        EcTone.gray => const EcToneColors(fg: EcColors.muted, bg: EcColors.surfaceMuted),
        EcTone.forest => const EcToneColors(fg: EcColors.lime, bg: EcColors.forest),
      };
}

class EcPill extends StatelessWidget {
  const EcPill({
    super.key,
    required this.label,
    this.tone = EcTone.green,
    this.icon,
  });

  final String label;
  final EcTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = EcToneColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(EcRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: colors.fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: EcTheme.smallStrong.copyWith(
              fontSize: 8,
              color: colors.fg,
              letterSpacing: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}

class EcCard extends StatelessWidget {
  const EcCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.onTap,
    this.color = EcColors.surface,
    this.borderColor = EcColors.line,
    this.radius = EcRadius.card,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: color == EcColors.surface ? EcShadows.soft : null,
      ),
      child: child,
    );
    final wrapped = margin == null
        ? content
        : Padding(padding: margin!, child: content);
    if (onTap == null) return wrapped;
    return EcPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: wrapped,
    );
  }
}

class EcIconBubble extends StatelessWidget {
  const EcIconBubble({
    super.key,
    required this.icon,
    this.tone = EcTone.green,
    this.size = 36,
    this.iconSize = 17,
  });

  final IconData icon;
  final EcTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = EcToneColors.of(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(size * 0.31),
      ),
      child: Icon(icon, size: iconSize, color: colors.fg),
    );
  }
}

class EcSectionHeader extends StatelessWidget {
  const EcSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: EcTheme.h3)),
        if (trailing != null)
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  trailing!,
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 8.5,
                    color: EcColors.emerald,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 12,
                  color: EcColors.emerald,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class EcPrimaryButton extends StatelessWidget {
  const EcPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.tone = EcTone.green,
    this.height = 44,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final EcTone tone;
  final double height;

  Color get _background => switch (tone) {
        EcTone.red => EcColors.red,
        EcTone.lime => EcColors.lime,
        EcTone.forest => EcColors.forest,
        _ => EcColors.emerald,
      };

  Color get _foreground => switch (tone) {
        EcTone.lime => EcColors.forest,
        EcTone.forest => EcColors.lime,
        _ => Colors.white,
      };

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: BorderRadius.circular(14),
          boxShadow: tone == EcTone.red
              ? const [
                  BoxShadow(
                    color: Color(0x3DD92D20),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: _foreground),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 12,
                color: _foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcRoundButton extends StatelessWidget {
  const EcRoundButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 32,
    this.background = const Color(0xF2FFFFFF),
    this.foreground = EcColors.ink,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color foreground;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: EcShadows.soft,
        ),
        child: Icon(icon, size: size * 0.5, color: foreground),
      ),
    );
  }
}

class EcBrandMark extends StatelessWidget {
  const EcBrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [EcColors.emerald, EcColors.forest],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3308251A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.health_and_safety_rounded,
        color: EcColors.lime,
        size: size * 0.55,
      ),
    );
  }
}

/// A slow, calm ring for the SOS surface. Do not use on pages that should
/// settle for tests; the shell uses a static ring instead.
class EcSosPulse extends StatefulWidget {
  const EcSosPulse({super.key, required this.child});

  final Widget child;

  @override
  State<EcSosPulse> createState() => _EcSosPulseState();
}

class _EcSosPulseState extends State<EcSosPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EcMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: (1 - t) * 0.35,
              child: Transform.scale(scale: 1 + t * 0.22, child: child),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}
