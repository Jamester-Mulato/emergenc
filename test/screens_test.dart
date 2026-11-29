import 'package:emergenc/emergenc/citizen/alerts_screen.dart';
import 'package:emergenc/emergenc/citizen/care/care_data.dart';
import 'package:emergenc/emergenc/citizen/directory_screen.dart';
import 'package:emergenc/emergenc/citizen/facility_screen.dart';
import 'package:emergenc/emergenc/citizen/home_screen.dart';
import 'package:emergenc/emergenc/citizen/profile_screen.dart';
import 'package:emergenc/emergenc/citizen/saved_screen.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final jakarta = FontLoader('PlusJakartaSans');
    for (final weight in const [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      jakarta.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await jakarta.load();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  late EcAppState state;

  setUp(() => state = EcAppState());

  Widget harness(Widget child) {
    return EcScope(
      state: state,
      child: MaterialApp(
        theme: EcTheme.light,
        home: Scaffold(body: child),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final error = tester.takeException();
    expect(error, isNull, reason: 'Unexpected build/layout error: $error');
  }

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('home builds and scrolls without layout errors', (tester) async {
    phone(tester);
    await tester.pumpWidget(harness(const CitizenHomeScreen()));
    await settle(tester);
    expect(find.byType(CitizenHomeScreen), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await settle(tester);
    }
  });

  testWidgets('alerts, saved and profile build without layout errors', (
    tester,
  ) async {
    phone(tester);

    for (final screen in <Widget>[
      const CitizenAlertsScreen(),
      const CitizenSavedScreen(),
      const CitizenProfileScreen(),
    ]) {
      await tester.pumpWidget(harness(screen));
      await settle(tester);
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await settle(tester);
      }
    }
  });

  testWidgets('directory and facility detail build without layout errors', (
    tester,
  ) async {
    phone(tester);

    await tester.pumpWidget(harness(const DirectoryScreen()));
    await settle(tester);
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await settle(tester);
    }

    await tester.pumpWidget(
      harness(CareFacilityScreen(facility: CareData.facilities.first)),
    );
    await settle(tester);
    for (var i = 0; i < 5; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await settle(tester);
    }
  });
}
