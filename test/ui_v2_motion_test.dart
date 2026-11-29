import 'package:emergenc/emergenc/widgets/v2/ec_v2_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('spring curve starts at zero and ends at one', () {
    const curve = EcV2SpringCurve();
    expect(curve.transform(0), 0);
    expect(curve.transform(1), 1);
  });

  testWidgets('v2 pressable reports taps', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EcV2Pressable(
            onTap: () => tapped = true,
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    expect(tapped, isTrue);
  });
}
