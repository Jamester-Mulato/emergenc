import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_widgets.dart';
import 'admin_screens.dart';
import 'lgu_common.dart';
import 'lgu_command_center.dart';
import 'lgu_detail.dart';
import 'lgu_inbox.dart';

class LguShell extends StatelessWidget {
  const LguShell({super.key});

  static const _titles = <EcLguSection, String>{
    EcLguSection.inbox: 'Office Inbox',
    EcLguSection.detail: 'Report Detail',
    EcLguSection.eoc: 'Command Center',
    EcLguSection.disaster: 'Disaster Mode',
    EcLguSection.intake: 'Operator Intake',
    EcLguSection.offices: 'Offices & Contacts',
    EcLguSection.routing: 'Routing Matrix',
    EcLguSection.analytics: 'Reports & Analytics',
    EcLguSection.barangay: 'Barangay Lite',
    EcLguSection.access: 'Access & Privacy',
    EcLguSection.abuse: 'Abuse Log',
    EcLguSection.afterAction: 'After-Action Report',
    EcLguSection.settings: 'Settings',
    EcLguSection.integrations: 'Integrations & Data',
  };

  static const _subtitles = <EcLguSection, String>{
    EcLguSection.inbox: 'Operations · BFP Cabadbaran Fire Station',
    EcLguSection.detail: 'Operations · sample report',
    EcLguSection.eoc: 'All clusters · Cabadbaran City · EOC',
    EcLguSection.disaster: 'EOC · emergency operations',
    EcLguSection.intake: 'Operations · caller-assisted report',
    EcLguSection.offices: 'Manage · routing directory',
    EcLguSection.routing: 'Manage · incident type → office',
    EcLguSection.analytics: 'Insights · sample data',
    EcLguSection.barangay: 'Field · Brgy. Sanghan',
    EcLguSection.access: 'Manage · restricted-access rules',
    EcLguSection.abuse: 'Manage · repeat false reports',
    EcLguSection.afterAction: 'Insights · EMC-2408 · sample',
    EcLguSection.settings: 'Workspace · notifications & audit',
    EcLguSection.integrations: 'Workspace · channels & data',
  };

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 900;
        final compact = constraints.maxWidth < 1220;
        final sidebarWidth = compact ? 214.0 : 238.0;
        final content = Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [EcColors.canvas, Color(0xFFF7FAF7)],
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: KeyedSubtree(
              key: ValueKey(state.lguSection),
              child: _sectionFor(state),
            ),
          ),
        );

        if (narrow) {
          return Scaffold(
            backgroundColor: EcColors.canvas,
            drawer: Drawer(
              width: 286,
              backgroundColor: Colors.transparent,
              shape: const RoundedRectangleBorder(),
              child: _Sidebar(state: state, compact: true),
            ),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _MobileTopbar(state: state),
                  Expanded(child: content),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: EcColors.canvas,
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: sidebarWidth,
                  child: _Sidebar(state: state, compact: compact),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _Topbar(state: state, compact: compact),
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

  Widget _sectionFor(EcAppState state) {
    return switch (state.lguSection) {
      EcLguSection.inbox => const LguInboxScreen(),
      EcLguSection.detail => LguReportDetailScreen(
        report: state.selectedInbox ?? state.inboxReports.first,
      ),
      EcLguSection.eoc => const LguCommandCenterScreen(),
      EcLguSection.disaster => const LguDisasterScreen(),
      EcLguSection.intake => const LguIntakeScreen(),
      EcLguSection.offices => const LguOfficesScreen(),
      EcLguSection.routing => const LguRoutingScreen(),
      EcLguSection.analytics => const LguAnalyticsScreen(),
      EcLguSection.barangay => const LguBarangayScreen(),
      EcLguSection.access => const LguAccessScreen(),
      EcLguSection.abuse => const LguAbuseScreen(),
      EcLguSection.afterAction => const LguAfterActionScreen(),
      EcLguSection.settings => const LguSettingsScreen(),
      EcLguSection.integrations => const LguIntegrationsScreen(),
    };
  }

  static String titleFor(EcLguSection section) =>
      _titles[section] ?? 'Workspace';
  static String subtitleFor(EcLguSection section) =>
      _subtitles[section] ?? 'Operations';
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.state, required this.compact});
  final EcAppState state;
  final bool compact;

  static const _sections = <EcLguSection, (IconData, String)>{
    EcLguSection.inbox: (Icons.description_rounded, 'Office Inbox'),
    EcLguSection.eoc: (Icons.radar_rounded, 'Command Center'),
    EcLguSection.disaster: (Icons.crisis_alert_rounded, 'Disaster Mode'),
    EcLguSection.intake: (Icons.phone_in_talk_rounded, 'Operator Intake'),
    EcLguSection.offices: (Icons.account_balance_rounded, 'Offices & Contacts'),
    EcLguSection.routing: (Icons.alt_route_rounded, 'Routing Matrix'),
    EcLguSection.access: (Icons.lock_outline_rounded, 'Access & Privacy'),
    EcLguSection.abuse: (Icons.flag_rounded, 'Abuse Log'),
    EcLguSection.analytics: (Icons.insights_rounded, 'Reports & Analytics'),
    EcLguSection.afterAction: (Icons.fact_check_rounded, 'After-Action Report'),
    EcLguSection.barangay: (Icons.groups_rounded, 'Barangay Lite'),
    EcLguSection.settings: (Icons.tune_rounded, 'Settings'),
    EcLguSection.integrations: (Icons.layers_rounded, 'Integrations & Data'),
  };

  @override
  Widget build(BuildContext context) {
    final role = state.role;
    final (initials, name) = switch (role) {
      EcRole.bfp => ('RS', 'R. Santos'),
      EcRole.cswdo => ('JC', 'J. Cruz'),
      EcRole.eoc => ('ML', 'M. Lim'),
      EcRole.admin => ('AD', 'LGU Admin'),
      EcRole.barangay => ('PB', 'Brgy. Sanghan'),
    };

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF082F1D), Color(0xFF052114), Color(0xFF03160D)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: EcBrand(compact: true, onDark: true, showSubtitle: true),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .055),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white.withValues(alpha: .09)),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: EcColors.emerald500.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    size: 13,
                    color: EcColors.emerald300,
                  ),
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cabadbaran City',
                        style: TextStyle(
                          fontFamily: EcTheme.headingFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Agusan del Norte · pilot',
                        style: TextStyle(
                          fontFamily: EcTheme.bodyFamily,
                          fontSize: 8.5,
                          color: Color(0xFF83AE95),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 13,
                  color: Color(0xFF6E9C81),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _group(context, 'Operations', const [
                    EcLguSection.inbox,
                    EcLguSection.eoc,
                    EcLguSection.disaster,
                    EcLguSection.intake,
                  ]),
                  _group(context, 'Manage', const [
                    EcLguSection.offices,
                    EcLguSection.routing,
                    EcLguSection.access,
                    EcLguSection.abuse,
                  ]),
                  _group(context, 'Insights', const [
                    EcLguSection.analytics,
                    EcLguSection.afterAction,
                  ]),
                  _group(context, 'Field', const [EcLguSection.barangay]),
                  _group(context, 'Settings', const [
                    EcLguSection.settings,
                    EcLguSection.integrations,
                  ]),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: state.showCitizen,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.smartphone_rounded,
                            size: 14,
                            color: Color(0xFF7FE0A6),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Citizen app preview',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: EcTheme.bodyFamily,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFA8C8B5),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 11,
                            color: Colors.white.withValues(alpha: .4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Divider(color: Color(0x1AFFFFFF)),
          InkWell(
            onTap: () => _showAccountMenu(context),
            borderRadius: BorderRadius.circular(7),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF177748),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .16),
                      ),
                    ),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontFamily: EcTheme.buttonFamily,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFDFF4E7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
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
                            color: Color(0xFF83AE95),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.more_horiz_rounded,
                    size: 13,
                    color: Color(0xFF6E9C81),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 10,
                color: Color(0xFFD98A86),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'EmergenC supports 911; it does not replace it.',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 8.5,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: .44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'PREVIEW 0.2 · SAMPLE DATA',
            style: TextStyle(
              fontFamily: EcTheme.buttonFamily,
              fontSize: 7,
              letterSpacing: .7,
              color: Colors.white.withValues(alpha: .26),
            ),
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
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 8,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
                color: Color(0xFF649478),
              ),
            ),
          ),
          const SizedBox(height: 3),
          for (final section in sections) _item(context, section),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, EcLguSection section) {
    final selected = state.lguSection == section;
    final data = _sections[section]!;
    final badge = section == EcLguSection.inbox
        ? '${state.unacknowledgedCount}'
        : section == EcLguSection.disaster && state.disasterMode
        ? 'EOC'
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: selected
            ? EcColors.emerald500.withValues(alpha: .18)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {
            state.setLguSection(section);
            final scaffold = Scaffold.maybeOf(context);
            if (scaffold?.isDrawerOpen == true) {
              Navigator.of(context).pop();
            }
          },
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border(
                left: BorderSide(
                  color: selected
                      ? const Color(0xFF34D27B)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  data.$1,
                  size: 15,
                  color: selected
                      ? const Color(0xFF7FE0A6)
                      : const Color(0xFF79A88C),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    data.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? Colors.white : const Color(0xFFA8C8B5),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: badge == 'EOC'
                          ? EcColors.amber.withValues(alpha: .2)
                          : EcColors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontFamily: EcTheme.buttonFamily,
                        fontSize: 6.8,
                        fontWeight: FontWeight.w600,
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

  void _showAccountMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Workspace account', style: EcTheme.h2),
              const SizedBox(height: 3),
              Text(
                'Demo role: ${state.role.label}. Access is scoped to this office and cluster.',
                style: EcTheme.small,
              ),
              const SizedBox(height: 10),
              for (final role in EcRole.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    role == state.role
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 18,
                    color: role == state.role
                        ? EcColors.emerald700
                        : EcColors.muted,
                  ),
                  title: Text(role.label, style: EcTheme.smallStrong),
                  onTap: () {
                    state.setRole(role);
                    Navigator.pop(context);
                  },
                ),
              const Divider(),
              EcButton(
                label: 'Sign out (demo)',
                icon: Icons.logout_rounded,
                style: EcButtonStyle.secondary,
                height: 44,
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

class _MobileTopbar extends StatelessWidget {
  const _MobileTopbar({required this.state});

  final EcAppState state;

  @override
  Widget build(BuildContext context) {
    final title = LguShell.titleFor(state.lguSection);
    final subtitle = LguShell.subtitleFor(state.lguSection);
    final initials = switch (state.role) {
      EcRole.bfp => 'RS',
      EcRole.cswdo => 'JC',
      EcRole.eoc => 'ML',
      EcRole.admin => 'AD',
      EcRole.barangay => 'PB',
    };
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
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h3.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          EcIconButton(
            icon: Icons.phone_rounded,
            size: 36,
            danger: true,
            tooltip: 'Call 911',
            onTap: () => showCall911Dialog(context),
          ),
          const SizedBox(width: 6),
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: EcColors.emerald100,
              shape: BoxShape.circle,
            ),
            child: Text(
              initials,
              style: const TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: EcColors.emerald700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar({required this.state, required this.compact});
  final EcAppState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = LguShell.titleFor(state.lguSection);
    final subtitle = LguShell.subtitleFor(state.lguSection);
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: EcTheme.h3.copyWith(fontSize: 14)),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            LguSearchField(hint: 'Search reports', width: 200),
            const SizedBox(width: 7),
            const EcDemoChip(label: 'Demo data'),
            const SizedBox(width: 7),
          ],
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: EcColors.line),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 13,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 4),
                DropdownButtonHideUnderline(
                  child: DropdownButton<EcRole>(
                    value: state.role,
                    isDense: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 13,
                      color: EcColors.muted,
                    ),
                    style: TextStyle(
                      fontFamily: EcTheme.buttonFamily,
                      fontSize: 9.5,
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
          ),
          const SizedBox(width: 5),
          EcIconButton(
            icon: Icons.phone_rounded,
            size: 30,
            danger: true,
            tooltip: 'Call 911',
            onTap: () => showCall911Dialog(context),
          ),
          const SizedBox(width: 4),
          EcIconButton(
            icon: Icons.notifications_rounded,
            size: 30,
            tooltip: 'Notifications',
            onTap: () => ecSnack(
              context,
              'Notification centre is a design placeholder.',
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: EcColors.emerald100,
              shape: BoxShape.circle,
            ),
            child: Text(
              switch (state.role) {
                EcRole.bfp => 'RS',
                EcRole.cswdo => 'JC',
                EcRole.eoc => 'ML',
                EcRole.admin => 'AD',
                EcRole.barangay => 'PB',
              },
              style: const TextStyle(
                fontFamily: EcTheme.buttonFamily,
                fontSize: 7.5,
                fontWeight: FontWeight.w600,
                color: EcColors.emerald700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
