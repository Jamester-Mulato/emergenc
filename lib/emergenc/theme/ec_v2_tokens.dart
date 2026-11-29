import 'package:flutter/material.dart';

/// Civic Calm design tokens. Kept separate from `EcColors`/`EcTheme` until the
/// LGU web surface is migrated, so the citizen redesign cannot restyle the
/// shared admin build by accident.
class EcV2Colors {
  EcV2Colors._();

  static const canvas = Color(0xFFF5F7F4);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEFF4F0);
  static const ink = Color(0xFF0B1F16);
  static const inkSecondary = Color(0xFF34483C);
  static const muted = Color(0xFF5F7268);
  static const line = Color(0xFFE1E9E3);
  static const emerald = Color(0xFF0A6B3D);
  static const emeraldSoft = Color(0xFFE7F4EC);
  static const lime = Color(0xFFC7F26A);
  static const red = Color(0xFFD92D20);
  static const redSoft = Color(0xFFFDEBEA);
  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFDF1D8);
  static const blue = Color(0xFF1D4ED8);
  static const blueSoft = Color(0xFFE7EDFC);
  static const white72 = Color(0xB8FFFFFF);
  static const white88 = Color(0xE0FFFFFF);
}

class EcV2Type {
  EcV2Type._();

  static const display = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 34,
    height: 1.06,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.4,
    color: EcV2Colors.ink,
  );

  static const h1 = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 28,
    height: 1.08,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    color: EcV2Colors.ink,
  );

  static const screenTitle = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.7,
    color: EcV2Colors.ink,
  );

  static const h2 = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 22,
    height: 1.14,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: EcV2Colors.ink,
  );

  static const h3 = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 17,
    height: 1.24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: EcV2Colors.ink,
  );

  static const title = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    color: EcV2Colors.ink,
  );

  static const body = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 1.47,
    fontWeight: FontWeight.w500,
    color: EcV2Colors.inkSecondary,
  );

  static const bodyStrong = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: EcV2Colors.ink,
  );

  static const caption = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 1.42,
    fontWeight: FontWeight.w500,
    color: EcV2Colors.muted,
  );

  static const label = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    height: 1.27,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: EcV2Colors.inkSecondary,
  );

  static const eyebrow = TextStyle(
    fontFamily: 'Inter',
    fontSize: 10.5,
    height: 1.24,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: EcV2Colors.emerald,
  );
}

class EcV2Space {
  EcV2Space._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 40;
}

class EcV2Radius {
  EcV2Radius._();

  static const double card = 20;
  static const double hero = 26;
  static const double sheet = 28;
  static const double control = 16;
  static const double pill = 999;

  static const BorderRadius rCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius rHero = BorderRadius.all(Radius.circular(hero));
  static const BorderRadius rSheet =
      BorderRadius.vertical(top: Radius.circular(sheet));
  static const BorderRadius rPill = BorderRadius.all(Radius.circular(pill));
}

class EcV2Shadows {
  EcV2Shadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x080B1F16), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0B1F16), blurRadius: 16, offset: Offset(0, 7)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x0A0B1F16), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1A0B1F16), blurRadius: 32, offset: Offset(0, 14)),
  ];
}

class EcV2Motion {
  EcV2Motion._();

  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration page = Duration(milliseconds: 320);

  static final SpringDescription settle = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 320,
    ratio: 1,
  );

  static final SpringDescription momentum = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 320,
    ratio: 0.82,
  );

  static final SpringDescription snap = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 500,
    ratio: 1,
  );
}
