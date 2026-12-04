import 'package:emergenc/emergenc/citizen/citizen_shell.dart';
import 'package:emergenc/emergenc/citizen/profile_screen.dart';
import 'package:emergenc/emergenc/citizen/saved_screen.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<EcAppState> pumpCitizen(
    WidgetTester tester,
    Widget child, {
    EcAppState? state,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final appState = state ?? EcAppState();
    await tester.pumpWidget(
      EcScope(
        state: appState,
        child: MaterialApp(
          theme: EcTheme.light,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    return appState;
  }

  testWidgets('primary navigation is Care, Map, Assistance and You', (
    tester,
  ) async {
    await pumpCitizen(tester, const CitizenShell());
    expect(find.text('Care'), findsWidgets);
    expect(find.text('Map'), findsWidgets);
    expect(find.text('Assistance'), findsWidgets);
    expect(find.text('You'), findsWidgets);
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('Saved items are reachable from Profile', (tester) async {
    await pumpCitizen(tester, const CitizenProfileScreen());
    await tester.pump(const Duration(milliseconds: 900));
    tester.view.physicalSize = const Size(390, 2800);
    await tester.pump();
    expect(find.text('SAVED & OFFLINE'), findsOneWidget);
    expect(find.text('Open saved items'), findsOneWidget);
    expect(find.text('Medical ID'), findsWidgets);
  });

  testWidgets('Saved items include an Assistance tab', (tester) async {
    final state = EcAppState()..savedProgrammeIds.add('malasakit');
    await pumpCitizen(tester, const CitizenSavedScreen(), state: state);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Assistance'), findsOneWidget);
    await tester.tap(find.text('Assistance'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Malasakit'), findsWidgets);
  });
}

