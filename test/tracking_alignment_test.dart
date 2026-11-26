import 'package:emergenc/emergenc/citizen/tracking_screen.dart';
import 'package:emergenc/emergenc/state/ec_app_state.dart';
import 'package:emergenc/emergenc/theme/ec_theme.dart';
import 'package:emergenc/emergenc/widgets/ec_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tracking action labels are centered in their pills', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = EcAppState();
    await tester.pumpWidget(
      EcScope(
        state: state,
        child: MaterialApp(
          theme: EcTheme.light,
          home: TrackingScreen(report: state.reports.first),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    final button = find.widgetWithText(EcSheenButton, 'Add update');
    final buttonRect = tester.getRect(button);
    final labelRect = tester.getRect(find.text('Add update'));
    expect(
      (buttonRect.center.dx - labelRect.center.dx).abs(),
      lessThan(1),
      reason: 'button=${buttonRect.center.dx} label=${labelRect.center.dx}',
    );

    final sos = find.widgetWithText(EcSheenButton, '911');
    final sosRect = tester.getRect(sos);
    final sosLabel = tester.getRect(find.text('911'));
    expect(
      (sosRect.center.dx - sosLabel.center.dx).abs(),
      lessThan(1),
      reason: '911 button=${sosRect.center.dx} label=${sosLabel.center.dx}',
    );
  });
}
