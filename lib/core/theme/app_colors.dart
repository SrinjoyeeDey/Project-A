import 'package:flutter/material.dart';

/// Calm Editorial Autism-Support Palette inspired by the reference UI:
/// Crisp White canvas, Soft Mint-Sage (#DDF4D6), Warm Apricot (#F7A863), Deep Ink (#111315).
class AppColors {
  AppColors._();

  // Primary Ink & Accents
  static const Color primaryTeal = Color(0xFF111315); // Deep Ink Charcoal
  static const Color primaryTealLight = Color(0xFFDDF4D6); // Soft Mint-Sage
  static const Color primaryTealDark = Color(0xFF111315);

  static const Color mintSage = Color(0xFFDDF4D6);
  static const Color mintSageSoft = Color(0xFFEEF9EA);
  static const Color warmApricot = Color(0xFFF7A863);
  static const Color warmApricotSoft = Color(0xFFFCEAD6);

  // Canvas & Surfaces
  static const Color deepNavy = Color(0xFF111315);
  static const Color warmCream = Color(0xFFFAFBF9);
  static const Color offWhite = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color frostedBlue = Color(0xFFEEF9EA);

  // Status Accents
  static const Color verifiedBg = Color(0xFFDDF4D6);
  static const Color verifiedInk = Color(0xFF1E5B32);

  static const Color amberBg = Color(0xFFFCEAD6);
  static const Color amberInk = Color(0xFF8C4E12);

  static const Color infoBg = Color(0xFFF2F4F7);
  static const Color infoInk = Color(0xFF111315);

  static const Color limeAccent = Color(0xFFDDF4D6);
  static const Color lavenderAccent = Color(0xFFFCEAD6);
  static const Color lavenderInk = Color(0xFF8C4E12);
  static const Color neutralBadgeBg = Color(0xFFF2F4F7);
  static const Color neutralBadgeInk = Color(0xFF5A6068);

  static const Color softCoral = Color(0xFFF7A863);
  static const Color softCoralLight = Color(0xFFFCEAD6);

  static const Color warmYellow = Color(0xFFFCEAD6);
  static const Color warmYellowLight = Color(0xFFFCEAD6);

  static const Color softSage = Color(0xFFDDF4D6);
  static const Color softSageDark = Color(0xFF1E5B32);

  // Typography & Borders
  static const Color bodyText = Color(0xFF111315);
  static const Color secondaryText = Color(0xFF8C9197);
  static const Color placeholderText = Color(0xFFA5ABB2);

  static const Color border = Color(0xFFE6E8EB);
  static const Color activeBorder = Color(0xFF111315);
  static const Color progressTrack = Color(0xFFECEEF1);
  static const Color divider = Color(0xFFEFEFEF);
  static const Color error = Color(0xFFD15B56);
  static const Color errorLight = Color(0xFFFCECEC);

  static LinearGradient get darkSlatePillGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF111315), Color(0xFF23262A)],
      );

  static LinearGradient get frostedCardGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFEEF9EA)],
      );

  static List<BoxShadow> get softCardShadow => const [
        BoxShadow(
          color: Color(0x06111315),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];
}
