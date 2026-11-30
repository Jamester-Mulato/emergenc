import 'package:emergenc_citizen/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots into the citizen shell', (tester) async {
    await tester.pumpWidget(const EmergenCCitizenApp());
    await tester.pumpAndSettle();
    expect(find.text('Care near you'), findsOneWidget);
  });
}
