import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../providers/assessment_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../widgets/domain_observation_card.dart';

class AssessmentReportScreen extends StatelessWidget {
  final String reportId;

  const AssessmentReportScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final report = assessment.getReportById(reportId) ??
        (assessment.reports.isNotEmpty ? assessment.reports.first : null);

    if (report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Screening Report')),
        body: const ResponsiveContainer(
          child: EmptyStateWidget(
            icon: Icons.description_outlined,
            title: 'Report not found',
            description: 'The requested screening report could not be located.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Assessment Report'),
        actions: [
          IconButton(
            tooltip: 'Download PDF (Demo)',
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Demo PDF summary generated for ${report.profileName}.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Info Card + Professional Review Status
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.profileName,
                              style: AppTypography.headingLarge,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTealLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              report.professionalReviewStatus,
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.primaryTealDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Age: ${report.profileAgeLabel} • Assessed on ${AppDateUtils.formatDate(report.assessmentDate)}',
                        style: AppTypography.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report.instrumentPlaceholder,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.deepNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Original ISAA Score & Printed Score-Card Band
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                  decoration: BoxDecoration(
                    color: AppColors.warmCream,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.health_and_safety_outlined,
                            color: AppColors.deepNavy,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '1. Original ISAA Score & Printed Band',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.deepNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '${report.isaaTotalScore}',
                            style: AppTypography.displayLarge.copyWith(
                              color: AppColors.deepNavy,
                            ),
                          ),
                          Text(
                            ' / ${report.isaaMaxScore}',
                            style: AppTypography.headingMedium.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Printed Band: ${report.isaaPrintedBandLabel}',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.primaryTealDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        report.screeningOutcomeDescription,
                        style: AppTypography.bodyMedium,
                      ),
                      if (report.isaaDomainScores.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 10),
                        ...report.isaaDomainScores.map(
                          (ds) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${ds.domainTitle} (${ds.itemCount} items)',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.deepNavy,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${ds.score} / ${ds.maxScore}',
                                  style: AppTypography.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'ISAA Domain-wise Observations',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 12),
                ...report.domainObservations.map(
                  (obs) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DomainObservationCard(observation: obs),
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Supplementary Parent Responses (Strictly Separate)
                Text(
                  '2. Additional Developmental Information',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Project-created parent/caregiver context. Not part of the ISAA score and not assigned severity levels.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: report.supplementaryEntries.isEmpty
                      ? Text(
                          'No additional developmental notes were recorded for this session.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: report.supplementaryEntries
                              .map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.sectionTitle,
                                        style:
                                            AppTypography.labelMedium.copyWith(
                                          color: AppColors.primaryTealDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        entry.questionPrompt,
                                        style: AppTypography.labelLarge,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.answerDisplay,
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
                const SizedBox(height: 22),

                // 3. Professional Observations
                Text(
                  '3. Professional Observations',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.softSage,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    report.professionalObservations,
                    style: AppTypography.bodyMedium,
                  ),
                ),
                const SizedBox(height: 22),

                // 4. Recommendations / Next Steps
                Text(
                  '4. Recommended Next Steps',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: report.recommendedNextSteps
                        .map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: AppColors.primaryTealDark,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    step,
                                    style: AppTypography.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Download PDF Report (Demo)',
                  icon: Icons.download_outlined,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Demo PDF exported for ${report.profileName}.',
                        ),
                      ),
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
