import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'ec_colors.dart';
import 'ec_tokens.dart';

/// Rubber-band scrolling everywhere, like the Tahanan material.
class EcScrollBehavior extends MaterialScrollBehavior {
  const EcScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

/// EmergenC type + theme. The scale is intentionally larger than the first
/// plan: citizens read this on a phone, outdoors, while stressed. Nothing
/// smaller than 11px carries meaning.
class EcTheme {
  EcTheme._();

  static const headingFamily = 'PlusJakartaSans';
  static const bodyFamily = 'Inter';
  static const buttonFamily = 'Inter';

  static const display = TextStyle(
    fontFamily: headingFamily,
    fontSize: 42,
    height: 1.04,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.6,
    color: EcColors.ink,
  );

  static const h1 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 30,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    color: EcColors.ink,
  );

  static const h2 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 22,
    height: 1.14,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: EcColors.ink,
  );

  static const h3 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 17,
    height: 1.24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: EcColors.ink,
  );

  static const title = TextStyle(
    fontFamily: headingFamily,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.15,
    color: EcColors.ink,
  );

  static const body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13.5,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: EcColors.inkSoft,
  );

  static const bodyStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: EcColors.ink,
  );

  static const small = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 11.5,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const smallStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12.5,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: EcColors.ink2,
  );

  static const caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 11.5,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const tiny = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 10.5,
    height: 1.38,
    fontWeight: FontWeight.w500,
    color: EcColors.muted,
  );

  static const eyebrow = TextStyle(
    fontFamily: buttonFamily,
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: EcColors.emerald700,
  );

  static const label = TextStyle(
    fontFamily: buttonFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: EcColors.muted,
  );

  static const button = TextStyle(
    fontFamily: buttonFamily,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Colors.white,
  );

  static const number = TextStyle(
    fontFamily: headingFamily,
    fontSize: 16,
    height: 1.05,
    fontWeight: FontWeight.w800,
    fontFeatures: [FontFeature.tabularFigures()],
    color: EcColors.ink,
  );

  // Hero-surface styles.
  static const heroTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 30,
    height: 1.06,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    color: EcColors.heroText,
  );

  static const heroSub = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: EcColors.heroMuted,
  );

  static const heroEyebrow = TextStyle(
    fontFamily: buttonFamily,
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: EcColors.lime,
  );

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: EcColors.emerald600,
      onPrimary: Colors.white,
      primaryContainer: EcColors.mint,
      onPrimaryContainer: EcColors.emerald900,
      secondary: EcColors.emerald700,
      onSecondary: Colors.white,
      secondaryContainer: EcColors.mintDeep,
      onSecondaryContainer: EcColors.emerald900,
      tertiary: EcColors.amber,
      onTertiary: Colors.white,
      tertiaryContainer: EcColors.amberSoft,
      onTertiaryContainer: EcColors.amber800,
      error: EcColors.sos,
      onError: Colors.white,
      errorContainer: EcColors.sosSoft,
      onErrorContainer: EcColors.sosDeep,
      surface: EcColors.surface,
      onSurface: EcColors.ink,
      onSurfaceVariant: EcColors.muted,
      outline: EcColors.borderStrong,
      outlineVariant: EcColors.border,
      surfaceTint: Colors.transparent,
      inverseSurface: EcColors.ink,
      onInverseSurface: Colors.white,
      inversePrimary: EcColors.emerald300,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: bodyFamily,
      scaffoldBackgroundColor: EcColors.bg,
      canvasColor: EcColors.bg,
      colorScheme: scheme,
      primaryColor: EcColors.emerald600,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: EcColors.emerald600.withValues(alpha: 0.035),
      focusColor: EcColors.emerald600.withValues(alpha: 0.08),
      splashFactory: NoSplash.splashFactory,
      visualDensity: VisualDensity.standard,
      textTheme: const TextTheme(
        displayLarge: display,
        displayMedium: display,
        displaySmall: h1,
        headlineLarge: h1,
        headlineMedium: h2,
        headlineSmall: h3,
        titleLarge: h2,
        titleMedium: title,
        titleSmall: smallStrong,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: small,
        labelLarge: button,
        labelMedium: label,
        labelSmall: tiny,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: EcColors.ink, size: 22),
        titleTextStyle: h3,
      ),
      cardTheme: CardThemeData(
        color: EcColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EcRadius.lg),
          side: const BorderSide(color: EcColors.hairline),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: EcColors.hairline,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: EcColors.emerald700,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EcRadius.sm),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: EcColors.ink,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: EcColors.borderStrong),
          textStyle: button.copyWith(color: EcColors.ink),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EcRadius.sm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: EcColors.emerald700,
          textStyle: label.copyWith(
            color: EcColors.emerald700,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EcRadius.xs),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: EcColors.inkSoft,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EcColors.surface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        hintStyle: body.copyWith(color: EcColors.mutedSoft),
        labelStyle: body.copyWith(color: EcColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EcRadius.sm),
          borderSide: const BorderSide(color: EcColors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EcRadius.sm),
          borderSide: const BorderSide(color: EcColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EcRadius.sm),
          borderSide: const BorderSide(color: EcColors.emerald500, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EcRadius.sm),
          borderSide: const BorderSide(color: EcColors.sosLine),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EcRadius.sm),
          borderSide: const BorderSide(color: EcColors.sos, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: EcColors.mint,
        selectedColor: EcColors.emerald700,
        side: BorderSide.none,
        labelStyle: label.copyWith(color: EcColors.inkSoft),
        secondaryLabelStyle: label.copyWith(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        shape: const StadiumBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: EcColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EcRadius.lg),
        ),
        titleTextStyle: h2,
        contentTextStyle: body.copyWith(color: EcColors.muted),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: EcColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: EcColors.surface,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EcColors.emerald900,
        contentTextStyle: const TextStyle(
          fontFamily: bodyFamily,
          fontSize: 13,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        actionTextColor: EcColors.lime,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EcRadius.xs),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? EcColors.emerald600
              : const Color(0xFFD5E2D9),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: EcColors.emerald600,
        linearTrackColor: EcColors.mintDeep,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: EcPageTransitionsBuilder(),
          TargetPlatform.iOS: EcPageTransitionsBuilder(),
          TargetPlatform.windows: EcPageTransitionsBuilder(),
          TargetPlatform.macOS: EcPageTransitionsBuilder(),
          TargetPlatform.linux: EcPageTransitionsBuilder(),
          TargetPlatform.fuchsia: EcPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Layered push: the incoming page slides in from the edge while the page
/// beneath drifts and dims. Interruptible for the whole transition.
class EcPageTransitionsBuilder extends PageTransitionsBuilder {
  const EcPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final incoming = CurvedAnimation(
      parent: animation,
      curve: EcCurves.enter,
      reverseCurve: EcCurves.exit,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: EcCurves.enter,
      reverseCurve: EcCurves.exit,
    );

    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.72).animate(outgoing),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.035, 0),
        ).animate(outgoing),
        child: FadeTransition(
          opacity: incoming,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.085, 0),
              end: Offset.zero,
            ).animate(incoming),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.994, end: 1).animate(incoming),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
