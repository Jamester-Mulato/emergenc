import 'package:emergenc/emergenc/citizen/map/map_carousel.dart';
import 'package:emergenc/emergenc/citizen/map_screen.dart';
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
      home: const Scaffold(body: CitizenMapScreen()),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final error = tester.takeException();
    expect(error, isNull, reason: 'Unexpected build/layout error: $error');
  }

  testWidgets('care map filters, carousel and sheet build cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('Care map'), findsOneWidget);
    expect(find.text('Verified care'), findsOneWidget);
    expect(
      tester.getRect(find.byType(CareMapCarousel)).bottom,
      closeTo(844 - 92, .1),
    );

    await tester.tap(find.text('Hide'));
    await settle(tester);
    expect(find.textContaining('Show '), findsOneWidget);

    await tester.tap(find.textContaining('Show '));
    await settle(tester);
    expect(find.text('Verified care'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune_rounded).first);
    await settle(tester);
    expect(find.text('Map filters'), findsOneWidget);
    expect(find.text('Verified facilities only'), findsOneWidget);
    expect(find.text('5 km'), findsWidgets);
    await tester.tap(find.text('Hospitals'));
    await settle(tester);

    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -300),
    );
    await settle(tester);
    expect(find.text('Sort by nearest first'), findsOneWidget);

    await tester.tap(find.textContaining('Apply'));
    await settle(tester);
    expect(find.text('Map filters'), findsNothing);

    await tester.enterText(find.byType(TextField), 'gamot');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Interpreted as pharmacy care'), findsOneWidget);
    expect(find.text('Verified care'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await settle(tester);
    expect(find.text('Interpreted as pharmacy care'), findsNothing);
    expect(find.byType(CareMapCarousel), findsOneWidget);
  });
}
