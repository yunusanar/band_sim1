import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const background = Color(0xFF120B1E);
  static const surface = Color(0xFF1F1530);
  static const surfaceHigh = Color(0xFF2A1E42);
  static const border = Color(0xFF3A2C58);
  static const primary = Color(0xFFFF4F9A);
  static const secondary = Color(0xFF7C5CFC);
  static const accentCyan = Color(0xFF5CE1E6);
  static const textPrimary = Color(0xFFF5F1FF);
  static const textSecondary = Color(0xFFB6AECB);
  static const rarityCommon = Color(0xFF9AA3AF);
  static const rarityRare = Color(0xFF4FC3F7);
  static const rarityEpic = Color(0xFFB388FF);
  static const rarityLegendary = Color(0xFFFFD166);
  static const success = Color(0xFF4CAF50);
  static const danger = Color(0xFFEF5350);
  static const warning = Color(0xFFFFB74D);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
      ),
      textTheme: base.textTheme.copyWith(
        displayLarge: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: 1.5),
        displayMedium: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        headlineMedium: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineSmall: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        titleMedium: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        bodyLarge: const TextStyle(fontSize: 16, color: AppColors.textPrimary, height: 1.6),
        bodyMedium: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
        labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }

  static Color rarityColor(String name) {
    switch (name) {
      case 'rare': return AppColors.rarityRare;
      case 'epic': return AppColors.rarityEpic;
      case 'legendary': return AppColors.rarityLegendary;
      default: return AppColors.rarityCommon;
    }
  }
}
