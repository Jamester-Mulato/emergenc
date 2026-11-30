import 'package:emergenc/emergenc/citizen/care/care_data.dart';
import 'package:emergenc/emergenc/citizen/sos_screen.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpSos(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      EcScope(
        state: EcAppState(),
        child: MaterialApp(
          theme: EcTheme.light,
          home: const SosScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('SOS shows emergency calling and the ten guidance categories', (
    tester,
  ) async {
    await pumpSos(tester);

    expect(find.text('CALL 911'), findsOneWidget);
    expect(find.text('Breathing'), findsOneWidget);
    for (final label in [
      'Unresponsive',
      'Not breathing',
      'Bleeding',
      'Choking',
      'Seizure',
      'Chest pain',
      'Stroke',
      'Burns',
      'Poisoning',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        220,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 20,
      );
      expect(find.text(label), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.text('CPR — adult, child and infant'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    expect(find.text('CPR — adult, child and infant'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No approved offline video published yet'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    expect(find.text('No approved offline video published yet'), findsOneWidget);
  });

  test('emergency facilities are emergency-capable and nearest first', () {
    final list = CareData.emergencyFacilities;
    expect(list, isNotEmpty);
    for (var index = 0; index < list.length; index++) {
      expect(
        list[index].services.any(
          (service) => service.toLowerCase().contains('emergency'),
        ),
        isTrue,
      );
      if (index > 0) {
        expect(
          list[index - 1].distanceKm <= list[index].distanceKm,
          isTrue,
        );
      }
    }
  });

  testWidgets('the SOS call action opens the emergency call flow', (
    tester,
  ) async {
    await pumpSos(tester);
    await tester.tap(find.text('CALL 911'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Call 911?'), findsOneWidget);
    await tester.tap(find.text('Call 911'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Call 911?'), findsNothing);
  });

  testWidgets('CPR guidance opens with all required sections', (tester) async {
    await pumpSos(tester);
    await tester.scrollUntilVisible(
      find.text('CPR — adult, child and infant'),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await tester.tap(find.text('CPR — adult, child and infant'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('A. Recognize the emergency'), findsOneWidget);
    expect(find.text('B. What to do'), findsOneWidget);
    expect(find.text('PENDING REVIEW'), findsOneWidget);
    for (final label in [
      'C. What NOT to do',
      'D. What to tell emergency responders',
      'E. Visual demonstration',
      'F. Emergency call shortcut',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 20,
      );
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Call 911 now'), findsOneWidget);
  });
}
