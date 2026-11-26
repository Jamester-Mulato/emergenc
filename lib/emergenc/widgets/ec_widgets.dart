import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../utils/ec_formatters.dart';

// ---------------------------------------------------------------------------
// Brand
// ---------------------------------------------------------------------------

class EcLogo extends StatelessWidget {
  const EcLogo({
    super.key,
    this.size = 42,
    this.radius = 13,
    this.dark = false,
  });
  final double size;
  final double radius;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [EcColors.emerald800, EcColors.emerald950]
              : const [EcColors.emerald500, EcColors.emerald700],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald700.withValues(alpha: .24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.add_location_alt_rounded,
        size: size * .52,
        color: Colors.white,
      ),
    );
  }
}

class EcBrand extends StatelessWidget {
  const EcBrand({
    super.key,
    this.compact = false,
    this.onDark = false,
    this.showSubtitle = false,
  });
  final bool compact;
  final bool onDark;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        EcLogo(size: compact ? 30 : 40, radius: compact ? 9 : 12),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                text: 'Emergen',
                children: const [
                  TextSpan(
                    text: 'C',
                    style: TextStyle(color: EcColors.emerald300),
                  ),
                ],
              ),
              style: TextStyle(
                fontFamily: EcTheme.headingFamily,
                fontSize: compact ? 17 : 21,
                fontWeight: FontWeight.w800,
                letterSpacing: -.8,
                color: onDark ? Colors.white : EcColors.ink,
              ),
            ),
            if (showSubtitle)
              Text(
                'FOR LGUS',
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: onDark ? const Color(0xFF7FAF93) : EcColors.muted,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum EcButtonStyle { primary, secondary, danger, dangerOutline, ghost, soft }

class EcButton extends StatelessWidget {
  const EcButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.style = EcButtonStyle.primary,
    this.height = 52,
    this.expanded = true,
    this.fontSize = 14,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EcButtonStyle style;
  final double height;
  final bool expanded;
  final double fontSize;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (style) {
      EcButtonStyle.primary => (EcColors.emerald600, Colors.white, null),
      EcButtonStyle.secondary => (Colors.white, EcColors.ink2, EcColors.line),
      EcButtonStyle.danger => (EcColors.red, Colors.white, null),
      EcButtonStyle.dangerOutline => (
        Colors.white,
        EcColors.red700,
        EcColors.redLine,
      ),
      EcButtonStyle.ghost => (Colors.transparent, EcColors.ink2, null),
      EcButtonStyle.soft => (
        EcColors.emerald50,
        EcColors.emerald800,
        EcColors.emerald100,
      ),
    };

    final child = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: border == null ? BorderSide.none : BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Container(
          height: height,
          width: expanded ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: expanded ? 16 : 18),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.1,
                  color: fg,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 7),
                Icon(trailingIcon, size: 17, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
    return Opacity(opacity: onPressed == null ? .45 : 1, child: child);
  }
}

