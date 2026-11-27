import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';

class AssessmentCompletionScreen extends StatelessWidget {
  final String reportId;

  const AssessmentCompletionScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ResponsiveContainer(
              maxWidth: 520,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.obsidian, width: 1.25),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.mintSage,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.obsidian,
                          width: 1.25,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 34,
                        color: AppColors.forestGreen,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Observations saved',
                      style: AppTypography.headingLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your screening responses have been saved and organized into a structured summary report.',
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.mintSageSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: AppColors.forestGreen,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This summary provides screening information to support conversations with a healthcare professional, not a standalone clinical diagnosis.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.obsidian,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'View Assessment Report',
                      onPressed: () => context.go('/report/$reportId'),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Find Support',
                      icon: Icons.place_outlined,
                      onPressed: () => context.push('/find-support'),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Back to Home',
                      onPressed: () => context.go('/dashboard'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
