import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../widgets/question_input_widget.dart';

class QuestionnaireScreen extends StatelessWidget {
  const QuestionnaireScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final profile = context.watch<ProfileProvider>().activeProfile;
    final session = assessment.activeSession;
    final questions = assessment.instrument.questions;

    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          assessment.startNewAssessment(profile?.id ?? 'prof_demo');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentIndex = session.currentQuestionIndex.clamp(0, questions.length - 1);
    final question = questions[currentIndex];
    final isFirst = currentIndex == 0;
    final isLast = currentIndex == questions.length - 1;
    final progress = (currentIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Screening Questionnaire'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Save & Exit',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Progress saved automatically.')),
            );
            context.pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => context.push('/assessment-review'),
            child: Text(
              'Review',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.primaryTealDark,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppProgressBar(
                        progress: progress,
                        leftLabel:
                            'Question ${question.number} of ${questions.length}',
                        rightLabel: '${(progress * 100).round()}%',
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: KeyedSubtree(
                          key: ValueKey(question.id),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warmCream,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  question.sectionTitle,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.deepNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                question.prompt,
                                style: AppTypography.headingMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question.description,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              const SizedBox(height: 22),
                              QuestionInputWidget(
                                question: question,
                                currentValue: session.answers[question.id],
                                onChanged: (val) =>
                                    assessment.setAnswer(question.id, val),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.horizontalPadding,
                vertical: 14,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.contentMaxWidth,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Previous',
                          onPressed: isFirst
                              ? null
                              : () => assessment.goToQuestion(currentIndex - 1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: isLast ? 'Review Answers' : 'Next',
                          onPressed: () {
                            if (isLast) {
                              context.push('/assessment-review');
                            } else {
                              assessment.goToQuestion(currentIndex + 1);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
