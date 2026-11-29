import 'package:emergenc/emergenc/widgets/ec_kit.dart';
import 'package:emergenc/emergenc/widgets/v2/ec_v2_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('v2 nav shows Care, Map, Saved and You, and raises SOS', (
    tester,
  ) async {
    var changed = -1;
    var sos = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EcV2BottomNav(
            index: 0,
            onChanged: (i) => changed = i,
            onSos: () => sos = true,
            destinations: const [
              EcNavDestination(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Care',
              ),
              EcNavDestination(
                icon: Icons.map_outlined,
                activeIcon: Icons.map_rounded,
                label: 'Map',
              ),
              EcNavDestination(
                icon: Icons.favorite_border_rounded,
                activeIcon: Icons.favorite_rounded,
                label: 'Saved',
              ),
              EcNavDestination(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'You',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Care'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);

    await tester.tap(find.text('You'));
    expect(changed, 3);

    await tester.tap(find.text('SOS'));
    expect(sos, isTrue);
  });
}
