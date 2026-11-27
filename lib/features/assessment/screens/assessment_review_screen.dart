import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class AssessmentReviewScreen extends StatefulWidget {
  const AssessmentReviewScreen({super.key});

  @override
  State<AssessmentReviewScreen> createState() => _AssessmentReviewScreenState();
}

class _AssessmentReviewScreenState extends State<AssessmentReviewScreen> {
  int _filter = 0; // 0: All, 1: Unanswered Required, 2: Completed, 3: Optional

  static const _filters = [
    'All',
    'Unanswered Required',
    'Completed',
    'Optional',
  ];

  Future<void> _confirmAndSubmit(
    BuildContext context,
    AssessmentProvider assessment,
    IndividualProfile profile,
    int unansweredMandatoryCount,
  ) async {
    if (unansweredMandatoryCount > 0) {
      setState(() => _filter = 1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please answer all $unansweredMandatoryCount remaining mandatory question(s) before submitting.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.obsidian, width: 1.25),
        ),
        title: Text(
          'Confirm final submission?',
          style: AppTypography.headingSmall,
        ),
        content: Text(
          'You are about to generate a structured screening report for ${profile.fullName} based on your recorded responses. This report supports professional review and is not a medical diagnosis.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Editing'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.obsidian,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Submit Responses'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final report = await assessment.submitAssessment(profile);
    if (context.mounted) {
      context.go('/assessment-complete/${report.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final activeProfile = profileProvider.activeProfile;
    final isaaQuestions = assessment.isaaQuestions;
    final suppQuestions = assessment.supplementaryQuestions;

    final unansweredRequiredIsaa = isaaQuestions
        .where(
          (q) => assessment.formatIsaaAnswer(q).startsWith('Not answered'),
        )
        .length;
    final unansweredRequiredSupp = suppQuestions
        .where(
          (sq) =>
              sq.isRequired &&
              assessment.formatSupplementaryAnswer(sq).startsWith('Not answered'),
        )
        .length;
    final totalUnansweredMandatory =
        unansweredRequiredIsaa + unansweredRequiredSupp;

    final optionalUnansweredCount = suppQuestions
        .where(
          (sq) =>
              !sq.isRequired &&
              assessment.formatSupplementaryAnswer(sq).startsWith('Not answered'),
        )
        .length;

    final reviewItems = <({
      int stepIndex,
      String badge,
      String prompt,
      String answer,
      bool isDone,
      bool isMandatory,
    })>[
      for (int i = 0; i < isaaQuestions.length; i++)
        () {
          final q = isaaQuestions[i];
          final answer = assessment.formatIsaaAnswer(q);
          return (
            stepIndex: i,
            badge: 'ISAA ${q.displayOrder} • Required',
            prompt: q.originalWording,
            answer: answer,
            isDone: !answer.startsWith('Not answered'),
            isMandatory: true,
          );
        }(),
      for (int i = 0; i < suppQuestions.length; i++)
        () {
          final sq = suppQuestions[i];
          final answer = assessment.formatSupplementaryAnswer(sq);
          return (
            stepIndex: isaaQuestions.length + i,
            badge:
                'Q${sq.displayOrder} • ${sq.sectionTitle} (${sq.isRequired ? 'Required' : 'Optional'})',
            prompt: sq.prompt,
            answer: answer,
            isDone: !answer.startsWith('Not answered'),
            isMandatory: sq.isRequired,
          );
        }(),
    ];

    final filteredItems = reviewItems.where((item) {
      if (_filter == 1) return item.isMandatory && !item.isDone;
      if (_filter == 2) return item.isDone;
      if (_filter == 3) return !item.isMandatory;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'REVIEW',
                  title: 'Review before submission',
                  subtitle: activeProfile != null
                      ? 'Child: ${activeProfile.fullName} • Saved locally on this device'
                      : 'Saved locally on this device',
                  showBack: true,
                ),
                const SizedBox(height: 16),

                // Summary Counts
                Row(
                  children: [
                    Expanded(
                      child: _CountCard(
                        label: 'Mandatory Completed',
                        countText:
                            '${(isaaQuestions.length + suppQuestions.where((s) => s.isRequired).length) - totalUnansweredMandatory} / ${isaaQuestions.length + suppQuestions.where((s) => s.isRequired).length}',
                        color: totalUnansweredMandatory == 0
                            ? AppColors.mintSage
                            : AppColors.warmApricotSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CountCard(
                        label: 'Optional Remaining',
                        countText: '$optionalUnansweredCount unanswered',
                        color: AppColors.surfaceMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Honest Media Attachment Summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.perm_media_outlined,
                        size: 19,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Video & Audio attachments: None uploaded (local prototype mode)',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.obsidian,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Filter Chips (Warm Orange + Dark Obsidian highlight)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_filters.length, (i) {
                      final selected = _filter == i;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            _filters[i],
                            style: AppTypography.labelLarge.copyWith(
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.obsidian,
                            ),
                          ),
                          selected: selected,
                          selectedColor: AppColors.warmApricot,
                          backgroundColor: AppColors.white,
                          checkmarkColor: AppColors.obsidian,
                          side: BorderSide(
                            color: AppColors.obsidian,
                            width: selected ? 1.3 : 1.0,
                          ),
                          onSelected: (_) => setState(() => _filter = i),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                if (filteredItems.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.mintSageSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      _filter == 1
                          ? 'All mandatory questions have been answered.'
                          : 'No questions match this filter.',
                      style: AppTypography.bodyMedium,
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return _ReviewTile(
                        badge: item.badge,
                        prompt: item.prompt,
                        answer: item.answer,
                        isDone: item.isDone,
                        isMandatory: item.isMandatory,
                        onEdit: () async {
                          await assessment.goToStep(item.stepIndex);
                          if (context.mounted) context.pop();
                        },
                      );
                    },
                  ),
                const SizedBox(height: 22),

                PrimaryButton(
                  label: totalUnansweredMandatory == 0
                      ? 'Submit & Generate Summary'
                      : 'Complete $totalUnansweredMandatory Mandatory Item(s)',
                  onPressed: () {
                    final profile = activeProfile ??
                        IndividualProfile(
                          id: 'prof_demo',
                          profileType: ProfileType.parentCaregiver,
                          fullName: 'Demo Profile',
                          dateOfBirth: DateTime(2022, 1, 1),
                          createdAt: DateTime.now(),
                        );
                    _confirmAndSubmit(
                      context,
                      assessment,
                      profile,
                      totalUnansweredMandatory,
                    );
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
  final bool isMandatory;
  final VoidCallback onEdit;

  const _ReviewTile({
    required this.badge,
    required this.prompt,
    required this.answer,
    required this.isDone,
    required this.isMandatory,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: !isDone && isMandatory ? AppColors.obsidian : AppColors.border,
          width: !isDone && isMandatory ? 1.25 : 1.0,
        ),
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
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.obsidian,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(44, 36),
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
              color: isDone
                  ? AppColors.mintSageSoft
                  : (isMandatory
                      ? AppColors.warmApricotSoft
                      : AppColors.surfaceMuted),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  isDone
                      ? Icons.check_circle_outline_rounded
                      : Icons.help_outline_rounded,
                  size: 16,
                  color: AppColors.obsidian,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    answer,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.obsidian,
                    ),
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

class _CountCard extends StatelessWidget {
  final String label;
  final String countText;
  final Color color;

  const _CountCard({
    required this.label,
    required this.countText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.obsidian, width: 1.15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodySmall),
          const SizedBox(height: 4),
          Text(
            countText,
            style: AppTypography.headingSmall.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
