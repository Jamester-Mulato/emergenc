import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../widgets/ec_kit.dart';
import '../widgets/v2/ec_v2_ambient.dart';
import '../widgets/v2/ec_v2_nav.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
import 'sos_screen.dart';

class CitizenShell extends StatelessWidget {
  const CitizenShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const EcV2Ambient(),
          Scaffold(
            extendBody: true,
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.transparent,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: RefreshIndicator(
                  color: EcColors.emerald700,
                  backgroundColor: EcColors.surface,
                  displacement: 34,
                  onRefresh: () async {
                    EcHaptics.tap();
                    await Future<void>.delayed(
                      const Duration(milliseconds: 650),
                    );
                  },
                  child: EcTabStage(
                    index: state.citizenTab,
                    children: const [
                      CitizenHomeScreen(),
                      CitizenMapScreen(),
                      CitizenSavedScreen(),
                      CitizenProfileScreen(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Only the pill paints above the screens. No bottomNavigationBar
          // slot, no full-width rectangle behind it.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: EcV2BottomNav(
              index: state.citizenTab,
              onChanged: state.setCitizenTab,
              onSos: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SosScreen()),
              ),
              destinations: [
                const EcNavDestination(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Care',
                ),
                const EcNavDestination(
                  icon: Icons.map_outlined,
                  activeIcon: Icons.map_rounded,
                  label: 'Map',
                ),
                EcNavDestination(
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: 'Saved',
                  badge: state.savedFacilityIds.length,
                ),
                const EcNavDestination(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'You',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
