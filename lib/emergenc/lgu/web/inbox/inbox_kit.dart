import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';

// ---------------------------------------------------------------------------
// Inbox kit — the shared material for the office web surface.
//
// Everything here is tuned for a desktop operations desk: 38-44px controls,
// 12-14px working text, soft mint paper, and tinted shadows. Nothing falls
// below 9px, even the smallest metadata.
// ---------------------------------------------------------------------------

class InboxPalette {
  InboxPalette._();

  static const page = Color(0xFFF2F8F4);
  static const paper = Color(0xFFFFFFFF);
  static const paperWarm = Color(0xFFFBFEFC);
  static const mint = EcColors.mint;
  static const mintDeep = EcColors.emerald50;
  static const line = EcColors.border;
  static const hairline = EcColors.hairline;
  static const ink = EcColors.ink;
  static const ink2 = EcColors.ink2;
  static const muted = EcColors.muted;
  static const muted2 = EcColors.muted2;
  static const emerald = EcColors.emerald700;
  static const emeraldBright = EcColors.emerald600;
  static const lime = EcColors.lime;
  static const red = EcColors.red700;
  static const amber = EcColors.amber800;
  static const blue = EcColors.blue800;
  static const violet = EcColors.violet;
}

class InboxShadows {
  InboxShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x090B1F14), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x100B1F14), blurRadius: 20, offset: Offset(0, 9)),
  ];

  static const List<BoxShadow> cardHover = [
    BoxShadow(color: Color(0x0C0B1F14), blurRadius: 5, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1C0B1F14), blurRadius: 34, offset: Offset(0, 16)),
  ];

  static const List<BoxShadow> sidePanel = [
    BoxShadow(color: Color(0x0C0B1F14), blurRadius: 4, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x180B1F14), blurRadius: 38, offset: Offset(0, 18)),
  ];

  static const List<BoxShadow> hero = [
    BoxShadow(color: Color(0x26043B22), blurRadius: 34, offset: Offset(0, 18)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x0C0B1F14), blurRadius: 8, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x240B1F14), blurRadius: 42, offset: Offset(0, 20)),
  ];

  static List<BoxShadow> glow(Color color, {double alpha = .24}) => [
    BoxShadow(
      color: color.withValues(alpha: alpha),
      blurRadius: 26,
      offset: const Offset(0, 12),
    ),
  ];
}

class InboxText {
  InboxText._();

  static const eyebrow = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 9.5,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.3,
    color: EcColors.emerald700,
  );

  static const label = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 10.5,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: .2,
    color: EcColors.muted,
  );

  static const labelStrong = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 11,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: .1,
    color: EcColors.ink2,
  );

  static const tiny = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 10,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const tinyStrong = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 10.5,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: EcColors.ink2,
  );

  static const body = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 12.5,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: EcColors.inkSoft,
  );

  static const bodyStrong = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 12.5,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: EcColors.ink,
  );

  static const heading = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 20,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -.5,
    color: EcColors.ink,
  );

  static const title = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 14,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -.2,
    color: EcColors.ink,
  );

  static const number = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 22,
    height: 1,
    fontWeight: FontWeight.w800,
    letterSpacing: -.7,
    fontFeatures: [FontFeature.tabularFigures()],
    color: EcColors.ink,
  );

  static const mono = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: .5,
    fontFeatures: [FontFeature.tabularFigures()],
    color: EcColors.ink2,
  );
}

// ---------------------------------------------------------------------------
// Press + hover
// ---------------------------------------------------------------------------

class InboxPressable extends StatefulWidget {
  const InboxPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = .985,
    this.cursor = SystemMouseCursors.click,
    this.borderRadius = 16,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final MouseCursor cursor;
  final double borderRadius;

  @override
  State<InboxPressable> createState() => _InboxPressableState();
}

class _InboxPressableState extends State<InboxPressable> {
  bool _down = false;
  bool _hover = false;