class EcIconButton extends StatelessWidget {
  const EcIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.danger = false,
    this.ghost = false,
    this.size = 48,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool danger;
  final bool ghost;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: ghost
          ? Colors.transparent
          : danger
          ? EcColors.redSoft
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size * .3),
        side: ghost
            ? BorderSide.none
            : BorderSide(color: danger ? EcColors.redLine : EcColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(size * .3),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * .44,
            color: danger ? EcColors.red700 : EcColors.ink2,
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

// ---------------------------------------------------------------------------
// Chips and badges
// ---------------------------------------------------------------------------

class EcTag extends StatelessWidget {
  const EcTag({
    super.key,
    required this.label,
    required this.color,
    required this.soft,
    this.icon,
    this.borderColor,
    this.fontSize = 10.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  final String label;
  final Color color;
  final Color soft;
  final IconData? icon;
  final Color? borderColor;
  final double fontSize;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: borderColor ?? soft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class EcStatusChip extends StatelessWidget {
  const EcStatusChip(this.status, {super.key, this.fontSize = 10.5});
  final EcReportStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: status.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: status.color,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcSeverityBadge extends StatelessWidget {
  const EcSeverityBadge(this.severity, {super.key, this.fontSize = 10.5});
  final EcSeverity severity;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: severity.soft,
        borderRadius: BorderRadius.circular(5),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: severity.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              severity.label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: severity.color,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcChannelTag extends StatelessWidget {
  const EcChannelTag(this.channel, {super.key, this.fontSize = 10.5});
  final EcChannel channel;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: channel.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: channel.color.withValues(alpha: .16)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(channel.icon, size: fontSize, color: channel.color),
            const SizedBox(width: 3),
            Text(
              channel.label.toUpperCase(),
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: .4,
                color: channel.color,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcOfficeChip extends StatelessWidget {
  const EcOfficeChip({
    super.key,
    required this.name,
    this.role,
    this.fontSize = 11,
  });

  final String name;
  final String? role;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final isPrimary = role?.toLowerCase() == 'primary';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isPrimary ? EcColors.emerald50 : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPrimary ? EcColors.emerald200 : EcColors.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isPrimary ? EcColors.emerald500 : EcColors.emerald300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                color: EcColors.ink2,
                height: 1.2,
              ),
            ),
          ),
          if (role != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.only(left: 6),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: EcColors.line)),
              ),
              child: Text(
                role!.toUpperCase(),
                style: TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: fontSize - 3,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .5,
                  color: EcColors.muted,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class EcDemoChip extends StatelessWidget {
  const EcDemoChip({
    super.key,
    this.label = 'Sample data',
    this.onDark = false,
  });
  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: .1) : EcColors.amberSoft,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: .18)
              : EcColors.amberLine,
        ),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: .6,
          color: onDark ? Colors.white70 : EcColors.amber800,
          height: 1.1,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout pieces
// ---------------------------------------------------------------------------

class EcCard extends StatelessWidget {
  const EcCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.borderColor = EcColors.line,
    this.radius = 16,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0D2A1B),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class EcSectionHeader extends StatelessWidget {
  const EcSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.margin = const EdgeInsets.only(top: 18, bottom: 9),
  });
  final String title;
  final Widget? trailing;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Row(
        children: [
          Expanded(child: Text(title, style: EcTheme.h3)),
          ?trailing,
        ],
      ),
    );
  }
}

class EcClusterIcon extends StatelessWidget {
  const EcClusterIcon(this.cluster, {super.key, this.size = 36});
  final EcCluster cluster;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cluster.soft,
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: Icon(cluster.icon, size: size * .52, color: cluster.color),
    );
  }
}

class EcClusterTile extends StatelessWidget {
  const EcClusterTile({
    super.key,
    required this.cluster,
    required this.onTap,
    this.compact = false,
  });

  final EcCluster cluster;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(compact ? 10 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: EcColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x080D2A1B),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  EcClusterIcon(cluster, size: compact ? 32 : 36),
                  SizedBox(height: compact ? 7 : 9),
                  Text(
                    cluster.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.title.copyWith(
                      fontSize: compact ? 11 : 12.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cluster.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 10.5,
                      color: EcColors.muted,
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cluster.isMvp
                        ? const Color(0xFFF2F6F3)
                        : const Color(0xFFFFF8E8),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: cluster.isMvp
                          ? const Color(0xFFE8EFEA)
                          : const Color(0xFFF2E3BC),
                    ),
                  ),
                  child: Text(
                    cluster.isMvp ? 'MVP' : 'PHASE 2',
                    style: TextStyle(
                      fontFamily: EcTheme.buttonFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .4,
                      color: cluster.isMvp
                          ? const Color(0xFF839288)
                          : const Color(0xFF8A6A20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EcBanner extends StatelessWidget {
  const EcBanner({
    super.key,
    required this.child,
    this.icon,
    this.kind = EcBannerKind.info,
    this.onTap,
  });

  final Widget child;
  final IconData? icon;
  final EcBannerKind kind;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (kind) {
      EcBannerKind.info => (
        EcColors.blueSoft,
        EcColors.blueLine,
        EcColors.blue800,
      ),
      EcBannerKind.warn => (
        EcColors.amberSoft,
        EcColors.amberLine,
        EcColors.amber800,
      ),
      EcBannerKind.danger => (
        EcColors.redSoft,
        EcColors.redLine,
        EcColors.red700,
      ),
      EcBannerKind.green => (
        EcColors.emerald50,
        EcColors.emerald100,
        EcColors.emerald800,
      ),
      EcBannerKind.offline => (
        const Color(0xFFEDF2EF),
        EcColors.line,
        EcColors.ink2,
      ),
      EcBannerKind.violet => (
        EcColors.violetSoft,
        EcColors.violetLine,
        const Color(0xFF5B1F8C),
      ),
      EcBannerKind.disaster => (Colors.white, EcColors.red, EcColors.red700),
    };
    final body = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          kind == EcBannerKind.disaster ? 13 : 10,
        ),
        border: Border.all(
          color: border,
          width: kind == EcBannerKind.disaster ? 1.6 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 7),
          ],
          Expanded(
            child: DefaultTextStyle(
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 10.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return body;
    return GestureDetector(onTap: onTap, child: body);
  }
}

enum EcBannerKind { info, warn, danger, green, offline, violet, disaster }

class EcEmptyState extends StatelessWidget {
  const EcEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.tint = EcColors.emerald50,
    this.color = EcColors.emerald600,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final Color tint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(21),
              border: Border.all(color: color.withValues(alpha: .12)),
            ),
            child: Icon(icon, size: 30, color: color),
          ),
          const SizedBox(height: 12),
          Text(title, style: EcTheme.h3, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            message,
            style: EcTheme.small.copyWith(height: 1.5),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}

class EcToggleRow extends StatelessWidget {
  const EcToggleRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
    this.iconColor = EcColors.emerald700,
    this.iconSoft = EcColors.emerald50,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final Color iconColor;
  final Color iconSoft;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: EcTheme.smallStrong),
              const SizedBox(height: 1),
              Text(subtitle, style: EcTheme.tiny),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class EcFieldLabel extends StatelessWidget {
  const EcFieldLabel(this.label, {super.key, this.top = 12});
  final String label;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 5, left: 2),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: .7,
          color: EcColors.muted,
        ),
      ),
    );
  }
}

