import 'package:flutter/material.dart';

/// Scandinavian Minimal Design System (Charcoal #1C1D20, Lime #C5F13A, Lavender #E4CEFF, Cool Grey #F6F6F7).
class AppColors {
  AppColors._();

  // Primary brand & action ink
  static const Color primaryTeal = Color(0xFF1C1D20);
  static const Color primaryTealLight = Color(0xFFF0F1F4);
  static const Color primaryTealDark = Color(0xFF18191C);

  // Canvas & Surfaces
  static const Color deepNavy = Color(0xFF18191C);
  static const Color warmCream = Color(0xFFF6F6F7);
  static const Color offWhite = Color(0xFFF6F6F7);
  static const Color white = Color(0xFFFFFFFF);

  // Status Accents (from reference screenshot)
  static const Color limeAccent = Color(0xFFC5F13A);
  static const Color lavenderAccent = Color(0xFFE4CEFF);
  static const Color lavenderInk = Color(0xFF2D1B4E);
  static const Color neutralBadgeBg = Color(0xFFECEDF0);
  static const Color neutralBadgeInk = Color(0xFF5F636E);

  static const Color softCoral = Color(0xFFE4CEFF);
  static const Color softCoralLight = Color(0xFFF5EEFF);

  static const Color warmYellow = Color(0xFFC5F13A);
  static const Color warmYellowLight = Color(0xFFF4FCE0);

  static const Color softSage = Color(0xFFC5F13A);
  static const Color softSageDark = Color(0xFF18191C);

  // Typography & Borders
  static const Color bodyText = Color(0xFF18191C);
  static const Color secondaryText = Color(0xFF7D818B);
  static const Color placeholderText = Color(0xFF9EA2AC);

  static const Color border = Color(0xFFEAEBEF);
  static const Color activeBorder = Color(0xFF1C1D20);
  static const Color progressTrack = Color(0xFFECEDF0);
  static const Color divider = Color(0xFFECEDF0);
  static const Color error = Color(0xFFD15B56);
  static const Color errorLight = Color(0xFFFCECEC);

  static List<BoxShadow> get softCardShadow => const [
        BoxShadow(
          color: Color(0x0518191C),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ];
}
