import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart'
    show ecSnack, showCall911Dialog, EcBrand, EcButton, EcButtonStyle,
        EcIconButton;
import 'assistance/lgu_web_assistance.dart';
import 'facilities/lgu_web_facilities.dart';
import 'lgu_web_kit.dart';
import 'operator/lgu_operator_screen.dart';
import 'sections/lgu_web_settings.dart';

/// The LGU verifier shell. Three destinations for the City Health Office, and
/// a single scoped workspace for a facility operator. It is not a command
/// centre and it carries no incident or dispatch surface.
class LguWebsiteShell extends StatelessWidget {
  const LguWebsiteShell({super.key});

  static const _sections = <EcLguSection>[
    EcLguSection.facilities,
    EcLguSection.assistance,
    EcLguSection.settings,
  ];

  static const _icons = <EcLguSection, IconData>{
    EcLguSection.facilities: Icons.local_hospital_rounded,
    EcLguSection.assistance: Icons.volunteer_activism_rounded,
    EcLguSection.settings: Icons.tune_rounded,
  };

  static const _labels = <EcLguSection, String>{
    EcLguSection.facilities: 'Facilities',
    EcLguSection.assistance: 'Assistance',
    EcLguSection.settings: 'Settings',
  };

  static String titleFor(EcLguSection section) => _labels[section] ?? 'Workspace';

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        final content = _LguWebContent(state: state);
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
                  width: 250,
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
  const _LguWebContent({required this.state});

  final EcAppState state;

  @override
  Widget build(BuildContext context) {
    final operator = state.role == EcLguRole.facilityOperator;
    final body = operator
        ? const LguOperatorScreen()
        : switch (state.lguSection) {
            EcLguSection.facilities => const LguWebFacilitiesScreen(),
            EcLguSection.assistance => const LguWebAssistanceScreen(),
            EcLguSection.settings => const LguWebSettingsScreen(),
          };
    return Stack(
      fit: StackFit.expand,
      children: [
        const _LguWebBackdrop(),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          child: KeyedSubtree(
            key: ValueKey('${state.role}-${state.lguSection}'),
            child: body,
          ),
        ),
      ],
    );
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
    final operator = state.role == EcLguRole.facilityOperator;
    final initials = operator ? 'OP' : 'CH';
    final name = operator ? 'Facility operator' : 'City Health Office';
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
                        'City Health Office',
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (operator)
                    _item(context, EcLguSection.facilities, label: 'My facility')
                  else
                    for (final section in LguWebsiteShell._sections)
                      _item(context, section),
                  const SizedBox(height: 8),
                  _citizenLink(context),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _liveStatus(),
          const SizedBox(height: 8),
          _account(context, initials, name),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 12,
                color: Color(0xFF8FB8A2),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'EmergenC publishes verified information and directions. '
                  'It does not receive requests, dispatch or track responders. '
                  '911 remains the emergency line.',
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

  Widget _item(
    BuildContext context,
    EcLguSection section, {
    String? label,
  }) {
    final selected =
        state.lguSection == section || state.role == EcLguRole.facilityOperator;
    final icon = LguWebsiteShell._icons[section]!;
    final text = label ?? LguWebsiteShell._labels[section]!;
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
            if (state.role == EcLguRole.facilityOperator) return;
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
                    text,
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
          Expanded(
            child: Text(
              healthcareRepository.isSampleData
                  ? 'Sample data — not connected'
                  : 'Connected to the published catalogue',
              style: const TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB3CCBD),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _account(BuildContext context, String initials, String name) {
    return InkWell(
      onTap: () => _accountSheet(context),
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
                    state.role.label,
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

  void _accountSheet(BuildContext context) {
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
                '${state.role.label}. Access is scoped to this workspace: '
                '${state.role == EcLguRole.facilityOperator ? 'one facility only' : 'all published facilities and programmes'}.',
                style: EcTheme.small,
              ),
              const SizedBox(height: 10),
              EcButton(
                label: 'Sign out',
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
    final operator = state.role == EcLguRole.facilityOperator;
    final title = operator
        ? 'My facility'
        : LguWebsiteShell.titleFor(state.lguSection);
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
                  'LGU / $title',
                  style: EcTheme.eyebrow.copyWith(fontSize: 8.5),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h2.copyWith(fontSize: 21),
                ),
              ],
            ),
          ),
          Container(
            width: 280,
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
                      hintText: 'Search facilities or programmes',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(width: 12),
          LguWebChip(
            label: operator ? 'Operator' : 'CHO officer',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            icon: operator
                ? Icons.badge_outlined
                : Icons.account_balance_outlined,
          ),
          const SizedBox(width: 10),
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
          EcAvatar(label: operator ? 'OP' : 'CH', size: 34),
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
    final operator = state.role == EcLguRole.facilityOperator;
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
                  operator
                      ? 'My facility'
                      : LguWebsiteShell.titleFor(state.lguSection),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h3.copyWith(fontSize: 14),
                ),
                Text(
                  'LGU verifier · sample data',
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
          EcAvatar(label: operator ? 'OP' : 'CH', size: 32),
        ],
      ),
    );
  }
}