class EcStatTile extends StatelessWidget {
  const EcStatTile({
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EcColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
          if (icon != null) const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: EcColors.ink,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: EcTheme.tiny),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
          ],
        ],
      ),
    );
  }
}

class EcTimerChip extends StatelessWidget {
  const EcTimerChip({super.key, required this.label, this.muted = false});
  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: muted ? EcColors.emerald50 : EcColors.redSoft,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: muted ? EcColors.emerald100 : EcColors.redLine,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: EcTheme.buttonFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: muted ? EcColors.emerald700 : EcColors.red700,
          height: 1.1,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------------

class EcTimelineStep {
  const EcTimelineStep({
    required this.title,
    required this.subtitle,
    this.time = '—',
    this.state = EcStepState.pending,
    this.demo = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final EcStepState state;
  final bool demo;
}

enum EcStepState { done, now, pending, missed, alert }

class EcTimeline extends StatelessWidget {
  const EcTimeline({super.key, required this.steps});
  final List<EcTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        final (dotColor, icon) = switch (step.state) {
          EcStepState.done => (EcColors.emerald600, Icons.check_rounded),
          EcStepState.now => (EcColors.blue, Icons.near_me_rounded),
          EcStepState.pending => (Colors.white, null),
          EcStepState.missed => (EcColors.amber, Icons.priority_high_rounded),
          EcStepState.alert => (EcColors.red, Icons.sync_rounded),
        };
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: step.state == EcStepState.pending
                              ? EcColors.line
                              : dotColor,
                          width: 2,
                        ),
                        boxShadow: step.state == EcStepState.now
                            ? [
                                BoxShadow(
                                  color: EcColors.blue.withValues(alpha: .18),
                                  spreadRadius: 4,
                                ),
                              ]
                            : step.state == EcStepState.alert
                            ? [
                                BoxShadow(
                                  color: EcColors.red.withValues(alpha: .16),
                                  spreadRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                      child: icon == null
                          ? null
                          : Icon(icon, size: 10, color: Colors.white),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          color: EcColors.line2,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 5,
                              runSpacing: 3,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  step.title,
                                  style: EcTheme.smallStrong.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                                if (step.demo) const EcDemoChip(label: 'Demo'),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            step.time,
                            style: EcTheme.tiny.copyWith(
                              fontFamily: EcTheme.buttonFamily,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(step.subtitle, style: EcTheme.tiny),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Map
// ---------------------------------------------------------------------------

class EcMapDot {
  const EcMapDot({
    required this.x,
    required this.y,
    required this.color,
    this.icon,
  });
  final double x;
  final double y;
  final Color color;
  final IconData? icon;
}

class EcMap extends StatelessWidget {
  const EcMap({
    super.key,
    this.height = 220,
    this.radius = 16,
    this.showPin = true,
    this.pinColor = EcColors.emerald600,
    this.pinIcon = Icons.local_fire_department_rounded,
    this.dots = const [],
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
    this.showLabels = true,
    this.child,
  });

  final double height;
  final double radius;
  final bool showPin;
  final Color pinColor;
  final IconData pinIcon;
  final List<EcMapDot> dots;
  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;
  final Widget? bottomRight;
  final bool showLabels;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _EcMapPainter(showLabels: showLabels),
              ),
            ),
            for (final dot in dots)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment(dot.x * 2 - 1, dot.y * 2 - 1),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: dot.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x33000000), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            if (showPin)
              Align(
                alignment: const Alignment(0, -.05),
                child: EcMapPin(color: pinColor, icon: pinIcon),
              ),
            if (topLeft != null) Positioned(top: 9, left: 9, child: topLeft!),
            if (topRight != null)
              Positioned(top: 9, right: 9, child: topRight!),
            if (bottomLeft != null)
              Positioned(bottom: 9, left: 9, child: bottomLeft!),
            if (bottomRight != null)
              Positioned(bottom: 9, right: 9, child: bottomRight!),
            if (child != null) Positioned.fill(child: child!),
          ],
        ),
      ),
    );
  }
}

