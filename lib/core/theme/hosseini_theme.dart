import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Owner-provided icy-blue palette for the approved light theme.
/// Semantic status colors and the dark palette remain intentionally unfinalized.
abstract final class HColors {
  static const primary = Color(0xFF78C6FF);
  static const secondary = Color(0xFF9DD7FF);
  static const accent = Color(0xFFBCE7FF);
  static const outline = Color(0xFFD6F0FF);
  static const surface = Color(0xFFEAF7FF);
  static const canvas = Color(0xFFF5FBFF);

  static const ink = Color(0xFF24313A);
  static const muted = Color(0xFF637987);

  /// Kept for the protected photographic property-hero gradient only.
  static const midnight = Color(0xFF17232D);

  /// Compatibility aliases for existing screen code. They are neutral,
  /// readable foregrounds until semantic status tokens receive owner approval.
  static const teal = ink;
  static const gold = ink;
}

abstract final class HosseiniTheme {
  static ThemeData get light => _build();

  static ThemeData _build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: HColors.primary,
      brightness: Brightness.light,
      primary: HColors.primary,
      onPrimary: HColors.ink,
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
          fontWeight: FontWeight.w800,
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
        foregroundColor: HColors.ink,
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
          foregroundColor: HColors.ink,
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
        bodyColor: HColors.ink,
        displayColor: HColors.ink,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: HColors.ink,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}