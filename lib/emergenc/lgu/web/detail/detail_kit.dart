import 'dart:async';

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_models.dart';

// ---------------------------------------------------------------------------
// Surfaces
// ---------------------------------------------------------------------------

class DetailTap extends StatefulWidget {
  const DetailTap({
    super.key,
    required this.child,
    this.onTap,
    this.cursor = SystemMouseCursors.click,
    this.radius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final MouseCursor cursor;
  final BorderRadius? radius;

  @override
  State<DetailTap> createState() => _DetailTapState();
}

class _DetailTapState extends State<DetailTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null;
    return MouseRegion(
      cursor: active ? widget.cursor : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: active ? (_) => setState(() => _down = true) : null,
        onTapUp: active ? (_) => setState(() => _down = false) : null,
        onTapCancel: active ? () => setState(() => _down = false) : null,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .988 : 1,
          duration: EcMotion.fast,
          curve: EcCurves.enter,
          child: widget.child,
        ),
      ),
    );
  }
}

class DetailSurface extends StatelessWidget {
  const DetailSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 22,
    this.color,
    this.gradient,
    this.borderColor = EcColors.hairline,
    this.onTap,
    this.shadow,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final Color borderColor;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Colors.white) : null,
        gradient: gradient ?? EcGradients.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: shadow ?? DetailShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? body : DetailTap(onTap: onTap, child: body);
  }
}

class DetailShadows {
  DetailShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x080B1F14), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0B1F14), blurRadius: 22, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x0A0B1F14), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x160B1F14), blurRadius: 34, offset: Offset(0, 16)),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(color: Color(0x2A0A5B2F), blurRadius: 36, offset: Offset(0, 18)),
  ];

  static const List<BoxShadow> lime = [
    BoxShadow(color: Color(0x38A3D84A), blurRadius: 24, offset: Offset(0, 10)),
  ];
}

class DetailPanel extends StatelessWidget {
  const DetailPanel({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.badge,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 18),
    this.footer,
    this.footerPadding = const EdgeInsets.fromLTRB(18, 12, 18, 14),
    this.accent = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.radius = 22,
    this.headerDivider = true,
    this.onTap,
    this.flat = false,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final Widget? badge;
  final EdgeInsets padding;
  final Widget? footer;
  final EdgeInsets footerPadding;
  final Color accent;
  final Color soft;
  final double radius;
  final bool headerDivider;
  final VoidCallback? onTap;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        gradient: flat ? null : EcGradients.surface,
        color: flat ? Colors.white : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: EcColors.hairline),
        boxShadow: flat ? null : DetailShadows.soft,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 16, 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  DetailIconTile(
                    icon: icon!,
                    color: accent,
                    soft: soft,
                    size: 36,
                  ),
                  const SizedBox(width: 11),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow != null) ...[
                        Text(
                          eyebrow!.toUpperCase(),
                          style: EcTheme.eyebrow.copyWith(
                            fontSize: 9,
                            color: accent,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                      ],
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.h3.copyWith(fontSize: 15),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 7),
                            badge!,
                          ],
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.caption.copyWith(fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              ],
            ),
          ),
          if (headerDivider) const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: padding, child: child),
          if (footer != null) ...[
            const Divider(height: 1, color: EcColors.hairline),
            Padding(padding: footerPadding, child: footer!),
          ],
        ],
      ),
    );
    return onTap == null ? card : DetailTap(onTap: onTap, child: card);
  }
}

class DetailSectionHeading extends StatelessWidget {
  const DetailSectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.bottom = 12,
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
                Text(
                  eyebrow.toUpperCase(),
                  style: EcTheme.eyebrow.copyWith(fontSize: 9.5),
                ),
                const SizedBox(height: 4),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 24)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.caption.copyWith(fontSize: 11.5),
                  ),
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

class DetailIconTile extends StatelessWidget {
  const DetailIconTile({
    super.key,
    required this.icon,
    required this.color,
    required this.soft,
    this.size = 38,
    this.iconSize,
    this.radius,
    this.border = true,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final double size;
  final double? iconSize;
  final double? radius;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(radius ?? size * .31),
        border: border ? Border.all(color: color.withValues(alpha: .13)) : null,
      ),
      child: Icon(icon, size: iconSize ?? size * .48, color: color),
    );
  }
}

