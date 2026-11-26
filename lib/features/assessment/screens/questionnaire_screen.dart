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
import '../../../shared/widgets/figma_page_header.dart';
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

    if (completedDomain != null &&
        _completedDomainBanner?.id != completedDomain.id) {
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

    final currentStep =
        session.currentStepIndex.clamp(0, assessment.totalSteps - 1);
    final isIsaa = assessment.isIsaaStep(currentStep);

    // Domain Complete screen (Figma 15 · Domain Complete)
    if (_completedDomainBanner != null) {
      final domain = _completedDomainBanner!;
      final isaaDone = assessment.isaaAnsweredCount;
      final isLastDomain = domain.displayOrder == 6;

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ResponsiveContainer(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.horizontalPadding,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FigmaPageHeader(
                      sectionTag: 'DOMAIN ${domain.displayOrder} OF 6',
                      title: 'Section complete',
                      subtitle: domain.shortTitle,
                      showBack: true,
                      onBack: () =>
                          setState(() => _completedDomainBanner = null),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLastDomain
                                ? 'You have completed all 40 ISAA items. Next is Additional Developmental Information.'
                                : 'Your answers have been saved automatically. Continue when you are ready.',
                            style: AppTypography.bodySmall.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 16),
                          AppProgressBar(
                            progress: isaaDone / 40,
                            leftLabel: '$isaaDone of 40 ISAA items',
                            rightLabel: '${((isaaDone / 40) * 100).round()}%',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: isLastDomain
                          ? 'Continue to additional questions'
                          : 'Continue to next domain',
                      onPressed: () async {
                        setState(() => _completedDomainBanner = null);
                        await assessment.goToStep(currentStep + 1);
                      },
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Back to edit answers',
                      onPressed: () =>
                          setState(() => _completedDomainBanner = null),
                    ),
                  ],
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

    final String sectionTag;
    final String progressLeftLabel;
    final double progressValue;
    final String questionIndexLabel;
    final String promptText;
    final String explanationText;
    final String keyId;

    if (isIsaa) {
      final q = assessment.isaaQuestions[currentStep];
      final domain = assessment.domainForIsaaStep(currentStep)!;
      sectionTag = 'ISAA · ${domain.shortTitle.toUpperCase()}';
      progressLeftLabel = 'QUESTION ${q.displayOrder} OF 40';
      progressValue = q.displayOrder / 40;
      questionIndexLabel =
          'QUESTION ${q.displayOrder.toString().padLeft(2, '0')}';
      promptText = q.originalWording;
      explanationText = q.shortExplanation ??
          'Consider the person’s usual behaviour across everyday situations.';
      keyId = q.id;
    } else {
      final sq = assessment
          .supplementaryQuestions[currentStep - assessment.isaaQuestions.length];
      sectionTag = sq.sectionTitle.toUpperCase();
      progressLeftLabel =
          'ADDITIONAL ${sq.displayOrder} OF ${assessment.supplementaryQuestions.length}';
      progressValue =
          sq.displayOrder / assessment.supplementaryQuestions.length;
      questionIndexLabel = SupplementaryData.sectionHeader.toUpperCase();
      promptText = sq.prompt;
      explanationText = sq.shortExplanation ??
          'Select the option that best describes your child.';
      keyId = sq.id;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.horizontalPadding,
                    vertical: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand + Back + Review
                      Row(
                        children: [
                          InkWell(
                            onTap: () => context.pop(),
                            borderRadius: BorderRadius.circular(15),
                            child: const Padding(
                              padding: EdgeInsets.only(right: 8, top: 4, bottom: 4),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: AppColors.deepNavy,
                              ),
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.mintSage,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.assignment_outlined,
                              size: 16,
                              color: AppColors.obsidian,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile != null
                                      ? 'ISAA Screening • ${profile.fullName}'
                                      : 'ISAA Screening',
                                  style: AppTypography.labelLarge.copyWith(
                                    fontSize: 13.5,
                                    color: AppColors.obsidian,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Saved automatically',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/assessment-review'),
                            child: Text(
                              'Save & Review',
                              style: AppTypography.labelLarge.copyWith(
                                fontSize: 13.5,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sectionTag,
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppProgressBar(
                        progress: progressValue,
                        leftLabel: progressLeftLabel,
                        rightLabel:
                            '${(progressValue * 100).toStringAsFixed(1).replaceAll('.0', '')}%',
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: KeyedSubtree(
                          key: ValueKey(keyId),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Editorial Mint-Sage Question Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.mintSageSoft,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.deepNavy,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.assignment_turned_in_outlined,
                                          size: 16,
                                          color: AppColors.forestGreen,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            questionIndexLabel,
                                            style: AppTypography.labelMedium
                                                .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.forestGreen,
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      promptText,
                                      style:
                                          AppTypography.headingLarge.copyWith(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      explanationText,
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isIsaa) ...[
                                const SizedBox(height: 14),
                                Text(
                                  'How frequently does this behaviour occur?',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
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
                color: AppColors.warmCream,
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
                          label: isLast ? 'Review answers' : 'Next',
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
