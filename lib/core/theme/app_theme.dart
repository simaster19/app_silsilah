import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color bgBlack = Color(0xFF050606);
  static const Color surfaceCard = Color(0xFF121415);
  static const Color surfaceElevated = Color(0xFF1A1D1F);
  static const Color borderSubtle = Color(0xFF262C2F);

  static const Color heroTeal = Color(0xFF0D4D5E);
  static const Color heroEmerald = Color(0xFF094934);
  static const Color accentMint = Color(0xFF34D399);
  static const Color accentSky = Color(0xFF60A5FA);
  static const Color accentRose = Color(0xFFF472B6);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accentMint,
      onPrimary: AppColors.bgBlack,
      secondary: AppColors.heroTeal,
      onSecondary: AppColors.textPrimary,
      surface: AppColors.surfaceCard,
      onSurface: AppColors.textPrimary,
      outline: AppColors.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bgBlack,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgBlack,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceCard,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentMint, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.4),
        ),
      ),
    );
  }
}
