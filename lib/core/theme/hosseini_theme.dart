import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HosseiniPalette { sageGreen, iceBlue, warmChampagne, matteGraphite }
extension HosseiniPaletteLabel on HosseiniPalette {
  String get title => switch (this) {
    HosseiniPalette.sageGreen => 'سبز مریم‌گلی',
    HosseiniPalette.iceBlue => 'آبی یخی',
    HosseiniPalette.warmChampagne => 'شامپاینی گرم',
    HosseiniPalette.matteGraphite => 'گرافیتی مات',
  };
  String get description => switch (this) {
    HosseiniPalette.sageGreen => 'آرام، طبیعی و مینیمال',
    HosseiniPalette.iceBlue => 'خنک، روشن و مدرن',
    HosseiniPalette.warmChampagne => 'گرم، روشن و ظریف',
    HosseiniPalette.matteGraphite => 'تیره ملایم با کنتراست خوانا',
  };
  bool get isDark => this == HosseiniPalette.matteGraphite;
}

@immutable
class HosseiniPaletteColors {
  const HosseiniPaletteColors({
    required this.primary, required this.secondary, required this.accent,
    required this.outline, required this.surface, required this.canvas,
    required this.ink, required this.muted, required this.dockIconMuted,
    required this.placeholder, required this.iconChip, required this.icon,
    required this.gold, required this.success, required this.favorite,
    required this.onPhoto, required this.glassFill, required this.glassBorder,
    required this.glassRing, required this.activePillFill,
    required this.activePillBorder, required this.activePillHighlight,
    required this.chipOverlay, required this.chipBorder, required this.cardShadow,
    required this.cardTopHighlight, required this.dockShadow, required this.createShadow,
    required this.createHighlight, required this.photoShadeStart,
    required this.photoPlaceholderStart, required this.photoPlaceholderEnd,
    required this.photoPlaceholderIcon, required this.midnight,
  });
  final Color primary, secondary, accent, outline, surface, canvas, ink, muted;
  final Color dockIconMuted, placeholder, iconChip, icon, gold, success, favorite, onPhoto;
  final Color glassFill, glassBorder, glassRing, activePillFill, activePillBorder;
  final Color activePillHighlight, chipOverlay, chipBorder, cardShadow, cardTopHighlight;
  final Color dockShadow, createShadow, createHighlight, photoShadeStart;
  final Color photoPlaceholderStart, photoPlaceholderEnd, photoPlaceholderIcon, midnight;

