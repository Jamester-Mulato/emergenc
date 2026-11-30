import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart';
import 'assistance/assistance_screen.dart';
import 'facilities/facilities_screen.dart';
import 'lgu_controller.dart';
import 'lgu_login.dart';
import 'models/lgu_models.dart';
import 'settings/settings_screen.dart';

class LguSurface extends StatelessWidget {
  const LguSurface({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    if (controller.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!controller.signedIn) return const LguLoginScreen();
    return const LguWebsiteShell();
  }
}

class LguWebsiteShell extends StatelessWidget {
  const LguWebsiteShell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 980;
          final body = _Body(controller: controller);
          if (narrow) {
            return Scaffold(
              backgroundColor: EcColors.bg,
              drawer: Drawer(
                width: 280,
                backgroundColor: Colors.transparent,
                shape: const RoundedRectangleBorder(),
                child: _Sidebar(controller: controller, compact: true),
              ),
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _MobileBar(controller: controller),
                    Expanded(child: body),
                  ],
                ),
              ),
            );
          }
          return SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: 250,
                  child: _Sidebar(controller: controller, compact: false),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _Topbar(controller: controller),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.controller});

  final LguController controller;

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    if (controller.isOperator) {
      screen = const FacilitiesScreen(operatorMode: true);
    } else {
      screen = switch (controller.section) {
        LguSection.facilities => const FacilitiesScreen(),
        LguSection.assistance => const AssistanceScreen(),
        LguSection.settings => const SettingsScreen(),
      };
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        const _Backdrop(),
        Column(
          children: [
            if (controller.busy) const LinearProgressIndicator(minHeight: 2),
            if (controller.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: EcBanner(
                  kind: EcBannerKind.danger,
                  icon: Icons.error_outline_rounded,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.error!,
                          style: EcTheme.small,
                        ),
                      ),
                      TextButton(
                        onPressed: controller.refresh,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            if (controller.banner != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: EcBanner(
                  kind: EcBannerKind.green,
                  icon: Icons.check_circle_outline_rounded,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.banner!,
                          style: EcTheme.small,
                        ),
                      ),
                      IconButton(
                        onPressed: controller.clearBanner,
                        icon: const Icon(Icons.close_rounded, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(
                    '${controller.section}-${controller.isOperator}',
                  ),
                  child: screen,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F9F5), Color(0xFFF8FCF9), Color(0xFFEAF6EE)],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.controller, required this.compact});

  final LguController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final user = controller.user;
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (controller.isOperator)
                    _item(
                      context,
                      LguSection.facilities,
                      label: 'My facility',
                      icon: Icons.local_hospital_rounded,
                    )
                  else ...[
                    _item(
                      context,
                      LguSection.facilities,
                      icon: Icons.local_hospital_rounded,
                    ),
                    _item(
                      context,
                      LguSection.assistance,
                      icon: Icons.volunteer_activism_rounded,
                    ),
                    _item(
                      context,
                      LguSection.settings,
                      icon: Icons.tune_rounded,
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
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
                  decoration: BoxDecoration(
                    color: controller.isDemo
                        ? EcColors.amberSoft
                        : EcColors.lime,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    controller.isDemo
                        ? 'Local demo — not live'
                        : 'Connected to Supabase',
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
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => controller.signOut(),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
              child: Row(
                children: [
                  EcAvatar(
                    label: _initials(user?.fullName ?? 'LGU'),
                    size: 34,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'LGU officer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: EcTheme.headingFamily,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.role.label ?? '',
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
                    Icons.logout_rounded,
                    size: 15,
                    color: Color(0xFF6E9C81),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    LguSection section, {
    String? label,
    required IconData icon,
  }) {
    final selected = controller.isOperator || controller.section == section;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected
            ? EcColors.emerald500.withValues(alpha: .20)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (controller.isOperator) return;
            controller.setSection(section);
            final scaffold = Scaffold.maybeOf(context);
            if (scaffold?.isDrawerOpen == true) Navigator.of(context).pop();
          },
          child: Container(
            height: 40,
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
                    label ?? section.label,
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
}

class _Topbar extends StatelessWidget {
  const _Topbar({required this.controller});

  final LguController controller;

  @override
  Widget build(BuildContext context) {
    final title = controller.isOperator
        ? 'My facility'
        : controller.section.label;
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
                Text('LGU / $title', style: EcTheme.eyebrow.copyWith(fontSize: 8.5)),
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
          EcPill(
            label: controller.isDemo ? 'Local demo' : 'Live',
            color: controller.isDemo ? EcColors.amber800 : EcColors.emerald700,
            soft: controller.isDemo ? EcColors.amberSoft : EcColors.mint,
            icon: controller.isDemo ? Icons.science_outlined : Icons.cloud_done,
          ),
          const SizedBox(width: 10),
          EcIconButton(
            icon: Icons.refresh_rounded,
            size: 38,
            tooltip: 'Refresh',
            onTap: controller.busy ? null : controller.refresh,
          ),
          const SizedBox(width: 6),
          EcAvatar(label: _initials(controller.user?.fullName ?? 'LGU'), size: 34),
        ],
      ),
    );
  }
}

class _MobileBar extends StatelessWidget {
  const _MobileBar({required this.controller});

  final LguController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 10),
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
                  controller.isOperator
                      ? 'My facility'
                      : controller.section.label,
                  style: EcTheme.h3.copyWith(fontSize: 14),
                ),
                Text(
                  controller.isDemo ? 'Local demo' : 'Supabase',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          EcAvatar(label: _initials(controller.user?.fullName ?? 'LGU'), size: 32),
        ],
      ),
    );
  }
}

String _initials(String value) {
  final parts = value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return 'LGU';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
