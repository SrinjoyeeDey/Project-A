import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/exotic_design_primitives.dart';
import '../../../shared/widgets/figma_page_header.dart';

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
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.horizontalPadding,
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.mintSage,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.obsidian,
                            width: 1.25,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const FourPointSparkle(size: 14),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Kindred Path',
                        style: AppTypography.headingSmall.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.obsidian,
                        width: 1.25,
                      ),
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FigmaPageHeader(
                          sectionTag: sectionTag,
                          title: title,
                          subtitle: subtitle,
                          showBack: showBackButton,
                          onBack: onBack,
                        ),
                        const SizedBox(height: 22),
                        child,
                      ],
                    ),
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 18),
                    Center(child: footer!),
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