// ---------------------------------------------------------------------------
// Text + labels
// ---------------------------------------------------------------------------

class DetailMicroLabel extends StatelessWidget {
  const DetailMicroLabel(
    this.label, {
    super.key,
    this.color = EcColors.muted2,
    this.fontSize = 9,
    this.letterSpacing = .7,
  });

  final String label;
  final Color color;
  final double fontSize;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: EcTheme.buttonFamily,
        fontSize: fontSize,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: letterSpacing,
        color: color,
      ),
    );
  }
}

class DetailKeyValue extends StatelessWidget {
  const DetailKeyValue({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.valueColor = EcColors.ink,
    this.icon,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final String? detail;
  final Color valueColor;
  final IconData? icon;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 11, color: EcColors.muted2),
              const SizedBox(width: 4),
            ],
            Flexible(child: DetailMicroLabel(label)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.smallStrong.copyWith(
            fontSize: 12.5,
            height: 1.35,
            color: valueColor,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 2),
          Text(
            detail!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              height: 1.4,
              color: EcColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class DetailMeta extends StatelessWidget {
  const DetailMeta({
    super.key,
    required this.icon,
    required this.label,
    this.color = EcColors.muted,
    this.fontSize = 10.5,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: fontSize + 1.5, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: fontSize,
              height: 1.35,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class DetailDivider extends StatelessWidget {
  const DetailDivider({super.key, this.label, this.inset = 0});
  final String? label;
  final double inset;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return Container(
        height: 1,
        margin: EdgeInsets.symmetric(horizontal: inset),
        color: EcColors.hairline,
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: EcColors.hairline)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DetailMicroLabel(label!, color: EcColors.mutedSoft),
          ),
          Expanded(child: Container(height: 1, color: EcColors.hairline)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chips
// ---------------------------------------------------------------------------

class DetailChip extends StatelessWidget {
  const DetailChip({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.icon,
    this.fontSize = 10,
    this.dot = false,
    this.dense = false,
    this.bold = true,
    this.onTap,
    this.tooltip,
  });

  final String label;
  final Color color;
  final Color soft;
  final IconData? icon;
  final double fontSize;
  final bool dot;
  final bool dense;
  final bool bold;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 7 : 9,
        vertical: dense ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 5.5,
              height: 5.5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1.5, color: color),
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
                fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: .1,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
    final wrapped = tooltip == null
        ? chip
        : Tooltip(
            message: tooltip!,
            waitDuration: const Duration(milliseconds: 450),
            decoration: BoxDecoration(
              color: EcColors.emerald900,
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: EcTheme.tiny.copyWith(
              color: Colors.white,
              fontSize: 10.5,
            ),
            child: chip,
          );
    return onTap == null ? wrapped : DetailTap(onTap: onTap, child: wrapped);
  }
}

class DetailCountChip extends StatelessWidget {
  const DetailCountChip({
    super.key,
    required this.count,
    this.color = EcColors.inkSoft,
    this.soft = EcColors.surface2,
    this.suffix = '',
  });

  final String count;
  final Color color;
  final Color soft;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        '$count$suffix',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 9.5,
          height: 1.15,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum DetailButtonTone { primary, secondary, ghost, soft, danger, lime, dark }

enum DetailButtonSize { small, medium, large }

class DetailButton extends StatefulWidget {
  const DetailButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailing,
    this.tone = DetailButtonTone.secondary,
    this.size = DetailButtonSize.medium,
    this.expand = false,
    this.tooltip,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? trailing;
  final DetailButtonTone tone;
  final DetailButtonSize size;
  final bool expand;
  final String? tooltip;
  final bool enabled;

  @override
  State<DetailButton> createState() => _DetailButtonState();
}

class _DetailButtonState extends State<DetailButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onPressed != null;
    final height = switch (widget.size) {
      DetailButtonSize.small => 34.0,
      DetailButtonSize.medium => 40.0,
      DetailButtonSize.large => 46.0,
    };
    final fontSize = switch (widget.size) {
      DetailButtonSize.small => 10.5,
      DetailButtonSize.medium => 11.5,
      DetailButtonSize.large => 12.5,
    };
    final (
      foreground,
      background,
      border,
      gradient,
      shadow,
    ) = switch (widget.tone) {
      DetailButtonTone.primary => (
        Colors.white,
        EcColors.emerald700,
        EcColors.emerald700,
        EcGradients.hero,
        DetailShadows.hero,
      ),
      DetailButtonTone.secondary => (
        EcColors.ink2,
        Colors.white,
        EcColors.borderStrong,
        null,
        null,
      ),
      DetailButtonTone.ghost => (
        EcColors.inkSoft,
        Colors.transparent,
        Colors.transparent,
        null,
        null,
      ),
      DetailButtonTone.soft => (
        EcColors.emerald800,
        EcColors.mint,
        EcColors.emerald100,
        null,
        null,
      ),
      DetailButtonTone.danger => (
        EcColors.red700,
        EcColors.redSoft,
        EcColors.redLine,
        null,
        null,
      ),
      DetailButtonTone.lime => (
        EcColors.emerald900,
        EcColors.lime,
        EcColors.limeDeep,
        EcGradients.lime,
        DetailShadows.lime,
      ),
      DetailButtonTone.dark => (
        Colors.white,
        EcColors.emerald900,
        EcColors.emerald800,
        null,
        null,
      ),
    };

    final content = AnimatedContainer(
      duration: EcMotion.fast,
      curve: EcCurves.enter,
      height: height,
      width: widget.expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        horizontal: widget.size == DetailButtonSize.small ? 11 : 14,
      ),
      transform: Matrix4.translationValues(0, _hover && active ? -1 : 0, 0),
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: border),
        boxShadow: _hover && active
            ? (shadow ?? DetailShadows.soft)
            : (widget.tone == DetailButtonTone.primary ? shadow : null),
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: widget.expand
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: fontSize + 3, color: foreground),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w600,
                letterSpacing: -.1,
                color: foreground,
              ),
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: 7),
            widget.trailing!,
          ],
        ],
      ),
    );

    final interactive = MouseRegion(
      cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: active ? widget.onPressed : null,
        child: Opacity(opacity: active ? 1 : .48, child: content),
      ),
    );

    if (widget.tooltip == null) return interactive;
    return Tooltip(
      message: widget.tooltip!,
      waitDuration: const Duration(milliseconds: 450),
      decoration: BoxDecoration(
        color: EcColors.emerald900,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: EcTheme.tiny.copyWith(color: Colors.white, fontSize: 10.5),
      child: interactive,
    );
  }
}

