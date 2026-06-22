import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DexTheme {
  // Theme Color Palette
  static const Color primaryDark = Color(0xFF0E0E10); // Deep blackish charcoal
  static const Color secondaryDark = Color(0xFF17171C); // Obsidian grey
  static const Color surfaceDark = Color(0xFF222228); // Medium charcoal grey
  static const Color borderDark = Color(0xFF33333E); // Subtle grey border

  // Accent Colors
  static const Color accentCyan = Color(
    0xFFFFCC29,
  ); // Premium Yellow (Logo main color)
  static const Color accentViolet = Color(0xFF8E8E93); // Sleek metallic grey
  static const Color accentPink = Color.fromARGB(
    255,
    228,
    58,
    49,
  ); // Premium Red (for alerts/errors)
  static const Color textHigh = Color(0xFFF8FAFC);
  static const Color textMedium = Color(0xFF94A3B8);
  static const Color textLow = Color(0xFF64748B);

  // Theme Data Builder
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      primaryColor: accentCyan,
      colorScheme: const ColorScheme.dark(
        primary: accentCyan,
        secondary: accentViolet,
        surface: secondaryDark,
        onSurface: textHigh,
        error: accentPink,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme.copyWith(
          displayLarge: TextStyle(
            color: textHigh,
            fontWeight: FontWeight.w800,
            fontSize: 32,
            letterSpacing: -0.5,
          ),
          displayMedium: TextStyle(
            color: textHigh,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
          bodyLarge: TextStyle(color: textHigh, fontSize: 16, height: 1.5),
          bodyMedium: TextStyle(color: textMedium, fontSize: 14, height: 1.5),
          labelLarge: TextStyle(
            color: textHigh,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      // Card Theme
      cardTheme: CardThemeData(
        color: surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderDark, width: 1),
        ),
        elevation: 0,
      ),
      // Slider Theme
      sliderTheme: SliderThemeData(
        activeTrackColor: accentCyan,
        inactiveTrackColor: borderDark,
        thumbColor: accentCyan,
        overlayColor: accentCyan.withValues(alpha: 0.2),
        trackHeight: 4,
        valueIndicatorColor: surfaceDark,
        valueIndicatorTextStyle: const TextStyle(
          color: accentCyan,
          fontWeight: FontWeight.bold,
        ),
      ),
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderDark, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderDark, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accentCyan, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textLow),
      ),
      // Scrollbar Theme
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(borderDark),
        trackColor: WidgetStateProperty.all(primaryDark),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
      ),
    );
  }

  // Light Theme Colors
  static const Color primaryLight = Color(
    0xFFF8FAFC,
  ); // Clean slate-white background
  static const Color secondaryLight = Color(0xFFFFFFFF); // Pure white surfaces
  static const Color surfaceLight = Color(0xFFF1F5F9); // Light grey cards
  static const Color borderLight = Color(0xFFE2E8F0); // Subtle grey border
  static const Color textHighLight = Color(0xFF0F172A); // Deep slate text
  static const Color textMediumLight = Color(0xFF475569); // Slate body text
  static const Color textLowLight = Color(0xFF64748B); // Faded grey details

  // Light Theme Data Builder
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: primaryLight,
      primaryColor: accentCyan,
      colorScheme: const ColorScheme.light(
        primary: accentCyan,
        secondary: accentViolet,
        surface: secondaryLight,
        onSurface: textHighLight,
        error: accentPink,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.light().textTheme.copyWith(
          displayLarge: const TextStyle(
            color: textHighLight,
            fontWeight: FontWeight.w800,
            fontSize: 32,
            letterSpacing: -0.5,
          ),
          displayMedium: const TextStyle(
            color: textHighLight,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
          bodyLarge: const TextStyle(
            color: textHighLight,
            fontSize: 16,
            height: 1.5,
          ),
          bodyMedium: const TextStyle(
            color: textMediumLight,
            fontSize: 14,
            height: 1.5,
          ),
          labelLarge: const TextStyle(
            color: textHighLight,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      // Card Theme
      cardTheme: CardThemeData(
        color: surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLight, width: 1),
        ),
        elevation: 0,
      ),
      // Slider Theme
      sliderTheme: SliderThemeData(
        activeTrackColor: accentCyan,
        inactiveTrackColor: borderLight,
        thumbColor: accentCyan,
        overlayColor: accentCyan.withValues(alpha: 0.2),
        trackHeight: 4,
        valueIndicatorColor: surfaceLight,
        valueIndicatorTextStyle: const TextStyle(
          color: accentCyan,
          fontWeight: FontWeight.bold,
        ),
      ),
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: secondaryLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: borderLight, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: borderLight, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: accentCyan, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textLowLight),
      ),
      // Scrollbar Theme
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(borderLight),
        trackColor: WidgetStateProperty.all(primaryLight),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
      ),
    );
  }
}

extension ThemeColors on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get primaryColor =>
      isDarkMode ? DexTheme.primaryDark : DexTheme.primaryLight;
  Color get secondaryColor =>
      isDarkMode ? DexTheme.secondaryDark : DexTheme.secondaryLight;
  Color get surfaceColor =>
      isDarkMode ? DexTheme.surfaceDark : DexTheme.surfaceLight;
  Color get borderColor =>
      isDarkMode ? DexTheme.borderDark : DexTheme.borderLight;
  Color get textHigh => isDarkMode ? DexTheme.textHigh : DexTheme.textHighLight;
  Color get textMedium =>
      isDarkMode ? DexTheme.textMedium : DexTheme.textMediumLight;
  Color get textLow => isDarkMode ? DexTheme.textLow : DexTheme.textLowLight;
  Color get accentCyan => DexTheme.accentCyan;
  Color get accentViolet => DexTheme.accentViolet;
  Color get accentPink => DexTheme.accentPink;
}
