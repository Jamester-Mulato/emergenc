import 'package:flutter/material.dart';

import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../widgets/ec_headers.dart';
import '../../widgets/ec_kit.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.state,
    required this.onAlerts,
    required this.onProfile,
  });

  final EcAppState state;
  final VoidCallback onAlerts;
  final VoidCallback onProfile;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return EcScreenHeader(
      leading: EcPressable(
        onTap: onProfile,
        child: EcAvatar(
          label: state.profileInitials,
          size: 48,
          badge: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: state.offline ? EcColors.amber800 : EcColors.emerald500,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ),
      eyebrow: 'Cabadbaran City',
      title: _greeting,
      subtitle: 'Verified care near you',
      actions: [
        EcIconCircleButton(
          icon: Icons.notifications_none_rounded,
          badgeCount: 2,
          onTap: onAlerts,
        ),
      ],
    );
  }
}
