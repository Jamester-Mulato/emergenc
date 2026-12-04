import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'data.dart';
import 'theme.dart';

class EcShell extends StatelessWidget {
  const EcShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.navIndex,
    this.onNav,
    this.onSos,
    this.onBack,
    this.avatar = false,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 0),
  });

  final String title;
  final String subtitle;
  final Widget child;
  final int? navIndex;
  final ValueChanged<int>? onNav;
  final VoidCallback? onSos;
  final VoidCallback? onBack;
  final bool avatar;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: EcColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                top: top + 68,
                bottom: navIndex == null ? 0 : 96 + bottom,
              ),
              child: child,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: EcHeader(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              onSos: onSos,
              avatar: avatar,
            ),
          ),
          if (navIndex != null && onNav != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: EcNav(index: navIndex!, onChanged: onNav!),
            ),
        ],
      ),
    );
  }
}

class EcHeader extends StatelessWidget {
  const EcHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.onSos,
    this.avatar = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onSos;
  final bool avatar;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: EcColors.surfaceLowest.withValues(alpha: 0.86),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  if (onBack != null)
                    _RoundIconButton(
                      icon: Symbols.arrow_back,
                      onTap: onBack!,
                    )
                  else
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: avatar
                              ? const [EcColors.primaryContainer, EcColors.secondary]
                              : const [EcColors.secondary, EcColors.primaryContainer],
                        ),
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x3300A34F), blurRadius: 12, offset: Offset(0, 4)),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        avatar ? Symbols.person : Symbols.shield,
                        size: 21,
                        color: Colors.white,
                        fill: 1,
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'EmergenC',
                              style: EcType.headlineSm.copyWith(
                                fontSize: 18,
                                color: EcColors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '•',
                              style: EcType.headlineSm.copyWith(
                                color: EcColors.outlineVariant,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcType.labelMd.copyWith(
                                  color: EcColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: EcColors.secondary,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Color(0x6600A34F), blurRadius: 6)],
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcType.labelSm.copyWith(
                                  fontSize: 10,
                                  color: EcColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (onSos != null)
                    EcSosPill(onTap: onSos!)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EcSosPill extends StatelessWidget {
  const EcSosPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open SOS emergency dispatch',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: EcColors.errorContainer.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: EcColors.error.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: EcColors.error.withValues(alpha: 0.12),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Symbols.emergency, size: 18, color: EcColors.error, fill: 1),
              const SizedBox(width: 4),
              Text(
                'SOS',
                style: EcType.labelSm.copyWith(
                  color: EcColors.error,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: EcColors.surfaceLowest,
          border: Border.all(color: EcColors.line),
          boxShadow: EcShadow.card,
        ),
        child: Icon(icon, size: 20, color: EcColors.onSurface),
      ),
    );
  }
}

