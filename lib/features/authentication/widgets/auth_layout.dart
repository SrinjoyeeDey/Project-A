import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/friendly_mascot.dart';

class AuthLayout extends StatelessWidget {
  final String sectionTag;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBackButton;
  final VoidCallback? onBack;

  const AuthLayout({
    super.key,
    this.sectionTag = 'ACCOUNT',
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.horizontalPadding,
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FigmaPageHeader(
                    sectionTag: sectionTag,
                    title: title,
                    subtitle: subtitle,
                    showBack: showBackButton,
                    onBack: onBack,
                    trailing: const FriendlyCompanionMascot(size: 46),
                  ),
                  const SizedBox(height: 18),
                  child,
                  if (footer != null) ...[
                    const SizedBox(height: 16),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
