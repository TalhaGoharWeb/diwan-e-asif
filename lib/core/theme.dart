import 'package:flutter/material.dart';

/// Design tokens from the v7 lib-reference design (08-v7-lib-reference-design.md).
/// v7 is authoritative on LOOK; the v6 master brief is authoritative on
/// structure and v1 scope.
enum AppThemeMode { light, dark, warmBook, system }

enum ReaderTheme { light, dark, sepia }

class AppColors {
  final Color bg;
  final Color surface;
  final Color surfaceSubtle;
  final Color text;
  final Color secondary;
  final Color muted;
  final Color border;
  final Color primary;
  final Color gold;
  final Color goldDark;
  final Color success;
  final Color warning;

  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceSubtle,
    required this.text,
    required this.secondary,
    required this.muted,
    required this.border,
    required this.primary,
    required this.gold,
    required this.goldDark,
    required this.success,
    required this.warning,
  });

  static const light = AppColors(
    bg: Color(0xFFFAF8F5),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF3EFE7),
    text: Color(0xFF1A1F1C),
    secondary: Color(0xFF535D57),
    muted: Color(0xFF7D8782),
    border: Color(0xFFE5DDD0),
    primary: Color(0xFF0F5132),
    gold: Color(0xFFC5A059),
    goldDark: Color(0xFF9E7C38),
    success: Color(0xFF198754),
    warning: Color(0xFFE67E22),
  );

  static const dark = AppColors(
    bg: Color(0xFF0F1412),
    surface: Color(0xFF17201C),
    surfaceSubtle: Color(0xFF1F2B26),
    text: Color(0xFFF0F4F1),
    secondary: Color(0xFFA2ABA5),
    muted: Color(0xFF78837D),
    border: Color(0xFF28362F),
    primary: Color(0xFF198754),
    gold: Color(0xFFC5A059),
    goldDark: Color(0xFFDFBF7A),
    success: Color(0xFF198754),
    warning: Color(0xFFE67E22),
  );

  static const warmBook = AppColors(
    bg: Color(0xFFF4EDE2),
    surface: Color(0xFFFAF5EC),
    surfaceSubtle: Color(0xFFEBE0D0),
    text: Color(0xFF2A2016),
    secondary: Color(0xFF6B5A49),
    muted: Color(0xFF8F7E6D),
    border: Color(0xFFDFD1BE),
    primary: Color(0xFF603813),
    gold: Color(0xFFC5A059),
    goldDark: Color(0xFF9E7C38),
    success: Color(0xFF198754),
    warning: Color(0xFFE67E22),
  );
}

class ReaderColors {
  final Color bg;
  final Color text;
  final Color muted;
  const ReaderColors({required this.bg, required this.text, required this.muted});

  static const light = ReaderColors(
    bg: Color(0xFFFDFBF7),
    text: Color(0xFF1E1B16),
    muted: Color(0xFF6E675C),
  );
  static const dark = ReaderColors(
    bg: Color(0xFF141412),
    text: Color(0xFFEDE8DC),
    muted: Color(0xFFA8A193),
  );
  static const sepia = ReaderColors(
    bg: Color(0xFFF4EAD5),
    text: Color(0xFF3B2F1E),
    muted: Color(0xFF7A6A4F),
  );
}

/// Type scale (v6 brief + v7 lib): Nastaleeq, never artificially bold.
class AppText {
  static const String urduFamily = 'NafeesNastaleeq';
  static const List<String> urduFallback = ['NotoNastaliqUrdu'];

  static TextStyle urdu(
    Color color,
    double size, {
    double height = 1.9,
  }) =>
      TextStyle(
        fontFamily: urduFamily,
        fontFamilyFallback: urduFallback,
        color: color,
        fontSize: size,
        height: height,
      );

  /// UI text (controls, labels): same Nastaleeq family, tighter height.
  static TextStyle ui(Color color, double size) => TextStyle(
        fontFamily: urduFamily,
        fontFamilyFallback: urduFallback,
        color: color,
        fontSize: size,
        height: 1.6,
      );

  static TextStyle latin(Color color, double size) => TextStyle(
        color: color,
        fontSize: size,
        height: 1.4,
      );
}

/// ThemeExtension carrying the v7 AppColors so widgets can read them.
class AppColorsExt extends ThemeExtension<AppColorsExt> {
  final AppColors colors;
  const AppColorsExt(this.colors);

  @override
  AppColorsExt copyWith({AppColors? colors}) =>
      AppColorsExt(colors ?? this.colors);

  @override
  AppColorsExt lerp(ThemeExtension<AppColorsExt>? other, double t) =>
      other is AppColorsExt ? other : this;
}

/// Sher font-size steps (brief): 16 / 18 / 20 / 24 / 28 sp.
const List<double> sherFontSteps = [16, 18, 20, 24, 28];

ThemeData buildTheme(AppColors c) {
  return ThemeData(
    extensions: [AppColorsExt(c)],
    brightness: c == AppColors.dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: c.bg,
    colorScheme: ColorScheme(
      brightness: c == AppColors.dark ? Brightness.dark : Brightness.light,
      primary: c.primary,
      onPrimary: Colors.white,
      secondary: c.gold,
      onSecondary: c.text,
      surface: c.surface,
      onSurface: c.text,
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: c.text,
      centerTitle: true,
      titleTextStyle: AppText.urdu(c.text, 18, height: 1.7),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.border, width: 1),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.surface,
      selectedItemColor: c.primary,
      unselectedItemColor: c.secondary,
      selectedLabelStyle: AppText.ui(c.primary, 11),
      unselectedLabelStyle: AppText.ui(c.secondary, 11),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    dividerColor: c.border,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.text,
      contentTextStyle: AppText.ui(c.surface, 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.primary, width: 1.5),
      ),
      hintStyle: AppText.ui(c.muted, 13),
    ),
    textTheme: TextTheme(
      bodyMedium: AppText.urdu(c.text, 15, height: 1.8),
      titleMedium: AppText.urdu(c.text, 18, height: 1.7),
    ),
  );
}
