import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import 'analytics_painters.dart';

/// Shared type ramp for the analytics workspace. The floor is 9px for
/// tertiary metadata, 10–11px for labels, 12–13px for body copy and large,
/// confident numbers for the actual metrics.
class AnalyticsType {
  AnalyticsType._();

  static const micro = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 9,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const microStrong = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 9.5,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: EcColors.inkSoft,
  );

  static const caption = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 10.5,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const label = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: .8,
    color: EcColors.emerald700,
  );

  static const labelMuted = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: .5,
    color: EcColors.muted,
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
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: EcColors.ink,
  );

  static const title = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -.2,
    color: EcColors.ink,
  );

  static const section = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 21,
    height: 1.16,
    fontWeight: FontWeight.w800,
    letterSpacing: -.55,
    color: EcColors.ink,
  );

  static const eyebrow = TextStyle(
    fontFamily: EcTheme.buttonFamily,
    fontSize: 9.5,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.2,
    color: EcColors.emerald700,
  );

  static const heroTitle = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 34,
    height: 1.04,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.4,
    color: Colors.white,
  );

  static const heroBody = TextStyle(
    fontFamily: EcTheme.bodyFamily,
    fontSize: 12.5,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: EcColors.heroMuted,
  );

  static const number = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 30,
    height: 1.02,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    fontFeatures: [FontFeature.tabularFigures()],
    color: EcColors.ink,
  );

  static const numberSmall = TextStyle(
    fontFamily: EcTheme.headingFamily,
    fontSize: 19,
    height: 1.05,
    fontWeight: FontWeight.w800,
    letterSpacing: -.4,
    fontFeatures: [FontFeature.tabularFigures()],
    color: EcColors.ink,
  );
}

/// Shared breakpoints for the desktop-first workspace.
class AnalyticsBreakpoints {
  AnalyticsBreakpoints._();

  static const double phone = 560;
  static const double tablet = 900;
  static const double desktop = 1180;
  static const double wide = 1440;

  static bool isPhone(double width) => width < phone;
  static bool isTablet(double width) => width < tablet;
  static bool isNarrow(double width) => width < desktop;
}

/// Raw premium surface. No header, no assumptions about content.
class AnalyticsSurface extends StatelessWidget {
  const AnalyticsSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 22,
    this.color = Colors.white,
    this.borderColor = EcColors.hairline,
    this.gradient,
    this.shadow = true,
    this.onTap,
    this.hoverable = false,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final Color borderColor;
  final Gradient? gradient;
  final bool shadow;
  final VoidCallback? onTap;
  final bool hoverable;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: gradient == null ? borderColor : Colors.transparent,
        ),
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: EcColors.shadowSoft,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
                BoxShadow(
                  color: EcColors.shadowPanel,
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) {
      return hoverable ? AnalyticsHover(child: body) : body;
    }
    return AnalyticsHover(
      child: EcPressable(onTap: onTap, child: body),
    );
  }
}

/// Panel with a quiet header, eyebrow and trailing slot. This is the workhorse
/// card used by every analytics module.
class AnalyticsPanel extends StatelessWidget {
  const AnalyticsPanel({
    super.key,
    required this.title,
    required this.child,
    this.eyebrow,
    this.subtitle,
    this.icon,
    this.iconColor = EcColors.emerald700,
    this.iconSoft = EcColors.mint,
    this.trailing,
    this.padding = const EdgeInsets.all(18),
    this.headerPadding = const EdgeInsets.fromLTRB(18, 16, 18, 13),
    this.radius = 22,
    this.childPadding,
    this.accent,
    this.footer,
    this.bareHeader = false,
  });

  final String title;
  final Widget child;
  final String? eyebrow;
  final String? subtitle;
  final IconData? icon;
  final Color iconColor;
  final Color iconSoft;
  final Widget? trailing;
  final EdgeInsets padding;
  final EdgeInsets headerPadding;
  final double radius;
  final EdgeInsets? childPadding;
  final Color? accent;
  final Widget? footer;
  final bool bareHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: EcColors.shadowSoft,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: EcColors.shadowPanel,
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: headerPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: iconSoft,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: iconColor.withValues(alpha: .10),
                      ),
                    ),
                    child: Icon(icon, size: 17, color: iconColor),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow != null) ...[
                        Text(
                          eyebrow!.toUpperCase(),
                          style: AnalyticsType.eyebrow,
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        title,
                        style: AnalyticsType.title.copyWith(fontSize: 15.5),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: AnalyticsType.caption.copyWith(fontSize: 10),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
          if (!bareHeader) ...[
            if (accent != null)
              Container(height: 2, color: accent!.withValues(alpha: .16))
            else
              const Divider(height: 1, color: EcColors.hairline),
          ],
          Padding(padding: childPadding ?? padding, child: child),
          if (footer != null) ...[
            const Divider(height: 1, color: EcColors.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Page-level section heading used between major analytics bands.
class AnalyticsSectionHeader extends StatelessWidget {
  const AnalyticsSectionHeader({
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final titleBlock = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow.toUpperCase(), style: AnalyticsType.eyebrow),
              const SizedBox(height: 5),
              Text(title, style: AnalyticsType.section),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AnalyticsType.caption.copyWith(fontSize: 11),
                ),
              ],
            ],
          );
          if (constraints.maxWidth < 640 || trailing == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleBlock,
                if (trailing != null) ...[
                  const SizedBox(height: 10),
                  trailing!,
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              trailing!,
            ],
          );
        },
      ),
    );
  }
}

