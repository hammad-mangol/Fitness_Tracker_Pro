import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeController {
  static final ValueNotifier<bool> darkMode = ValueNotifier<bool>(true);
  static bool get isDark => darkMode.value;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    darkMode.value = prefs.getBool('dark_mode') ?? true;
  }

  static Future<void> setDarkMode(bool value) async {
    darkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }
}

class AppColors {
  static const _darkBackground = Color(0xFF090909);
  static const _darkSurface = Color(0xFF121212);
  static const _darkCard = Color(0xFF1B1715);
  static const _darkWhite = Color(0xFFFFFFFF);
  static const _darkMuted = Color(0xFFA6A09C);
  static const _darkOutline = Color(0xFF4B4643);

  static const _lightBackground = Color(0xFFF4F5F7);
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightCard = Color(0xFFE9EBEF);
  static const _lightWhite = Color(0xFF17191D);
  static const _lightMuted = Color(0xFF666D78);
  static const _lightOutline = Color(0xFFD0D4DA);

  static Color get background => AppThemeController.isDark ? _darkBackground : _lightBackground;
  static Color get surface => AppThemeController.isDark ? _darkSurface : _lightSurface;
  static Color get card => AppThemeController.isDark ? _darkCard : _lightCard;
  static const orange = Color(0xFFFF650D);
  static const secondaryOrange = Color(0xFFFF8A24);
  static const red = Color(0xFFF04424);
  static Color get white => AppThemeController.isDark ? _darkWhite : _lightWhite;
  static Color get muted => AppThemeController.isDark ? _darkMuted : _lightMuted;
  static Color get outline => AppThemeController.isDark ? _darkOutline : _lightOutline;
  static Color get line => outline;
}

class AppTheme {
  static ThemeData theme(bool dark) {
    final base = dark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
    final foreground = dark ? Colors.white : const Color(0xFF17191D);
    final muted = dark ? const Color(0xFFA6A09C) : const Color(0xFF666D78);
    return base.copyWith(
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: dark ? const Color(0xFF090909) : const Color(0xFFF4F5F7),
      colorScheme: dark
          ? ColorScheme.dark(primary: AppColors.orange, secondary: AppColors.secondaryOrange, surface: Color(0xFF121212), error: Color(0xFFDE3730))
          : ColorScheme.light(primary: AppColors.orange, secondary: AppColors.secondaryOrange, surface: Color(0xFFFFFFFF), error: Color(0xFFB3261E)),
      textTheme: base.textTheme.copyWith(
        displayLarge: GoogleFonts.archivo(fontSize: 32, fontWeight: FontWeight.w800, color: foreground),
        headlineLarge: GoogleFonts.archivo(fontSize: 24, fontWeight: FontWeight.w700, color: foreground),
        headlineMedium: GoogleFonts.archivo(fontSize: 20, fontWeight: FontWeight.w700, color: foreground),
        bodyLarge: GoogleFonts.commissioner(fontSize: 16, color: foreground),
        bodyMedium: GoogleFonts.commissioner(fontSize: 14, color: muted),
      ),
      appBarTheme: AppBarTheme(backgroundColor: dark ? const Color(0xFF090909) : const Color(0xFFF4F5F7), foregroundColor: foreground, elevation: 0, centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF1B1715) : const Color(0xFFE9EBEF),
        hintStyle: TextStyle(color: muted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: dark ? Colors.white12 : const Color(0xFFD0D4DA))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: dark ? Colors.white12 : const Color(0xFFD0D4DA))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.orange)),
      ),
    );
  }
}
