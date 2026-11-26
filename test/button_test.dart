import 'package:emergenc/emergenc/widgets/ec_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('expanded button label stays optically centered', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: EcSheenButton(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final button = tester.getRect(find.byType(EcSheenButton));
    final label = tester.getCenter(find.text('Continue'));
    expect((button.center.dx - label.dx).abs(), lessThan(0.6));
  });

  testWidgets('compact 911 label stays centered with its icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: EcSheenButton(
              label: '911',
              icon: Icons.call_rounded,
              tone: EcButtonTone.lime,
              expand: false,
              height: 46,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    final button = tester.getRect(find.byType(EcSheenButton));
    final label = tester.getRect(find.text('911'));
    expect(
      (button.center.dx - label.center.dx).abs(),
      lessThan(1),
      reason: 'button=${button.center.dx} label=${label.center.dx}',
    );
    expect(
      (button.center.dy - label.center.dy).abs(),
      lessThan(1),
      reason: 'button=${button.center.dy} label=${label.center.dy}',
    );
  });

  testWidgets('ghost back button label is centered', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: EcSheenButton(
                label: 'Back to home',
                tone: EcButtonTone.ghost,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final button = tester.getRect(find.byType(EcSheenButton));
    final label = tester.getRect(find.text('Back to home'));
    expect(
      (button.center.dx - label.center.dx).abs(),
      lessThan(1),
      reason: 'button=${button.center.dx} label=${label.center.dx}',
    );
    expect(
      (button.center.dy - label.center.dy).abs(),
      lessThan(1),
      reason: 'button=${button.center.dy} label=${label.center.dy}',
    );
  });
}
