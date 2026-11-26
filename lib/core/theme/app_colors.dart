import 'package:flutter/material.dart';

/// Core colour palette for the Warm Human-Centred Healthcare design system.
class AppColors {
  AppColors._();

  static const Color primaryTeal = Color(0xFF3BA7A0);
  static const Color primaryTealLight = Color(0xFFE6F4F3);
  static const Color primaryTealDark = Color(0xFF2B847E);

  static const Color deepNavy = Color(0xFF172A46);
  static const Color warmCream = Color(0xFFF7F3E9);
  static const Color offWhite = Color(0xFFF7F8F4);

  static const Color softCoral = Color(0xFFE98B78);
  static const Color softCoralLight = Color(0xFFFDF0ED);

  static const Color warmYellow = Color(0xFFF2C66D);
  static const Color warmYellowLight = Color(0xFFFDF7E8);

  static const Color softSage = Color(0xFFE7F3E1);
  static const Color softSageDark = Color(0xFF4C7A52);

  static const Color bodyText = Color(0xFF263548);
  static const Color secondaryText = Color(0xFF728078);
  static const Color white = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFE3E7E1);
  static const Color divider = Color(0xFFEBEEE8);
  static const Color error = Color(0xFFD15B56);
  static const Color errorLight = Color(0xFFFCECEC);

  /// Subtle warm shadow for elevated healthcare cards (no harsh drop-shadows).
  static List<BoxShadow> get softCardShadow => const [
        BoxShadow(
          color: Color(0x0A172A46),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ];
}
