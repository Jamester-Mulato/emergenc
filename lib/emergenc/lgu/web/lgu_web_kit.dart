import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';

/// LGU web surface kit. Independent from the citizen mobile layout, but built
/// from the same EmergenC material: emerald hero gradients, mint paper, soft
/// cards, large type and quiet status colour.
class LguWebSurface extends StatelessWidget {
  const LguWebSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 20,
    this.header,
    this.trailing,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Widget? header;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x120B1F14),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 11),
              child: Row(
                children: [
                  Expanded(child: header!),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          if (header != null)
            const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: padding, child: child),
        ],
      ),
    );
    return onTap == null ? body : EcPressable(onTap: onTap, child: body);
  }
}

class LguWebSectionTitle extends StatelessWidget {
  const LguWebSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.bottom = 10,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
                const SizedBox(height: 4),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 22)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: EcTheme.caption),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

class LguWebStat extends StatelessWidget {
  const LguWebStat({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.caption,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.spark,
    this.onTap,
  });

  final String value;
  final String label;
  final IconData icon;
  final String? caption;
  final Color color;
  final Color soft;
  final List<double>? spark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const Spacer(),
              if (spark != null)
                SizedBox(
                  width: 54,
                  height: 24,
                  child: CustomPaint(
                    painter: _LguWebSpark(values: spark!, color: color),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 28, color: EcColors.ink),
          ),
          const SizedBox(height: 1),
          Text(label, style: EcTheme.caption.copyWith(fontSize: 11.5)),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 9.5,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
    return onTap == null ? card : EcPressable(onTap: onTap, child: card);
  }
}

class _LguWebSpark extends CustomPainter {
  const _LguWebSpark({required this.values, required this.color});
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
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
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _LguWebSpark oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class LguWebChip extends StatelessWidget {
  const LguWebChip({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.icon,
    this.fontSize = 10,
  });

  final String label;
  final Color color;
  final Color soft;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: fontSize,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LguWebAction extends StatelessWidget {
  const LguWebAction({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.primary = false,
    this.danger = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = primary
        ? Colors.white
        : danger
        ? EcColors.red700
        : EcColors.ink2;
    final bg = primary
        ? EcColors.emerald700
        : danger
        ? EcColors.redSoft
        : Colors.white;
    final border = primary
        ? EcColors.emerald700
        : danger
        ? EcColors.redLine
        : EcColors.border;
    return EcPressable(
      onTap: onPressed,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: border),
          boxShadow: primary ? EcShadows.greenGlow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LguWebProgress extends StatelessWidget {
  const LguWebProgress({
    super.key,
    required this.label,
    required this.value,
    this.color = EcColors.emerald600,
    this.trailing,
  });

  final String label;
  final double value;
  final Color color;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
              ),
              Text(
                trailing ?? '${(value * 100).round()}%',
                style: EcTheme.tiny.copyWith(
                  fontSize: 9.5,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 7,
              backgroundColor: EcColors.mint,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A visible data-source failure. The console never silently swaps in sample
/// data when the live catalogue cannot be reached.
class LguWebErrorNotice extends StatelessWidget {
  const LguWebErrorNotice({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EcColors.redSoft,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.redLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 16, color: EcColors.red700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: EcTheme.tiny.copyWith(
                fontSize: 10,
                color: EcColors.red700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
