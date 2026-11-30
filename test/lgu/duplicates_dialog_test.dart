import 'package:emergenc/emergenc/lgu/duplicates.dart';
import 'package:emergenc/emergenc/lgu/models/lgu_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const matches = [
    DuplicateMatch(
      id: 'duplicate-id',
      name: 'Existing Hospital',
      subtitle: 'Existing Address',
      score: 0.92,
      recordType: 'facility',
      verificationStatus: VerificationStatus.verified,
      publicationStatus: PublicationStatus.published,
    ),
  ];

  Future<void> pumpDialog(
    WidgetTester tester, {
    required bool editMode,
  }) async {
    DuplicateChoice? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showDuplicateDialog(
                    context,
                    recordLabel: 'facility',
                    matches: matches,
                    editMode: editMode,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  }

  testWidgets('add mode offers merge and separate save', (tester) async {
    await pumpDialog(tester, editMode: false);
    expect(find.text('Save and merge'), findsOneWidget);
    expect(find.text('Save as separate record'), findsOneWidget);
  });

  testWidgets('edit mode does not offer destructive merge', (tester) async {
    await pumpDialog(tester, editMode: true);
    expect(find.text('Save and merge'), findsNothing);
    expect(find.text('Save changes to this record'), findsOneWidget);
    expect(find.text('Open existing'), findsOneWidget);
  });
}
