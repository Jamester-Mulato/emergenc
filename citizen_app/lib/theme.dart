import 'package:flutter/material.dart';

abstract final class EcColors {
  static const surface = Color(0xFFF0FFF3);
  static const canvas = Color(0xFFF8FCF8);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFE9FBEE);
  static const surfaceContainer = Color(0xFFDFF8E6);
  static const surfaceHigh = Color(0xFFD6F2DE);
  static const surfaceHighest = Color(0xFFCEEDD7);
  static const onSurface = Color(0xFF0A2115);
  static const onSurfaceVariant = Color(0xFF3B4F42);
  static const outline = Color(0xFF6A7C6F);
  static const outlineVariant = Color(0xFFBFD6C4);
  static const primary = Color(0xFF004D2B);
  static const primaryContainer = Color(0xFF0B8A4B);
  static const onPrimary = Colors.white;
  static const onPrimaryContainer = Color(0xFFA9FFC3);
  static const secondary = Color(0xFF00A34F);
  static const secondaryContainer = Color(0xFF9CFFB8);
  static const onSecondaryContainer = Color(0xFF00713A);
  static const tertiary = Color(0xFF374C00);
  static const tertiaryFixed = Color(0xFFD8FF6E);
  static const error = Color(0xFFD21F1F);
  static const errorContainer = Color(0xFFFFDCD8);
  static const onErrorContainer = Color(0xFF9B0007);
  static const ink = Color(0xFF07170E);
  static const muted = Color(0xFF5C6F64);
  static const line = Color(0xFFE2F2E6);
}

abstract final class EcType {
  static const display = 'PlusJakartaSans';
  static const body = 'Inter';

  static const headlineXl = TextStyle(
    fontFamily: display,
    fontSize: 34,
    height: 40 / 34,
    letterSpacing: -1,
    fontWeight: FontWeight.w800,
    color: EcColors.onSurface,
  );
  static const headlineLg = TextStyle(
    fontFamily: display,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: -0.7,
    fontWeight: FontWeight.w800,
    color: EcColors.onSurface,
  );
  static const headlineMd = TextStyle(
    fontFamily: display,
    fontSize: 23,
    height: 28 / 23,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w800,
    color: EcColors.onSurface,
  );
  static const headlineSm = TextStyle(
    fontFamily: display,
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w700,
    color: EcColors.onSurface,
  );
  static const bodyLg = TextStyle(
    fontFamily: body,
    fontSize: 16,
    height: 24 / 16,
    color: EcColors.onSurface,
  );
  static const bodyMd = TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 20 / 14,
    color: EcColors.onSurface,
  );
  static const bodySm = TextStyle(
    fontFamily: body,
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0.065,
    color: EcColors.onSurfaceVariant,
  );
  static const labelLg = TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.14,
    fontWeight: FontWeight.w600,
    color: EcColors.onSurface,
  );
  static const labelMd = TextStyle(
    fontFamily: body,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.24,
    fontWeight: FontWeight.w600,
    color: EcColors.onSurfaceVariant,
  );
  static const labelSm = TextStyle(
    fontFamily: body,
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.44,
    fontWeight: FontWeight.w700,
    color: EcColors.onSurfaceVariant,
  );
}

abstract final class EcRadius {
  static const card = 24.0;
  static const cardSm = 16.0;
  static const sheet = 28.0;
  static const field = 16.0;
  static const button = 16.0;
  static const pill = 999.0;
}

abstract final class EcShadow {
  static const card = [
    BoxShadow(
      color: Color(0x0A0A6B3D),
      blurRadius: 16,
      offset: Offset(0, 4),
      spreadRadius: -2,
    ),
  ];
  static const float = [
    BoxShadow(
      color: Color(0x120A6B3D),
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];
  static const modal = [
    BoxShadow(
      color: Color(0x1F08170F),
      blurRadius: 40,
      offset: Offset(0, 16),
      spreadRadius: -8,
    ),
  ];
  static const nav = [
    BoxShadow(
      color: Color(0x140A6B3D),
      blurRadius: 24,
      offset: Offset(0, -8),
      spreadRadius: -4,
    ),
  ];
}

ThemeData ecTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: EcColors.primaryContainer,
    brightness: Brightness.light,
    surface: EcColors.surface,
  ).copyWith(
    primary: EcColors.primaryContainer,
    onPrimary: Colors.white,
    secondary: EcColors.secondary,
    onSecondary: Colors.white,
    error: EcColors.error,
    surface: EcColors.surface,
    onSurface: EcColors.onSurface,
    outline: EcColors.outlineVariant,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EcColors.surface,
    fontFamily: EcType.body,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
}
