import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/mascot_banner.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';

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
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'ASSESSMENT',
                  title: 'A clearer picture',
                  subtitle:
                      'This guided questionnaire helps collect information for professional review.',
                  showBack: true,
                ),
                const SizedBox(height: 14),
                const MascotBanner(
                  title: 'Take your time',
                  message:
                      'I am here to guide you through each question at your own pace. Your answers save automatically.',
                ),
                const SizedBox(height: 14),

                // White bullet card (exact Figma 11 · Assessment Intro)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• 40 ISAA items across six domains',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '• Additional developmental questions',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '• Pause and continue later',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '• Review answers before submission',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Important information card (#EAF4F1)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTealLight,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'This is a screening-support process, not a standalone diagnosis. Results require professional interpretation.',
                    style: AppTypography.bodySmall.copyWith(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // Age & Applicability Review Notice
                if (!instrument.isApplicabilityVerifiedByProfessional)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmYellowLight,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      instrument.applicabilityNotice,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11,
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
                if (hasDraft) ...[
                  PrimaryButton(
                    label: 'Resume assessment',
                    onPressed: () => context.push('/questionnaire'),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'View sections & start fresh',
                    onPressed: () async {
                      await assessment.startNewAssessment(activeProfile.id);
                      if (context.mounted) {
                        context.push('/assessment-sections');
                      }
                    },
                  ),
                ] else
                  PrimaryButton(
                    label: 'Begin assessment',
                    onPressed: () async {
                      final pid = activeProfile?.id ?? 'prof_demo';
                      await assessment.startNewAssessment(pid);
                      if (context.mounted) {
                        context.push('/assessment-sections');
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