/// Compact pill used inside analytics cards. Slightly smaller and flatter than
/// the citizen app pill because the web canvas is denser.
class AnalyticsPill extends StatelessWidget {
  const AnalyticsPill({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.icon,
    this.dot = false,
    this.fontSize = 9.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
    this.border = true,
  });

  final String label;
  final Color color;
  final Color soft;
  final IconData? icon;
  final bool dot;
  final double fontSize;
  final EdgeInsets padding;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: border ? Border.all(color: color.withValues(alpha: .12)) : null,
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
            const SizedBox(width: 4),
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
                height: 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: .1,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Delta chip with semantic direction. Pass [positiveIsGood] false for metrics
/// where an increase is bad (for example false reports or acknowledgment time).
class AnalyticsDelta extends StatelessWidget {
  const AnalyticsDelta({
    super.key,
    required this.value,
    this.suffix = '%',
    this.positiveIsGood = true,
    this.label,
    this.fontSize = 9.5,
  });

  final double value;
  final String suffix;
  final bool positiveIsGood;
  final String? label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final good = positiveIsGood ? value >= 0 : value <= 0;
    final color = value == 0
        ? EcColors.muted
        : good
        ? EcColors.emerald700
        : EcColors.red700;
    final soft = value == 0
        ? EcColors.mint
        : good
        ? EcColors.emerald50
        : EcColors.redSoft;
    final icon = value > 0
        ? Icons.trending_up_rounded
        : value < 0
        ? Icons.trending_down_rounded
        : Icons.trending_flat_rounded;
    final sign = value > 0 ? '+' : '';
    final valueLabel = '$sign${value.toStringAsFixed(1)}$suffix';
    return AnalyticsPill(
      label: label == null ? valueLabel : '$valueLabel $label',
      color: color,
      soft: soft,
      icon: icon,
      fontSize: fontSize,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    );
  }
}

/// Simple legend row that stays readable at 9–10px.
class AnalyticsLegendItem {
  const AnalyticsLegendItem({
    required this.color,
    required this.label,
    this.value,
    this.dashed = false,
    this.dot = true,
  });

  final Color color;
  final String label;
  final String? value;
  final bool dashed;
  final bool dot;
}

class AnalyticsLegend extends StatelessWidget {
  const AnalyticsLegend({
    super.key,
    required this.items,
    this.spacing = 14,
    this.runSpacing = 8,
  });

  final List<AnalyticsLegendItem> items;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.dot)
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                )
              else
                Container(
                  width: 14,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: item.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const SizedBox(width: 5),
              Text(
                item.label,
                style: AnalyticsType.micro.copyWith(
                  fontSize: 9.5,
                  color: EcColors.inkSoft,
                ),
              ),
              if (item.value != null) ...[
                const SizedBox(width: 4),
                Text(
                  item.value!,
                  style: AnalyticsType.microStrong.copyWith(fontSize: 9.5),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// Tint icon square used in KPI and office rows.
class AnalyticsIconTile extends StatelessWidget {
  const AnalyticsIconTile({
    super.key,
    required this.icon,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.size = 36,
    this.radius = 11,
    this.iconSize,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final double size;
  final double radius;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color.withValues(alpha: .10)),
      ),
      child: Icon(icon, size: iconSize ?? size * .48, color: color),
    );
  }
}

/// Tiny label + value pair used in dense headers and details.
class AnalyticsKeyValue extends StatelessWidget {
  const AnalyticsKeyValue({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
    this.alignEnd = false,
    this.width,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final bool alignEnd;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AnalyticsType.micro.copyWith(
              fontSize: 8.5,
              letterSpacing: .7,
              fontWeight: FontWeight.w700,
              color: EcColors.mutedSoft,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style:
                valueStyle ??
                AnalyticsType.microStrong.copyWith(
                  fontSize: 11,
                  color: EcColors.ink,
                ),
          ),
        ],
      ),
    );
  }
}

