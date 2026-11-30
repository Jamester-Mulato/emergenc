import 'package:emergenc/emergenc/lgu/data/demo_lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/lgu_controller.dart';
import 'package:emergenc/emergenc/lgu/lgu_shell.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<LguController> signedIn(String email) async {
    final controller = LguController(backend: DemoLguBackend());
    await controller.initialize();
    await controller.signIn(email, 'demo1234');
    return controller;
  }

  Future<void> pumpSurface(
    WidgetTester tester,
    LguController controller,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LguScope(
        controller: controller,
        child: MaterialApp(
          theme: EcTheme.light,
          home: const LguSurface(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('CHO shell exposes exactly Facilities, Assistance, Settings', (
    tester,
  ) async {
    final controller = await signedIn('cho@emergenc.local');
    await pumpSurface(tester, controller);

    expect(find.text('Facilities'), findsWidgets);
    expect(find.text('Assistance'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Add facility'), findsOneWidget);
    expect(find.text('Facility DeepSearch'), findsOneWidget);
    expect(find.text('Assistance DeepSearch'), findsOneWidget);
  });

  testWidgets('operator shell exposes only My facility', (tester) async {
    final controller = await signedIn('operator@emergenc.local');
    await pumpSurface(tester, controller);

    expect(find.text('My facility'), findsWidgets);
    expect(find.text('Assistance'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Add facility'), findsNothing);
    expect(find.text('Submit update'), findsOneWidget);
  });

  testWidgets('approve then publish updates the record', (tester) async {
    final controller = await signedIn('cho@emergenc.local');
    await pumpSurface(tester, controller);

    await tester.tap(find.text('Cabadbaran City Health Office').first);
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsOneWidget);

    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    final updated = controller.facility('demo-facility-cho');
    expect(updated?.publicationStatus.name, 'published');
    expect(find.text('Published'), findsWidgets);
  });

  testWidgets('Facility DeepSearch reviews artifacts without publishing', (
    tester,
  ) async {
    final controller = await signedIn('cho@emergenc.local');
    await pumpSurface(tester, controller);

    await tester.tap(find.text('Facility DeepSearch'));
    await tester.pumpAndSettle();
    expect(find.text('Run discovery'), findsOneWidget);

    await tester.tap(find.text('Run discovery'));
    await tester.pumpAndSettle();
    expect(find.text('Inspect'), findsWidgets);

    await tester.tap(find.text('Inspect').first);
    await tester.pumpAndSettle();
    expect(find.text('Supporting sources'), findsWidgets);
    expect(find.text('Missing information'), findsWidgets);
    expect(find.text('Possible duplicates'), findsWidgets);
    expect(find.text('Edit & save'), findsWidgets);
    expect(find.text('Save raw'), findsWidgets);

    await tester.tap(find.text('Edit & save').last);
    await tester.pumpAndSettle();
    expect(find.text('Save facility'), findsOneWidget);
    await tester.ensureVisible(find.text('Save facility'));
    await tester.tap(find.text('Save facility'));
    await tester.pumpAndSettle();

    expect(
      controller.facilities.any((facility) => facility.sourceConflicts.isNotEmpty),
      isTrue,
      reason: 'Edit & save keeps discovery conflicts',
    );
  });

  testWidgets('Assistance overlay shows sources and review actions', (
    tester,
  ) async {
    final controller = await signedIn('cho@emergenc.local');
    controller.setSection(LguSection.assistance);
    await pumpSurface(tester, controller);

    expect(
      find.text('AICS — Assistance to Individuals in Crisis Situation'),
      findsOneWidget,
    );

    await tester.tap(
      find.text('AICS — Assistance to Individuals in Crisis Situation'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Programme information'), findsOneWidget);
    expect(find.text('Sources and document links'), findsOneWidget);
    expect(find.text('Review history'), findsOneWidget);
    expect(find.text('Withdraw'), findsWidgets);
    expect(find.text('Missing or uncertain information'), findsOneWidget);
  });

  testWidgets('adding a likely duplicate shows the duplicate review', (
    tester,
  ) async {
    final controller = await signedIn('cho@emergenc.local');
    await pumpSurface(tester, controller);

    await tester.tap(find.text('Add facility'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(
      fields.at(0),
      'Cabadbaran District Hospital',
    );
    await tester.enterText(fields.at(2), 'Barangay 9, Cabadbaran City');
    await tester.enterText(fields.at(3), '9.1228');
    await tester.enterText(fields.at(4), '125.5345');
    await tester.ensureVisible(find.text('Save facility'));
    await tester.tap(find.text('Save facility'));
    await tester.pumpAndSettle();

    expect(find.text('Possible duplicate facility'), findsOneWidget);
    expect(find.text('Save and merge'), findsWidgets);
    expect(find.text('Save as separate record'), findsOneWidget);

    await tester.tap(find.text('Save as separate record'));
    await tester.pumpAndSettle();
    expect(controller.facilities.length, greaterThan(3));
  });

  testWidgets('Settings contains account and personalisation only', (
    tester,
  ) async {
    final controller = await signedIn('cho@emergenc.local');
    controller.setSection(LguSection.settings);
    await pumpSurface(tester, controller);

    expect(find.text('Officer profile'), findsOneWidget);
    expect(find.text('Password and account security'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Dashboard appearance'), findsOneWidget);
    expect(find.text('Session'), findsOneWidget);
    expect(find.text('Add facility'), findsNothing);
    expect(find.text('Add programme'), findsNothing);

    await controller.signOut();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('LGU sign in'), findsOneWidget);
  });
}
