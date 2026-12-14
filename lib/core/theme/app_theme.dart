import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.deepMidnight,
      primaryColor: AppColors.electricTeal,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.electricTeal,
        secondary: AppColors.softAqua,
        surface: AppColors.darkTealSlate,
        onPrimary: AppColors.offWhite,
        onSecondary: AppColors.deepMidnight,
        onSurface: AppColors.offWhite,
        outline: AppColors.cardBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.deepMidnight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.offWhite),
        titleTextStyle: TextStyle(
          color: AppColors.offWhite,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.deepMidnight,
        scrimColor: Colors.black54,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkTealSlate,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(
            color: AppColors.cardBorder,
            width: 1,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkTealSlate,
        contentTextStyle: const TextStyle(
          color: AppColors.offWhite,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.offWhite,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: AppColors.offWhite,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: AppColors.offWhite,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: AppColors.offWhite,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: TextStyle(
          color: AppColors.mutedSilver,
          fontSize: 13,
          fontWeight: FontWeight.normal,
        ),
        labelMedium: TextStyle(
          color: AppColors.mutedSilver,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
