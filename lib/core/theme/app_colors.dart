import 'package:flutter/material.dart';

/// Frosted Slate-Blue & Ice-White Design System matching the reference UI.
class AppColors {
  AppColors._();

  // Primary Slate-Navy & Ice-Blue accents
  static const Color primaryTeal = Color(0xFF1C304A); // Deep Slate Navy
  static const Color primaryTealLight = Color(0xFFEAF1F8); // Frosted Ice-Blue
  static const Color primaryTealDark = Color(0xFF142336); // Midnight Slate

  // Atmospheric Hero Gradient stops
  static const Color heroSlateTop = Color(0xFF5D7B96);
  static const Color heroSlateMid = Color(0xFF8FA7BC);
  static const Color heroSlateBottom = Color(0xFFD5E1EC);

  // Canvas & Surfaces
  static const Color deepNavy = Color(0xFF142336);
  static const Color warmCream = Color(0xFFF7F9FB);
  static const Color offWhite = Color(0xFFF7F9FB);
  static const Color white = Color(0xFFFFFFFF);
  static const Color frostedBlue = Color(0xFFEEF5FB);

  // Status Accents (Mint Verified, Amber Review, Ice-Blue Info)
  static const Color verifiedBg = Color(0xFFE6F6ED);
  static const Color verifiedInk = Color(0xFF238653);

  static const Color amberBg = Color(0xFFFDF3DF);
  static const Color amberInk = Color(0xFFB37619);

  static const Color infoBg = Color(0xFFE7F0FA);
  static const Color infoInk = Color(0xFF28598A);

  static const Color limeAccent = Color(0xFFE6F6ED);
  static const Color lavenderAccent = Color(0xFFE7F0FA);
  static const Color lavenderInk = Color(0xFF28598A);
  static const Color neutralBadgeBg = Color(0xFFEEF2F6);
  static const Color neutralBadgeInk = Color(0xFF5F7082);

  static const Color softCoral = Color(0xFFB37619);
  static const Color softCoralLight = Color(0xFFFDF3DF);

  static const Color warmYellow = Color(0xFFFDF3DF);
  static const Color warmYellowLight = Color(0xFFFDF3DF);

  static const Color softSage = Color(0xFFE6F6ED);
  static const Color softSageDark = Color(0xFF238653);

  // Typography & Borders
  static const Color bodyText = Color(0xFF142336);
  static const Color secondaryText = Color(0xFF6B7C8E);
  static const Color placeholderText = Color(0xFF96A5B4);

  static const Color border = Color(0xFFE3EBF2);
  static const Color activeBorder = Color(0xFF2B4666);
  static const Color progressTrack = Color(0xFFE5ECF3);
  static const Color divider = Color(0xFFE8EFF5);
  static const Color error = Color(0xFFD15B56);
  static const Color errorLight = Color(0xFFFCECEC);

  static LinearGradient get darkSlatePillGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF152438), Color(0xFF2C4868)],
      );

  static LinearGradient get heroHeaderGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF5C7B96),
          Color(0xFF8CA5BA),
          Color(0xFFDCE6EF),
          Color(0xFFF7F9FB),
        ],
        stops: [0.0, 0.42, 0.82, 1.0],
      );

  static LinearGradient get frostedCardGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF6FAFD), Color(0xFFEAF2F9)],
      );

  static List<BoxShadow> get softCardShadow => const [
        BoxShadow(
          color: Color(0x0E142336),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ];
}
