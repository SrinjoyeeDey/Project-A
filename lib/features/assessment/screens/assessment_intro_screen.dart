import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/warm_illustrations.dart';

class AssessmentIntroScreen extends StatelessWidget {
  const AssessmentIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final activeProfile = context.watch<ProfileProvider>().activeProfile;
    final instrument = assessment.instrument;

    final hasDraft = activeProfile != null &&
        assessment.activeSession != null &&
        assessment.activeSession!.profileId == activeProfile.id;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Assessment Overview')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTealLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    instrument.version,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primaryTealDark,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const MilestonePathGraphic(height: 68),
                const SizedBox(height: 14),
                Text(instrument.title, style: AppTypography.headingLarge),
                const SizedBox(height: 8),
                if (activeProfile != null)
                  Text(
                    'Preparing for ${activeProfile.fullName} (${activeProfile.ageLabel})',
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.primaryTealDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 16),

                // Age & Instrument Applicability Notice
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: instrument.isApplicabilityVerifiedByProfessional
                        ? AppColors.softSage
                        : AppColors.warmYellowLight,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            instrument.isApplicabilityVerifiedByProfessional
                                ? Icons.verified_outlined
                                : Icons.info_outline_rounded,
                            size: 20,
                            color: AppColors.deepNavy,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              instrument.isApplicabilityVerifiedByProfessional
                                  ? 'Applicability Verified by Authorized Professional'
                                  : 'Professional Applicability Review Required',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.deepNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        instrument.isApplicabilityVerifiedByProfessional
                            ? 'An authorized professional has confirmed this instrument is appropriate for ${activeProfile?.fullName ?? 'this profile'}.'
                            : instrument.applicabilityNotice,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.deepNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.people_outline_rounded,
                        label: 'Age & Eligibility',
                        value: instrument.applicableAgeInfo,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.schedule_rounded,
                        label: 'Estimated Time',
                        value: instrument.estimatedTime,
                      ),
                      const Divider(height: 24),
                      const _InfoRow(
                        icon: Icons.layers_outlined,
                        label: 'Structure',
                        value:
                            'Part 1: 40 Original ISAA Items (6 Domains) • Part 2: 22 Additional Developmental Questions',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Before you begin', style: AppTypography.headingSmall),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: instrument.instructions
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: AppColors.primaryTealDark,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: AppTypography.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.warmCream,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: AppColors.deepNavy,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          instrument.privacyNote,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (hasDraft) ...[
                  PrimaryButton(
                    label: 'Resume Saved Assessment',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.push('/questionnaire'),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'Start Fresh Assessment',
                    onPressed: () async {
                      await assessment.startNewAssessment(activeProfile.id);
                      if (context.mounted) {
                        context.push('/questionnaire');
                      }
                    },
                  ),
                ] else
                  PrimaryButton(
                    label: 'Begin Assessment',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () async {
                      final pid = activeProfile?.id ?? 'prof_demo';
                      await assessment.startNewAssessment(pid);
                      if (context.mounted) {
                        context.push('/questionnaire');
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primaryTealDark),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.labelMedium),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
