import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import 'alerts_models.dart';
import 'alerts_painters.dart';
import 'alerts_widgets.dart';

class AlertsTopBar extends StatelessWidget {
  const AlertsTopBar({
    super.key,
    required this.unread,
    required this.onPreferences,
  });

  final int unread;
  final VoidCallback onPreferences;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        EcAvatar(
          label: 'KA',
          size: 46,
          badge: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: EcColors.amber,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.notifications_rounded,
              size: 8,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CABADBARAN CITY',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const SizedBox(height: 2),
              Text('Alerts', style: EcTheme.h2.copyWith(fontSize: 24)),
              const SizedBox(height: 2),
              Text(
                'Health advisories and nearby responses',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.caption.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        EcIconCircleButton(
          icon: Icons.tune_rounded,
          badgeCount: unread,
          onTap: onPreferences,
        ),
      ],
    );
  }
}

class AlertsCityWatchHero extends StatelessWidget {
  const AlertsCityWatchHero({
    super.key,
    required this.level,
    required this.onAdvisories,
    required this.onMap,
  });

  final AlertLevel level;
  final VoidCallback onAdvisories;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF062719), Color(0xFF0A4530), Color(0xFF0E6C3E)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.hero),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: const AlertContourPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EcPill(
                      label: 'CITY WATCH',
                      color: EcColors.emerald900,
                      soft: EcColors.lime,
                      icon: Icons.radar_rounded,
                      fontSize: 10.5,
                    ),
                    const SizedBox(width: 6),
                    AlertsLevelPill(level: level, fontSize: 10.5),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: EcColors.lime,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'SAMPLE FEED',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              letterSpacing: .7,
                              fontWeight: FontWeight.w800,
                              color: EcColors.heroMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Know before\nyou need it.',
                            style: EcTheme.heroTitle.copyWith(
                              fontSize: 28,
                              height: 1.04,
                              letterSpacing: -1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'One ER advisory and two unread notices. '
                            'Official health warnings come from the City Health Office, PAGASA and NDRRMC.',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 10.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _WatchGauge(level: level),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: EcSheenButton(
                        label: 'Advisories',
                        tone: EcButtonTone.lime,
                        height: 44,
                        onPressed: onAdvisories,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: EcSheenButton(
                        label: 'Map',
                        tone: EcButtonTone.ghost,
                        height: 44,
                        onPressed: onMap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 11,
                      color: EcColors.lime,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        level.instruction,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          height: 1.35,
                          color: EcColors.heroMuted,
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
    );
  }
}

class _WatchGauge extends StatelessWidget {
  const _WatchGauge({required this.level});

  final AlertLevel level;

