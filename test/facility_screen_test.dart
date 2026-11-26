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

  testWidgets('facility record builds, scrolls and reports outdated info', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('Cabadbaran District Hospital'), findsWidgets);
    expect(find.text('Verified by the LGU'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('What they can handle'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('What they can handle'), findsOneWidget);
    expect(find.text('Emergency'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('See something outdated?'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await settle(tester);
    expect(find.text('Where this came from'), findsOneWidget);
    expect(find.text('See something outdated?'), findsOneWidget);

    await tester.tap(find.text('Report'));
    await settle(tester);
    expect(find.text('Report outdated info'), findsOneWidget);
    expect(find.text('Send to City Health Office'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await settle(tester);
    expect(find.text('Report outdated info'), findsNothing);
  });
}