class EcMapPill extends StatelessWidget {
  const EcMapPill({
    super.key,
    required this.label,
    this.icon,
    this.color = EcColors.ink2,
    this.onDark = false,
  });
  final String label;
  final IconData? icon;
  final Color color;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: onDark
            ? EcColors.emerald900.withValues(alpha: .88)
            : Colors.white.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: onDark ? Colors.white.withValues(alpha: .14) : EcColors.line,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: onDark ? Colors.white70 : color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: onDark ? Colors.white70 : color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class EcMapPin extends StatelessWidget {
  const EcMapPin({
    super.key,
    this.color = EcColors.emerald600,
    this.icon = Icons.local_fire_department_rounded,
    this.size = 36,
  });
  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(99),
              topRight: Radius.circular(99),
              bottomRight: Radius.circular(99),
              bottomLeft: Radius.circular(8),
            ),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Icon(icon, size: size * .44, color: Colors.white),
          ),
        ),
        Container(
          width: 2,
          height: 7,
          color: Colors.black.withValues(alpha: .22),
        ),
      ],
    );
  }
}

class _EcMapPainter extends CustomPainter {
  _EcMapPainter({required this.showLabels});
  final bool showLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bg = Paint()..color = const Color(0xFFE9F0E7);
    canvas.drawRect(Offset.zero & size, bg);

    // River.
    final river = Path()
      ..moveTo(0, h * .82)
      ..cubicTo(w * .18, h * .72, w * .34, h * .96, w * .52, h * .86)
      ..cubicTo(w * .7, h * .76, w * .84, h * .9, w, h * .8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFFD6E8E3));

    // Blocks.
    final blockPaint = Paint()..color = const Color(0xFFF7FBF7);
    final blockBorder = Paint()
      ..color = const Color(0xFFDDE9DF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final blocks = <Rect>[
      Rect.fromLTWH(w * .05, h * .08, w * .14, h * .18),
      Rect.fromLTWH(w * .23, h * .06, w * .16, h * .21),
      Rect.fromLTWH(w * .43, h * .09, w * .13, h * .16),
      Rect.fromLTWH(w * .61, h * .06, w * .16, h * .19),
      Rect.fromLTWH(w * .81, h * .08, w * .14, h * .18),
      Rect.fromLTWH(w * .05, h * .36, w * .16, h * .18),
      Rect.fromLTWH(w * .25, h * .34, w * .11, h * .18),
      Rect.fromLTWH(w * .4, h * .33, w * .15, h * .21),
      Rect.fromLTWH(w * .61, h * .32, w * .14, h * .16),
      Rect.fromLTWH(w * .81, h * .33, w * .14, h * .18),
      Rect.fromLTWH(w * .07, h * .64, w * .12, h * .14),
      Rect.fromLTWH(w * .24, h * .62, w * .14, h * .15),
      Rect.fromLTWH(w * .44, h * .63, w * .12, h * .13),
      Rect.fromLTWH(w * .61, h * .61, w * .12, h * .16),
      Rect.fromLTWH(w * .79, h * .59, w * .13, h * .18),
    ];
    for (final rect in blocks) {
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rr, blockPaint);
      canvas.drawRRect(rr, blockBorder);
    }

    // Parks.
    canvas.drawCircle(
      Offset(w * .33, h * .54),
      math.min(w, h) * .035,
      Paint()..color = const Color(0xFFDBEDD5),
    );

    // Roads.
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void line(double x1, double y1, double x2, double y2, double width) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        road..strokeWidth = width,
      );
    }

    line(0, .29, 1, .29, 12);
    line(.2, 0, .2, 1, 11);
    line(.57, 0, .57, 1, 10);
    line(0, .56, 1, .56, 9);
    line(.78, 0, .78, 1, 7);
    line(.36, 0, .36, 1, 5);
    line(0, .44, 1, .44, 4);

    // Barangay boundary.
    final boundary = Path()
      ..moveTo(w * .03, h * .84)
      ..cubicTo(w * .22, h * .66, w * .42, h * .84, w * .6, h * .68)
      ..cubicTo(w * .76, h * .54, w * .86, h * .64, w * .98, h * .52);
    final dashPaint = Paint()
      ..color = const Color(0xFF7CA98C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final metric in boundary.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + 6, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dashPaint);
        distance += 11;
      }
    }

    if (showLabels) {
      void label(String text, double x, double y, {double size = 7}) {
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: size,
              fontWeight: FontWeight.w700,
              letterSpacing: .5,
              color: const Color(0xFF8CA095),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(w * x, h * y));
      }

      label('POBLACION 2', .06, .23);
      label('SANGHAN', .62, .18);
      label('BARANGAY HALL', .41, .48);
      label('AGUSAN RIVER', .73, .93);
    }
  }

  @override
  bool shouldRepaint(covariant _EcMapPainter oldDelegate) =>
      oldDelegate.showLabels != showLabels;
}

