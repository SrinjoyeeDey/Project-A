import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Balanced Healthcare Typography Scale using Inter with tabular numerals:
/// Crisp, legible proportions across mobile (360–440px) and desktop,
/// scaling smoothly with Settings -> Accessibility Text Size (1.0x / 1.15x / 1.3x).
class AppTypography {
  AppTypography._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle get displayLarge => GoogleFonts.inter(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.obsidian,
        letterSpacing: -0.6,
        height: 1.2,
        fontFeatures: tabular,
      );

  static TextStyle get headingLarge => GoogleFonts.inter(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: AppColors.obsidian,
        letterSpacing: -0.4,
        height: 1.25,
      );

  static TextStyle get headingMedium => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.obsidian,
        letterSpacing: -0.25,
        height: 1.3,
      );

  static TextStyle get headingSmall => GoogleFonts.inter(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: AppColors.obsidian,
        letterSpacing: -0.15,
        height: 1.35,
      );

  static TextStyle get button => GoogleFonts.inter(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.25,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.bodyText,
        height: 1.5,
        fontFeatures: tabular,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.bodyText,
        height: 1.5,
        fontFeatures: tabular,
      );

  static TextStyle get bodySmall => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryText,
        height: 1.45,
        fontFeatures: tabular,
      );

  static TextStyle get labelLarge => GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: AppColors.obsidian,
        letterSpacing: -0.1,
        height: 1.35,
        fontFeatures: tabular,
      );

  static TextStyle get labelMedium => GoogleFonts.inter(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: AppColors.secondaryText,
        letterSpacing: 0.1,
        height: 1.3,
        fontFeatures: tabular,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
        height: 1.4,
        fontFeatures: tabular,
      );
}
