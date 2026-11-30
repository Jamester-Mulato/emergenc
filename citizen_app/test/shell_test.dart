import 'package:emergenc_citizen/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('boots into Care with the four tabs and SOS', (tester) async {
    await tester.pumpWidget(const EmergenCCitizenApp());
    await tester.pumpAndSettle();

    expect(find.text('Care near you'), findsOneWidget);
    for (final label in ['Care', 'Map', 'Assistance', 'You']) {
      expect(find.byKey(ValueKey('nav-$label')), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Open emergency guidance'), findsOneWidget);
  });

  testWidgets('Map and Assistance tabs are reachable', (tester) async {
    await tester.pumpWidget(const EmergenCCitizenApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Search this area'), findsOneWidget);

    await tester.tap(find.text('Assistance'));
    await tester.pumpAndSettle();
    expect(find.text('Official programmes, with the source attached.'), findsOneWidget);
  });

  testWidgets('SOS opens the emergency surface without a report form', (tester) async {
    await tester.pumpWidget(const EmergenCCitizenApp());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Open emergency guidance'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Emergency?'), findsOneWidget);
    expect(find.text('Call 911 now'), findsOneWidget);
    expect(find.textContaining('does not receive the call'), findsOneWidget);
    expect(find.text('Guided first aid'), findsOneWidget);
  });
}
