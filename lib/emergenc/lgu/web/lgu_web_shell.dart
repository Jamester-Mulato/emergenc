import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import 'command/lgu_web_command.dart';
import 'inbox/lgu_web_inbox.dart';
import 'lgu_web_kit.dart';
import 'analytics/lgu_web_analytics.dart';
import 'sections/lgu_web_after_action.dart';
import 'sections/lgu_web_desks.dart';
import 'sections/lgu_web_disaster.dart';
import 'sections/lgu_web_intake.dart';
import 'sections/lgu_web_settings.dart';

/// The LGU website chrome. Independent from the citizen app's bottom-nav
/// mobile frame: a desktop operations shell with grouped navigation,
/// global search, role switch, live status and a mobile drawer.
class LguWebsiteShell extends StatelessWidget {
  const LguWebsiteShell({super.key});

  // Curated navigation. Each destination owns one job; the legacy deep-link
  // sections (detail, intake, routing, access, abuse, barangay, integrations)
  // resolve into the screen that owns that work instead of getting their own
  // sidebar entry.
  static const _groups = <String, List<EcLguSection>>{
    'Operations': [EcLguSection.eoc, EcLguSection.inbox, EcLguSection.disaster],
    'Command': [EcLguSection.offices],
    'Insights': [EcLguSection.analytics, EcLguSection.afterAction],
    'Workspace': [EcLguSection.settings],
  };

  static const _icons = <EcLguSection, IconData>{
    EcLguSection.eoc: Icons.radar_rounded,
    EcLguSection.inbox: Icons.inbox_rounded,
    EcLguSection.disaster: Icons.crisis_alert_rounded,
    EcLguSection.intake: Icons.phone_in_talk_rounded,
    EcLguSection.detail: Icons.description_rounded,
    EcLguSection.offices: Icons.account_balance_rounded,
    EcLguSection.routing: Icons.alt_route_rounded,
    EcLguSection.access: Icons.lock_outline_rounded,
    EcLguSection.abuse: Icons.flag_rounded,
    EcLguSection.analytics: Icons.insights_rounded,
    EcLguSection.afterAction: Icons.fact_check_rounded,
    EcLguSection.barangay: Icons.groups_rounded,
    EcLguSection.settings: Icons.tune_rounded,
    EcLguSection.integrations: Icons.layers_rounded,
  };

  static const _labels = <EcLguSection, String>{
    EcLguSection.eoc: 'Command Center',
    EcLguSection.inbox: 'Reports',
    EcLguSection.disaster: 'Crisis Mode',
    EcLguSection.intake: 'Reports',
    EcLguSection.detail: 'Reports',
    EcLguSection.offices: 'Offices & Routing',
    EcLguSection.routing: 'Offices & Routing',
    EcLguSection.access: 'Settings',
    EcLguSection.abuse: 'Reports',
    EcLguSection.analytics: 'Analytics',
    EcLguSection.afterAction: 'After-Action',
    EcLguSection.barangay: 'Reports',
    EcLguSection.settings: 'Settings',
    EcLguSection.integrations: 'Settings',
  };

  /// The header title for a section. Legacy deep links show the title of the
  /// screen that actually opens.
  static String titleFor(EcLguSection section) {
    final title = _labels[section] ?? 'Workspace';
    if (section == EcLguSection.afterAction) return 'After-Action';
    return title;
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        final content = _LguWebContent(section: state.lguSection, state: state);
        if (narrow) {
          return Scaffold(
            backgroundColor: EcColors.bg,
            drawer: Drawer(
              width: 292,
              backgroundColor: Colors.transparent,
              shape: const RoundedRectangleBorder(),
              child: _LguWebSidebar(state: state, compact: true),
            ),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _LguWebMobileBar(state: state),
                  Expanded(child: content),
                ],
              ),
            ),
          );
        }
        return Scaffold(
          backgroundColor: EcColors.bg,
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: 262,
                  child: _LguWebSidebar(state: state, compact: false),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _LguWebTopbar(state: state),
                      Expanded(child: content),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LguWebContent extends StatelessWidget {
  const _LguWebContent({required this.section, required this.state});

  final EcLguSection section;
  final EcAppState state;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _LguWebBackdrop(),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          child: KeyedSubtree(
            key: ValueKey(section),
            child: _sectionFor(state),
          ),
        ),
      ],
    );
  }

  Widget _sectionFor(EcAppState state) {
    // Seven destinations, each with one job. Legacy deep links resolve into
    // the screen that owns that work instead of duplicating a sidebar entry.
    return switch (state.lguSection) {
      EcLguSection.eoc => const LguWebCommandCenterScreen(),
      EcLguSection.disaster => const LguWebDisasterScreen(),
      EcLguSection.intake => const LguWebIntakeScreen(),
      EcLguSection.offices || EcLguSection.routing => const LguWebDesksScreen(),
      EcLguSection.analytics => const LguWebAnalyticsScreen(),
      EcLguSection.afterAction => const LguWebAfterActionScreen(),
      EcLguSection.settings ||
      EcLguSection.access ||
      EcLguSection.integrations => const LguWebSettingsScreen(),
      EcLguSection.inbox ||
      EcLguSection.detail ||
      EcLguSection.abuse ||
      EcLguSection.barangay => const LguWebInboxScreen(),
    };
  }
}

