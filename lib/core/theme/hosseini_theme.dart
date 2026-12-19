import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Owner-approved Cool Mist light palette.
/// Dark theme remains deferred until the owner approves a dark palette.
abstract final class HColors {
  static const primary = Color(0xFF1F6F8B);
  static const secondary = Color(0xFF2A8099);
  static const accent = Color(0xFFE9EEF4);
  static const outline = Color(0xFFE4E9F0);
  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF1F4F7);
  static const ink = Color(0xFF0F1B2D);
  static const muted = Color(0xFF7A8698);
  static const dockIconMuted = Color(0xFF6B7789);
  static const placeholder = Color(0xFF9AA6B6);
  static const iconChip = Color(0xFFE9EEF4);
  static const icon = Color(0xFF44546A);
  static const gold = Color(0xFFA08650);
  static const success = Color(0xFF5FE0A5);
  static const favorite = Color(0xFFB84E5B);
  static const onPhoto = Color(0xFFFFFFFF);
  static const glassFill = Color(0x9EFFFFFF);
  static const glassBorder = Color(0xF2FFFFFF);
  static const glassRing = Color(0x140F1B2D);
  static const activePillFill = Color(0x386E7D94);
  static const activePillBorder = Color(0xCCFFFFFF);
  static const activePillHighlight = Color(0x26FFFFFF);
  static const chipOverlay = Color(0x4D000000);
  static const chipBorder = Color(0x6BFFFFFF);
  static const cardShadow = Color(0x12325080);
  static const cardTopHighlight = Color(0xB3FFFFFF);
  static const dockShadow = Color(0x29000000);
  static const createShadow = Color(0x591F6F8B);
  static const createHighlight = Color(0x59FFFFFF);
  static const photoShadeStart = Color(0x610A1423);
  static const photoPlaceholderStart = Color(0xFFDCE4EA);
  static const photoPlaceholderEnd = Color(0xFFBFCBD4);
  static const photoPlaceholderIcon = Color(0xFF8797A5);
  // Legacy launch-orb materials are intentionally isolated so its default
  // (non-flat) appearance stays unchanged while the app palette evolves.
  static const orbLaunchCanvas = Color(0xFFF5FBFF);
  static const orbLaunchAccent = Color(0xFFBCE7FF);
  static const orbBorder = Color(0xEFFFFFFF);
  static const orbInnerBorder = Color(0x61FFFFFF);
  static const orbSheenStrong = Color(0x8FFFFFFF);
  static const orbSheenSoft = Color(0x06FFFFFF);
  static const orbGlow = Color(0x3D78C6FF);
  static const orbInnerAccent = Color(0x1F78C6FF);
  static const RadialGradient canvasGradient = RadialGradient(
    center: Alignment.topCenter, radius: 1.25,
    colors: [Color(0xFFFBFCFE), Color(0xFFF1F4F7), Color(0xFFE9EEF3)],
    stops: [0, .55, 1],
  );
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFBFD)],
  );
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF2A8099), Color(0xFF1F6F8B)],
  );
  static const midnight = Color(0xFF17232D);
  static const teal = primary;
}

abstract final class HosseiniTheme {
  static ThemeData get light => _build();

  static ThemeData _build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: HColors.primary,
      brightness: Brightness.light,
      primary: HColors.primary,
      onPrimary: HColors.onPhoto,
      secondary: HColors.secondary,
      onSecondary: HColors.ink,
      surface: HColors.surface,
      onSurface: HColors.ink,
      outline: HColors.outline,
    );

    const radius = 20.0;
    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: HColors.outline, width: .8),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: HColors.canvas,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HColors.canvas,
        foregroundColor: HColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: HColors.ink,
          fontSize: 17,
          fontWeight: FontWeight.w500,
          fontFamily: 'Vazirmatn',
          letterSpacing: .2,
        ),
      ),
      cardTheme: CardThemeData(
        color: HColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: HColors.primary.withValues(alpha: .10),
        margin: EdgeInsets.zero,
        shape: roundedShape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HColors.surface,
        hintStyle: const TextStyle(color: HColors.muted),
        labelStyle: const TextStyle(color: HColors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: HColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: HColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: HColors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFB94747)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFB94747), width: 1.4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: HColors.surface,
        indicatorColor: HColors.primary.withValues(alpha: .22),
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: HColors.primary,
        foregroundColor: HColors.onPhoto,
        elevation: 3,
        shape: const CircleBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: HColors.surface,
        selectedColor: HColors.primary.withValues(alpha: .22),
        side: const BorderSide(color: HColors.outline),
        labelStyle: const TextStyle(color: HColors.ink, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      dividerTheme: const DividerThemeData(
        color: HColors.outline,
        thickness: .8,
        space: 1,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: HColors.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HColors.primary,
          foregroundColor: HColors.onPhoto,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HColors.ink,
          side: const BorderSide(color: HColors.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      iconTheme: const IconThemeData(color: HColors.ink),
      textTheme: ThemeData.light().textTheme.apply(
        fontFamily: 'Vazirmatn',
        bodyColor: HColors.ink,
        displayColor: HColors.ink,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: HColors.ink,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }
}