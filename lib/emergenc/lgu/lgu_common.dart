import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_widgets.dart';

class LguPageHeader extends StatelessWidget {
  const LguPageHeader({
    super.key,
    required this.title,
    required this.description,
    this.actions = const [],
    this.badge,
  });

  final String title;
  final String description;
  final List<Widget> actions;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CABADBARAN CITY · LGU WORKSPACE',
          style: EcTheme.heroEyebrow.copyWith(fontSize: 8.5),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.heroTitle.copyWith(fontSize: 26, height: 1.08),
              ),
            ),
            if (badge != null) ...[const SizedBox(width: 8), badge!],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.heroSub.copyWith(fontSize: 11, height: 1.45),
        ),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF052E1C), Color(0xFF0A4B30), Color(0xFF0F7A44)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald700.withValues(alpha: .16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -90,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .07)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 720) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(spacing: 6, runSpacing: 6, children: actions),
                      ],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: heading),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(width: 14),
                      Wrap(spacing: 6, runSpacing: 6, children: actions),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class LguHeroMetric {
  const LguHeroMetric({required this.value, required this.label});
  final String value;
  final String label;
}

class LguWebHero extends StatelessWidget {
  const LguWebHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.metrics = const [],
    this.actions = const [],
  });

  final String eyebrow;
  final String title;
  final String description;
  final List<LguHeroMetric> metrics;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF052E1C), Color(0xFF0A4B30), Color(0xFF0F7A44)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald700.withValues(alpha: .18),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -90,
            top: -110,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .08),
                  width: 1,
                ),
              ),
            ),
          ),
          Positioned(
            right: -30,
            top: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .06),
                  width: 1,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 17, 20, 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 800;
                    if (narrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heading(context),
                          if (metrics.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _metricWrap(),
                          ],
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _heading(context)),
                        if (metrics.isNotEmpty) ...[
                          const SizedBox(width: 18),
                          _metricWrap(),
                        ],
                      ],
                    );
                  },
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 13),
                  Wrap(spacing: 6, runSpacing: 6, children: actions),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: EcTheme.heroEyebrow.copyWith(fontSize: 9),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: EcTheme.heroTitle.copyWith(fontSize: 27, height: 1.08),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.heroSub.copyWith(fontSize: 11, height: 1.45),
        ),
      ],
    );
  }

  Widget _metricWrap() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final metric in metrics)
          Container(
            width: 74,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.value,
                  style: EcTheme.number.copyWith(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 8,
                    color: EcColors.heroMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class LguPanel extends StatelessWidget {
  const LguPanel({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.meta,
    this.padding = const EdgeInsets.all(12),
    this.trailing,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final Widget? meta;
  final EdgeInsets padding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: EcColors.emerald700),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.h3.copyWith(fontSize: 12.5),
                  ),
                ),
                if (meta != null) ...[
                  const SizedBox(width: 6),
                  Flexible(child: meta!),
                ],
                if (trailing != null) ...[const SizedBox(width: 6), trailing!],
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class LguSmallButton extends StatelessWidget {
  const LguSmallButton({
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
        ? EcColors.emerald600
        : danger
        ? EcColors.redSoft
        : Colors.white;
    final border = primary
        ? EcColors.emerald600
        : danger
        ? EcColors.redLine
        : EcColors.line;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LguFilterDropdown extends StatelessWidget {
  const LguFilterDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: EcColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 14,
            color: EcColors.muted,
          ),
          style: TextStyle(
            fontFamily: EcTheme.buttonFamily,
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: EcColors.ink2,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem(value: item, child: Text(item)),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class LguSearchField extends StatelessWidget {
  const LguSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.width = 230,
    this.onChanged,
  });

  final String hint;
  final TextEditingController? controller;
  final double width;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 32,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: EcTheme.small.copyWith(fontSize: 10),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, size: 15),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          fillColor: EcColors.canvasAlt,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: EcColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: EcColors.line),
          ),
        ),
      ),
    );
  }
}

class LguTabBar extends StatelessWidget {
  const LguTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final Map<String, String> tabs;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final entry in tabs.entries)
              InkWell(
                onTap: () => onSelected(entry.key),
                child: Padding(
                  padding: const EdgeInsets.only(right: 18),
                  child: Container(
                    height: 34,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: selected == entry.key
                              ? EcColors.emerald600
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(
                            fontFamily: EcTheme.buttonFamily,
                            fontSize: 9.5,
                            fontWeight: selected == entry.key
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected == entry.key
                                ? EcColors.emerald700
                                : EcColors.muted,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: selected == entry.key
                                ? EcColors.emerald100
                                : const Color(0xFFEEF3EF),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              fontFamily: EcTheme.buttonFamily,
                              fontSize: 7.5,
                              color: selected == entry.key
                                  ? EcColors.emerald700
                                  : EcColors.muted,
                            ),
                          ),
                        ),
                      ],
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

class LguKpiCard extends StatelessWidget {
  const LguKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.icon,
    this.color = EcColors.emerald700,
    this.soft = EcColors.emerald50,
  });

  final String label;
  final String value;
  final String? sub;
  final IconData? icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080D2A1B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, size: 12, color: color),
                ),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: EcTheme.buttonFamily,
                    fontSize: 6.5,
                    fontWeight: FontWeight.w500,
                    letterSpacing: .4,
                    color: EcColors.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: -.5,
              color: EcColors.ink,
              height: 1,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
          ],
        ],
      ),
    );
  }
}
