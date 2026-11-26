import 'package:flutter/material.dart';

/// Exact Figma layout, spacing, and radius tokens (390x844 mobile reference).
class AppSpacing {
  AppSpacing._();

  static const double base = 8.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 14.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const double horizontalPadding = 24.0;
  static const double cardPadding = 16.0;
  static const double cardPaddingCompact = 15.0;
  static const double cardPaddingExpanded = 18.0;

  static const double cardRadius = 17.0;
  static const double inputRadius = 11.0;
  static const double buttonRadius = 13.0;
  static const double chipRadius = 20.0;

  static const double buttonHeight = 52.0;

  static const double mobileMaxWidth = 600.0;
  static const double tabletMaxWidth = 1024.0;
  static const double contentMaxWidth = 440.0;
  static const double dashboardMaxWidth = 440.0;

  static EdgeInsets get screenPadding => const EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: lg,
      );

  static EdgeInsets get cardInsets => const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 15.0,
      );
}
