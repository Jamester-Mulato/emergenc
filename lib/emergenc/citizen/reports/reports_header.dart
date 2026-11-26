import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'reports_models.dart';
import 'reports_painters.dart';
import 'reports_samples.dart';
import 'reports_widgets.dart';

class ReportsTopBar extends StatelessWidget {
  const ReportsTopBar({
    super.key,
    required this.total,
    required this.active,
    required this.resolved,
    required this.onExport,
    required this.onFilter,
  });

  final int total;
  final int active;
  final int resolved;
  final VoidCallback onExport;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EcAvatar(
          label: 'KA',
          size: 46,
          badge: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: EcColors.lime,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.description_rounded,
              size: 8,
              color: EcColors.emerald900,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR REQUESTS',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const SizedBox(height: 2),
              Text(
                'My requests',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.h2.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 2),
              Text(
                '$total reports · $active active',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.caption.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        EcIconCircleButton(icon: Icons.tune_rounded, onTap: onFilter),
        const SizedBox(width: 7),
        EcIconCircleButton(icon: Icons.ios_share_rounded, onTap: onExport),
      ],
    );
  }
}

class ReportsHero extends StatelessWidget {
  const ReportsHero({
    super.key,
    required this.metrics,
    required this.range,
    required this.onReport,
    required this.onFilter,
  });

