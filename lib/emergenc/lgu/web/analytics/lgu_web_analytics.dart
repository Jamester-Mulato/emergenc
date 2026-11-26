import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart';
import 'analytics_charts.dart';
import 'analytics_heatmap.dart';
import 'analytics_hero.dart';
import 'analytics_kit.dart';
import 'analytics_kpis.dart';
import 'analytics_models.dart';
import 'analytics_offices.dart';
import 'analytics_trends.dart';

/// Independent LGU web Reports & Analytics screen.
///
/// The screen is intentionally self-contained: it owns its sample dataset,
/// responsive layout, period state and export preview. It is not wired into the
/// existing LGU shell, so it can be reviewed or integrated deliberately.
class LguWebAnalyticsScreen extends StatefulWidget {
  const LguWebAnalyticsScreen({
    super.key,
    this.initialPeriod = AnalyticsPeriod.month,
  });

  final AnalyticsPeriod initialPeriod;

  @override
  State<LguWebAnalyticsScreen> createState() => _LguWebAnalyticsScreenState();
}

class _LguWebAnalyticsScreenState extends State<LguWebAnalyticsScreen> {
  late AnalyticsPeriod _period = widget.initialPeriod;
  String _activeSection = 'Overview';

  final GlobalKey _overviewKey = GlobalKey();
  final GlobalKey _distributionKey = GlobalKey();
  final GlobalKey _responseKey = GlobalKey();
  final GlobalKey _ownershipKey = GlobalKey();

  AnalyticsSnapshot get _snapshot => AnalyticsSnapshot.forPeriod(_period);

  void _changePeriod(AnalyticsPeriod period) {
    if (period == _period) return;
    setState(() => _period = period);
  }