  RadialGradient get canvasGradient => RadialGradient(
    center: Alignment.topCenter, radius: 1.25,
    colors: [surface, canvas, accent], stops: const [0, .55, 1],
  );
  LinearGradient get cardGradient => LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [surface, Color.alphaBlend(const Color(0x0A000000), surface)],
  );
  LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [secondary, primary],
  );

  static HosseiniPaletteColors forPalette(HosseiniPalette palette) => switch (palette) {
    HosseiniPalette.sageGreen => const HosseiniPaletteColors(
      primary: Color(0xFF587261), secondary: Color(0xFF789483), accent: Color(0xFFEAF0EA),
      outline: Color(0xFFDDE6DE), surface: Color(0xFFFFFFFF), canvas: Color(0xFFF3F6F2),
      ink: Color(0xFF1D2A22), muted: Color(0xFF626E65), dockIconMuted: Color(0xFF68766C),
      placeholder: Color(0xFF98A49A), iconChip: Color(0xFFE9F0E9), icon: Color(0xFF4D6354),
      gold: Color(0xFF80683F), success: Color(0xFF4F9871), favorite: Color(0xFFB84E5B),
      onPhoto: Color(0xFFFFFFFF), glassFill: Color(0xBFFFFFFF), glassBorder: Color(0xEFFFFFFF),
      glassRing: Color(0x142A4935), activePillFill: Color(0x386F8C78),
      activePillBorder: Color(0xCCFFFFFF), activePillHighlight: Color(0x26FFFFFF),
      chipOverlay: Color(0x4D000000), chipBorder: Color(0x6BFFFFFF), cardShadow: Color(0x123B5A46),
      cardTopHighlight: Color(0xB3FFFFFF), dockShadow: Color(0x26000000),
      createShadow: Color(0x59607D6C), createHighlight: Color(0x59FFFFFF),
      photoShadeStart: Color(0x610A1710), photoPlaceholderStart: Color(0xFFDCE7DD),
      photoPlaceholderEnd: Color(0xFFBFCEC1), photoPlaceholderIcon: Color(0xFF829589),
      midnight: Color(0xFF202D25),
    ),
    HosseiniPalette.iceBlue => const HosseiniPaletteColors(
      primary: Color(0xFF356F83), secondary: Color(0xFF5795A7), accent: Color(0xFFE8F0F4),
      outline: Color(0xFFDCE5EB), surface: Color(0xFFFFFFFF), canvas: Color(0xFFF2F5F7),
      ink: Color(0xFF172535), muted: Color(0xFF5F6E7D), dockIconMuted: Color(0xFF6B7789),
      placeholder: Color(0xFF9AA6B6), iconChip: Color(0xFFE9EEF4), icon: Color(0xFF44546A),
      gold: Color(0xFF806B42), success: Color(0xFF559A83), favorite: Color(0xFFB84E5B),
      onPhoto: Color(0xFFFFFFFF), glassFill: Color(0xBFFFFFFF), glassBorder: Color(0xF2FFFFFF),
      glassRing: Color(0x140F1B2D), activePillFill: Color(0x386E7D94),
      activePillBorder: Color(0xCCFFFFFF), activePillHighlight: Color(0x26FFFFFF),
      chipOverlay: Color(0x4D000000), chipBorder: Color(0x6BFFFFFF), cardShadow: Color(0x12325080),
      cardTopHighlight: Color(0xB3FFFFFF), dockShadow: Color(0x29000000),
      createShadow: Color(0x59397C91), createHighlight: Color(0x59FFFFFF),
      photoShadeStart: Color(0x610A1423), photoPlaceholderStart: Color(0xFFDCE4EA),
      photoPlaceholderEnd: Color(0xFFBFCBD4), photoPlaceholderIcon: Color(0xFF8797A5),
      midnight: Color(0xFF17232D),
    ),
    HosseiniPalette.warmChampagne => const HosseiniPaletteColors(
      primary: Color(0xFF806B4B), secondary: Color(0xFFAE9875), accent: Color(0xFFF2EDE4),
      outline: Color(0xFFE8E0D3), surface: Color(0xFFFFFEFC), canvas: Color(0xFFF8F5EF),
      ink: Color(0xFF30291F), muted: Color(0xFF716657), dockIconMuted: Color(0xFF817667),
      placeholder: Color(0xFFAAA092), iconChip: Color(0xFFF0EADF), icon: Color(0xFF665943),
      gold: Color(0xFF7D6037), success: Color(0xFF648C70), favorite: Color(0xFFB84E5B),
      onPhoto: Color(0xFFFFFFFF), glassFill: Color(0xDFFFFFFF), glassBorder: Color(0xF5FFFFFF),
      glassRing: Color(0x1F51432F), activePillFill: Color(0x38A28D6B),
      activePillBorder: Color(0xCCFFFFFF), activePillHighlight: Color(0x26FFFFFF),
      chipOverlay: Color(0x4D000000), chipBorder: Color(0x6BFFFFFF), cardShadow: Color(0x174D3E29),
      cardTopHighlight: Color(0xB3FFFFFF), dockShadow: Color(0x26000000),
      createShadow: Color(0x59927B58), createHighlight: Color(0x59FFFFFF),
      photoShadeStart: Color(0x61302618), photoPlaceholderStart: Color(0xFFEAE2D4),
      photoPlaceholderEnd: Color(0xFFD2C5B0), photoPlaceholderIcon: Color(0xFF988A75),
      midnight: Color(0xFF30291F),
    ),
    HosseiniPalette.matteGraphite => const HosseiniPaletteColors(
      primary: Color(0xFF8CB7A1), secondary: Color(0xFFA5C7B5), accent: Color(0xFF394442),
      outline: Color(0xFF4A5753), surface: Color(0xFF303A37), canvas: Color(0xFF252E2B),
      ink: Color(0xFFEAF0EB), muted: Color(0xFFAAB8AF), dockIconMuted: Color(0xFFB0BDB5),
      placeholder: Color(0xFF87958D), iconChip: Color(0xFF3C4944), icon: Color(0xFFD0DDD4),
      gold: Color(0xFFD0B27A), success: Color(0xFF83C49A), favorite: Color(0xFFE28A91),
      onPhoto: Color(0xFF17211C), glassFill: Color(0xD92F3935), glassBorder: Color(0x665D7066),
      glassRing: Color(0x55000000), activePillFill: Color(0x555C806D),
      activePillBorder: Color(0x775E776A), activePillHighlight: Color(0x1FFFFFFF),
      chipOverlay: Color(0x66000000), chipBorder: Color(0x668A9A90), cardShadow: Color(0x55000000),
      cardTopHighlight: Color(0x335FFFFF), dockShadow: Color(0x70000000),
      createShadow: Color(0x668CB7A1), createHighlight: Color(0x335FFFFF),
      photoShadeStart: Color(0x99000000), photoPlaceholderStart: Color(0xFF47544E),
      photoPlaceholderEnd: Color(0xFF303B36), photoPlaceholderIcon: Color(0xFFB0BEB5),
      midnight: Color(0xFF151D19),
    ),
  };
}

