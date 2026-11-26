import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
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
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 560,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'ASSESSMENT',
                  title: 'Before you begin',
                  subtitle:
                      'This structured questionnaire helps record developmental observations for professional review.',
                  showBack: true,
                ),
                const SizedBox(height: 18),

                // Structured process overview card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.obsidian, width: 1.2),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How this screening works',
                        style: AppTypography.headingSmall,
                      ),
                      const SizedBox(height: 14),
                      const _IntroBullet(
                        icon: Icons.format_list_numbered_rounded,
                        title: '40 ISAA items across 6 domains',
                        detail:
                            'Covers social relationship, emotional responsiveness, speech, behaviour, sensory, and cognitive areas.',
                      ),
                      const SizedBox(height: 12),
                      const _IntroBullet(
                        icon: Icons.note_alt_outlined,
                        title: 'Additional developmental context',
                        detail:
                            'Includes caregiver background questions to support clinical context.',
                      ),
                      const SizedBox(height: 12),
                      const _IntroBullet(
                        icon: Icons.save_outlined,
                        title: 'Automatic saving',
                        detail:
                            'Every answer saves automatically. You can pause and resume at any time.',
                      ),
                      const SizedBox(height: 12),
                      const _IntroBullet(
                        icon: Icons.fact_check_outlined,
                        title: 'Review before submitting',
                        detail:
                            'You can review or edit any response before generating a summary report.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Clinical safety & non-diagnostic notice
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.mintSage,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.2),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 22,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Important clinical notice',
                              style: AppTypography.labelLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'This is an early screening-support tool, not a standalone medical diagnosis. Scores and bands require qualified professional interpretation.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.obsidian,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (!instrument.isApplicabilityVerifiedByProfessional) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.amberBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.obsidian, width: 1.1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: AppColors.amberInk,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Age applicability for the ISAA scale should be confirmed by a qualified clinician during review.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.obsidian,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                PrimaryButton(
                  label: hasDraft ? 'Resume Assessment' : 'Start Assessment',
                  icon: hasDraft
                      ? Icons.play_arrow_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (activeProfile != null && !hasDraft) {
                      assessment.startNewAssessment(activeProfile.id);
                    }
                    context.push('/questionnaire');
                  },
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Browse 6 ISAA Domains',
                  onPressed: () => context.push('/assessments'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntroBullet extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _IntroBullet({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.mintSageSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.obsidian, width: 1.0),
          ),
          child: Icon(icon, size: 18, color: AppColors.obsidian),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.labelLarge),
              const SizedBox(height: 2),
              Text(detail, style: AppTypography.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
