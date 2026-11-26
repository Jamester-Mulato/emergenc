import 'package:emergenc/emergenc/citizen/alerts_screen.dart';
import 'package:emergenc/emergenc/citizen/directory_screen.dart';
import 'package:emergenc/emergenc/citizen/home_screen.dart';
import 'package:emergenc/emergenc/citizen/profile_screen.dart';
import 'package:emergenc/emergenc/citizen/report_flow.dart';
import 'package:emergenc/emergenc/citizen/reports_screen.dart';
import 'package:emergenc/emergenc/citizen/sms_fallback_screen.dart';
import 'package:emergenc/emergenc/citizen/tracking_screen.dart';
import 'package:emergenc/emergenc/citizen/welfare_screen.dart';
import 'package:emergenc/emergenc/models/ec_models.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:emergenc/emergenc/widgets/ec_kit.dart';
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

  testWidgets('home builds and scrolls without layout errors', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(const CitizenHomeScreen()));
    await settle(tester);
    expect(find.byType(CitizenHomeScreen), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await settle(tester);
    }
  });

  testWidgets('reports, alerts and profile build without layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final screen in <Widget>[
      const CitizenReportsScreen(),
      const CitizenAlertsScreen(),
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

  testWidgets('report flow walks through all four steps', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      harness(const ReportFlowScreen(initialCluster: EcCluster.medical)),
    );
    await settle(tester);

    for (var step = 0; step < 3; step++) {
      await tester.tap(find.text('Continue').last);
      await settle(tester);
    }

    expect(find.text('Review and send'), findsOneWidget);
  });

  testWidgets('filter sheet scrolls to the last option', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(const CitizenReportsScreen()));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await settle(tester);
    expect(find.text('Filter reports'), findsOneWidget);
    expect(find.text('All reports'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -320));
    await settle(tester);
    expect(find.text('Sent by SMS'), findsOneWidget);
  });

  testWidgets('tracking screen owns its action bar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      harness(TrackingScreen(report: state.reports.first)),
    );
    await settle(tester);

    expect(find.widgetWithText(EcSheenButton, 'Add update'), findsOneWidget);
    expect(find.text('Request status'), findsOneWidget);
  });

  testWidgets('directory, welfare and SMS screens have no layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final screen in <Widget>[
      const DirectoryScreen(),
      const WelfareScreen(),
      const SmsFallbackScreen(),
    ]) {
      await tester.pumpWidget(harness(screen));
      await settle(tester);
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await settle(tester);
      }
    }
  });
}
