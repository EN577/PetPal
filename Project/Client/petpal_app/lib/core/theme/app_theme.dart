import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Main Colors
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primaryMain,
        primaryContainer: AppColors.primary300,
        onPrimary: AppColors.white,
        secondary: AppColors.secondaryMain,
        secondaryContainer: AppColors.secondary50,
        onSecondary: AppColors.white,
        error: AppColors.error300,
        onError: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.gray900,
      ),

      // Global Typography
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.screenTitle,
        titleLarge: AppTextStyles.sectionTitle,
        titleMedium: AppTextStyles.sectionInnerTitle,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.oneLinerRegular,
        labelLarge: AppTextStyles.oneLinerSemibold,
        bodySmall: AppTextStyles.smallRegular,
        labelSmall: AppTextStyles.smallSemibold,
      ),

      // Scaffold
      scaffoldBackgroundColor: AppColors.white,

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        elevation: 0,
        titleTextStyle: AppTextStyles.sectionTitle,
        iconTheme: IconThemeData(color: AppColors.dark),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryMain,
          foregroundColor: AppColors.white,
          textStyle: AppTextStyles.oneLinerSemibold,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.gray100,
        hintStyle: AppTextStyles.sectionInnerTitle.copyWith(
          color: AppColors.gray400,
        ),
        labelStyle: AppTextStyles.sectionInnerTitle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}