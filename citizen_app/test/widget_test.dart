import 'package:emergenc_citizen/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('boots into the Care feed', (tester) async {
    await tester.pumpWidget(const EcApp());
    await tester.pumpAndSettle();
    expect(find.text('14 Units Synced'), findsOneWidget);
  });
}