  void _setDown(bool value) {
    if (!mounted) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return MouseRegion(
      cursor: enabled ? widget.cursor : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setDown(true) : null,
        onTapCancel: enabled ? () => _setDown(false) : null,
        onTapUp: enabled ? (_) => _setDown(false) : null,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? widget.scale : (_hover ? 1.004 : 1),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class InboxHover extends StatefulWidget {
  const InboxHover({
    super.key,
    required this.builder,
    this.onTap,
    this.borderRadius = 18,
  });

  final Widget Function(bool hovered) builder;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  State<InboxHover> createState() => _InboxHoverState();
}

class _InboxHoverState extends State<InboxHover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: widget.builder(_hover),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Surfaces
// ---------------------------------------------------------------------------

class InboxSurface extends StatelessWidget {
  const InboxSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.color = InboxPalette.paper,
    this.borderColor = InboxPalette.hairline,
    this.shadows = InboxShadows.card,
    this.onTap,
    this.clip = false,
    this.header,
    this.headerPadding = const EdgeInsets.fromLTRB(16, 13, 16, 11),
    this.trailing,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final Color borderColor;
  final List<BoxShadow> shadows;
  final VoidCallback? onTap;
  final bool clip;
  final Widget? header;
  final EdgeInsets headerPadding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: shadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: headerPadding,
              child: Row(
                children: [
                  Expanded(child: header!),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          if (header != null)
            const Divider(
              height: 1,
              thickness: 1,
              color: InboxPalette.hairline,
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
    if (onTap == null) return content;
    return InboxPressable(
      onTap: onTap,
      borderRadius: radius,
      scale: .992,
      child: content,
    );
  }
}

class InboxSectionHeading extends StatelessWidget {
  const InboxSectionHeading({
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
                Text(eyebrow.toUpperCase(), style: InboxText.eyebrow),
                const SizedBox(height: 3),
                Text(title, style: InboxText.heading),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: InboxText.tiny),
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

class InboxDivider extends StatelessWidget {
  const InboxDivider({
    super.key,
    this.label,
    this.color = InboxPalette.hairline,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String? label;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return Padding(
        padding: padding,
        child: Divider(height: 1, thickness: 1, color: color),
      );
    }
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Divider(height: 1, color: color)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Text(
              label!.toUpperCase(),
              style: InboxText.label.copyWith(
                fontSize: 9,
                letterSpacing: .9,
                color: EcColors.muted2,
              ),
            ),
          ),
          Expanded(child: Divider(height: 1, color: color)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum InboxButtonTone { primary, lime, soft, ghost, danger, dark, violet }

class InboxButton extends StatelessWidget {
  const InboxButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.tone = InboxButtonTone.soft,
    this.height = 38,
    this.fontSize = 11.5,
    this.expand = false,
    this.trailingIcon,
    this.tooltip,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final InboxButtonTone tone;
  final double height;
  final double fontSize;
  final bool expand;
  final IconData? trailingIcon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, border, shadows) = switch (tone) {
      InboxButtonTone.primary => (
        Colors.white,
        EcColors.emerald700,
        EcColors.emerald700,
        InboxShadows.glow(EcColors.emerald700, alpha: .22),
      ),
      InboxButtonTone.lime => (
        EcColors.emerald900,
        EcColors.lime,
        EcColors.limeDeep,
        InboxShadows.glow(EcColors.limeDeep, alpha: .26),
      ),
      InboxButtonTone.soft => (
        EcColors.ink2,
        Colors.white,
        EcColors.border,
        const <BoxShadow>[],
      ),
      InboxButtonTone.ghost => (
        EcColors.muted,
        Colors.transparent,
        Colors.transparent,
        const <BoxShadow>[],
      ),
      InboxButtonTone.danger => (
        EcColors.red700,
        EcColors.redSoft,
        EcColors.redLine,
        const <BoxShadow>[],
      ),
      InboxButtonTone.dark => (
        Colors.white,
        Colors.white.withValues(alpha: .10),
        Colors.white.withValues(alpha: .20),
        const <BoxShadow>[],
      ),
      InboxButtonTone.violet => (
        EcColors.violet,
        EcColors.violetSoft,
        EcColors.violetLine,
        const <BoxShadow>[],
      ),
    };
    final child = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: height < 34 ? 9 : 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(height >= 44 ? 14 : 11),
        border: Border.all(color: border),
        boxShadow: shadows,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: height < 34 ? 13 : 15, color: fg),
            const SizedBox(width: 6),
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
                fontWeight: FontWeight.w700,
                letterSpacing: -.1,
                color: fg,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(trailingIcon, size: height < 34 ? 13 : 15, color: fg),
          ],
        ],
      ),
    );
    final pressed = InboxPressable(
      onTap: onPressed,
      scale: .97,
      borderRadius: 12,
      cursor: onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: child,
    );
    if (tooltip == null) return pressed;
    return Tooltip(message: tooltip!, child: pressed);
  }
}

class InboxIconButton extends StatelessWidget {
  const InboxIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 34,
    this.iconSize = 16,
    this.color = EcColors.ink2,
    this.background = Colors.white,
    this.border = EcColors.border,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color color;
  final Color background;
  final Color border;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final button = InboxPressable(
      onTap: onPressed,
      scale: .94,
      borderRadius: size / 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active ? EcColors.emerald700 : background,
          borderRadius: BorderRadius.circular(size >= 38 ? 12 : 10),
          border: Border.all(color: active ? EcColors.emerald700 : border),
        ),
        child: Icon(icon, size: iconSize, color: active ? Colors.white : color),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(
      message: tooltip!,
      waitDuration: const Duration(milliseconds: 450),
      child: button,
    );
  }
}

class InboxPill extends StatelessWidget {
  const InboxPill({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.border,
    this.icon,
    this.dot = false,
    this.fontSize = 9.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
    this.bold = false,
  });