abstract final class HColors {
  static HosseiniPaletteColors _current = HosseiniPaletteColors.forPalette(HosseiniPalette.sageGreen);
  static void usePalette(HosseiniPalette palette) => _current = HosseiniPaletteColors.forPalette(palette);
  static Color get primary => _current.primary;
  static Color get secondary => _current.secondary;
  static Color get accent => _current.accent;
  static Color get outline => _current.outline;
  static Color get surface => _current.surface;
  static Color get canvas => _current.canvas;
  static Color get ink => _current.ink;
  static Color get muted => _current.muted;
  static Color get dockIconMuted => _current.dockIconMuted;
  static Color get placeholder => _current.placeholder;
  static Color get iconChip => _current.iconChip;
  static Color get icon => _current.icon;
  static Color get gold => _current.gold;
  static Color get success => _current.success;
  static Color get favorite => _current.favorite;
  static Color get onPhoto => _current.onPhoto;
  static Color get glassFill => _current.glassFill;
  static Color get glassBorder => _current.glassBorder;
  static Color get glassRing => _current.glassRing;
  static Color get activePillFill => _current.activePillFill;
  static Color get activePillBorder => _current.activePillBorder;
  static Color get activePillHighlight => _current.activePillHighlight;
  static Color get chipOverlay => _current.chipOverlay;
  static Color get chipBorder => _current.chipBorder;
  static Color get cardShadow => _current.cardShadow;
  static Color get cardTopHighlight => _current.cardTopHighlight;
  static Color get dockShadow => _current.dockShadow;
  static Color get createShadow => _current.createShadow;
  static Color get createHighlight => _current.createHighlight;
  static Color get photoShadeStart => _current.photoShadeStart;
  static Color get photoPlaceholderStart => _current.photoPlaceholderStart;
  static Color get photoPlaceholderEnd => _current.photoPlaceholderEnd;
  static Color get photoPlaceholderIcon => _current.photoPlaceholderIcon;
  static Color get midnight => _current.midnight;
  static Color get teal => _current.primary;
  static RadialGradient get canvasGradient => _current.canvasGradient;
  static LinearGradient get cardGradient => _current.cardGradient;
  static LinearGradient get primaryGradient => _current.primaryGradient;