  final ReportMetrics metrics;
  final ReportInsightRange range;
  final VoidCallback onReport;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final ratio = metrics.resolutionRate;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.heroDeep,
        borderRadius: BorderRadius.circular(EcRadius.hero),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: const ReportsContourPainter()),
          ),
          Positioned(
            right: -34,
            top: -40,
            child: IgnorePointer(
              child: SizedBox(
                width: 190,
                height: 190,
                child: Opacity(
                  opacity: .30,
                  child: EcLottie('aurora', fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              EcPill(
                                label: 'CITIZEN REQUEST',
                                color: EcColors.emerald900,
                                soft: EcColors.lime,
                                icon: Icons.folder_shared_rounded,
                                fontSize: 10.5,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: EcPill(
                                  label: 'Demo',
                                  color: EcColors.amber800,
                                  soft: EcColors.amberSoft,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Every request,\naccounted for.',
                            style: EcTheme.heroTitle.copyWith(
                              fontSize: 27,
                              height: 1.05,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Statuses below are sample data. In a real deployment the LGU desk updates each case.',
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 11,
                              height: 1.45,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _HealthRing(metrics: metrics),
                  ],
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ReportsLegendDot(
                            color: EcColors.lime,
                            label: 'Requests',
                            value: '${metrics.total}',
                          ),
                          const SizedBox(width: 12),
                          ReportsLegendDot(
                            color: Colors.white70,
                            label: 'Closed',
                            value: '${metrics.resolved}',
                          ),
                          const Spacer(),
                          Text(
                            range.label,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              color: EcColors.lime,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 46,
                        child: CustomPaint(
                          painter: ReportsTrendPainter(
                            reports: range.reports,
                            resolved: range.resolved,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: EcSheenButton(
                        label: 'New request',
                        tone: EcButtonTone.lime,
                        height: 46,
                        onPressed: onReport,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: EcSheenButton(
                        label: 'Filter',
                        tone: EcButtonTone.ghost,
                        height: 46,
                        onPressed: onFilter,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 11,
                      color: EcColors.lime,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${ratio == 0 ? 'No' : (ratio * 100).round()}% closed · '
                        '${metrics.acknowledgmentRate == 0 ? 'none' : (metrics.acknowledgmentRate * 100).round()}% ack · '
                        '${metrics.media} media',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ON THIS PHONE',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        letterSpacing: .8,
                        fontWeight: FontWeight.w800,
                        color: EcColors.lime.withValues(alpha: .8),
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

class _HealthRing extends StatelessWidget {
  const _HealthRing({required this.metrics});

  final ReportMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final ratio = metrics.resolutionRate;
    return SizedBox(
      width: 86,
      height: 104,
      child: Column(
        children: [
          EcRing(
            value: ratio,
            size: 82,
            stroke: 8,
            color: EcColors.lime,
            track: Colors.white.withValues(alpha: .14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(ratio * 100).round()}%',
                  style: EcTheme.number.copyWith(
                    fontSize: 19,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'closed',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.heroMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${metrics.active} still open',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.heroMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsQuickMetrics extends StatelessWidget {
  const ReportsQuickMetrics({super.key, required this.metrics});

  final ReportMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ReportsMetricTile(
                label: 'Total reports',
                value: '${metrics.total}',
                icon: Icons.description_rounded,
                caption: 'all time, this phone',
                spark: const [1, 2, 2, 3, 4, 4],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ReportsMetricTile(
                label: 'Active now',
                value: '${metrics.active}',
                icon: Icons.bolt_rounded,
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                caption: 'sent, ack, en route',
                spark: const [2, 1, 3, 2, 3, 4],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ReportsMetricTile(
                label: 'Closed',
                value: '${metrics.resolved}',
                icon: Icons.check_circle_rounded,
                color: EcColors.teal,
                soft: EcColors.medSoft,
                caption: 'closed safely',
                spark: const [1, 1, 2, 2, 3, 3],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ReportsMetricTile(
                label: 'Acknowledged',
                value: metrics.total == 0
                    ? '0%'
                    : '${(metrics.acknowledgmentRate * 100).round()}%',
                icon: Icons.timer_rounded,
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                caption: '${metrics.acknowledged} of ${metrics.total}',
                spark: const [1, 2, 3, 3, 4, 5],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportsHealthStrip extends StatelessWidget {
  const ReportsHealthStrip({super.key, required this.metrics});

  final ReportMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: EcGradients.surface,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 52,
            child: CustomPaint(
              painter: ReportsGaugePainter(
                value: metrics.acknowledgmentRate,
                color: EcColors.emerald600,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    metrics.total == 0
                        ? '—'
                        : '${(metrics.acknowledgmentRate * 100).round()}%',
                    style: EcTheme.number.copyWith(
                      fontSize: 14,
                      color: EcColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report health',
                  style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 2),
                Text(
                  metrics.total == 0
                      ? 'Send your first report to start the record.'
                      : '${metrics.acknowledged} acknowledged · ${metrics.withUpdates} with updates · ${metrics.escalated} escalated',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ReportsMetaChip(
                      label: '${metrics.sent} waiting',
                      icon: Icons.schedule_rounded,
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                    ),
                    const SizedBox(width: 5),
                    ReportsMetaChip(
                      label: '${metrics.escalated} backup',
                      icon: Icons.alt_route_rounded,
                      color: EcColors.sos,
                      soft: EcColors.sosSoft,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'SAMPLE',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                  color: EcColors.mutedSoft,
                ),
              ),
              const SizedBox(height: 2),
              const Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: EcColors.emerald500,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReportsSavedViews extends StatelessWidget {
  const ReportsSavedViews({
    super.key,
    required this.onSelect,
    required this.onManage,
  });

  final ValueChanged<ReportSavedView> onSelect;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('SAVED VIEWS', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
            const Spacer(),
            TextButton(
              onPressed: onManage,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 24),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Manage',
                style: EcTheme.label.copyWith(
                  fontSize: 10.5,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: ReportsSample.savedViews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final view = ReportsSample.savedViews[index];
              return EcPressable(
                onTap: () => onSelect(view),
                child: Container(
                  width: 168,
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .82),
                    borderRadius: BorderRadius.circular(EcRadius.md),
                    border: Border.all(color: EcColors.hairline),
                    boxShadow: EcShadows.soft,
                  ),
                  child: Row(
                    children: [
                      ReportsIconArt(
                        name: view.icon,
                        color: EcColors.emerald700,
                        soft: EcColors.mint,
                        size: 28,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    view.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EcTheme.smallStrong.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${view.count}',
                                  style: EcTheme.number.copyWith(
                                    fontSize: 11,
                                    color: EcColors.emerald700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            Text(
                              view.detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.tiny.copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ReportsDisasterNote extends StatelessWidget {
  const ReportsDisasterNote({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B2C5A), Color(0xFF123D76)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: [
          BoxShadow(
            color: EcColors.blue.withValues(alpha: .22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const EcLottie('aurora', size: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Operations center is active',
                  style: EcTheme.smallStrong.copyWith(
                    color: Colors.white,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Demo mode: disaster status changes are local only.',
                  style: EcTheme.tiny.copyWith(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'DEMO',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
