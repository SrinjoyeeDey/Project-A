import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(highContrast: false);

  static ThemeData get highContrastTheme => _buildTheme(highContrast: true);

  static ThemeData _buildTheme({required bool highContrast}) {
    final borderSideColor = highContrast
        ? AppColors.obsidian
        : AppColors.border;
    final borderWidth = highContrast ? 1.8 : 1.15;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.offWhite,
      colorScheme: ColorScheme.light(
        primary: AppColors.obsidian,
        onPrimary: AppColors.white,
        secondary: AppColors.forestGreen,
        onSecondary: AppColors.white,
        tertiary: AppColors.mintSage,
        onTertiary: AppColors.obsidian,
        surface: AppColors.white,
        onSurface: highContrast ? Colors.black : AppColors.bodyText,
        error: AppColors.error,
        onError: AppColors.white,
        outline: borderSideColor,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge,
        headlineLarge: AppTypography.headingLarge,
        headlineMedium: AppTypography.headingMedium,
        headlineSmall: AppTypography.headingSmall,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLarge,
        labelMedium: AppTypography.labelMedium,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.obsidian,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headingSmall.copyWith(fontSize: 20),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderSideColor, width: borderWidth),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.placeholderText,
          fontSize: 15,
        ),
        labelStyle: AppTypography.labelLarge.copyWith(
          color: AppColors.secondaryText,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderSideColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderSideColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.forestGreen,
            width: highContrast ? 2.4 : 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 2.0),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: highContrast ? AppColors.obsidian : AppColors.divider,
        thickness: highContrast ? 1.2 : 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.warmApricot,
        checkmarkColor: AppColors.obsidian,
        labelStyle: AppTypography.labelLarge.copyWith(
          fontSize: 13.5,
          color: AppColors.obsidian,
        ),
        secondaryLabelStyle: AppTypography.labelLarge.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: AppColors.obsidian,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderSideColor, width: borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.obsidian,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
