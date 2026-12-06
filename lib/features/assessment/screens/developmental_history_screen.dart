import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_intake_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class DevelopmentalHistoryScreen extends StatelessWidget {
  const DevelopmentalHistoryScreen({super.key});

  static const _fields = [
    (
      id: 'child_age',
      title: 'Child’s age',
      helper: 'Use years and months if that is helpful.',
      hint: 'For example, 4 years and 2 months',
    ),
    (
      id: 'early_communication',
      title: 'Early communication',
      helper: 'Share any early words, sounds, gestures or other milestones.',
      hint: 'Add notes, or leave this blank if you are unsure',
    ),
    (
      id: 'motor_social',
      title: 'Movement and social development',
      helper: 'Anything you would like to share about movement or connecting with others.',
      hint: 'Add notes in your own words',
    ),
    (
      id: 'behaviour',
      title: 'Everyday behaviour',
      helper: 'Share situations or routines you think may be useful to know about.',
      hint: 'Optional notes',
    ),
    (
      id: 'sensory',
      title: 'Sensory experiences',
      helper: 'You may mention sounds, touch, food, movement or other experiences.',
      hint: 'Optional notes',
    ),
    (
      id: 'family_context',
      title: 'Family-provided background',
      helper: 'Add any family history or context you would like to share.',
      hint: 'Optional notes',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().activeProfile;
    final intake = context.watch<AssessmentIntakeProvider>();

    if (profile == null) {
      return Scaffold(
        body: SafeArea(
          child: ResponsiveContainer(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'HISTORY',
                  title: 'Developmental history',
                  subtitle: 'A child profile is needed to save your notes.',
                  showBack: true,
                  onBack: () => context.go('/assessments'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileId = profile.id;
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
                        sectionTag: 'HISTORY',
                        title: 'Developmental history',
                        subtitle:
                            'Share what you know about ${profile.fullName}. It is fine to leave anything blank or write “not sure”.',
                        showBack: true,
                        onBack: () => context.go('/assessments'),
                      ),
                      const SizedBox(height: 18),
                      _HistoryField(
                        field: _fields.first,
                        initialValue: intake.historyAnswer(
                              profileId,
                              _fields.first.id,
                            ) ??
                            profile.ageLabel,
                        onChanged: (value) => intake.setHistoryAnswer(
                          profileId,
                          _fields.first.id,
                          value,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final field in _fields.skip(1)) ...[
                        _HistoryField(
                          field: field,
                          initialValue:
                              intake.historyAnswer(profileId, field.id) ?? '',
                          onChanged: (value) => intake.setHistoryAnswer(
                            profileId,
                            field.id,
                            value,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _PreviousAssessmentsCard(
                        profileId: profileId,
                        intake: intake,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.mintSageSoft,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'This information is saved on this device for your own reference. It is not sent to a professional or used to produce an assessment result.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.obsidian,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Save history on this device',
                        icon: Icons.save_outlined,
                        onPressed: () {
                          intake.markHistoryReviewed(profileId);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Developmental notes saved.'),
                            ),
                          );
                          context.go('/assessments');
                        },
                      ),
                      const SizedBox(height: 12),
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

class _HistoryField extends StatelessWidget {
  final ({
    String id,
    String title,
    String helper,
    String hint,
  }) field;
  final String initialValue;
  final ValueChanged<String> onChanged;

  const _HistoryField({
    required this.field,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(field.title, style: AppTypography.labelLarge),
          const SizedBox(height: 4),
          Text(field.helper, style: AppTypography.bodySmall),
          const SizedBox(height: 10),
          TextFormField(
            key: ValueKey(field.id),
            initialValue: initialValue,
            onChanged: onChanged,
            minLines: 1,
            maxLines: field.id == 'child_age' ? 1 : 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: field.hint,
              filled: true,
              fillColor: AppColors.warmCream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviousAssessmentsCard extends StatelessWidget {
  final String profileId;
  final AssessmentIntakeProvider intake;

  const _PreviousAssessmentsCard({
    required this.profileId,
    required this.intake,
  });

  @override
  Widget build(BuildContext context) {
    final selected = intake.historyAnswer(profileId, 'previous_assessments');
    return Container(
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
          Text('Previous professional assessments', style: AppTypography.labelLarge),
          const SizedBox(height: 4),
          Text(
            'Has your child had an assessment or support visit before?',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final value in const ['Yes', 'No', 'Not sure'])
                ChoiceChip(
                  label: Text(value),
                  selected: selected == value,
                  onSelected: (_) => intake.setHistoryAnswer(
                    profileId,
                    'previous_assessments',
                    value,
                  ),
                  selectedColor: AppColors.mintSage,
                  side: BorderSide(
                    color: selected == value
                        ? AppColors.forestGreen
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const ValueKey('professional_assessment_details'),
            initialValue:
                intake.historyAnswer(profileId, 'professional_details') ?? '',
            onChanged: (value) => intake.setHistoryAnswer(
              profileId,
              'professional_details',
              value,
            ),
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Optional details, such as when or what support',
              filled: true,
              fillColor: AppColors.warmCream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
