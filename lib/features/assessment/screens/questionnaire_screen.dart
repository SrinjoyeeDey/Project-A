import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/supplementary_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/question_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../widgets/question_input_widget.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  AssessmentDomain? _completedDomainBanner;

  Future<void> _handleNext(AssessmentProvider assessment) async {
    if (!assessment.isCurrentStepValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an option before continuing.'),
        ),
      );
      return;
    }

    final currentStep = assessment.activeSession!.currentStepIndex;
    final completedDomain = assessment.completedDomainAtStep(currentStep);

    if (completedDomain != null && _completedDomainBanner?.id != completedDomain.id) {
      setState(() => _completedDomainBanner = completedDomain);
      return;
    }

    setState(() => _completedDomainBanner = null);

    if (currentStep >= assessment.totalSteps - 1) {
      context.push('/assessment-review');
    } else {
      await assessment.goToStep(currentStep + 1);
    }
  }

  Future<void> _handlePrevious(AssessmentProvider assessment) async {
    if (_completedDomainBanner != null) {
      setState(() => _completedDomainBanner = null);
      return;
    }
    final currentStep = assessment.activeSession!.currentStepIndex;
    if (currentStep > 0) {
      await assessment.goToStep(currentStep - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final profile = context.watch<ProfileProvider>().activeProfile;
    final session = assessment.activeSession;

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

    final currentStep = session.currentStepIndex.clamp(0, assessment.totalSteps - 1);
    final isIsaa = assessment.isIsaaStep(currentStep);
    final overallProgress = (currentStep + 1) / assessment.totalSteps;

    // Section completion view after each of the 6 ISAA domains
    if (_completedDomainBanner != null) {
      final domain = _completedDomainBanner!;
      final isaaDone = assessment.isaaAnsweredCount;
      final isLastDomain = domain.displayOrder == 6;

      return Scaffold(
        backgroundColor: AppColors.offWhite,
        appBar: AppBar(
          title: const Text('ISAA Developmental Assessment'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() => _completedDomainBanner = null),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ResponsiveContainer(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.softSage,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 34,
                          color: AppColors.softSageDark,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Domain ${domain.displayOrder} of 6 Complete',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.primaryTealDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        domain.shortTitle,
                        style: AppTypography.headingLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isLastDomain
                            ? 'You have completed all 40 ISAA items. Next is a short optional section for Additional Developmental Information.'
                            : 'Your responses for this domain have been saved automatically. Take a breath and continue whenever you are ready.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      AppProgressBar(
                        progress: isaaDone / 40,
                        leftLabel: 'ISAA Progress: $isaaDone of 40 items',
                        rightLabel: '${((isaaDone / 40) * 100).round()}%',
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: isLastDomain
                            ? 'Continue to Additional Information'
                            : 'Continue to Domain ${domain.displayOrder + 1}',
                        onPressed: () async {
                          setState(() => _completedDomainBanner = null);
                          await assessment.goToStep(currentStep + 1);
                        },
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Back to Edit Answers',
                        onPressed: () =>
                            setState(() => _completedDomainBanner = null),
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

    final isFirst = currentStep == 0;
    final isLast = currentStep == assessment.totalSteps - 1;
    final canProceed = assessment.isCurrentStepValid();

    final String assessmentTitle = isIsaa
        ? 'ISAA Developmental Assessment'
        : SupplementaryData.sectionHeader;

    final String domainOrSectionTitle;
    final String questionNumberLabel;
    final String promptText;
    final String? explanationText;
    final String keyId;

    if (isIsaa) {
      final q = assessment.isaaQuestions[currentStep];
      final domain = assessment.domainForIsaaStep(currentStep)!;
      domainOrSectionTitle = domain.title;
      questionNumberLabel = 'Question ${q.displayOrder} of 40';
      promptText = q.originalWording;
      explanationText = q.shortExplanation;
      keyId = q.id;
    } else {
      final sq = assessment
          .supplementaryQuestions[currentStep - assessment.isaaQuestions.length];
      domainOrSectionTitle = sq.sectionTitle;
      questionNumberLabel =
          'Additional Question ${sq.displayOrder} of ${assessment.supplementaryQuestions.length}';
      promptText = sq.prompt;
      explanationText = sq.shortExplanation;
      keyId = sq.id;
    }

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          assessmentTitle,
          style: AppTypography.headingSmall,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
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
                        progress: overallProgress,
                        leftLabel: questionNumberLabel,
                        rightLabel: '${(overallProgress * 100).round()}% overall',
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.cloud_done_outlined,
                            size: 14,
                            color: AppColors.primaryTealDark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Saved automatically',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primaryTealDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: KeyedSubtree(
                          key: ValueKey(keyId),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isIsaa
                                      ? AppColors.warmCream
                                      : AppColors.softSage,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  domainOrSectionTitle,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.deepNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                promptText,
                                style: AppTypography.headingMedium,
                              ),
                              if (explanationText != null &&
                                  explanationText.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  explanationText,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              if (isIsaa)
                                IsaaQuestionInput(
                                  question:
                                      assessment.isaaQuestions[currentStep],
                                  selectedOptionId: session
                                      .isaaResponses[keyId]
                                      ?.selectedOptionIds
                                      .firstOrNull,
                                  onSelected: (opt) =>
                                      assessment.setIsaaAnswer(keyId, opt),
                                )
                              else
                                SupplementaryQuestionInput(
                                  question: assessment.supplementaryQuestions[
                                      currentStep -
                                          assessment.isaaQuestions.length],
                                  currentResponse:
                                      session.supplementaryResponses[keyId],
                                  onChanged: (ids, text) =>
                                      assessment.setSupplementaryAnswer(
                                    questionId: keyId,
                                    selectedOptionIds: ids,
                                    textValue: text,
                                  ),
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
                              : () => _handlePrevious(assessment),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: isLast ? 'Review Answers' : 'Next',
                          onPressed: canProceed
                              ? () => _handleNext(assessment)
                              : null,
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
