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
    final isaaQuestions = assessment.isaaQuestions;
    final suppQuestions = assessment.supplementaryQuestions;

    final isaaAnswered = assessment.isaaAnsweredCount;
    final suppAnswered = assessment.supplementaryAnsweredCount;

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
                  'Review your 40 ISAA items and Additional Developmental Information below. Tap Edit on any item to update your answer.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _CountCard(
                        label: 'ISAA Items',
                        countText: '$isaaAnswered / ${isaaQuestions.length}',
                        color: isaaAnswered == isaaQuestions.length
                            ? AppColors.softSage
                            : AppColors.warmYellowLight,
                        textColor: AppColors.deepNavy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CountCard(
                        label: 'Additional Info',
                        countText: '$suppAnswered / ${suppQuestions.length}',
                        color: AppColors.primaryTealLight,
                        textColor: AppColors.deepNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                Text(
                  'Part 1: Original ISAA Items (40)',
                  style: AppTypography.headingSmall,
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: isaaQuestions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final q = isaaQuestions[index];
                    final answerText = assessment.formatIsaaAnswer(q);
                    final isDone = !answerText.startsWith('Not answered');
                    return _ReviewTile(
                      badge: 'ISAA ${q.displayOrder}',
                      prompt: q.originalWording,
                      answer: answerText,
                      isDone: isDone,
                      onEdit: () async {
                        await assessment.goToStep(index);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                Text(
                  'Part 2: Additional Developmental Information (${suppQuestions.length})',
                  style: AppTypography.headingSmall,
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: suppQuestions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final sq = suppQuestions[index];
                    final answerText = assessment.formatSupplementaryAnswer(sq);
                    final isDone = !answerText.startsWith('Not answered');
                    return _ReviewTile(
                      badge: 'Q${sq.displayOrder} • ${sq.sectionTitle}',
                      prompt: sq.prompt,
                      answer: answerText,
                      isDone: isDone,
                      onEdit: () async {
                        await assessment
                            .goToStep(isaaQuestions.length + index);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                PrimaryButton(
                  label: 'Submit for Professional Review',
                  onPressed: () async {
                    if (isaaAnswered < isaaQuestions.length) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please complete all 40 ISAA items before submitting ($isaaAnswered/40 completed).',
                          ),
                        ),
                      );
                      return;
                    }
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
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final String badge;
  final String prompt;
  final String answer;
  final bool isDone;
  final VoidCallback onEdit;

  const _ReviewTile({
    required this.badge,
    required this.prompt,
    required this.answer,
    required this.isDone,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  badge,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primaryTealDark,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepNavy,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(prompt, style: AppTypography.labelLarge),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDone ? AppColors.offWhite : AppColors.warmYellowLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              answer,
              style: AppTypography.bodyMedium.copyWith(
                color: isDone ? AppColors.bodyText : AppColors.deepNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String label;
  final String countText;
  final Color color;
  final Color textColor;

  const _CountCard({
    required this.label,
    required this.countText,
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
            countText,
            style: AppTypography.headingLarge.copyWith(color: textColor),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.labelLarge.copyWith(color: textColor)),
        ],
      ),
    );
  }
}
