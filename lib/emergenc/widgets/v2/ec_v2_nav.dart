import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/ec_v2_tokens.dart';
import '../ec_kit.dart' show EcNavDestination;
import 'ec_v2_motion.dart';

/// Civic Calm navigation: one floating material pill, four jobs and SOS.
///
/// The chrome is the only blurred surface in the shell. Screens keep opaque
/// reading surfaces so text never sits on another translucent layer.
class EcV2BottomNav extends StatelessWidget {
  const EcV2BottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    required this.onSos,
    required this.destinations,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onSos;
  final List<EcNavDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final items = <Widget>[];
    for (var i = 0; i < destinations.length; i++) {
      if (i == 2) items.add(_EcV2SosItem(onTap: onSos));
      items.add(
        Expanded(
          child: _EcV2NavItem(
            destination: destinations[i],
            selected: index == i,
            onTap: () => onChanged(i),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + bottom),
      child: RepaintBoundary(
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            boxShadow: EcV2Shadows.floating,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 68,
                decoration: BoxDecoration(
                  color: EcV2Colors.white72,
                  border: Border.all(color: EcV2Colors.white88),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EcV2NavItem extends StatelessWidget {
  const _EcV2NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final EcNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcV2Pressable(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: EcV2Motion.standard,
                curve: const EcV2SpringCurve(ratio: .9),
                width: selected ? 46 : 36,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? EcV2Colors.emeraldSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(EcV2Radius.pill),
                ),
                child: Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 21,
                  color: selected ? EcV2Colors.emerald : EcV2Colors.muted,
                ),
              ),
              if (destination.badge > 0)
                Positioned(
                  right: selected ? 5 : 1,
                  top: -3,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 15),
                    height: 15,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: EcV2Colors.red,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        destination.badge > 9 ? '9+' : '${destination.badge}',
                        style: EcV2Type.label.copyWith(
                          fontSize: 10,
                          height: 1,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: EcV2Motion.fast,
            style: EcV2Type.label.copyWith(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? EcV2Colors.emerald : EcV2Colors.muted,
            ),
            child: Text(destination.label),
          ),
        ],
      ),
    );
  }
}

class _EcV2SosItem extends StatelessWidget {
  const _EcV2SosItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      child: EcV2Pressable(
        onTap: onTap,
        scale: .94,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: -12,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.32, -0.44),
                    radius: .95,
                    colors: [
                      Color(0xFFF04438),
                      Color(0xFFD92D20),
                      Color(0xFFB42318),
                    ],
                    stops: [0, .6, 1],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: EcV2Colors.red.withValues(alpha: .36),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: .22),
                      blurRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.phone_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 5,
              child: Text(
                'SOS',
                textAlign: TextAlign.center,
                style: EcV2Type.label.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: EcV2Colors.red,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
