import 'package:flutter/material.dart';
import 'sawt_colors.dart';

class SawtTheme {
  const SawtTheme._();

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: SawtColors.gold,
      onPrimary: SawtColors.black,
      secondary: SawtColors.goldDark,
      surface: SawtColors.charcoal,
      onSurface: SawtColors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: SawtColors.black,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SawtColors.charcoal,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SawtColors.gold,
          foregroundColor: SawtColors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