  final String label;
  final Color color;
  final Color soft;
  final Color? border;
  final IconData? icon;
  final bool dot;
  final double fontSize;
  final EdgeInsets padding;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border ?? color.withValues(alpha: .12)),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: fontSize,
              height: 1.1,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: .1,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class InboxCountBadge extends StatelessWidget {
  const InboxCountBadge({
    super.key,
    required this.value,
    this.selected = false,
    this.color = EcColors.emerald700,
    this.soft = EcColors.emerald50,
    this.minWidth = 22,
  });

  final int value;
  final bool selected;
  final Color color;
  final Color soft;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: BoxConstraints(minWidth: minWidth),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: .10) : soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$value',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 9.5,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: selected ? color : color.withValues(alpha: .75),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatars, icon tiles, identity
// ---------------------------------------------------------------------------

class InboxAvatar extends StatelessWidget {
  const InboxAvatar({
    super.key,
    required this.label,
    this.size = 34,
    this.color = EcColors.emerald700,
    this.soft = EcColors.emerald100,
    this.ring = false,
    this.icon,
  });

  final String label;
  final double size;
  final Color color;
  final Color soft;
  final bool ring;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: ring ? const EdgeInsets.all(2) : EdgeInsets.zero,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: ring ? Border.all(color: color.withValues(alpha: .22)) : null,
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [soft, Color.lerp(soft, Colors.white, .35)!],
          ),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, size: size * .44, color: color)
              : Text(
                  label,
                  style: TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: size * .31,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.2,
                    color: color,
                  ),
                ),
        ),
      ),
    );
  }
}

class InboxIconTile extends StatelessWidget {
  const InboxIconTile({
    super.key,
    required this.icon,
    this.size = 40,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.radius,
    this.border,
    this.badge,
  });

  final IconData icon;
  final double size;
  final Color color;
  final Color soft;
  final double? radius;
  final Color? border;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(radius ?? size * .3),
        border: Border.all(color: border ?? color.withValues(alpha: .10)),
      ),
      child: Icon(icon, size: size * .46, color: color),
    );
    if (badge == null) return tile;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        tile,
        Positioned(right: -4, top: -4, child: badge!),
      ],
    );
  }
}

class InboxLiveDot extends StatefulWidget {
  const InboxLiveDot({
    super.key,
    this.color = EcColors.emerald500,
    this.size = 6,
    this.animate = true,
  });

  final Color color;
  final double size;
  final bool animate;

  @override
  State<InboxLiveDot> createState() => _InboxLiveDotState();
}

class _InboxLiveDotState extends State<InboxLiveDot>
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
    if (!widget.animate) return _dot(1);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final value = _controller.value;
        return SizedBox(
          width: widget.size * 2.4,
          height: widget.size * 2.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1 - value) * .45,
                child: Container(
                  width: widget.size + value * widget.size * 1.6,
                  height: widget.size + value * widget.size * 1.6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: .35),
                  ),
                ),
              ),
              _dot(1),
            ],
          ),
        );
      },
    );
  }

  Widget _dot(double opacity) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search, tabs, menus
