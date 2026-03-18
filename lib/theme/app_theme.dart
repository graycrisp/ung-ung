import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.neonCyan,
          secondary: AppColors.neonPink,
          surface: AppColors.surface,
          background: AppColors.background,
        ),
        fontFamily: 'Courier New',
        textTheme: TextTheme(
          displayLarge: const TextStyle(
            color: AppColors.neonCyan,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          titleMedium: const TextStyle(
            color: AppColors.neonCyan,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
          bodySmall: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            letterSpacing: 1,
          ),
          labelSmall: TextStyle(
            color: AppColors.textMuted,
            fontSize: 8,
            letterSpacing: 3,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}
