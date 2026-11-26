import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';

/// Centers content on larger screens while keeping mobile horizontal padding (20px).
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.contentMaxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ??
              const EdgeInsets.symmetric(
                horizontal: AppSpacing.horizontalPadding,
                vertical: AppSpacing.md,
              ),
          child: child,
        ),
      ),
    );
  }
}