// ---------------------------------------------------------------------------

class InboxSearchField extends StatefulWidget {
  const InboxSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    this.hint = 'Search reports, places, desks…',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.height = 40,
    this.width,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final double height;
  final double? width;

  @override
  State<InboxSearchField> createState() => _InboxSearchFieldState();
}

class _InboxSearchFieldState extends State<InboxSearchField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final field = Focus(
      onFocusChange: (value) => setState(() => _focused = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: widget.height,
        decoration: BoxDecoration(
          color: _focused ? Colors.white : EcColors.canvasAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _focused ? EcColors.emerald500 : EcColors.border,
            width: _focused ? 1.4 : 1,
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: EcColors.emerald600.withValues(alpha: .08),
                    blurRadius: 0,
                    spreadRadius: 3,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(
              Icons.search_rounded,
              size: 17,
              color: _focused ? EcColors.emerald600 : EcColors.muted2,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                cursorColor: EcColors.emerald600,
                style: InboxText.body.copyWith(color: EcColors.ink),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: widget.hint,
                  hintStyle: InboxText.body.copyWith(color: EcColors.muted2),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            if (widget.controller.text.isNotEmpty)
              InboxPressable(
                onTap: () {
                  widget.controller.clear();
                  widget.onChanged?.call('');
                  widget.onClear?.call();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: EcColors.muted,
                  ),
                ),
              ),
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: EcColors.border),
              ),
              child: Text(
                '/',
                style: InboxText.label.copyWith(
                  fontSize: 9,
                  color: EcColors.muted2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.width == null) return field;
    return SizedBox(width: widget.width, child: field);
  }
}

class InboxTabStrip extends StatelessWidget {
  const InboxTabStrip({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final List<InboxTabData> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            _Tab(
              data: tabs[i],
              selected: i == selected,
              onTap: () => onSelected(i),
              compact: compact,
            ),
          ],
        ],
      ),
    );
  }
}

class InboxTabData {
  const InboxTabData({required this.label, required this.count, this.icon});

  final String label;
  final int count;
  final IconData? icon;
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.data,
    required this.selected,
    required this.onTap,
    required this.compact,
  });

  final InboxTabData data;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InboxPressable(
      onTap: onTap,
      scale: .98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: compact ? 32 : 36,
        padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 11),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald50 : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? EcColors.emerald100 : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (data.icon != null) ...[
              Icon(
                data.icon,
                size: compact ? 12 : 13,
                color: selected ? EcColors.emerald700 : EcColors.muted2,
              ),
              SizedBox(width: compact ? 4 : 5),
            ],
            Text(
              data.label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: compact ? 10 : 11,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? EcColors.emerald700 : EcColors.muted,
              ),
            ),
            const SizedBox(width: 6),
            InboxCountBadge(
              value: data.count,
              selected: selected,
              color: EcColors.emerald700,
              soft: const Color(0xFFF1F6F3),
            ),
          ],
        ),
      ),
    );
  }
}

class InboxMenuEntry<T> {
  const InboxMenuEntry({
    required this.value,
    required this.label,
    this.icon,
    this.subtitle,
    this.color,
    this.selected = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final String? subtitle;
  final Color? color;
  final bool selected;
}

class InboxMenuButton<T> extends StatelessWidget {
  const InboxMenuButton({
    super.key,
    required this.entries,
    required this.onSelected,
    required this.child,
    this.tooltip,
    this.offset = const Offset(0, 6),
  });

  final List<InboxMenuEntry<T>> entries;
  final ValueChanged<T> onSelected;
  final Widget child;
  final String? tooltip;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final button = PopupMenuButton<T>(
      tooltip: tooltip ?? '',
      offset: offset,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x330B1F14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EcColors.border),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final entry in entries)
          PopupMenuItem<T>(
            value: entry.value,
            height: 42,
            child: Row(
              children: [
                if (entry.icon != null) ...[
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: (entry.color ?? EcColors.emerald700).withValues(
                        alpha: .08,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      entry.icon,
                      size: 14,
                      color: entry.color ?? EcColors.emerald700,
                    ),
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.label,
                        style: InboxText.bodyStrong.copyWith(
                          fontSize: 11.5,
                          color: entry.color ?? EcColors.ink2,
                        ),
                      ),
                      if (entry.subtitle != null)
                        Text(
                          entry.subtitle!,
                          style: InboxText.tiny.copyWith(fontSize: 9.5),
                        ),
                    ],
                  ),
                ),
                if (entry.selected)
                  const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: EcColors.emerald600,
                  ),
              ],
            ),
          ),
      ],
      child: child,
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class InboxFilterButton extends StatelessWidget {
  const InboxFilterButton({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.onTap,
    this.trailing,
    this.height = 38,
  });

  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback? onTap;
  final Widget? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InboxPressable(
      onTap: onTap,
      scale: .98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? EcColors.emerald50 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? EcColors.emerald200 : EcColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: active ? EcColors.emerald700 : EcColors.muted,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: InboxText.labelStrong.copyWith(
                fontSize: 10.5,
                color: active ? EcColors.emerald700 : EcColors.ink2,
              ),
            ),
            const SizedBox(width: 4),
            trailing ??
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 15,
                  color: active ? EcColors.emerald600 : EcColors.muted2,
                ),
          ],
        ),
      ),
    );
  }
}

