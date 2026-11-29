import 'package:flutter/material.dart';

import '../../theme/ec_v2_tokens.dart';

/// A quiet, static paper wash for the citizen shell.
///
/// The current ambient orbs are removed here: the map, content and material
/// chrome should carry the depth. No animation means no reduced-motion
/// exception is needed.
class EcV2Ambient extends StatelessWidget {
  const EcV2Ambient({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF9FBF8),
              EcV2Colors.canvas,
              Color(0xFFEDF3EE),
            ],
            stops: [0, .48, 1],
          ),
        ),
      ),
    );
  }
}