class DetailIconButton extends StatefulWidget {
  const DetailIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color = EcColors.inkSoft,
    this.soft = Colors.white,
    this.border = EcColors.hairline,
    this.size = 36,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color color;
  final Color soft;
  final Color border;
  final double size;

  @override
  State<DetailIconButton> createState() => _DetailIconButtonState();
}

class _DetailIconButtonState extends State<DetailIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: EcMotion.fast,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: _hover ? EcColors.mint : widget.soft,
            borderRadius: BorderRadius.circular(widget.size * .3),
            border: Border.all(color: widget.border),
          ),
          child: Icon(
            widget.icon,
            size: widget.size * .43,
            color: widget.color,
          ),
        ),
      ),
    );
    if (widget.tooltip == null) return button;
    return Tooltip(
      message: widget.tooltip!,
      waitDuration: const Duration(milliseconds: 450),
      decoration: BoxDecoration(
        color: EcColors.emerald900,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: EcTheme.tiny.copyWith(color: Colors.white, fontSize: 10.5),
      child: button,
    );
  }
}

// ---------------------------------------------------------------------------
// Progress
// ---------------------------------------------------------------------------

class DetailProgress extends StatelessWidget {
  const DetailProgress({
    super.key,
    required this.value,
    this.label,
    this.trailing,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.height = 7,
    this.bottom = 0,
  });

