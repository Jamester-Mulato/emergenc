import 'package:emergenc/emergenc/theme/ec_v2_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Civic Calm reading colours meet AA on canvas', () {
    expect(
      _contrast(EcV2Colors.ink, EcV2Colors.canvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(EcV2Colors.muted, EcV2Colors.canvas),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(EcV2Colors.emerald, EcV2Colors.canvas),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('type roles use the brand families and a readable body size', () {
    expect(EcV2Type.h1.fontFamily, 'Plus Jakarta Sans');
    expect(EcV2Type.body.fontFamily, 'Inter');
    expect(EcV2Type.body.fontSize, greaterThanOrEqualTo(14));
    expect(EcV2Type.eyebrow.fontSize, greaterThanOrEqualTo(10));
  });
}
