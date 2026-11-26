import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class AssessmentReviewScreen extends StatelessWidget {
  const AssessmentReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final questions = assessment.instrument.questions;
    final answered = assessment.answeredCount;
    final unanswered = assessment.unansweredCount;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Review Responses')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Summary before submission',
                  style: AppTypography.headingLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'You can edit any response below before generating your screening summary.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _CountCard(
                        label: 'Completed',
                        count: answered,
                        color: AppColors.softSage,
                        textColor: AppColors.softSageDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CountCard(
                        label: 'Unanswered',
                        count: unanswered,
                        color: unanswered > 0
                            ? AppColors.warmYellowLight
                            : AppColors.white,
                        textColor: AppColors.deepNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: questions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final isDone = assessment.isQuestionAnswered(q.id);
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Question ${q.number}',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.primaryTealDark,
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () async {
                                  await assessment.goToQuestion(index);
                                  if (context.mounted) {
                                    context.pop();
                                  }
                                },
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Edit'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.deepNavy,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            q.prompt,
                            style: AppTypography.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.offWhite
                                  : AppColors.warmYellowLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              assessment.formatAnswerPreview(q),
                              style: AppTypography.bodyMedium.copyWith(
                                color: isDone
                                    ? AppColors.bodyText
                                    : AppColors.deepNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Submit Assessment',
                  onPressed: () async {
                    final profile = profileProvider.activeProfile ??
                        IndividualProfile(
                          id: 'prof_demo',
                          profileType: ProfileType.parentCaregiver,
                          fullName: 'Demo Profile',
                          dateOfBirth: DateTime(2022, 1, 1),
                          createdAt: DateTime.now(),
                        );
                    final report = await assessment.submitAssessment(profile);
                    if (context.mounted) {
                      context.go('/assessment-complete/${report.id}');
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

class _CountCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color textColor;

  const _CountCard({
    required this.label,
    required this.count,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: AppTypography.displayLarge.copyWith(color: textColor),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.labelLarge.copyWith(color: textColor)),
        ],
      ),
    );
  }
}