class EcNav extends StatelessWidget {
  const EcNav({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Symbols.local_hospital, 'Care'),
    (Symbols.distance, 'Map'),
    (Symbols.health_and_safety, 'Assistance'),
    (Symbols.shield_person, 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottom + 10),
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: EcColors.surfaceLowest.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E005A32),
              blurRadius: 30,
              offset: Offset(0, 14),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: Color(0x0F08170F),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: Semantics(
                  selected: index == i,
                  button: true,
                  label: _items[i].$2,
                  child: GestureDetector(
                    onTap: () => onChanged(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index == i ? EcColors.primaryContainer : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: index == i
                            ? const [
                                BoxShadow(
                                  color: Color(0x330B8A4B),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _items[i].$1,
                            size: 22,
                            color: index == i ? Colors.white : EcColors.muted,
                            fill: index == i ? 1 : 0,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _items[i].$2,
                            style: EcType.labelSm.copyWith(
                              fontSize: 9.5,
                              color: index == i ? Colors.white : EcColors.muted,
                              fontWeight: index == i ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EcCard extends StatelessWidget {
  const EcCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.color = EcColors.surfaceLowest,
    this.radius = EcRadius.card,
    this.border = true,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final bool border;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: EcColors.line) : null,
        boxShadow: shadow ? EcShadow.card : null,
      ),
      child: child,
    );
    final wrapped = margin == null
        ? content
        : Padding(padding: margin!, child: content);
    if (onTap == null) return wrapped;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: wrapped);
  }
}

class EcPill extends StatelessWidget {
  const EcPill({
    super.key,
    required this.label,
    this.tone = EcTone.green,
    this.icon,
    this.dot = false,
    this.uppercase = false,
  });

  final String label;
  final EcTone tone;
  final IconData? icon;
  final bool dot;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final colors = EcData.tone(tone);
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: colors.fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: colors.fg, fill: 1),
            const SizedBox(width: 4),
          ],
          Text(
            uppercase ? label.toUpperCase() : label,
            style: EcType.labelSm.copyWith(
              fontSize: 10.5,
              color: colors.fg,
              fontWeight: FontWeight.w800,
              letterSpacing: uppercase ? 0.8 : 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class EcIconTile extends StatelessWidget {
  const EcIconTile({
    super.key,
    required this.icon,
    this.tone = EcTone.green,
    this.size = 44,
    this.iconSize = 22,
  });

  final IconData icon;
  final EcTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = EcData.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(size * 0.36),
      ),
      child: Icon(icon, size: iconSize, color: colors.fg, fill: 1),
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
        Expanded(
          child: Text(title, style: EcType.headlineSm.copyWith(fontSize: 17)),
        ),
        if (trailing != null)
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  trailing!,
                  style: EcType.labelMd.copyWith(
                    color: EcColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Symbols.expand_more,
                  size: 16,
                  color: EcColors.secondary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class EcSearch extends StatelessWidget {
  const EcSearch({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onFilter,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: EcColors.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: EcShadow.card,
      ),
      child: Row(
        children: [
          const Icon(Symbols.search, size: 20, color: EcColors.outline),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: EcType.bodyMd,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: EcType.bodyMd.copyWith(color: EcColors.outline),
              ),
            ),
          ),
          IconButton(
            onPressed: onFilter,
            icon: const Icon(Symbols.tune, size: 20, color: EcColors.outline),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class EcPrimaryButton extends StatelessWidget {
  const EcPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 52,
    this.background = EcColors.primaryContainer,
    this.foreground = Colors.white,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final Color background;
  final Color foreground;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: EcType.headlineSm.copyWith(
        fontSize: 14.5,
        color: foreground,
        fontWeight: FontWeight.w800,
      ),
    );
    final child = GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: background == EcColors.primaryContainer
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [EcColors.primaryContainer, EcColors.secondary],
                )
              : null,
          color: background == EcColors.primaryContainer ? null : background,
          borderRadius: BorderRadius.circular(18),
          boxShadow: background == EcColors.primaryContainer
              ? const [
                  BoxShadow(
                    color: Color(0x4000A34F),
                    blurRadius: 22,
                    offset: Offset(0, 9),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 21, color: foreground, fill: 1),
              const SizedBox(width: 7),
            ],
            if (expand) Flexible(child: labelText) else labelText,
          ],
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class EcStat extends StatelessWidget {
  const EcStat({super.key, required this.value, required this.label, this.icon});

  final String value;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: EcColors.secondary, fill: 1),
          const SizedBox(height: 6),
        ],
        Text(
          value,
          style: EcType.headlineMd.copyWith(
            fontSize: 20,
            color: EcColors.secondary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: EcType.labelSm.copyWith(fontSize: 10)),
      ],
    );
  }
}

class EcBars extends StatelessWidget {
  const EcBars({super.key, required this.filled, this.total = 3, this.color = EcColors.secondary});

  final int filled;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < filled ? color : EcColors.outlineVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class EcDot extends StatelessWidget {
  const EcDot({super.key, this.color = EcColors.secondary, this.size = 8, this.pulse = false});

  final Color color;
  final double size;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: pulse
            ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 0, spreadRadius: 4)]
            : null,
      ),
    );
  }
}