/// Small segmented control for chart ranges. Keeps the 34px web rhythm instead
/// of the taller mobile control.
class AnalyticsSegmented extends StatelessWidget {
  const AnalyticsSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.height = 32,
    this.fontSize = 9.5,
    this.minWidth = 0,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final double height;
  final double fontSize;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: minWidth),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        mainAxisSize: minWidth > 0 ? MainAxisSize.min : MainAxisSize.max,
        children: [
          for (final option in options)
            if (minWidth > 0)
              SizedBox(
                width: minWidth / options.length,
                child: _segmentOption(option, context),
              )
            else
              Expanded(child: _segmentOption(option, context)),
        ],
      ),
    );
  }

  Widget _segmentOption(String option, BuildContext context) {
    return EcPressable(
      onTap: () => onSelected(option),
      child: AnimatedContainer(
        duration: EcMotion.fast,
        curve: EcCurves.enter,
        height: height - 6,
        padding: EdgeInsets.symmetric(horizontal: minWidth > 0 ? 8 : 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected == option ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          boxShadow: selected == option
              ? const [
                  BoxShadow(
                    color: EcColors.shadowSoft,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          option,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: EcTheme.buttonFamily,
            fontSize: fontSize,
            height: 1.2,
            fontWeight: selected == option ? FontWeight.w700 : FontWeight.w500,
            color: selected == option ? EcColors.emerald800 : EcColors.muted,
          ),
        ),
      ),
    );
  }
}

/// Progress track with an optional target marker. Used sparingly — charts
/// carry most of the volume story, not walls of progress bars.
class AnalyticsProgress extends StatelessWidget {
  const AnalyticsProgress({
    super.key,
    required this.value,
    this.target,
    this.color = EcColors.emerald600,
    this.height = 7,
    this.background = EcColors.mintDeep,
    this.showTarget = true,
    this.gradient,
  });

  final double value;
  final double? target;
  final Color color;
  final double height;
  final Color background;
  final bool showTarget;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final targetX = target == null
            ? 0.0
            : (target!.clamp(0.0, 1.0) * width);
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: clamped,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: gradient == null ? color : null,
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              if (showTarget && target != null)
                Positioned(
                  left: targetX - 1,
                  top: -2,
                  bottom: -2,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: EcColors.ink.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Sparkline wrapper with an area fill and optional target line.
class AnalyticsSpark extends StatelessWidget {
  const AnalyticsSpark({
    super.key,
    required this.values,
    required this.color,
    this.width = 78,
    this.height = 28,
    this.strokeWidth = 1.8,
    this.fill = true,
    this.target,
    this.lastDot = true,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;
  final double strokeWidth;
  final bool fill;
  final double? target;
  final bool lastDot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: AnalyticsSparkPainter(
          values: values,
          color: color,
          strokeWidth: strokeWidth,
          fill: fill,
          target: target,
          lastDot: lastDot,
        ),
      ),
    );
  }
}

/// Reusable insight callout. The tint and icon carry the tone, not a loud
/// background.
class AnalyticsInsight extends StatelessWidget {
  const AnalyticsInsight({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.color,
    required this.soft,
    required this.icon,
    this.metric,
    this.footnote,
    this.action,
    this.compact = false,
  });

  final String eyebrow;
  final String title;
  final String body;
  final Color color;
  final Color soft;
  final IconData icon;
  final String? metric;
  final String? footnote;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: soft.withValues(alpha: .62),
        borderRadius: BorderRadius.circular(compact ? 14 : 16),
        border: Border.all(color: color.withValues(alpha: .13)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: compact ? 28 : 32,
            height: compact ? 28 : 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: color.withValues(alpha: .14)),
            ),
            child: Icon(icon, size: compact ? 14 : 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        eyebrow.toUpperCase(),
                        style: AnalyticsType.eyebrow.copyWith(
                          fontSize: 8.5,
                          color: color,
                        ),
                      ),
                    ),
                    if (metric != null)
                      Text(
                        metric!,
                        style: AnalyticsType.numberSmall.copyWith(
                          fontSize: compact ? 15 : 17,
                          color: color,
                          letterSpacing: -.4,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AnalyticsType.bodyStrong.copyWith(
                    fontSize: compact ? 11.5 : 12.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: AnalyticsType.caption.copyWith(
                    fontSize: compact ? 9.5 : 10.5,
                    height: 1.45,
                    color: EcColors.inkSoft,
                  ),
                ),
                if (footnote != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    footnote!,
                    style: AnalyticsType.micro.copyWith(
                      fontSize: 8.5,
                      color: color.withValues(alpha: .82),
                    ),
                  ),
                ],
                if (action != null) ...[const SizedBox(height: 8), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Footer note used under charts to explain sample scope.
class AnalyticsFootnote extends StatelessWidget {
  const AnalyticsFootnote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color = EcColors.muted,
    this.trailing,
  });

  final String text;
  final IconData icon;
  final Color color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 11, color: color.withValues(alpha: .8)),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: AnalyticsType.micro.copyWith(
              fontSize: 8.5,
              height: 1.4,
              color: color,
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

/// Hover lift for premium web cards. The lift is deliberately tiny (2px), the
/// way a good dashboard acknowledges the pointer without bouncing.
class AnalyticsHover extends StatefulWidget {
  const AnalyticsHover({
    super.key,
    required this.child,
    this.enabled = true,
    this.lift = 2,
  });

  final Widget child;
  final bool enabled;
  final double lift;

  @override
  State<AnalyticsHover> createState() => _AnalyticsHoverState();
}

class _AnalyticsHoverState extends State<AnalyticsHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: EcMotion.fast,
        curve: EcCurves.enter,
        transform: Matrix4.translationValues(0, _hovered ? -widget.lift : 0, 0),
        child: widget.child,
      ),
    );
  }
}

