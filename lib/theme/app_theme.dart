import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C4CF1);
  static const Color primaryDark = Color(0xFF5B3FE0);
  static const Color primaryLight = Color(0xFF8E6BFF);
  static const Color accent = Color(0xFFD9D0FF);
  static const Color background = Color(0xFFF6F3FF);
  static const Color surface = Colors.white;
  static const Color outerBackground = Color(0xFF1B1830);
  static const Color textMuted = Colors.grey;
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        bodyMedium: TextStyle(fontSize: 14),
        bodySmall: TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
