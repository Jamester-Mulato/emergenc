import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../lgu_web_kit.dart';
import 'command_models.dart';
import 'command_painters.dart';

class CmdHero extends StatelessWidget {
  const CmdHero({
    super.key,
    required this.tab,
    required this.onTab,
    required this.onEscalate,
    required this.onActivate,
    required this.onExport,
  });

  final CmdTab tab;
  final ValueChanged<CmdTab> onTab;
  final VoidCallback onEscalate;
  final VoidCallback onActivate;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF042416), Color(0xFF073A24), Color(0xFF0E6B40)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: EcColors.emerald700.withValues(alpha: .22),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: CmdHeroContourPainter()),
          ),
          Positioned(
            right: -74,
            top: -100,
            child: SizedBox(
              width: 330,
              height: 330,
              child: CustomPaint(
                painter: CmdRadarPainter(
                  sweep: .18,
                  color: EcColors.lime,
                  showCrosshair: false,
                  points: const [
                    Offset(.30, .34),
                    Offset(.62, .52),
                    Offset(.42, .72),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -34,
            child: IgnorePointer(
              child: SizedBox(
                width: 210,
                height: 210,
                child: Opacity(
                  opacity: .16,
                  child: EcLottie('aurora', fill: true),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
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
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const LguWebChip(
                                label: 'CITY OPERATIONS',
                                color: EcColors.emerald900,
                                soft: EcColors.lime,
                                icon: Icons.radar_rounded,
                                fontSize: 9,
                              ),
                              LguWebChip(
                                label: 'LIVE SAMPLE',
                                color: EcColors.emerald900,
                                soft: Colors.white,
                                fontSize: 8.5,
                              ),
                              _LiveDot(),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'The city,\nheld together.',
                            style: EcTheme.heroTitle.copyWith(
                              fontSize: 38,
                              height: 1.01,
                              letterSpacing: -1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '46 active sample reports across 6 clusters. '
                            '8 still need an acknowledgment, 2 are ready for the backup desk.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _HeroAction(
                                label: 'Escalation queue',
                                icon: Icons.alt_route_rounded,
                                onTap: onEscalate,
                              ),
                              _HeroAction(
                                label: 'Activate EOC',
                                icon: Icons.crisis_alert_rounded,
                                lime: true,
                                onTap: onActivate,
                              ),
                              _HeroAction(
                                label: 'Export brief',
                                icon: Icons.ios_share_rounded,
                                onTap: onExport,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    _OpsRing(),
                  ],
                ),
                const SizedBox(height: 16),
                _HeroStatStrip(),
                const SizedBox(height: 14),
                CmdTabs(tab: tab, onTab: onTab),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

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
        final t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: EcColors.lime.withValues(alpha: .35 + .55 * t),
            boxShadow: [
              BoxShadow(
                color: EcColors.lime.withValues(alpha: .25 * t),
                blurRadius: 10,
                spreadRadius: 3 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OpsRing extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EcRing(
          value: .72,
          size: 112,
          stroke: 9,
          color: EcColors.lime,
          track: Colors.white.withValues(alpha: .13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '46',
                style: EcTheme.number.copyWith(
                  fontSize: 28,
                  color: Colors.white,
                ),
              ),
              Text(
                'ACTIVE',
                style: EcTheme.tiny.copyWith(
                  fontSize: 8.5,
                  letterSpacing: .9,
                  fontWeight: FontWeight.w800,
                  color: EcColors.lime,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '6 clusters · 24 desks',
          style: EcTheme.tiny.copyWith(
            fontSize: 9.5,
            color: EcColors.heroMuted,
          ),
        ),
      ],
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.lime = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool lime;

  @override
  Widget build(BuildContext context) {
    final fg = lime ? EcColors.emerald900 : Colors.white;
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: lime ? EcColors.lime : Colors.white.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: lime ? EcColors.lime : Colors.white.withValues(alpha: .16),
          ),
          boxShadow: lime
              ? [
                  BoxShadow(
                    color: EcColors.limeDeep.withValues(alpha: .22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: const [
        _HeroStat(
          icon: Icons.schedule_rounded,
          value: '8',
          label: 'unacknowledged',
        ),
        _HeroStat(
          icon: Icons.alt_route_rounded,
          value: '2',
          label: 'escalations',
        ),
        _HeroStat(icon: Icons.timer_outlined, value: '4m', label: 'median ack'),
        _HeroStat(
          icon: Icons.check_circle_rounded,
          value: '17',
          label: 'resolved today',
        ),
        _HeroStat(
          icon: Icons.groups_rounded,
          value: '24',
          label: 'desks online',
        ),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withValues(alpha: .11)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: EcColors.heroMuted),
          const SizedBox(width: 5),
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 14, color: Colors.white),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 9,
              color: EcColors.heroMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class CmdTabs extends StatefulWidget {
  const CmdTabs({super.key, required this.tab, required this.onTab});

  final CmdTab tab;
  final ValueChanged<CmdTab> onTab;

  @override
  State<CmdTabs> createState() => _CmdTabsState();
}

class _CmdTabsState extends State<CmdTabs> with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late int _from = widget.tab.index;
  late int _to = widget.tab.index;

  @override
  void didUpdateWidget(covariant CmdTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tab != widget.tab) {
      _from = oldWidget.tab.index;
      _to = widget.tab.index;
      _slide.forward(from: 0);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: .10)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / CmdTab.values.length;
          return Stack(
            children: [
              AnimatedBuilder(
                animation: _slide,
                builder: (context, _) {
                  final t = Curves.easeOutCubic.transform(_slide.value);
                  final left = itemWidth * (_from + (_to - _from) * t);
                  return Positioned(
                    left: left,
                    top: 0,
                    bottom: 0,
                    width: itemWidth,
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: EcColors.lime,
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: EcColors.limeDeep.withValues(alpha: .22),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  for (final tab in CmdTab.values)
                    Expanded(
                      child: EcPressable(
                        onTap: () => widget.onTab(tab),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                tab.icon,
                                size: 14,
                                color: widget.tab == tab
                                    ? EcColors.emerald900
                                    : EcColors.heroMuted,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.tiny.copyWith(
                                    fontSize: 10,
                                    fontWeight: widget.tab == tab
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: widget.tab == tab
                                        ? EcColors.emerald900
                                        : EcColors.heroMuted,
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
            ],
          );
        },
      ),
    );
  }
}
