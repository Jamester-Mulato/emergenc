import 'package:emergenc_citizen/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _boot(WidgetTester tester) async {
  await tester.pumpWidget(const EmergenCCitizenApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('search narrows the published facility list', (tester) async {
    await _boot(tester);

    await tester.enterText(find.byType(TextField).first, 'district hospital');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Results for “district hospital”'), findsOneWidget);
    expect(find.text('Cabadbaran District Hospital'), findsWidgets);
    expect(find.text('Duay General Hospital'), findsNothing);
    expect(find.text('Santiago Birthing Home'), findsNothing);
  });

  testWidgets('a facility opens its verified detail and directions', (tester) async {
    await _boot(tester);

    await tester.tap(find.text('Cabadbaran District Hospital').last);
    await tester.pumpAndSettle();

    expect(find.text('Cabadbaran District Hospital'), findsWidgets);
    expect(find.textContaining('Publication does not guarantee admission'), findsOneWidget);

    await tester.tap(find.text('Directions').first);
    await tester.pumpAndSettle();

    expect(find.text('To the entrance'), findsOneWidget);
    expect(find.text('Head north on Rizal Street'), findsOneWidget);
  });

  testWidgets('assistance detail says when no deadline is published', (tester) async {
    await _boot(tester);

    await tester.tap(find.byKey(const ValueKey('nav-Assistance')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Malasakit Center — hospital bill assistance').first);
    await tester.pumpAndSettle();

    expect(find.text('No deadline published'), findsOneWidget);
    expect(find.textContaining('does not guarantee approval'), findsOneWidget);
  });

  testWidgets('SOS opens CPR guidance with all A–F sections', (tester) async {
    await _boot(tester);

    await tester.tap(find.bySemanticsLabel('Open emergency guidance'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.scrollUntilVisible(
      find.text('CPR — adult, child and infant'),
      300,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 20,
    );
    await tester.tap(find.text('CPR — adult, child and infant'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('A. Recognize the emergency'), findsOneWidget);
    expect(find.text('C. What NOT to do'), findsOneWidget);
    expect(find.text('D. What to tell emergency responders'), findsOneWidget);
    expect(find.text('F. Emergency call shortcut'), findsOneWidget);
    expect(find.text('Call 911 now'), findsOneWidget);
    expect(find.text('Do not check for a pulse.'), findsOneWidget);
  });

  testWidgets('You opens saved facilities', (tester) async {
    await _boot(tester);

    await tester.tap(find.byKey(const ValueKey('nav-You')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('Saved for later'), findsOneWidget);
    expect(find.text('Cabadbaran District Hospital'), findsOneWidget);
  });
}
