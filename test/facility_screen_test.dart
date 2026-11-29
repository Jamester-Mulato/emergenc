import 'package:emergenc/emergenc/citizen/care/care_data.dart';
import 'package:emergenc/emergenc/citizen/facility_screen.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget harness(EcAppState state) => EcScope(
    state: state,
    child: MaterialApp(
      theme: EcTheme.light,
      home: CareFacilityScreen(facility: CareData.facilities.first),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final error = tester.takeException();
    expect(error, isNull, reason: 'Unexpected build/layout error: $error');
  }

  testWidgets('facility record builds, scrolls and is honest about unknown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('Cabadbaran District Hospital'), findsWidgets);
    // The sample catalogue must not claim LGU verification.
    expect(find.text('Verified by the LGU'), findsNothing);
    expect(
      find.textContaining('Sample catalogue'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('What they can handle'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('What they can handle'), findsOneWidget);
    expect(find.text('Emergency room'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Where this came from'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await settle(tester);
    expect(find.text('Where this came from'), findsOneWidget);
    expect(find.text('Published facility record'), findsOneWidget);

    // EmergenC does not accept reports or requests. There is no report CTA.
    expect(find.text('See something outdated?'), findsNothing);
    expect(find.text('Report outdated info'), findsNothing);
  });
}