  // The launch orb intentionally retains its original identity materials.
  static const orbLaunchCanvas = Color(0xFFF5FBFF);
  static const orbLaunchAccent = Color(0xFFBCE7FF);
  static const orbBorder = Color(0xEFFFFFFF);
  static const orbInnerBorder = Color(0x61FFFFFF);
  static const orbSheenStrong = Color(0x8FFFFFFF);
  static const orbSheenSoft = Color(0x06FFFFFF);
  static const orbGlow = Color(0x3D78C6FF);
  static const orbInnerAccent = Color(0x1F78C6FF);
}

class HosseiniThemeController extends ChangeNotifier {
  HosseiniThemeController._() { HColors.usePalette(_palette); }
  static final instance = HosseiniThemeController._();
  static const _preferenceKey = 'hosseini_appearance_palette';
  HosseiniPalette _palette = HosseiniPalette.sageGreen;
  HosseiniPalette get palette => _palette;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_preferenceKey);
      if (saved == null) return;
      final match = HosseiniPalette.values.where((value) => value.name == saved);
      if (match.isEmpty) return;
      _palette = match.first;
      HColors.usePalette(_palette);
      notifyListeners();
    } catch (_) {
      // Keep the safe default when platform preferences are unavailable.
    }
  }

  Future<void> select(HosseiniPalette palette) async {
    if (_palette == palette) return;
    _palette = palette;
    HColors.usePalette(palette);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, palette.name);
  }
}

abstract final class HosseiniTheme {
  static ThemeData get light => forPalette(HosseiniPalette.sageGreen);
  static ThemeData forPalette(HosseiniPalette palette) {
    final colors = HosseiniPaletteColors.forPalette(palette);
    final brightness = palette.isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.primary, brightness: brightness,
      primary: colors.primary, onPrimary: colors.onPhoto,
      secondary: colors.secondary, onSecondary: colors.ink,
      surface: colors.surface, onSurface: colors.ink, outline: colors.outline,
      error: palette.isDark ? const Color(0xFFFFA4A4) : const Color(0xFFB94747),
    );
    const radius = 20.0;
    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: colors.outline, width: .8),
    );
    return ThemeData(
      useMaterial3: true, fontFamily: 'Vazirmatn', brightness: brightness,
      colorScheme: scheme, scaffoldBackgroundColor: colors.canvas,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas, foregroundColor: colors.ink,
        surfaceTintColor: Colors.transparent, elevation: 0, centerTitle: false,
        titleTextStyle: TextStyle(color: colors.ink, fontSize: 17,
          fontWeight: FontWeight.w500, fontFamily: 'Vazirmatn', letterSpacing: .2),
      ),
      cardTheme: CardThemeData(
        color: colors.surface, surfaceTintColor: Colors.transparent, elevation: 1,
        shadowColor: colors.primary.withValues(alpha: .10), margin: EdgeInsets.zero,
        shape: roundedShape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.muted), labelStyle: TextStyle(color: colors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colors.outline)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colors.outline)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colors.primary, width: 1.4)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface, indicatorColor: colors.primary.withValues(alpha: .22),
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary, foregroundColor: colors.onPhoto,
        elevation: 3, shape: const CircleBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface, selectedColor: colors.primary.withValues(alpha: .22),
        side: BorderSide(color: colors.outline),
        labelStyle: TextStyle(color: colors.ink, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      dividerTheme: DividerThemeData(color: colors.outline, thickness: .8, space: 1),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: colors.ink)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: colors.primary, foregroundColor: colors.onPhoto,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: colors.ink, side: BorderSide(color: colors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      iconTheme: IconThemeData(color: colors.ink),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        fontFamily: 'Vazirmatn', bodyColor: colors.ink, displayColor: colors.ink),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.ink, contentTextStyle: TextStyle(color: colors.surface),
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }
}