class InboxSegment extends StatelessWidget {
  const InboxSegment({
    super.key,
    required this.left,
    required this.right,
    required this.leftSelected,
    required this.onChanged,
    this.height = 32,
  });

  final InboxTabData left;
  final InboxTabData right;
  final bool leftSelected;
  final ValueChanged<bool> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6F3),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(left, leftSelected, () => onChanged(true)),
          _segment(right, !leftSelected, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _segment(InboxTabData data, bool selected, VoidCallback onTap) {
    return InboxPressable(
      onTap: onTap,
      scale: .96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x120B1F14),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              data.icon ?? Icons.circle,
              size: 11,
              color: selected ? EcColors.emerald700 : EcColors.muted2,
            ),
            const SizedBox(width: 4),
            Text(
              data.label,
              style: InboxText.label.copyWith(
                fontSize: 9.5,
                color: selected ? EcColors.emerald700 : EcColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Meters, skeletons, empty states
// ---------------------------------------------------------------------------

class InboxMeter extends StatelessWidget {
  const InboxMeter({
    super.key,
    required this.value,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.height = 6,
    this.radius = 99,
  });

  final double value;
  final Color color;
  final Color track;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          Container(height: height, color: track),
          LayoutBuilder(
            builder: (context, constraints) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                height: height,
                width: constraints.maxWidth * value.clamp(0, 1),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: .72), color],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class InboxSkeleton extends StatefulWidget {
  const InboxSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 6,
    this.color = const Color(0xFFEAF2ED),
  });

  final double? width;
  final double height;
  final double radius;
  final Color color;

  @override
  State<InboxSkeleton> createState() => _InboxSkeletonState();
}

class _InboxSkeletonState extends State<InboxSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2.4, 0),
              end: Alignment(-.4 + t * 2.4, 0),
              colors: [
                widget.color,
                Color.lerp(widget.color, Colors.white, .65)!,
                widget.color,
              ],
              stops: const [0, .5, 1],
            ),
          ),
        );
      },
    );
  }
}

