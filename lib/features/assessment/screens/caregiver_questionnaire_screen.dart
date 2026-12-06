import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/caregiver_questionnaire.dart';
import '../../../providers/assessment_intake_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';

class CaregiverQuestionnaireScreen extends StatefulWidget {
  const CaregiverQuestionnaireScreen({super.key});

  @override
  State<CaregiverQuestionnaireScreen> createState() =>
      _CaregiverQuestionnaireScreenState();
}

class _CaregiverQuestionnaireScreenState
    extends State<CaregiverQuestionnaireScreen> {
  bool _showReview = false;

  void _openReview() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _showReview = true);
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().activeProfile;
    final intake = context.watch<AssessmentIntakeProvider>();

    if (profile == null) {
      return _MissingProfileScreen(
        onBack: () => context.go('/assessments'),
      );
    }

    final profileId = profile.id;
    final step = intake
        .questionnaireStep(profileId)
        .clamp(0, caregiverPrompts.length - 1)
        .toInt();
    final prompt = caregiverPrompts[step];
    final answered =
        intake.questionnaireAnsweredCount(profileId, caregiverPrompts.length);
    final progress = (step + 1) / caregiverPrompts.length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveContainer(
                  maxWidth: 620,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.horizontalPadding,
                    vertical: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FigmaPageHeader(
                        sectionTag: 'QUESTIONNAIRE',
                        title: _showReview
                            ? 'Review your notes'
                            : 'Caregiver questionnaire',
                        subtitle: _showReview
                            ? 'Check your responses. You can return to any prompt to make a change.'
                            : 'A few prompts to help organise what you would like to share about ${profile.fullName}.',
                        showBack: true,
                        onBack: _showReview
                            ? () => setState(() => _showReview = false)
                            : () => context.go('/assessments'),
                        trailing: _showReview
                            ? null
                            : TextButton(
                                onPressed: _openReview,
                                child: Text(
                                  'Save & review',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      _NoticeCard(
                        icon: Icons.info_outline_rounded,
                        title: 'Prototype conversation prompts',
                        message:
                            'These prompts are not a validated questionnaire or diagnostic tool. No score or assessment result is generated. Validated content will be added separately.',
                      ),
                      const SizedBox(height: 16),
                      if (_showReview)
                        _ReviewContent(
                          profileId: profileId,
                          onEdit: (index) {
                            intake.setQuestionnaireStep(
                              profileId,
                              index,
                              caregiverPrompts.length,
                            );
                            setState(() => _showReview = false);
                          },
                        )
                      else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${prompt.section} · ${step + 1} of ${caregiverPrompts.length}',
                                style: AppTypography.labelLarge,
                              ),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: AppTypography.labelMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.progressTrack,
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.forestGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var index = 0;
                                index < caregiverPromptSections.length;
                                index++)
                              _SectionChip(
                                label: 'Part ${index + 1}',
                                selected: caregiverPromptSections[index] ==
                                    prompt.section,
                                onTap: () {
                                  final firstIndex = caregiverPrompts
                                      .indexWhere((q) =>
                                          q.section ==
                                          caregiverPromptSections[index]);
                                  intake.setQuestionnaireStep(
                                    profileId,
                                    firstIndex,
                                    caregiverPrompts.length,
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _QuestionCard(
                          prompt: prompt,
                          answer: intake.questionnaireAnswer(
                                profileId,
                                prompt.id,
                              ) ??
                              '',
                          onAnswer: (answer) =>
                              intake.setQuestionnaireAnswer(
                            profileId,
                            prompt.id,
                            answer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: AppColors.warmCream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
                  child: _showReview
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PrimaryButton(
                              label: 'Save answers on this device',
                              icon: Icons.save_outlined,
                              onPressed: () {
                                intake.markQuestionnaireReviewed(profileId);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      answered == caregiverPrompts.length
                                          ? 'Your notes are saved on this device.'
                                          : 'Your notes are saved. You can complete the remaining prompts later.',
                                    ),
                                  ),
                                );
                                context.go('/assessments');
                              },
                            ),
                            const SizedBox(height: 8),
                            SecondaryButton(
                              label: 'Keep editing',
                              onPressed: () =>
                                  setState(() => _showReview = false),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: SecondaryButton(
                                    label: 'Previous',
                                    onPressed: step == 0
                                        ? null
                                        : () => intake.setQuestionnaireStep(
                                              profileId,
                                              step - 1,
                                              caregiverPrompts.length,
                                            ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: PrimaryButton(
                                    label: step == caregiverPrompts.length - 1
                                        ? 'Review answers'
                                        : 'Next prompt',
                                    onPressed: () {
                                      if (step ==
                                          caregiverPrompts.length - 1) {
                                        _openReview();
                                      } else {
                                        intake.setQuestionnaireStep(
                                          profileId,
                                          step + 1,
                                          caregiverPrompts.length,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _openReview,
                              icon: const Icon(
                                Icons.fact_check_outlined,
                                size: 18,
                              ),
                              label: const Text('Save & review'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                foregroundColor: AppColors.forestGreen,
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

class _ReviewContent extends StatelessWidget {
  final String profileId;
  final ValueChanged<int> onEdit;

  const _ReviewContent({
    required this.profileId,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final intake = context.watch<AssessmentIntakeProvider>();
    return Column(
      children: [
        for (var index = 0; index < caregiverPrompts.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          caregiverPrompts[index].prompt,
                          style: AppTypography.labelLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onEdit(index),
                        child: const Text('Edit'),
                      ),
                    ],
                  ),
                  Text(
                    (intake.questionnaireAnswer(
                              profileId,
                              caregiverPrompts[index].id,
                            ) ??
                            '')
                        .trim()
                        .isEmpty
                        ? 'Not answered'
                        : intake
                            .questionnaireAnswer(
                              profileId,
                              caregiverPrompts[index].id,
                            )!
                            .trim(),
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        const _NoticeCard(
          icon: Icons.save_outlined,
          title: 'Saved only on this device',
          message:
              'Nothing will be submitted or analysed. You can update these notes later.',
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final CaregiverPrompt prompt;
  final String answer;
  final ValueChanged<String> onAnswer;

  const _QuestionCard({
    required this.prompt,
    required this.answer,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final choices = switch (prompt.type) {
      CaregiverPromptType.yesNo => const ['Yes', 'No', 'Not sure'],
      CaregiverPromptType.choice => prompt.choices,
      CaregiverPromptType.text => const <String>[],
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.obsidian, width: 1.15),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt.prompt, style: AppTypography.headingSmall),
          const SizedBox(height: 7),
          Text(
            prompt.type == CaregiverPromptType.text
                ? 'Share as much or as little as you like.'
                : 'Choose the answer that feels closest. You can change it later.',
            style: AppTypography.bodySmall,
          ),
          if (choices.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final choice in choices)
              _AnswerChoice(
                label: choice,
                selected: answer == choice,
                onTap: () => onAnswer(choice),
              ),
          ],
          if (prompt.type == CaregiverPromptType.text) ...[
            const SizedBox(height: 14),
            TextFormField(
              key: ValueKey(prompt.id),
              initialValue: answer,
              onChanged: onAnswer,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: prompt.hint,
                alignLabelWithHint: true,
                filled: true,
                fillColor: AppColors.warmCream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.forestGreen, width: 2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AnswerChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.mintSageSoft : AppColors.white,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.forestGreen : AppColors.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? AppColors.forestGreen : AppColors.secondaryText,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(label, style: AppTypography.bodyMedium)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: selected ? AppColors.mintSage : AppColors.white,
      side: BorderSide(
        color: selected ? AppColors.forestGreen : AppColors.border,
      ),
      labelStyle: AppTypography.labelMedium.copyWith(
        color: AppColors.obsidian,
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _NoticeCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.amberInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelLarge),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.obsidian,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingProfileScreen extends StatelessWidget {
  final VoidCallback onBack;

  const _MissingProfileScreen({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FigmaPageHeader(
                sectionTag: 'QUESTIONNAIRE',
                title: 'Caregiver questionnaire',
                subtitle: 'A child profile is needed to save your notes.',
                showBack: true,
                onBack: onBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
