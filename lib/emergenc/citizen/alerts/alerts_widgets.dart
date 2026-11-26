import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'alerts_models.dart';

class AlertsSectionTitle extends StatelessWidget {
  const AlertsSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.top = 0,
    this.bottom = 10,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: bottom),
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
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class AlertsPanel extends StatelessWidget {
  const AlertsPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.radius = EcRadius.lg,
    this.color,
    this.border = false,
    this.onTap,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final bool border;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: shadow ?? EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class AlertsLevelPill extends StatelessWidget {
  const AlertsLevelPill({
    super.key,
    required this.level,
    this.fontSize = 10.5,
    this.icon = true,
  });

  final AlertLevel level;
  final double fontSize;
  final bool icon;

  @override
  Widget build(BuildContext context) {
    return EcPill(
      label: level.short,
      color: level.color,
      soft: level.soft,
      icon: icon ? level.icon : null,
      fontSize: fontSize,
    );
  }
}

class AlertsSourceBadge extends StatelessWidget {
  const AlertsSourceBadge({
    super.key,
    required this.source,
    this.fontSize = 10.5,
    this.official,
  });

  final AlertSource source;
  final double fontSize;
  final bool? official;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
      decoration: BoxDecoration(
        color: source.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: source.color.withValues(alpha: .14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(source.icon, size: fontSize + 2, color: source.color),
          const SizedBox(width: 3),
          Text(
            source.short,
            style: EcTheme.tiny.copyWith(
              fontSize: fontSize,
              color: source.color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (official ?? source.official) ...[
            const SizedBox(width: 3),
            Icon(
              Icons.verified_rounded,
              size: fontSize + 1,
              color: source.color,
            ),
          ],
        ],
      ),
    );
  }
}

class AlertsMetricTile extends StatelessWidget {
  const AlertsMetricTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
    this.onTap,
    this.caption,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
  final VoidCallback? onTap;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcIconTile(
                icon: icon,
                color: color,
                soft: soft,
                size: 26,
                radius: 9,
              ),
              const Spacer(),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 18, color: EcColors.ink),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
    return onTap == null ? tile : EcPressable(onTap: onTap, child: tile);
  }
}

