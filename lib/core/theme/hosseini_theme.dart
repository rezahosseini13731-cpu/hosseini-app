import 'package:flutter/material.dart';
abstract final class HColors {
  static const midnight = Color(0xFF17232D), ink = Color(0xFF24313A);
  static const gold = Color(0xFFB99A65), teal = Color(0xFF527E80);
  static const canvas = Color(0xFFF4F3F0), muted = Color(0xFF879097);
  static const darkCanvas = Color(0xFF111A21), darkSurface = Color(0xFF1B2730);
}
abstract final class HosseiniTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: HColors.teal, brightness: brightness,
      primary: dark ? const Color(0xFF9AB9B4) : HColors.teal,
      secondary: HColors.gold, surface: dark ? HColors.darkSurface : Colors.white);
    final text = dark ? const Color(0xFFE9E7E1) : HColors.ink;
    return ThemeData(
      useMaterial3: true, brightness: brightness, colorScheme: scheme,
      scaffoldBackgroundColor: dark ? HColors.darkCanvas : HColors.canvas,
      appBarTheme: AppBarTheme(backgroundColor: dark ? HColors.darkCanvas : HColors.canvas,
        foregroundColor: text, elevation: 0, titleTextStyle: TextStyle(color: text, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 2)),
      cardTheme: CardThemeData(color: dark ? HColors.darkSurface : Colors.white, elevation: 0,
        margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21))),
      inputDecorationTheme: InputDecorationTheme(filled: true,
        fillColor: dark ? HColors.darkSurface : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13)),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: dark ? HColors.darkSurface : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: .13)),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(bodyColor: text, displayColor: text),
    );
  }
}