class _LguWebBackdrop extends StatelessWidget {
  const _LguWebBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F9F5), Color(0xFFF8FCF9), Color(0xFFEAF6EE)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -140,
            top: -160,
            child: _orb(420, EcColors.emerald300, .12),
          ),
          Positioned(
            left: 260,
            bottom: -220,
            child: _orb(540, EcColors.lime, .07),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, Color color, double alpha) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _LguWebSidebar extends StatelessWidget {
  const _LguWebSidebar({required this.state, required this.compact});

  final EcAppState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final role = state.role;
    final initials = switch (role) {
      EcRole.bfp => 'RS',
      EcRole.cswdo => 'JC',
      EcRole.eoc => 'ML',
      EcRole.admin => 'AD',
      EcRole.barangay => 'PB',
    };
    final name = switch (role) {
      EcRole.bfp => 'R. Santos',
      EcRole.cswdo => 'J. Cruz',
      EcRole.eoc => 'M. Lim',
      EcRole.admin => 'LGU Admin',
      EcRole.barangay => 'Brgy. Sanghan',
    };
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF073823), Color(0xFF052A19), Color(0xFF03170D)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              const EcBrand(compact: true, onDark: true, showSubtitle: true),
              const Spacer(),
              if (compact)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Colors.white70,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: .10)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: EcColors.emerald500.withValues(alpha: .22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    size: 17,
                    color: EcColors.emerald300,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cabadbaran City',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: EcTheme.headingFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Agusan del Norte · pilot',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 9,
                          color: Color(0xFF8FB8A2),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 15,
                  color: Color(0xFF6E9C81),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in LguWebsiteShell._groups.entries)
                    _group(context, entry.key, entry.value),
                  const SizedBox(height: 8),
                  _citizenLink(context),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _liveStatus(),
          const SizedBox(height: 8),
          _account(context, initials, name, role),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 12,
                color: Color(0xFFD98A86),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'EmergenC supports 911; it does not replace it. Sample data only.',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 8.5,
                    height: 1.45,
                    color: Colors.white.withValues(alpha: .46),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _group(
    BuildContext context,
    String label,
    List<EcLguSection> sections,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Colors.white.withValues(alpha: .34),
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final section in sections) _item(context, section),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, EcLguSection section) {
    final selected = state.lguSection == section;
    final icon = LguWebsiteShell._icons[section]!;
    final label = LguWebsiteShell._labels[section]!;
    final badge = section == EcLguSection.inbox
        ? '${state.unacknowledgedCount}'
        : section == EcLguSection.disaster && state.disasterMode
        ? 'EOC'
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected
            ? EcColors.emerald500.withValues(alpha: .20)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            state.setLguSection(section);
            final scaffold = Scaffold.maybeOf(context);
            if (scaffold?.isDrawerOpen == true) Navigator.of(context).pop();
          },
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border(
                left: BorderSide(
                  color: selected ? EcColors.lime : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? const Color(0xFFA8F0C5)
                      : const Color(0xFF7FA88F),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Colors.white : const Color(0xFFB3CCBD),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badge == 'EOC'
                          ? EcColors.amber.withValues(alpha: .22)
                          : EcColors.red,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontFamily: EcTheme.buttonFamily,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: badge == 'EOC'
                            ? const Color(0xFFF5C56F)
                            : Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _citizenLink(BuildContext context) {
    return InkWell(
      onTap: state.showCitizen,
      borderRadius: BorderRadius.circular(9),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        child: Row(
          children: [
            const Icon(
              Icons.smartphone_rounded,
              size: 16,
              color: Color(0xFF7FE0A6),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Citizen app',
                style: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB3CCBD),
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 13,
              color: Colors.white.withValues(alpha: .35),
            ),
          ],
        ),
      ),
    );
  }

  Widget _liveStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withValues(alpha: .09)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: EcColors.lime,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          const Expanded(
            child: Text(
              'Live sample workspace',
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB3CCBD),
              ),
            ),
          ),
          Text(
            'DEMO',
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 7,
              letterSpacing: .7,
              fontWeight: FontWeight.w800,
              color: Colors.white.withValues(alpha: .45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _account(
    BuildContext context,
    String initials,
    String name,
    EcRole role,
  ) {
    return InkWell(
      onTap: () => _accountSheet(context, role),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF177748),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .18)),
              ),
              child: Text(
                initials,
                style: const TextStyle(
                  fontFamily: EcTheme.buttonFamily,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDFF4E7),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: EcTheme.headingFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    role.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 8.5,
                      color: Color(0xFF8FB8A2),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.more_horiz_rounded,
              size: 15,
              color: Color(0xFF6E9C81),
            ),
          ],
        ),
      ),
    );
  }

  void _accountSheet(BuildContext context, EcRole role) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EcColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Workspace account', style: EcTheme.h2),
              const SizedBox(height: 4),
              Text(
                'Demo role: ${role.label}. Access is scoped to this office and cluster.',
                style: EcTheme.small,
              ),
              const SizedBox(height: 10),
              EcButton(
                label: 'Sign out (demo)',
                icon: Icons.logout_rounded,
                style: EcButtonStyle.secondary,
                height: 46,
                onPressed: () {
                  Navigator.pop(context);
                  state.signOutLgu();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LguWebTopbar extends StatelessWidget {
  const _LguWebTopbar({required this.state});

  final EcAppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .86),
        border: const Border(bottom: BorderSide(color: EcColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'LGU / ${LguWebsiteShell.titleFor(state.lguSection)}',
                  style: EcTheme.eyebrow.copyWith(fontSize: 8.5),
                ),
                const SizedBox(height: 3),
                Text(
                  LguWebsiteShell.titleFor(state.lguSection),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h2.copyWith(fontSize: 21),
                ),
              ],
            ),
          ),
          Container(
            width: 260,
            height: 40,
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: EcColors.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    style: EcTheme.body.copyWith(fontSize: 11.5),
                    decoration: const InputDecoration(
                      hintText: 'Search cases, offices, people',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                LguWebChip(
                  label: 'DEMO',
                  color: EcColors.amber800,
                  soft: EcColors.amberSoft,
                  fontSize: 7,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _roleDropdown(context),
          const SizedBox(width: 8),
          EcIconButton(
            icon: Icons.phone_rounded,
            size: 38,
            danger: true,
            tooltip: 'Call 911',
            onTap: () => showCall911Dialog(context),
          ),
          const SizedBox(width: 6),
          EcIconButton(
            icon: Icons.notifications_rounded,
            size: 38,
            tooltip: 'Notifications',
            onTap: () => ecSnack(
              context,
              'Notification centre is a design placeholder.',
            ),
          ),
          const SizedBox(width: 8),
          const EcAvatar(label: 'RS', size: 34),
        ],
      ),
    );
  }

  Widget _roleDropdown(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_outline_rounded,
            size: 15,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 4),
          DropdownButtonHideUnderline(
            child: DropdownButton<EcRole>(
              value: state.role,
              isDense: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: EcColors.muted,
              ),
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: EcColors.ink2,
              ),
              items: [
                for (final role in EcRole.values)
                  DropdownMenuItem(value: role, child: Text(role.label)),
              ],
              onChanged: (role) {
                if (role != null) state.setRole(role);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LguWebMobileBar extends StatelessWidget {
  const _LguWebMobileBar({required this.state});

  final EcAppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        children: [
          Material(
            color: EcColors.canvasAlt,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Scaffold.of(context).openDrawer(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.menu_rounded, size: 21, color: EcColors.ink2),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  LguWebsiteShell.titleFor(state.lguSection),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h3.copyWith(fontSize: 14),
                ),
                Text(
                  'LGU workspace · sample data',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          EcIconButton(
            icon: Icons.phone_rounded,
            size: 36,
            danger: true,
            tooltip: 'Call 911',
            onTap: () => showCall911Dialog(context),
          ),
          const SizedBox(width: 5),
          const EcAvatar(label: 'RS', size: 32),
        ],
      ),
    );
  }
}
