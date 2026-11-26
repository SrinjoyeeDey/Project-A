import 'package:flutter/material.dart';

/// Kindred Path Healthcare Design Tokens:
/// Warm off-white / crisp white canvas, muted natural green (#E1F5D6),
/// forest green (#1B5E3C), warm apricot attention (#FAA65C), deep charcoal (#0E0F11).
class AppColors {
  AppColors._();

  // Core Brand & Ink
  static const Color obsidian = Color(0xFF0E0F11);
  static const Color deepNavy = Color(0xFF0E0F11);
  static const Color forestGreen = Color(0xFF1B5E3C);
  static const Color primaryTeal = Color(0xFF1B5E3C);
  static const Color primaryTealLight = Color(0xFFE1F5D6);
  static const Color primaryTealDark = Color(0xFF14472D);

  // Signature Accents
  static const Color mintSage = Color(0xFFE1F5D6);
  static const Color mintSageSoft = Color(0xFFF3FAF0);
  static const Color warmApricot = Color(0xFFFAA65C);
  static const Color warmApricotSoft = Color(0xFFFEEAD6);

  // Canvas & Surfaces
  static const Color warmCream = Color(0xFFFAFBF9);
  static const Color offWhite = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF4F6F4);
  static const Color frostedBlue = Color(0xFFF3FAF0);
  static const Color gridLine = Color(0xFFECEDEE);

  // Status Accents (WCAG AA compliant text pairings)
  static const Color verifiedBg = Color(0xFFE1F5D6);
  static const Color verifiedInk = Color(0xFF14472D);

  static const Color amberBg = Color(0xFFFEEAD6);
  static const Color amberInk = Color(0xFF7A3E0A);

  static const Color infoBg = Color(0xFFF2F4F6);
  static const Color infoInk = Color(0xFF0E0F11);

  static const Color limeAccent = Color(0xFFE1F5D6);
  static const Color lavenderAccent = Color(0xFFFEEAD6);
  static const Color lavenderInk = Color(0xFF7A3E0A);
  static const Color neutralBadgeBg = Color(0xFFF2F4F6);
  static const Color neutralBadgeInk = Color(0xFF3E4349);

  static const Color softCoral = Color(0xFFFAA65C);
  static const Color softCoralLight = Color(0xFFFEEAD6);

  static const Color warmYellow = Color(0xFFFEEAD6);
  static const Color warmYellowLight = Color(0xFFFEEAD6);

  static const Color softSage = Color(0xFFE1F5D6);
  static const Color softSageDark = Color(0xFF14472D);

  // Accessible Typography & Crisp Borders (AA+ contrast)
  static const Color bodyText = Color(0xFF0E0F11);
  static const Color secondaryText = Color(0xFF555960);
  static const Color placeholderText = Color(0xFF6E737A);

  static const Color border = Color(0xFFD8DCE0);
  static const Color inkBorder = Color(0xFF0E0F11);
  static const Color activeBorder = Color(0xFF1B5E3C);
  static const Color progressTrack = Color(0xFFE4E7EA);
  static const Color divider = Color(0xFFE8EAEC);
  static const Color error = Color(0xFFC4342F);
  static const Color errorLight = Color(0xFFFCECEC);

  static LinearGradient get darkSlatePillGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0E0F11), Color(0xFF1C2124)],
      );

  static LinearGradient get frostedCardGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFF3FAF0)],
      );

  static List<BoxShadow> get softCardShadow => const [
        BoxShadow(
          color: Color(0x080E0F11),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get showcaseFrameShadow => const [
        BoxShadow(
          color: Color(0x180E0F11),
          blurRadius: 36,
          offset: Offset(0, 14),
        ),
      ];
}