// ---------------------------------------------------------------------------
// Dialogs and feedback
// ---------------------------------------------------------------------------

void ecSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: EcTheme.small.copyWith(color: Colors.white, fontSize: 11.5),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: EcColors.emerald900,
        elevation: 6,
        // Float above the pill navigation bar instead of behind it.
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 104,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
      ),
    );
}

Future<void> showCall911Dialog(BuildContext context) {
  final pageContext = context;
  return showDialog<void>(
    context: pageContext,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: EcColors.redSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.phone_rounded, color: EcColors.red700),
        ),
        title: const Text('Call 911?'),
        content: const Text(
          'EmergenC supports 911 but does not replace it. In this preview, this button would open your phone dialer. No call is placed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EcColors.red,
              minimumSize: const Size(120, 46),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              ecSnack(pageContext, 'Demo only — your phone dialer would open.');
            },
            child: const Text('Open dialer'),
          ),
        ],
      );
    },
  );
}

Future<String?> showReasonSheet(
  BuildContext context, {
  required String title,
  required String message,
  required List<String> actions,
  String confirmLabel = 'Continue',
  bool danger = false,
}) {
  String selected = actions.first;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: EcTheme.h2),
                  const SizedBox(height: 5),
                  Text(message, style: EcTheme.small),
                  const SizedBox(height: 14),
                  for (final action in actions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => selected = action),
                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: selected == action
                                ? EcColors.redSoft
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected == action
                                  ? EcColors.red
                                  : EcColors.line,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected == action
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                size: 18,
                                color: selected == action
                                    ? EcColors.red700
                                    : EcColors.muted2,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(action, style: EcTheme.smallStrong),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  EcButton(
                    label: confirmLabel,
                    style: danger
                        ? EcButtonStyle.danger
                        : EcButtonStyle.primary,
                    onPressed: () => Navigator.pop(context, selected),
                  ),
                  const SizedBox(height: 6),
                  EcButton(
                    label: 'Keep report',
                    style: EcButtonStyle.secondary,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

String ecHomeHeadline(EcReport? report) {
  if (report == null) return 'No active reports';
  switch (report.status) {
    case EcReportStatus.escalated:
      return 'Escalated to backup';
    case EcReportStatus.resolved:
      return 'Report resolved';
    case EcReportStatus.acknowledged:
    case EcReportStatus.inProgress:
      return 'Help is being notified';
    case EcReportStatus.sent:
      return 'Waiting for acknowledgment';
  }
}

String ecStatusLine(EcReport? report) {
  if (report == null) {
    return 'Reports you send will show their live status here.';
  }
  if (report.escalated) return 'Backup office: ${report.backup}';
  if (report.acknowledged) return '${report.primary} received your report';
  return 'Waiting for ${report.primary}';
}

String ecElapsedLabel(DateTime time) => ecRelative(time);
