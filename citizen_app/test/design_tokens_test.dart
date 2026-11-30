import 'dart:math' as math;

import 'package:emergenc_citizen/design/ec_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _luminance(Color color) {
  double channel(double c) {
    final v = c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    return v;
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('reading colours meet AA on the paper canvas', () {
    expect(contrast(EcColors.ink, EcColors.canvas), greaterThanOrEqualTo(4.5));
    expect(contrast(EcColors.ink2, EcColors.canvas), greaterThanOrEqualTo(4.5));
    expect(contrast(EcColors.muted, EcColors.canvas), greaterThanOrEqualTo(3.0));
    expect(contrast(Colors.white, EcColors.emerald), greaterThanOrEqualTo(4.5));
  });

  test('display and body families are distinct', () {
    expect(EcTheme.display.fontFamily, 'PlusJakartaSans');
    expect(EcTheme.body.fontFamily, 'Inter');
    expect(EcTheme.small.fontSize, lessThan(EcTheme.body.fontSize!));
  });

  test('tone palette keeps semantic colours separate', () {
    expect(EcColors.red, isNot(EcColors.emerald));
    expect(EcColors.amber, isNot(EcColors.emerald));
    expect(EcColors.lime, isNot(EcColors.emerald));
  });
}
