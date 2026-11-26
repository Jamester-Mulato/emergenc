import 'package:emergenc/emergenc/citizen/saved_screen.dart';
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
      home: const Scaffold(body: CitizenSavedScreen()),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final error = tester.takeException();
    expect(error, isNull, reason: 'Unexpected build/layout error: $error');
  }

  testWidgets('saved tab builds, filters, opens guides and adds a contact', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Facilities'), findsWidgets);
    expect(find.text('Cabadbaran District Hospital'), findsWidgets);

    await tester.tap(find.text('Open now').first);
    await settle(tester);
    expect(find.textContaining('shown'), findsOneWidget);

    await tester.tap(find.text('Guides').last);
    await settle(tester);
    expect(find.text('Severe bleeding'), findsOneWidget);
    await tester.tap(find.text('Severe bleeding'));
    await settle(tester);
    expect(
      find.text('Press hard on the wound with a clean cloth.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Contacts').last);
    await settle(tester);
    expect(find.text('911'), findsWidgets);
    expect(find.text('Add a personal contact'), findsOneWidget);

    await tester.tap(find.text('Add a personal contact'));
    await settle(tester);
    expect(find.text('Add personal contact'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Maya');
    await tester.enterText(fields.at(1), '+63 900 000 0000');
    await tester.tap(find.text('Add contact'));
    await settle(tester);
    expect(find.text('Maya'), findsOneWidget);
    expect(state.personalContacts.length, 1);
  });
}