/// Entrance animation that still respects the platform's reduce-motion setting.
class AnalyticsReveal extends StatelessWidget {
  const AnalyticsReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 460),
    this.offset = 12,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final total = duration + delay;
    final start = total.inMilliseconds == 0
        ? 0.0
        : delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: EcCurves.enter),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, offset * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Small icon-only action that matches the web density.
class AnalyticsIconAction extends StatelessWidget {
  const AnalyticsIconAction({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.color = EcColors.inkSoft,
    this.background = Colors.white,
    this.border = EcColors.border,
    this.size = 32,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color color;
  final Color background;
  final Color border;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = EcPressable(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: border),
        ),
        child: Icon(icon, size: size * .44, color: color),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Horizontal hairline with a label in the middle, used to separate detail
/// groups without adding another card.
class AnalyticsRuleLabel extends StatelessWidget {
  const AnalyticsRuleLabel({
    super.key,
    required this.label,
    this.color = EcColors.mutedSoft,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: EcColors.hairline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label.toUpperCase(),
            style: AnalyticsType.micro.copyWith(
              fontSize: 8,
              letterSpacing: .7,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: EcColors.hairline)),
      ],
    );
  }
}

/// Two-up responsive row with a configurable breakpoint.
class AnalyticsSplit extends StatelessWidget {
  const AnalyticsSplit({
    super.key,
    required this.left,
    required this.right,
    this.breakpoint = 980,
    this.gap = 18,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.alignStart = true,
  });

  final Widget left;
  final Widget right;
  final double breakpoint;
  final double gap;
  final int leftFlex;
  final int rightFlex;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              left,
              SizedBox(height: gap),
              right,
            ],
          );
        }
        return Row(
          crossAxisAlignment: alignStart
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: leftFlex, child: left),
            SizedBox(width: gap),
            Expanded(flex: rightFlex, child: right),
          ],
        );
      },
    );
  }
}

/// Three-up responsive row used in supporting metrics.
class AnalyticsTriple extends StatelessWidget {
  const AnalyticsTriple({
    super.key,
    required this.children,
    this.breakpoint = 760,
    this.gap = 12,
  });

  final List<Widget> children;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}

/// Muted ticket-style note that closes a card.
class AnalyticsScopeNote extends StatelessWidget {
  const AnalyticsScopeNote({
    super.key,
    required this.text,
    this.icon = Icons.science_outlined,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: EcColors.mutedSoft),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AnalyticsType.micro.copyWith(
                fontSize: 8.5,
                height: 1.4,
                color: EcColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline metric label used above chart axes.
class AnalyticsAxisLabel extends StatelessWidget {
  const AnalyticsAxisLabel({
    super.key,
    required this.label,
    this.color = EcColors.mutedSoft,
    this.fontSize = 8.5,
    this.align,
  });

  final String label;
  final Color color;
  final double fontSize;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: AnalyticsType.micro.copyWith(
        fontSize: fontSize,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Percentage donut-free ring for compact confidence displays.
class AnalyticsConfidenceDial extends StatelessWidget {
  const AnalyticsConfidenceDial({
    super.key,
    required this.value,
    this.size = 54,
    this.color = EcColors.emerald600,
    this.label,
  });

  final double value;
  final double size;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: AnalyticsRingPainter(
              progress: value.clamp(0.0, 1.0),
              color: color,
              track: EcColors.mintDeep,
              strokeWidth: size * .09,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(value * 100).round()}%',
                style: AnalyticsType.numberSmall.copyWith(
                  fontSize: size * .24,
                  color: EcColors.ink,
                ),
              ),
              if (label != null)
                Text(
                  label!,
                  style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
