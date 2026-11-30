import 'package:flutter/material.dart';

/// Civic Calm 2.0 tokens. The same values as `design/redesign/tokens.css`.
abstract final class EcColors {
  static const canvas = Color(0xFFF5F7F4);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEFF4F0);
  static const ink = Color(0xFF0B1F16);
  static const ink2 = Color(0xFF34483C);
  static const muted = Color(0xFF5F7268);
  static const line = Color(0xFFE1E9E3);
  static const emerald = Color(0xFF0A6B3D);
  static const emeraldDeep = Color(0xFF074D2B);
  static const emeraldSoft = Color(0xFFE7F4EC);
  static const lime = Color(0xFFC7F26A);
  static const limeInk = Color(0xFF2E4D0E);
  static const red = Color(0xFFD92D20);
  static const redSoft = Color(0xFFFDECEA);
  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFFF4E5);
  static const blue = Color(0xFF1D4ED8);
  static const blueSoft = Color(0xFFEAF0FF);
  static const forest = Color(0xFF08251A);
  static const forest2 = Color(0xFF0D3526);
  static const forest3 = Color(0xFF12432F);
}

abstract final class EcRadius {
  static const pill = 999.0;
  static const card = 18.0;
  static const hero = 24.0;
  static const sheet = 28.0;
  static const field = 14.0;
  static const small = 11.0;
}

abstract final class EcSpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
}

abstract final class EcShadows {
  static const soft = [
    BoxShadow(color: Color(0x0A0B1F16), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0B1F16), blurRadius: 30, offset: Offset(0, 12)),
  ];
  static const panel = [
    BoxShadow(color: Color(0x0D0B1F16), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x170B1F16), blurRadius: 60, offset: Offset(0, 24)),
  ];
  static const float = [
    BoxShadow(color: Color(0x2E0B1F16), blurRadius: 50, offset: Offset(0, 18)),
  ];
}

abstract final class EcTheme {
  static const String displayFamily = 'PlusJakartaSans';
  static const String bodyFamily = 'Inter';

  static const TextStyle display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    height: 1.02,
    letterSpacing: -1.3,
    fontWeight: FontWeight.w800,
    color: EcColors.ink,
  );

  static const TextStyle title = TextStyle(
    fontFamily: displayFamily,
    fontSize: 19,
    height: 1.08,
    letterSpacing: -0.8,
    fontWeight: FontWeight.w800,
    color: EcColors.ink,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: displayFamily,
    fontSize: 13,
    height: 1.2,
    letterSpacing: -0.35,
    fontWeight: FontWeight.w800,
    color: EcColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 1.5,
    color: EcColors.ink,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 1.45,
    fontWeight: FontWeight.w700,
    color: EcColors.ink,
  );

  static const TextStyle small = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 10,
    height: 1.45,
    color: EcColors.muted,
  );

  static const TextStyle smallStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 10,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: EcColors.ink2,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 8.5,
    height: 1.2,
    letterSpacing: 1.35,
    fontWeight: FontWeight.w800,
    color: EcColors.emerald,
  );

  static const TextStyle mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 10,
    height: 1.4,
    color: EcColors.ink2,
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: EcColors.emerald,
      brightness: Brightness.light,
      surface: EcColors.canvas,
    ).copyWith(
      primary: EcColors.emerald,
      onPrimary: Colors.white,
      secondary: EcColors.lime,
      onSecondary: EcColors.limeInk,
      error: EcColors.red,
      onError: Colors.white,
      surface: EcColors.canvas,
      onSurface: EcColors.ink,
      outline: EcColors.line,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: EcColors.canvas,
      fontFamily: bodyFamily,
      textTheme: const TextTheme(
        displayLarge: display,
        displayMedium: display,
        headlineLarge: title,
        headlineMedium: title,
        titleLarge: h3,
        titleMedium: h3,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: small,
        labelLarge: smallStrong,
        labelMedium: smallStrong,
        labelSmall: eyebrow,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: EcColors.canvas,
        foregroundColor: EcColors.ink,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(color: EcColors.line, thickness: 1),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