  final double value;
  final String? label;
  final String? trailing;
  final Color color;
  final Color track;
  final double height;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || trailing != null) ...[
            Row(
              children: [
                if (label != null)
                  Expanded(
                    child: Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(
                        fontSize: 10.5,
                        color: EcColors.inkSoft,
                      ),
                    ),
                  ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: height,
              backgroundColor: track,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

class DetailMeter extends StatelessWidget {
  const DetailMeter({
    super.key,
    required this.value,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.segments = 14,
    this.height = 7,
  });

  final double value;
  final Color color;
  final Color track;
  final int segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final filled = (value.clamp(0, 1) * segments).round();
    return Row(
      children: [
        for (var i = 0; i < segments; i++) ...[
          Expanded(
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: i < filled ? color : track,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          if (i != segments - 1) const SizedBox(width: 2),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Live elements
// ---------------------------------------------------------------------------

class DetailLiveDot extends StatefulWidget {
  const DetailLiveDot({
    super.key,
    this.color = EcColors.emerald600,
    this.size = 8,
  });

  final Color color;
  final double size;

  @override
  State<DetailLiveDot> createState() => _DetailLiveDotState();
}

class _DetailLiveDotState extends State<DetailLiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return SizedBox(
          width: widget.size * 2.4,
          height: widget.size * 2.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: widget.size + widget.size * 1.4 * t,
                height: widget.size + widget.size * 1.4 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: .18 * (1 - t)),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: .4),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DetailTicker extends StatefulWidget {
  const DetailTicker({
    super.key,
    required this.since,
    this.color = Colors.white,
    this.fontSize = 22,
    this.prefix = '',
    this.interval = const Duration(seconds: 1),
  });

  final DateTime since;
  final Color color;
  final double fontSize;
  final String prefix;
  final Duration interval;

  @override
  State<DetailTicker> createState() => _DetailTickerState();
}

class _DetailTickerState extends State<DetailTicker> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${widget.prefix}${detailElapsed(widget.since)}',
      style: EcTheme.number.copyWith(
        fontSize: widget.fontSize,
        color: widget.color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatars
// ---------------------------------------------------------------------------

class DetailAvatar extends StatelessWidget {
  const DetailAvatar({
    super.key,
    required this.label,
    this.size = 32,
    this.color = EcColors.emerald700,
    this.background = EcColors.mint,
    this.ring = Colors.white,
    this.badge,
  });

  final String label;
  final double size;
  final Color color;
  final Color background;
  final Color ring;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: Border.all(color: ring, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: EcTheme.headingFamily,
              fontSize: size * .3,
              height: 1,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        if (badge != null) Positioned(right: -2, bottom: -2, child: badge!),
      ],
    );
  }
}

class DetailAvatarStack extends StatelessWidget {
  const DetailAvatarStack({
    super.key,
    required this.labels,
    this.size = 26,
    this.limit = 4,
  });

  final List<String> labels;
  final double size;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final shown = labels.take(limit).toList();
    final extra = labels.length - shown.length;
    final count = shown.length + (extra > 0 ? 1 : 0);
    final width = size + (count > 1 ? (count - 1) * size * .68 : 0);
    return SizedBox(
      width: width,
      height: size + 4,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * (size * .68),
              top: 0,
              child: DetailAvatar(
                label: detailInitials(shown[i]),
                size: size,
                background: i.isEven ? EcColors.mint : EcColors.blueSoft,
                color: i.isEven ? EcColors.emerald700 : EcColors.blue800,
              ),
            ),
          if (extra > 0)
            Positioned(
              left: shown.length * (size * .68),
              top: 0,
              child: DetailAvatar(
                label: '+$extra',
                size: size,
                background: EcColors.surface2,
                color: EcColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Segmented + toggles
// ---------------------------------------------------------------------------

class DetailSegmented extends StatelessWidget {
  const DetailSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 30 : 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            GestureDetector(
              onTap: () => onChanged(option),
              child: AnimatedContainer(
                duration: EcMotion.fast,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 11,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: selected == option ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: selected == option ? DetailShadows.soft : null,
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: compact ? 9.5 : 10.5,
                    height: 1.15,
                    fontWeight: selected == option
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: selected == option
                        ? EcColors.emerald700
                        : EcColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DetailToggle extends StatelessWidget {
  const DetailToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = EcColors.emerald600,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: EcMotion.standard,
        curve: EcCurves.enter,
        width: 38,
        height: 22,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? activeColor : EcColors.borderStrong,
          borderRadius: BorderRadius.circular(99),
        ),
        child: AnimatedAlign(
          duration: EcMotion.standard,
          curve: EcCurves.enter,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x220B1F14),
                  blurRadius: 4,
                  offset: Offset(0, 1),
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
// Checklist
// ---------------------------------------------------------------------------

class DetailCheckRow extends StatelessWidget {
  const DetailCheckRow({
    super.key,
    required this.label,
    required this.detail,
    required this.checked,
    this.onTap,
    this.required = true,
    this.compact = false,
  });

  final String label;
  final String detail;
  final bool checked;
  final VoidCallback? onTap;
  final bool required;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DetailTap(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 5 : 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: EcMotion.fast,
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: checked ? EcColors.emerald600 : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: checked ? EcColors.emerald600 : EcColors.borderStrong,
                  width: checked ? 1 : 1.2,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: EcTheme.smallStrong.copyWith(
                            fontSize: compact ? 11 : 11.5,
                            color: checked ? EcColors.muted : EcColors.inkSoft,
                            decoration: checked
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: EcColors.mutedSoft,
                          ),
                        ),
                      ),
                      if (!required) ...[
                        const SizedBox(width: 5),
                        DetailChip(
                          label: 'Optional',
                          color: EcColors.muted,
                          soft: EcColors.surface2,
                          fontSize: 9,
                          dense: true,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    detail,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      height: 1.4,
                      color: EcColors.muted,
                    ),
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

// ---------------------------------------------------------------------------
// Banners and empty states
// ---------------------------------------------------------------------------

enum DetailBannerTone { info, warn, danger, success, restricted, demo }

class DetailBanner extends StatelessWidget {
  const DetailBanner({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.tone = DetailBannerTone.info,
    this.trailing,
    this.compact = false,
  });

  final String message;
  final String? title;
  final IconData? icon;
  final DetailBannerTone tone;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (color, soft, line, fallbackIcon) = switch (tone) {
      DetailBannerTone.info => (
        EcColors.blue800,
        EcColors.blueSoft,
        EcColors.blueLine,
        Icons.info_outline_rounded,
      ),
      DetailBannerTone.warn => (
        EcColors.amber800,
        EcColors.amberSoft,
        EcColors.amberLine,
        Icons.schedule_rounded,
      ),
      DetailBannerTone.danger => (
        EcColors.red700,
        EcColors.redSoft,
        EcColors.redLine,
        Icons.warning_rounded,
      ),
      DetailBannerTone.success => (
        EcColors.emerald800,
        EcColors.mint,
        EcColors.emerald100,
        Icons.verified_rounded,
      ),
      DetailBannerTone.restricted => (
        EcColors.violet,
        EcColors.violetSoft,
        EcColors.violetLine,
        Icons.lock_outline_rounded,
      ),
      DetailBannerTone.demo => (
        EcColors.amber800,
        EcColors.amberSoft,
        EcColors.amberLine,
        Icons.science_rounded,
      ),
    };

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(compact ? 11 : 13),
        border: Border.all(color: line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: compact ? 24 : 28,
            height: compact ? 24 : 28,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .72),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: line),
            ),
            child: Icon(
              icon ?? fallbackIcon,
              size: compact ? 13 : 15,
              color: color,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: compact ? 10.5 : 11.5,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 1),
                ],
                Text(
                  message,
                  style: EcTheme.tiny.copyWith(
                    fontSize: compact ? 9.5 : 10.5,
                    height: 1.45,
                    color: color.withValues(alpha: .92),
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

class DetailEmpty extends StatelessWidget {
  const DetailEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          DetailIconTile(
            icon: icon,
            color: EcColors.muted,
            soft: Colors.white,
            size: 38,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------------

class DetailTooltip extends StatelessWidget {
  const DetailTooltip({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      waitDuration: const Duration(milliseconds: 450),
      decoration: BoxDecoration(
        color: EcColors.emerald900,
        borderRadius: BorderRadius.circular(8),
        boxShadow: DetailShadows.soft,
      ),
      textStyle: EcTheme.tiny.copyWith(color: Colors.white, fontSize: 10.5),
      child: child,
    );
  }
}

class DetailNumber extends StatelessWidget {
  const DetailNumber(
    this.value, {
    super.key,
    this.size = 22,
    this.color = EcColors.ink,
  });

  final String value;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: EcTheme.number.copyWith(fontSize: size, color: color),
    );
  }
}
