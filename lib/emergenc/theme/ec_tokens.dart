import 'package:flutter/material.dart';

import 'ec_colors.dart';

/// Spacing scale. Every gap, pad and inset comes from here so the citizen app,
/// the report flow and the LGU views all breathe at the same rhythm.
class EcSpace {
  const EcSpace._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double giant = 56;

  static const EdgeInsets page = EdgeInsets.fromLTRB(20, 10, 20, 40);
  static const EdgeInsets card = EdgeInsets.all(20);
  static const EdgeInsets cardTight = EdgeInsets.all(16);
}

/// Large, soft geometry. Cards are never square; their corners carry the
/// premium feel more than any border or shadow.
class EcRadius {
  const EcRadius._();

  static const double xs = 12;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 28;
  static const double xxl = 34;
  static const double hero = 38;
  static const double pill = 999;

  static const BorderRadius rXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius rXxl = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius rHero = BorderRadius.all(Radius.circular(hero));
  static const BorderRadius rPill = BorderRadius.all(Radius.circular(pill));
}

/// One tempo for the whole app. Short, decisive, interruptible.
class EcMotion {
  const EcMotion._();

  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration page = Duration(milliseconds: 280);
  static const Duration entrance = Duration(milliseconds: 520);
  static const Duration ambient = Duration(seconds: 28);
  static const Duration stagger = Duration(milliseconds: 55);

  static const double pressScale = 0.974;
  static const double cardPressScale = 0.986;
}

class EcCurves {
  const EcCurves._();

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve soft = Cubic(0.05, 0.7, 0.1, 1);
}

/// Tinted, layered elevations. Nothing uses pure black.
class EcShadows {
  const EcShadows._();

  static List<BoxShadow> get soft => const [
    BoxShadow(color: Color(0x0A0B1F14), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x110B1F14), blurRadius: 18, offset: Offset(0, 8)),
  ];

  static List<BoxShadow> get panel => const [
    BoxShadow(color: Color(0x0A0B1F14), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x120B1F14), blurRadius: 24, offset: Offset(0, 12)),
  ];

  static List<BoxShadow> get floating => const [
    BoxShadow(color: Color(0x0A0B1F14), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1F0B1F14), blurRadius: 36, offset: Offset(0, 18)),
  ];

  static List<BoxShadow> get greenGlow => [
    BoxShadow(
      color: EcColors.emerald600.withValues(alpha: 0.22),
      blurRadius: 30,
      offset: const Offset(0, 14),
    ),
  ];

  static List<BoxShadow> get sosGlow => [
    BoxShadow(
      color: EcColors.red.withValues(alpha: 0.28),
      blurRadius: 30,
      offset: const Offset(0, 14),
    ),
  ];

  static List<BoxShadow> get floatNav => const [
    BoxShadow(color: Color(0x140B1F14), blurRadius: 10, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x260B1F14), blurRadius: 42, offset: Offset(0, 20)),
  ];
}

class EcGradients {
  const EcGradients._();

  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF052E1C), Color(0xFF0A4B30), Color(0xFF0F7A44)],
    stops: [0, 0.55, 1],
  );

  static const heroDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF04150D), Color(0xFF06301D), Color(0xFF0A4B30)],
    stops: [0, 0.5, 1],
  );

  static const lime = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9FA8B), Color(0xFFC7F26A)],
  );

  static const sos = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB42318), Color(0xFFD92D20), Color(0xFFF04438)],
    stops: [0, 0.52, 1],
  );

  static const mint = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF4FCF7), Color(0xFFE8F7EE)],
  );

  static const surface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFBFEFC)],
  );

  static const sheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
    stops: [0, 0.55],
  );
}
