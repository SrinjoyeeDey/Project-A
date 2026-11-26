import 'package:flutter/material.dart';

/// Layout, spacing, and radius tokens.
class AppSpacing {
  AppSpacing._();

  static const double base = 8.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const double horizontalPadding = 20.0;
  static const double cardPadding = 18.0;
  static const double cardPaddingCompact = 16.0;
  static const double cardPaddingExpanded = 20.0;

  static const double cardRadius = 18.0;
  static const double inputRadius = 12.0;
  static const double buttonRadius = 14.0;
  static const double chipRadius = 24.0;

  static const double buttonHeight = 54.0;

  // Responsive breakpoints
  static const double mobileMaxWidth = 600.0;
  static const double tabletMaxWidth = 1024.0;
  static const double contentMaxWidth = 540.0;
  static const double dashboardMaxWidth = 920.0;

  static EdgeInsets get screenPadding => const EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: md,
      );

  static EdgeInsets get cardInsets => const EdgeInsets.all(cardPadding);
}
