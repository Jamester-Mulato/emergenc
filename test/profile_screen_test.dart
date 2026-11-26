import 'package:emergenc/emergenc/citizen/profile_screen.dart';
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
          home: const Scaffold(body: CitizenProfileScreen()),
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final error = tester.takeException();
    expect(error, isNull, reason: 'Unexpected build/layout error: $error');
  }

  testWidgets('profile builds emergency identity, ICE and assistance readiness', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Emergency actions'), findsOneWidget);
    expect(find.text('Medical ID'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('People to call'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('People to call'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Benefits & coverage'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('Benefits & coverage'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Offline care pack'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('Offline care pack'), findsOneWidget);

    await tester.tap(find.text('Save offline pack'));
    await settle(tester);
    expect(state.offlinePackSavedAt, isNotNull);

    await tester.scrollUntilVisible(
      find.text('Call the right desk'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('Call the right desk'), findsOneWidget);
  });

  testWidgets('profile can add an ICE contact', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    await tester.scrollUntilVisible(
      find.text('+ Add'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    await tester.tap(find.text('+ Add'));
    await settle(tester);
    expect(find.text('Add emergency contact'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Maya');
    await tester.enterText(fields.at(1), '+63 900 000 0000');
    await tester.tap(find.text('Add contact'));
    await settle(tester);

    expect(state.personalContacts.length, 1);
    expect(state.personalContacts.first.name, 'Maya');
    expect(state.primaryContactId, state.personalContacts.first.id);
  });
}