class InboxEmptyState extends StatelessWidget {
  const InboxEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_rounded,
    this.color = EcColors.emerald600,
    this.soft = EcColors.mint,
    this.action,
    this.compact = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final Color soft;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: compact ? 24 : 42,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: compact ? 58 : 76,
                    height: compact ? 58 : 76,
                    decoration: BoxDecoration(
                      color: soft,
                      borderRadius: BorderRadius.circular(compact ? 19 : 24),
                      border: Border.all(color: color.withValues(alpha: .12)),
                    ),
                  ),
                  Icon(icon, size: compact ? 25 : 32, color: color),
                  Positioned(
                    right: 0,
                    top: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: EcColors.border),
                      ),
                      child: Icon(
                        Icons.search_off_rounded,
                        size: 9,
                        color: EcColors.muted2,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 12 : 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: InboxText.title.copyWith(fontSize: compact ? 13 : 15),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: InboxText.tiny.copyWith(height: 1.5),
              ),
              if (action != null) ...[const SizedBox(height: 13), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class InboxLoadingQueue extends StatelessWidget {
  const InboxLoadingQueue({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < rows; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const InboxSkeleton(width: 38, height: 38, radius: 12),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          InboxSkeleton(width: 150, height: 11),
                          SizedBox(height: 6),
                          InboxSkeleton(width: 96, height: 9),
                        ],
                      ),
                    ),
                    const InboxSkeleton(width: 54, height: 20, radius: 99),
                  ],
                ),
                const SizedBox(height: 12),
                const InboxSkeleton(height: 9),
                const SizedBox(height: 6),
                const InboxSkeleton(width: 220, height: 9),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    InboxSkeleton(width: 72, height: 20, radius: 99),
                    SizedBox(width: 6),
                    InboxSkeleton(width: 58, height: 20, radius: 99),
                    Spacer(),
                    InboxSkeleton(width: 52, height: 9),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class InboxDemoChip extends StatelessWidget {
  const InboxDemoChip({super.key, this.label = 'Demo data'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return InboxPill(
      label: label,
      icon: Icons.science_outlined,
      color: EcColors.emerald800,
      soft: EcColors.mint,
      border: EcColors.emerald200,
      fontSize: 9,
    );
  }
}

class InboxKeyHint extends StatelessWidget {
  const InboxKeyHint({super.key, required this.label, this.keyLabel = '/'});

  final String label;
  final String keyLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: EcColors.border),
          ),
          child: Text(
            keyLabel,
            style: InboxText.label.copyWith(
              fontSize: 9,
              color: EcColors.muted2,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: InboxText.tiny.copyWith(fontSize: 9.5)),
      ],
    );
  }
}

class InboxNotice extends StatelessWidget {
  const InboxNotice({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.color = EcColors.emerald800,
    this.soft = EcColors.mint,
    this.border = EcColors.emerald200,
    this.trailing,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final Color soft;
  final Color border;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InboxIconTile(
            icon: icon,
            size: 28,
            color: color,
            soft: Colors.white.withValues(alpha: .55),
            radius: 8,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: InboxText.tinyStrong.copyWith(
                    fontSize: 10.5,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: InboxText.tiny.copyWith(
                    fontSize: 9.5,
                    height: 1.45,
                    color: color.withValues(alpha: .82),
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

class InboxBarcode extends StatelessWidget {
  const InboxBarcode({
    super.key,
    this.color = EcColors.muted2,
    this.height = 18,
  });

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final widths = [
      2.0,
      1.0,
      3.0,
      1.0,
      2.0,
      4.0,
      1.0,
      2.0,
      1.0,
      3.0,
      2.0,
      1.0,
      1.0,
      3.0,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < widths.length; i++) ...[
          Container(
            width: widths[i],
            height: height - (i.isEven ? 0 : 4),
            color: color.withValues(alpha: .7),
          ),
          const SizedBox(width: 2),
        ],
      ],
    );
  }
}

class InboxStagger extends StatefulWidget {
  const InboxStagger({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 360),
    this.offset = 8,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  State<InboxStagger> createState() => _InboxStaggerState();
}

class _InboxStaggerState extends State<InboxStagger> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _shown = true;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : Offset(0, widget.offset / 100),
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class InboxWrap extends StatelessWidget {
  const InboxWrap({
    super.key,
    required this.children,
    this.spacing = 6,
    this.runSpacing = 6,
    this.alignment = WrapAlignment.start,
  });

  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

class InboxSparkline extends StatelessWidget {
  const InboxSparkline({
    super.key,
    required this.values,
    this.color = EcColors.lime,
    this.width = 72,
    this.height = 28,
    this.fill = true,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _MiniSparkPainter(values: values, color: color, fill: fill),
      ),
    );
  }
}

class _MiniSparkPainter extends CustomPainter {
  const _MiniSparkPainter({
    required this.values,
    required this.color,
    required this.fill,
  });

  final List<double> values;
  final Color color;
  final bool fill;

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
          size.height - ((values[i] - min) / span) * (size.height - 3) - 1.5;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    if (fill) {
      final area = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .28), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniSparkPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.fill != fill;
}

class InboxNumberTicker extends StatelessWidget {
  const InboxNumberTicker({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 420),
  });

  final int value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return Text('${animated.round()}', style: style ?? InboxText.number);
      },
    );
  }
}