class AlertsFilterChips extends StatelessWidget {
  const AlertsFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
    this.counts = const {},
  });

  final AlertsFilter selected;
  final ValueChanged<AlertsFilter> onChanged;
  final Map<AlertsFilter, int> counts;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final filter in AlertsFilter.values) ...[
            EcPressable(
              onTap: () {
                EcHaptics.tap();
                onChanged(filter);
              },
              child: AnimatedContainer(
                duration: EcMotion.standard,
                curve: EcCurves.enter,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected == filter
                      ? EcColors.emerald700
                      : Colors.white.withValues(alpha: .82),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: selected == filter
                        ? EcColors.emerald700
                        : EcColors.border,
                  ),
                  boxShadow: selected == filter ? EcShadows.greenGlow : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected == filter) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      filter.label,
                      style: EcTheme.label.copyWith(
                        fontSize: 11,
                        color: selected == filter
                            ? Colors.white
                            : EcColors.inkSoft,
                        fontWeight: selected == filter
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    if (counts[filter] != null) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: selected == filter
                              ? Colors.white.withValues(alpha: .18)
                              : EcColors.mint,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${counts[filter]}',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: selected == filter
                                ? Colors.white
                                : EcColors.emerald700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (filter != AlertsFilter.values.last) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class AlertsSearchBar extends StatelessWidget {
  const AlertsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilter,
    this.filterCount = 0,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
  final int filterCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(EcRadius.sm),
              border: Border.all(color: EcColors.hairline),
              boxShadow: EcShadows.soft,
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: EcTheme.body.copyWith(color: EcColors.ink),
              decoration: InputDecoration(
                hintText: 'Search advisories',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: EcColors.muted,
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 38),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: EcColors.muted,
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        EcPressable(
          onTap: onFilter,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: EcColors.hairline),
              boxShadow: EcShadows.soft,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Center(
                  child: Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: EcColors.inkSoft,
                  ),
                ),
                if (filterCount > 0)
                  Positioned(
                    right: 7,
                    top: 7,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: EcColors.sos,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Alert cards
// ---------------------------------------------------------------------------

class AlertsFeaturedCard extends StatelessWidget {
  const AlertsFeaturedCard({
    super.key,
    required this.alert,
    required this.onTap,
    required this.onAction,
  });

  final AlertItem alert;
  final VoidCallback onTap;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF072A1A), Color(0xFF0A4B30), Color(0xFF0F6A3C)],
          ),
          borderRadius: BorderRadius.circular(EcRadius.hero),
          boxShadow: EcShadows.greenGlow,
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -34,
              child: IgnorePointer(
                child: SizedBox(
                  width: 170,
                  height: 170,
                  child: Opacity(
                    opacity: .30,
                    child: EcLottie('aurora', fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AlertsLevelPill(level: alert.level, fontSize: 10.5),
                      const SizedBox(width: 5),
                      AlertsSourceBadge(source: alert.source, fontSize: 10.5),
                      const Spacer(),
                      if (alert.unread)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: const BoxDecoration(
                            color: EcColors.lime,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Text(
                        alert.time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .14),
                          ),
                        ),
                        child: Icon(
                          alert.kind.icon,
                          size: 18,
                          color: EcColors.lime,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.h3.copyWith(
                                color: Colors.white,
                                fontSize: 16.5,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              alert.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.heroSub.copyWith(
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 11,
                        color: EcColors.lime,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          alert.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.heroMuted,
                          ),
                        ),
                      ),
                      if (alert.validUntil != null) ...[
                        const Icon(
                          Icons.schedule_rounded,
                          size: 10,
                          color: EcColors.heroMuted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'until ${alert.validUntil}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.heroMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Expanded(
                        child: EcPressable(
                          onTap: onAction,
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: EcColors.lime,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  alert.action ?? 'Open advisory',
                                  style: EcTheme.label.copyWith(
                                    fontSize: 11,
                                    color: EcColors.emerald900,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 13,
                                  color: EcColors.emerald900,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      EcPressable(
                        onTap: onTap,
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Read',
                                style: EcTheme.label.copyWith(
                                  fontSize: 10.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class AlertsCard extends StatelessWidget {
  const AlertsCard({
    super.key,
    required this.alert,
    required this.onTap,
    this.onSave,
  });

  final AlertItem alert;
  final VoidCallback onTap;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 11),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.lg),
          border: Border.all(
            color: alert.level == AlertLevel.critical
                ? EcColors.sosLine
                : EcColors.hairline,
          ),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EcIconTile(
              icon: alert.kind.icon,
              color: alert.kind.color,
              soft: alert.kind.soft,
              size: 39,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                        ),
                      ),
                      if (alert.unread)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: const BoxDecoration(
                            color: EcColors.emerald500,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      AlertsLevelPill(
                        level: alert.level,
                        fontSize: 10.5,
                        icon: false,
                      ),
                      const SizedBox(width: 4),
                      AlertsSourceBadge(
                        source: alert.source,
                        fontSize: 10.5,
                        official: alert.official,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          alert.time,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onSave != null) ...[
              const SizedBox(width: 3),
              EcPressable(
                onTap: onSave,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    alert.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 15,
                    color: alert.saved
                        ? EcColors.emerald700
                        : EcColors.mutedSoft,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AlertsNearbyRow extends StatelessWidget {
  const AlertsNearbyRow({super.key, required this.alert, required this.onTap});

  final NearbyAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 10, 9, 10),
        decoration: BoxDecoration(
          gradient: EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            EcIconTile(
              icon: alert.cluster.icon,
              color: alert.cluster.color,
              soft: alert.cluster.soft,
              size: 38,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 12),
                        ),
                      ),
                      AlertsLevelPill(level: alert.level, fontSize: 10.5),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${alert.barangay} · ${alert.distance} · ${alert.time}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: alert.cluster.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '${alert.reports} citizen report${alert.reports == 1 ? '' : 's'} · ${alert.status}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.inkSoft,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: EcColors.mutedSoft,
                      ),
                    ],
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

class AlertsHistoryRow extends StatelessWidget {
  const AlertsHistoryRow({super.key, required this.entry, this.last = false});

  final AlertHistoryEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: entry.level.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(entry.level.icon, size: 13, color: entry.level.color),
            ),
            if (!last)
              Container(width: 1.5, height: 24, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.source.short} · ${entry.time}',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: EcColors.mint,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        entry.closed ? 'Closed' : 'Active',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: EcColors.emerald700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AlertsDeskRow extends StatelessWidget {
  const AlertsDeskRow({super.key, required this.desk, this.last = false});

  final AlertSourceDesk desk;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: desk.source.color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(desk.source.icon, size: 15, color: desk.source.color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        desk.source.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11),
                      ),
                    ),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: desk.active
                            ? EcColors.emerald500
                            : EcColors.mutedSoft,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${desk.detail} · ${desk.cadence}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsCheckRow extends StatelessWidget {
  const AlertsCheckRow({super.key, required this.item, required this.onTap});

  final AlertChecklistItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: item.done ? EcColors.mint : EcColors.surface2,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: item.done ? EcColors.emerald200 : EcColors.border,
                ),
              ),
              child: Icon(
                item.done ? Icons.check_rounded : item.icon,
                size: 13,
                color: item.done ? EcColors.emerald700 : EcColors.muted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 11,
                      decoration: item.done ? TextDecoration.lineThrough : null,
                      color: item.done ? EcColors.muted : EcColors.inkSoft,
                    ),
                  ),
                  Text(
                    item.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            AlertsLevelPill(level: item.level, fontSize: 10.5, icon: false),
          ],
        ),
      ),
    );
  }
}

class AlertsTimelineRow extends StatelessWidget {
  const AlertsTimelineRow({super.key, required this.entry, this.last = false});

  final AlertTimelineEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: entry.done ? entry.level.soft : EcColors.surface2,
                shape: BoxShape.circle,
                border: Border.all(
                  color: entry.done
                      ? entry.level.color.withValues(alpha: .18)
                      : EcColors.border,
                ),
              ),
              child: Icon(
                entry.icon,
                size: 12,
                color: entry.done ? entry.level.color : EcColors.mutedSoft,
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 28, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11),
                      ),
                    ),
                    Text(
                      entry.time,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  entry.detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AlertsSosCard extends StatelessWidget {
  const AlertsSosCard({super.key, required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A0D0A), Color(0xFF7A1712), Color(0xFFB42318)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.lg),
        boxShadow: EcShadows.sosGlow,
      ),
      child: Row(
        children: [
          const EcSosPulse(size: 42),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerts can be delayed',
                  style: EcTheme.smallStrong.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'In immediate danger, call 911 first.',
                  style: EcTheme.tiny.copyWith(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          EcPressable(
            onTap: onCall,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'Call 911',
                style: EcTheme.label.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: EcColors.sos,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsFooter extends StatelessWidget {
  const AlertsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AlertsPanel(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EcLottie('shield', size: 40),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Official sources first',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Weather warnings come from PAGASA and NDRRMC. '
                      'This app relays citizen reports and LGU advisories. '
                      'Always verify with the original source.',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Sample advisories for design preview only. No live feed.',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.mutedSoft,
          ),
        ),
      ],
    );
  }
}
