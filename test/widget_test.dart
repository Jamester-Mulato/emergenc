import 'package:emergenc/emergenc/citizen/citizen_shell.dart';
import 'package:emergenc/emergenc/emergenc_app.dart';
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

  testWidgets('EmergenC boots into the citizen shell', (tester) async {
    await tester.pumpWidget(const EmergenCApp());
    await tester.pump(const Duration(milliseconds: 2400));

    expect(find.byType(CitizenShell), findsOneWidget);
  });
}