  @override
  Widget build(BuildContext context) {
    final value = switch (level) {
      AlertLevel.information => .24,
      AlertLevel.watch => .48,
      AlertLevel.warning => .74,
      AlertLevel.critical => 1.0,
    };
    return SizedBox(
      width: 88,
      height: 78,
      child: CustomPaint(
        painter: AlertGaugePainter(
          value: value,
          color: level == AlertLevel.critical ? EcColors.sos : EcColors.lime,
          track: Colors.white.withValues(alpha: .14),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Column(
            children: [
              Text(
                level == AlertLevel.critical
                    ? 'HIGH'
                    : level == AlertLevel.warning
                    ? 'ELEV'
                    : level == AlertLevel.watch
                    ? 'WATCH'
                    : 'LOW',
                style: EcTheme.number.copyWith(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              Text(
                'city level',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: EcColors.heroMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlertsStatsRow extends StatelessWidget {
  const AlertsStatsRow({super.key, this.onStat});

  final ValueChanged<AlertsFilter>? onStat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AlertsMetricTile(
                value: '${AlertsSample.activeCount}',
                label: 'Active',
                icon: Icons.notifications_active_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                caption: 'all sources',
                onTap: onStat == null ? null : () => onStat!(AlertsFilter.all),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AlertsMetricTile(
                value: '${AlertsSample.unreadCount}',
                label: 'Unread',
                icon: Icons.mark_email_unread_rounded,
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                caption: 'tap to review',
                onTap: onStat == null ? null : () => onStat!(AlertsFilter.all),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: AlertsMetricTile(
                value: '${AlertsSample.nearbyCount}',
                label: 'Nearby',
                icon: Icons.radar_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                caption: 'privacy-safe',
                onTap: onStat == null
                    ? null
                    : () => onStat!(AlertsFilter.nearby),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AlertsMetricTile(
                value: '${AlertsSample.savedCount}',
                label: 'Saved',
                icon: Icons.bookmark_rounded,
                color: EcColors.violet,
                soft: EcColors.violetSoft,
                caption: 'kept for later',
                onTap: onStat == null
                    ? null
                    : () => onStat!(AlertsFilter.saved),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AlertsUnreadStrip extends StatelessWidget {
  const AlertsUnreadStrip({
    super.key,
    required this.count,
    required this.onOpen,
  });

  final int count;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
        decoration: BoxDecoration(
          gradient: EcGradients.mint,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: EcColors.emerald700,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(
                child: Text(
                  '$count',
                  style: EcTheme.number.copyWith(
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count == 1
                        ? 'One advisory is still unread'
                        : '$count advisories are still unread',
                    style: EcTheme.smallStrong.copyWith(fontSize: 11),
                  ),
                  Text(
                    'Open them so nothing important is missed.',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 15,
              color: EcColors.emerald700,
            ),
          ],
        ),
      ),
    );
  }
}

class AlertsLevelLegend extends StatelessWidget {
  const AlertsLevelLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final level in AlertLevel.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: level.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 3),
              Text(level.short, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            ],
          ),
      ],
    );
  }
}

class AlertsWeatherStrip extends StatelessWidget {
  const AlertsWeatherStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'SAMPLE OUTLOOK',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              const Icon(Icons.cloud_rounded, size: 14, color: EcColors.sky),
              const SizedBox(width: 3),
              Text(
                'Not a live forecast',
                style: EcTheme.tiny.copyWith(fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final slot in AlertsSample.weather)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        slot['label'] ?? '—',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        slot['value'] ?? '—',
                        style: EcTheme.number.copyWith(
                          fontSize: 14,
                          color: EcColors.ink,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        slot['detail'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.air_rounded,
                size: 11,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 3),
              Text('8 km/h NE', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              const SizedBox(width: 9),
              const Icon(
                Icons.water_drop_rounded,
                size: 10,
                color: EcColors.blue800,
              ),
              const SizedBox(width: 3),
              Text('78% humidity', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              const Spacer(),
              SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(painter: AlertWindPainter(direction: .18)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsArchiveStrip extends StatelessWidget {
  const AlertsArchiveStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'ALERT ACTIVITY',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              Text('last 7 days', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: CustomPaint(
              painter: AlertBarsPainter(
                values: const [2, 4, 1, 5, 2, 3, 1],
                colors: const [
                  EcColors.emerald600,
                  EcColors.amber,
                  EcColors.blue,
                  EcColors.fire,
                  EcColors.med,
                  EcColors.peace,
                  EcColors.road,
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 11,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  'Sample alerts peaked mid-week.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ),
              Text(
                '18 total',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: EcColors.emerald700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsRadarCard extends StatefulWidget {
  const AlertsRadarCard({super.key, required this.onOpenMap});

  final VoidCallback onOpenMap;

  @override
  State<AlertsRadarCard> createState() => _AlertsRadarCardState();
}

class _AlertsRadarCardState extends State<AlertsRadarCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      onTap: widget.onOpenMap,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEARBY WATCH',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rough areas, not addresses',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const AlertsLevelPill(level: AlertLevel.warning, fontSize: 10.5),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 104,
            child: reduce
                ? CustomPaint(
                    painter: AlertMapPainter(showLabels: true),
                    child: const SizedBox.expand(),
                  )
                : AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        const CustomPaint(
                          painter: AlertMapPainter(showLabels: true),
                        ),
                        CustomPaint(
                          painter: AlertRadarPainter(
                            sweep: _controller.value,
                            color: EcColors.emerald600,
                            points: const [
                              Offset(.30, .34),
                              Offset(.62, .52),
                              Offset(.42, .72),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              for (final item in AlertsSample.nearby.take(3))
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: item.cluster.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '${item.barangay} · ${item.time}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsPreparednessBadge extends StatelessWidget {
  const AlertsPreparednessBadge({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    final color = value >= .75
        ? EcColors.emerald600
        : value >= .4
        ? EcColors.amber
        : EcColors.sos;
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(
              painter: _PreparednessRing(value: value, color: color),
              child: Center(
                child: Text(
                  '${(value * 100).round()}%',
                  style: EcTheme.number.copyWith(
                    fontSize: 12,
                    color: EcColors.ink,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Household readiness',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  value >= .75
                      ? 'Most basics are ready. Keep it that way.'
                      : value >= .4
                      ? 'Some basics are ready. Add water and medicine.'
                      : 'Start with water, medicine and a flashlight.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: EcColors.mutedSoft,
          ),
        ],
      ),
    );
  }
}

class _PreparednessRing extends CustomPainter {
  const _PreparednessRing({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = EcColors.mint,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PreparednessRing oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}