  void _goTo(String section, GlobalKey key) {
    setState(() => _activeSection = section);
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: EcMotion.page,
      curve: EcCurves.emphasized,
      alignment: .03,
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Theme(
      data: EcTheme.light,
      child: Scaffold(
        backgroundColor: EcColors.bg,
        body: Stack(
          children: [
            const Positioned.fill(child: _AnalyticsBackdrop()),
            SafeArea(
              child: ScrollConfiguration(
                behavior: const EcScrollBehavior(),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    MediaQuery.sizeOf(context).width <
                            AnalyticsBreakpoints.phone
                        ? 14
                        : 24,
                    MediaQuery.sizeOf(context).width <
                            AnalyticsBreakpoints.phone
                        ? 14
                        : 20,
                    MediaQuery.sizeOf(context).width <
                            AnalyticsBreakpoints.phone
                        ? 14
                        : 24,
                    26,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _AnalyticsTopBar(
                            snapshot: snapshot,
                            activeSection: _activeSection,
                            onSection: _goToSection,
                            onRefresh: () => ecSnack(
                              context,
                              'Sample snapshot reloaded. The demo numbers did not change.',
                            ),
                            onHelp: () => _showHelpDialog(context, snapshot),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            key: _overviewKey,
                            child: AnalyticsReveal(
                              child: AnalyticsHero(
                                snapshot: snapshot,
                                onPeriodChanged: _changePeriod,
                                onExport: () => showAnalyticsExportDialog(
                                  context,
                                  snapshot,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnalyticsReveal(
                            delay: const Duration(milliseconds: 70),
                            child: AnalyticsKpiGrid(
                              snapshot: snapshot,
                              onInspect: (label) => ecSnack(
                                context,
                                '$label detail is a design placeholder.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Container(
                            key: _distributionKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AnalyticsSectionHeader(
                                  eyebrow: 'DISTRIBUTION',
                                  title: 'Where the work came from',
                                  subtitle: 'Volume by response cluster and by barangay, read against the same reporting window.',
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnalyticsPill(
                                        label: snapshot.period.compactLabel,
                                        icon: Icons.calendar_month_rounded,
                                        fontSize: 8.5,
                                      ),
                                      const SizedBox(width: 6),
                                      AnalyticsPill(
                                        label:
                                            '${snapshot.totalReports} reports',
                                        color: EcColors.violet,
                                        soft: EcColors.violetSoft,
                                        icon: Icons.summarize_outlined,
                                        fontSize: 8.5,
                                      ),
                                    ],
                                  ),
                                ),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 90),
                                  child: AnalyticsSplit(
                                    left: ClusterBreakdownCard(
                                      snapshot: snapshot,
                                    ),
                                    right: BarangayBreakdownCard(
                                      snapshot: snapshot,
                                    ),
                                    leftFlex: 5,
                                    rightFlex: 7,
                                    breakpoint: 1080,
                                    gap: 18,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 110),
                                  child: AnalyticsSplit(
                                    left: ClusterFingerprintCard(
                                      snapshot: snapshot,
                                    ),
                                    right: ChannelMixCard(snapshot: snapshot),
                                    leftFlex: 4,
                                    rightFlex: 8,
                                    breakpoint: 980,
                                    gap: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 26),
                          Container(
                            key: _responseKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AnalyticsSectionHeader(
                                  eyebrow: 'RESPONSE PERFORMANCE',
                                  title: 'From first touch to closed case',
                                  subtitle: 'Speed, closure and the hours in which the duty desk carries the most weight.',
                                  trailing: AnalyticsPill(
                                    label: 'median ${snapshot.medianAckLabel}',
                                    color: EcColors.blue800,
                                    soft: EcColors.blueSoft,
                                    icon: Icons.timer_outlined,
                                    fontSize: 8.5,
                                  ),
                                ),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 90),
                                  child: AnalyticsTrendSection(
                                    snapshot: snapshot,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 110),
                                  child: AnalyticsSplit(
                                    left: AcknowledgmentCard(
                                      snapshot: snapshot,
                                    ),
                                    right: ResolutionOutcomeCard(
                                      snapshot: snapshot,
                                    ),
                                    leftFlex: 5,
                                    rightFlex: 7,
                                    breakpoint: 1040,
                                    gap: 18,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 130),
                                  child: ResponseHeatmapSection(
                                    snapshot: snapshot,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 26),
                          Container(
                            key: _ownershipKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AnalyticsSectionHeader(
                                  eyebrow: 'OWNERSHIP & LEARNING',
                                  title: 'Who carries the queue — and what it taught us',
                                  subtitle: 'Office load against first-touch targets, then the learning loop that closes the week.',
                                  trailing: AnalyticsPill(
                                    label:
                                        '${snapshot.activeOffices} offices · 18 barangays',
                                    color: EcColors.emerald700,
                                    soft: EcColors.mint,
                                    icon: Icons.account_tree_outlined,
                                    fontSize: 8.5,
                                  ),
                                ),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 90),
                                  child: OfficeLoadSection(snapshot: snapshot),
                                ),
                                const SizedBox(height: 12),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 100),
                                  child: OfficeInsightStrip(snapshot: snapshot),
                                ),
                                const SizedBox(height: 18),
                                AnalyticsReveal(
                                  delay: const Duration(milliseconds: 110),
                                  child: AfterActionSection(snapshot: snapshot),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnalyticsReveal(
                            delay: const Duration(milliseconds: 120),
                            child: _AnalyticsMethodBar(snapshot: snapshot),
                          ),
                          const SizedBox(height: 14),
                          _AnalyticsFooter(
                            onBackToTop: () => _goTo('Overview', _overviewKey),
                          ),
                        ],
                      ),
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

  void _goToSection(String section) {
    switch (section) {
      case 'Distribution':
        _goTo(section, _distributionKey);
      case 'Response':
        _goTo(section, _responseKey);
      case 'Ownership':
        _goTo(section, _ownershipKey);
      default:
        _goTo('Overview', _overviewKey);
    }
  }
}

// ---------------------------------------------------------------------------
// Backdrop
// ---------------------------------------------------------------------------

class _AnalyticsBackdrop extends StatelessWidget {
  const _AnalyticsBackdrop();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [EcColors.bgTop, EcColors.bg, EcColors.bgBottom],
                  stops: [0, .45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            right: -130,
            top: -100,
            child: Container(
              width: 430,
              height: 430,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    EcColors.emerald100.withValues(alpha: .55),
                    EcColors.emerald100.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: -160,
            top: 480,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    EcColors.lime.withValues(alpha: .10),
                    EcColors.lime.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar
// ---------------------------------------------------------------------------

class _AnalyticsTopBar extends StatelessWidget {
  const _AnalyticsTopBar({
    required this.snapshot,
    required this.activeSection,
    required this.onSection,
    required this.onRefresh,
    required this.onHelp,
  });

  final AnalyticsSnapshot snapshot;
  final String activeSection;
  final ValueChanged<String> onSection;
  final VoidCallback onRefresh;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 780;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [EcColors.emerald700, EcColors.emerald500],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: EcColors.emerald700.withValues(alpha: .18),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'EmergenC',
                            style: AnalyticsType.title.copyWith(
                              fontSize: 13,
                              letterSpacing: -.3,
                            ),
                          ),
                          if (!compact) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 1,
                              height: 12,
                              color: EcColors.border,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Cabadbaran City · LGU workspace',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AnalyticsType.micro.copyWith(fontSize: 9),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        compact
                            ? 'REPORTS & ANALYTICS'
                            : 'CITY DESK / REPORTS / ANALYTICS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AnalyticsType.micro.copyWith(
                          fontSize: 7.5,
                          letterSpacing: .7,
                          fontWeight: FontWeight.w700,
                          color: EcColors.mutedSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!compact) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.mint,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: EcColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: EcColors.emerald500,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Sample workspace',
                          style: AnalyticsType.micro.copyWith(
                            fontSize: 8.5,
                            color: EcColors.emerald800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
                AnalyticsIconAction(
                  icon: Icons.refresh_rounded,
                  onTap: onRefresh,
                  tooltip: 'Refresh sample snapshot',
                  background: Colors.white.withValues(alpha: .72),
                  size: 30,
                ),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  AnalyticsIconAction(
                    icon: Icons.help_outline_rounded,
                    onTap: onHelp,
                    tooltip: 'How to read this workspace',
                    background: Colors.white.withValues(alpha: .72),
                    size: 30,
                  ),
                ],
                const SizedBox(width: 7),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: EcColors.emerald800,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .55),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'LG',
                      style: AnalyticsType.microStrong.copyWith(
                        fontSize: 8,
                        color: Colors.white,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .64),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: EcColors.hairline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final section in const [
                            'Overview',
                            'Distribution',
                            'Response',
                            'Ownership',
                          ])
                            _TopSectionChip(
                              label: section,
                              selected: activeSection == section,
                              onTap: () => onSection(section),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    Container(
                      width: 1,
                      height: 18,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: EcColors.hairline,
                    ),
                    Text(
                      snapshot.period.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AnalyticsType.micro.copyWith(
                        fontSize: 8.5,
                        color: EcColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnalyticsPill(
                      label: 'DEMO',
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                      fontSize: 7.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopSectionChip extends StatelessWidget {
  const _TopSectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald700 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: EcColors.emerald700.withValues(alpha: .18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: selected ? EcColors.lime : EcColors.mutedSoft,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: AnalyticsType.micro.copyWith(
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : EcColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Method bar
// ---------------------------------------------------------------------------

class _AnalyticsMethodBar extends StatelessWidget {
  const _AnalyticsMethodBar({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      _MethodItem(
        icon: Icons.science_outlined,
        label: 'Source',
        value: 'Synthetic sample dataset',
        note: 'No real incident records',
      ),
      _MethodItem(
        icon: Icons.rule_rounded,
        label: 'Reconciliation',
        value:
            '${snapshot.resolved} + ${snapshot.open} + ${snapshot.falseReports} = ${snapshot.totalReports}',
        note: 'Report-level totals',
      ),
      _MethodItem(
        icon: Icons.sync_rounded,
        label: 'Refreshed',
        value: 'Nov 21, 2026 · 9:42 AM',
        note: 'Illustrative timestamp',
      ),
      _MethodItem(
        icon: Icons.straighten_rounded,
        label: 'Reading window',
        value: snapshot.period.label,
        note: snapshot.period.reportingCaveat,
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.mint.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 760) {
            return Wrap(
              spacing: 16,
              runSpacing: 11,
              children: [
                for (final item in items)
                  SizedBox(width: (constraints.maxWidth - 16) / 2, child: item),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    height: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: EcColors.borderStrong.withValues(alpha: .5),
                  ),
                Expanded(child: items[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MethodItem extends StatelessWidget {
  const _MethodItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
  });

  final IconData icon;
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: EcColors.emerald700),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: AnalyticsType.micro.copyWith(
                  fontSize: 7.5,
                  letterSpacing: .5,
                  fontWeight: FontWeight.w700,
                  color: EcColors.mutedSoft,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AnalyticsType.microStrong.copyWith(fontSize: 9.5),
              ),
              Text(
                note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AnalyticsType.micro.copyWith(
                  fontSize: 7.5,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Footer
// ---------------------------------------------------------------------------

class _AnalyticsFooter extends StatelessWidget {
  const _AnalyticsFooter({required this.onBackToTop});

  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final left = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: EcColors.emerald700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.shield_rounded,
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
                    'EmergenC · LGU Analytics',
                    style: AnalyticsType.microStrong.copyWith(fontSize: 9.5),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Sample design build. No real statistics, response times or partner numbers are claimed. Targets, reporting periods and exports are configured by the LGU.',
                    style: AnalyticsType.micro.copyWith(
                      fontSize: 8,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        final right = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnalyticsPill(
              label: 'Desktop-first 1440',
              color: EcColors.muted,
              soft: EcColors.bg,
              icon: Icons.desktop_windows_outlined,
              fontSize: 7.5,
            ),
            const SizedBox(width: 6),
            EcPressable(
              onTap: onBackToTop,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: EcColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_upward_rounded,
                      size: 10,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Back to top',
                      style: AnalyticsType.microStrong.copyWith(
                        fontSize: 7.5,
                        color: EcColors.emerald800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [left, const SizedBox(height: 9), right],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: left),
            const SizedBox(width: 16),
            right,
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Help dialog
// ---------------------------------------------------------------------------

Future<void> _showHelpDialog(BuildContext context, AnalyticsSnapshot snapshot) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: EcColors.hairline),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 610, maxHeight: 660),
          child: Padding(
            padding: const EdgeInsets.all(21),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AnalyticsIconTile(
                      icon: Icons.help_outline_rounded,
                      size: 36,
                      radius: 11,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How to read this workspace',
                            style: AnalyticsType.title.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'A sample Reports & Analytics surface for the LGU web workspace.',
                            style: AnalyticsType.caption.copyWith(
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnalyticsIconAction(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.pop(dialogContext),
                      background: EcColors.bg,
                      border: EcColors.hairline,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AnalyticsRuleLabel(label: 'Three rules of thumb'),
                        const SizedBox(height: 8),
                        const _HelpPoint(
                          number: '01',
                          icon: Icons.calendar_month_rounded,
                          title: 'Read every card against the period',
                          body: 'The reporting window is chosen in the hero and printed in every panel footer. Switching 7, 20 or 90 days changes the sample counts together — the page never mixes windows.',
                        ),
                        const SizedBox(height: 7),
                        _HelpPoint(
                          number: '02',
                          icon: Icons.rule_rounded,
                          title: 'Reconcile the parts before trusting a rate',
                          body:
                              '${snapshot.resolved} resolved + ${snapshot.open} open + ${snapshot.falseReports} false = ${snapshot.totalReports} reports. Acknowledgment is a separate lens: ${snapshot.acknowledged} acknowledged and ${snapshot.unacknowledged} awaiting a first touch.',
                        ),
                        const SizedBox(height: 7),
                        const _HelpPoint(
                          number: '03',
                          icon: Icons.lock_outline_rounded,
                          title: 'Treat the numbers as a design specimen',
                          body: 'No real records, personal data or live dispatch activity are used. Cluster names, barangays and offices come from the EmergenC sample world; targets and response windows would be configured by the LGU.',
                        ),
                        const SizedBox(height: 13),
                        const AnalyticsRuleLabel(label: 'Data dictionary'),
                        const SizedBox(height: 7),
                        _DictionaryRow(
                          term: 'Reports received',
                          meaning: 'All reports entered in the period, including duplicates before merge.',
                        ),
                        _DictionaryRow(
                          term: 'Acknowledged',
                          meaning: 'A human at the receiving desk has opened and accepted the report.',
                        ),
                        _DictionaryRow(
                          term: 'Resolved',
                          meaning: 'Closed with a verified outcome, not merely marked done.',
                        ),
                        _DictionaryRow(
                          term: 'False report',
                          meaning: 'Duplicate, prank or unverifiable after review. Excluded from resolution.',
                        ),
                        _DictionaryRow(
                          term: 'First touch',
                          meaning: 'Minutes from receipt to the first human acknowledgment.',
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: EcColors.amberSoft.withValues(alpha: .55),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: EcColors.amberLine.withValues(alpha: .6),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 13,
                                color: EcColors.amber800,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'This screen is independent and not wired into the LGU navigation. Export and detail actions are design placeholders.',
                                  style: AnalyticsType.micro.copyWith(
                                    fontSize: 8.5,
                                    height: 1.45,
                                    color: EcColors.amber800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _HelpPoint extends StatelessWidget {
  const _HelpPoint({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EcColors.bg.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 14, color: EcColors.emerald700),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      number,
                      style: AnalyticsType.numberSmall.copyWith(
                        fontSize: 10,
                        color: EcColors.emerald500,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        title,
                        style: AnalyticsType.bodyStrong.copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AnalyticsType.caption.copyWith(
                    fontSize: 9,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DictionaryRow extends StatelessWidget {
  const _DictionaryRow({required this.term, required this.meaning});

  final String term;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(
              term,
              style: AnalyticsType.microStrong.copyWith(fontSize: 9),
            ),
          ),
          Expanded(
            child: Text(
              meaning,
              style: AnalyticsType.micro.copyWith(fontSize: 8.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
