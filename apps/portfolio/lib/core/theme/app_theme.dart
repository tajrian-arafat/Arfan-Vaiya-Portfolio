import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static Color parseColor(String hex) {
    var value = hex.replaceAll('#', '');
    if (value.length == 6) value = 'FF$value';
    return Color(int.parse(value, radix: 16));
  }

  static ThemeData fromApiTheme(Map<String, dynamic> theme) {
    final primary = parseColor(theme['primary_color'] as String? ?? '#0B2F69');
    final accent = parseColor(theme['accent_color'] as String? ?? '#C9A227');
    final background = parseColor(theme['background_color'] as String? ?? '#FAF8F5');

    final headingFont = _headingTextTheme(theme['heading_font'] as String? ?? 'Fraunces');
    final bodyFont = _bodyTextTheme(theme['body_font'] as String? ?? 'DM Sans');

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: accent,
      surface: background,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFF1A1A2E),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        displayLarge: headingFont.copyWith(fontSize: 48, fontWeight: FontWeight.w600, color: primary),
        displayMedium: headingFont.copyWith(fontSize: 36, fontWeight: FontWeight.w600, color: primary),
        displaySmall: headingFont.copyWith(fontSize: 28, fontWeight: FontWeight.w600, color: primary),
        headlineLarge: headingFont.copyWith(fontSize: 32, fontWeight: FontWeight.w600, color: primary),
        headlineMedium: headingFont.copyWith(fontSize: 24, fontWeight: FontWeight.w600, color: primary),
        headlineSmall: headingFont.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
        titleLarge: headingFont.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
        titleMedium: bodyFont.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
        titleSmall: bodyFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        bodyLarge: bodyFont.copyWith(fontSize: 16, height: 1.6),
        bodyMedium: bodyFont.copyWith(fontSize: 14, height: 1.5),
        bodySmall: bodyFont.copyWith(fontSize: 12, height: 1.4),
        labelLarge: bodyFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: headingFont.copyWith(fontSize: 18, fontWeight: FontWeight.w600, color: primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: bodyFont.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: primary.withValues(alpha: 0.08)),
        ),
        color: Colors.white,
        shadowColor: primary.withValues(alpha: 0.14),
      ),
      dividerTheme: DividerThemeData(color: primary.withValues(alpha: 0.1)),
    );
  }

  static TextStyle _headingTextTheme(String fontName) {
    return switch (fontName.toLowerCase()) {
      'fraunces' => GoogleFonts.fraunces(),
      'playfair display' => GoogleFonts.playfairDisplay(),
      'lora' => GoogleFonts.lora(),
      _ => GoogleFonts.fraunces(),
    };
  }

  static TextStyle _bodyTextTheme(String fontName) {
    return switch (fontName.toLowerCase()) {
      'dm sans' => GoogleFonts.dmSans(),
      'inter' => GoogleFonts.inter(),
      'source sans 3' => GoogleFonts.sourceSans3(),
      _ => GoogleFonts.dmSans(),
    };
  }
}
