import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';
import 'inbox_painters.dart';

// ---------------------------------------------------------------------------
// Queue hero
//
// The first thing an office user sees: the queue in four numbers, the 911
// line, and the two actions that matter. Emerald hero, lime accent, mint
// paper metrics.
// ---------------------------------------------------------------------------

class InboxQueueHero extends StatelessWidget {
  const InboxQueueHero({
    super.key,
    required this.stats,
    required this.onAcknowledgeNext,
    required this.onCall911,
    required this.onLogCall,
    required this.onOpenSla,
    this.office = 'BFP Cabadbaran Fire Station',
    this.deskLabel = 'Fire & Rescue desk',
    this.density = WebDensity.comfortable,
  });

  final WebQueueStats stats;
  final VoidCallback onAcknowledgeNext;
  final VoidCallback onCall911;
  final VoidCallback onLogCall;
  final VoidCallback onOpenSla;
  final String office;
  final String deskLabel;
  final WebDensity density;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 860;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: EcGradients.hero,
            borderRadius: BorderRadius.circular(24),
            boxShadow: InboxShadows.hero,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: InboxTopographyPainter(
                      color: Colors.white,
                      opacity: .10,
                      offset: 8,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: InboxRoutePainter(
                      color: EcColors.lime,
                      progress: 1,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -70,
                top: -100,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        EcColors.lime.withValues(alpha: .16),
                        EcColors.lime.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  narrow ? 16 : 20,
                  narrow ? 14 : 15,
                  narrow ? 16 : 18,
                  narrow ? 14 : 15,
                ),
                child: narrow
                    ? _narrow(context)
                    : _wide(context, constraints.maxWidth),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _wide(BuildContext context, double width) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.only(right: 22),
            child: _HeroCopy(
              stats: stats,
              onAcknowledgeNext: onAcknowledgeNext,
              onCall911: onCall911,
              onLogCall: onLogCall,
              onOpenSla: onOpenSla,
              office: office,
              deskLabel: deskLabel,
            ),
          ),
        ),
        SizedBox(
          width: width < 1040 ? 318 : 396,
          child: _HeroNumbers(
            stats: stats,
            onOpenSla: onOpenSla,
            compact: width < 1040,
          ),
        ),
      ],
    );
  }

  Widget _narrow(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HeroCopy(
          stats: stats,
          onAcknowledgeNext: onAcknowledgeNext,
          onCall911: onCall911,
          onLogCall: onLogCall,
          onOpenSla: onOpenSla,
          office: office,
          deskLabel: deskLabel,
          narrow: true,
        ),
        const SizedBox(height: 16),
        _HeroNumbers(stats: stats, onOpenSla: onOpenSla, compact: true),
      ],
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.stats,
    required this.onAcknowledgeNext,
    required this.onCall911,
    required this.onLogCall,
    required this.onOpenSla,
    required this.office,
    required this.deskLabel,
    this.narrow = false,
  });

  final WebQueueStats stats;
  final VoidCallback onAcknowledgeNext;
  final VoidCallback onCall911;
  final VoidCallback onLogCall;
  final VoidCallback onOpenSla;
  final String office;
  final String deskLabel;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _HeroPill(
              label: office.toUpperCase(),
              icon: Icons.local_fire_department_rounded,
              background: EcColors.lime,
              foreground: EcColors.emerald900,
            ),
            _HeroOutlinePill(label: deskLabel, icon: Icons.badge_outlined),
            _HeroOutlinePill(
              label: 'Live queue',
              icon: Icons.radio_button_checked_rounded,
              live: true,
            ),
          ],
        ),
        SizedBox(height: narrow ? 12 : 12),
        Text(
          'The office queue, in one calm view.',
          maxLines: narrow ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.heroTitle.copyWith(
            fontSize: narrow ? 27 : 30,
            height: 1.03,
            letterSpacing: -1.1,
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: narrow ? 420 : 486),
          child: Text(
            narrow
                ? 'Every report gets an owner, an acknowledgment clock and a paper trail. 911 stays first.'
                : 'Every report lands with an owner, an acknowledgment clock and a '
                      'paper trail. 911 stays the first line for anything life-threatening.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.heroSub.copyWith(
              fontSize: 11.5,
              height: 1.5,
              color: EcColors.heroMuted,
            ),
          ),
        ),
        const SizedBox(height: 11),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            InboxPressable(
              onTap: onAcknowledgeNext,
              scale: .98,
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  gradient: EcGradients.lime,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: EcColors.limeDeep.withValues(alpha: .25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Acknowledge next',
                      style: InboxText.labelStrong.copyWith(
                        fontSize: 11.5,
                        color: EcColors.emerald900,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: EcColors.emerald900,
                    ),
                  ],
                ),
              ),
            ),
            _HeroAction(
              label: 'Log caller report',
              icon: Icons.phone_in_talk_rounded,
              onTap: onLogCall,
            ),
            if (!narrow)
              _HeroAction(
                label: 'SLA settings',
                icon: Icons.timer_outlined,
                onTap: onOpenSla,
                subtle: true,
              ),
          ],
        ),
        const SizedBox(height: 11),
        _Hero911Rail(overdue: stats.overdue, onCall911: onCall911),
      ],
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.subtle = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return InboxPressable(
      onTap: onTap,
      scale: .97,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: subtle
              ? Colors.transparent
              : Colors.white.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: subtle ? .13 : .20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: EcColors.heroMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: InboxText.labelStrong.copyWith(
                fontSize: 10.5,
                color: subtle ? EcColors.heroMuted : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InboxText.labelStrong.copyWith(
                fontSize: 9.5,
                letterSpacing: .7,
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOutlinePill extends StatelessWidget {
  const _HeroOutlinePill({
    required this.label,
    required this.icon,
    this.live = false,
  });

  final String label;
  final IconData icon;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live)
            const Padding(
              padding: EdgeInsets.only(right: 5),
              child: InboxLiveDot(size: 5, color: EcColors.lime),
            )
          else
            Icon(icon, size: 10, color: EcColors.heroMuted),
          if (!live) const SizedBox(width: 4),
          Text(
            label,
            style: InboxText.tiny.copyWith(
              fontSize: 9,
              color: EcColors.heroMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero911Rail extends StatelessWidget {
  const _Hero911Rail({required this.overdue, required this.onCall911});

  final int overdue;
  final VoidCallback onCall911;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final veryNarrow = constraints.maxWidth < 330;
        final compact = constraints.maxWidth < 380;
        final detail = overdue > 0
            ? (compact
                  ? '$overdue past the desk clock. This inbox is the record, not dispatch.'
                  : '$overdue open reports are past the desk clock. This inbox is the record, not dispatch.')
            : (compact
                  ? 'This inbox is the LGU record, not the 911 dispatch line.'
                  : 'This inbox is the LGU record. It does not replace the 911 dispatch line.');
        return Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                EcColors.sos.withValues(alpha: .22),
                EcColors.sos.withValues(alpha: .10),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EcColors.sos.withValues(alpha: .24)),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: EcColors.sos.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.emergency_share_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Life-threatening? Call 911 first.',
                      style: InboxText.tinyStrong.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                    if (!veryNarrow)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: InboxText.tiny.copyWith(
                          fontSize: 9,
                          color: const Color(0xFFD5EADF),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InboxPressable(
                onTap: onCall911,
                scale: .95,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.call_rounded,
                        size: 12,
                        color: EcColors.sos,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '911',
                        style: InboxText.labelStrong.copyWith(
                          fontSize: 10,
                          color: EcColors.sos,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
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

class _HeroNumbers extends StatelessWidget {
  const _HeroNumbers({
    required this.stats,
    required this.onOpenSla,
    this.compact = false,
  });

  final WebQueueStats stats;
  final VoidCallback onOpenSla;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'TODAY AT THIS DESK',
                style: InboxText.eyebrow.copyWith(
                  fontSize: 9.5,
                  color: EcColors.lime,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              InboxPressable(
                onTap: onOpenSla,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Timers',
                      style: InboxText.tiny.copyWith(
                        fontSize: 9,
                        color: EcColors.heroMuted,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 10,
                      color: EcColors.heroMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 7 : 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: .09)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HeroMetric(
                    value: stats.fresh,
                    label: 'New',
                    icon: Icons.fiber_new_rounded,
                    accent: EcColors.amberLine,
                    accentSoft: EcColors.amberSoft.withValues(alpha: .18),
                    alert: stats.overdue > 0,
                  ),
                ),
                _MetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    value: stats.acknowledged,
                    label: compact ? 'Ack' : 'Acknowledged',
                    icon: Icons.mark_email_read_rounded,
                    accent: const Color(0xFF9BBBF5),
                    accentSoft: EcColors.blueSoft.withValues(alpha: .14),
                  ),
                ),
                _MetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    value: stats.inProgress,
                    label: 'In progress',
                    icon: Icons.local_shipping_rounded,
                    accent: const Color(0xFF8FC1F2),
                    accentSoft: EcColors.blueSoft.withValues(alpha: .14),
                  ),
                ),
                _MetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    value: stats.resolved,
                    label: 'Resolved',
                    icon: Icons.task_alt_rounded,
                    accent: EcColors.emerald300,
                    accentSoft: EcColors.emerald100.withValues(alpha: .13),
                  ),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            SizedBox(height: compact ? 8 : 10),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: .09)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: compact ? 54 : 62,
                    height: compact ? 54 : 62,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: InboxGaugePainter(
                              value: stats.ownershipShare,
                              color: EcColors.lime,
                              track: Colors.white.withValues(alpha: .10),
                              stroke: 6,
                              ticks: 7,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              webPercent(stats.ownershipShare),
                              style: InboxText.number.copyWith(
                                fontSize: compact ? 13 : 15,
                                color: Colors.white,
                                letterSpacing: -.4,
                              ),
                            ),
                            Text(
                              'owned',
                              style: InboxText.tiny.copyWith(
                                fontSize: 9,
                                color: EcColors.heroMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Queue health',
                          style: InboxText.tinyStrong.copyWith(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stats.overdue > 0
                              ? '${stats.overdue} outside the desk clock. Oldest open ${stats.oldestLabel}.'
                              : 'All open reports are inside the desk clock. Oldest open ${stats.oldestLabel}.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: InboxText.tiny.copyWith(
                            fontSize: 9,
                            height: 1.4,
                            color: EcColors.heroMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _MiniSpark(
                              values: const [3, 5, 4, 7, 6, 8, 7, 9, 8, 11],
                              color: EcColors.lime,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${stats.todayTotal} received today',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: InboxText.tiny.copyWith(
                                  fontSize: 9.5,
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
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniSpark extends StatelessWidget {
  const _MiniSpark({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 24,
      child: CustomPaint(
        painter: InboxAreaChartPainter(
          values: values,
          color: color,
          showDots: false,
          grid: false,
        ),
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.white.withValues(alpha: .10),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.accent,
    required this.accentSoft,
    this.alert = false,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color accent;
  final Color accentSoft;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 10, color: accent),
              ),
              const Spacer(),
              if (alert)
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: EcColors.amberLine,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '$value',
            style: InboxText.number.copyWith(
              fontSize: 20,
              height: .95,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: InboxText.tiny.copyWith(
              fontSize: 9,
              color: alert ? EcColors.amberLine : EcColors.heroMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
