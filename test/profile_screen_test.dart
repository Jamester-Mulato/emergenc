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

  testWidgets('profile builds a small profile, contacts and privacy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    expect(find.text('You'), findsOneWidget);
    expect(find.text('Emergency contacts'), findsOneWidget);
    expect(find.text('Saved & offline'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Refresh published data'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    await tester.tap(find.text('Refresh published data'));
    await settle(tester);
    expect(state.dataVersion, 1);
    expect(find.text('Saved & offline'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Privacy & permissions'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('Privacy & permissions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('About EmergenC'),
      320,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await settle(tester);
    expect(find.text('About EmergenC'), findsOneWidget);
    expect(
      find.textContaining('does not receive requests'),
      findsOneWidget,
    );
  });

  testWidgets('profile can add a personal emergency contact', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(harness(state));
    await settle(tester);

    await tester.tap(find.text('Add'));
    await settle(tester);
    expect(find.text('Add a contact'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Maya');
    await tester.enterText(fields.at(1), '+63 900 000 0000');
    await tester.tap(find.text('Add contact'));
    await settle(tester);

    expect(state.personalContacts.length, 1);
    expect(state.personalContacts.first.name, 'Maya');
  });
}
