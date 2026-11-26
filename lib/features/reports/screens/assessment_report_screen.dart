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
        title: const Text('Screening Summary'),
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
                // Header Info Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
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

                // Screening Outcome (Non-diagnostic language)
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
                          Text(
                            'Screening Outcome (Demo)',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.deepNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        report.screeningOutcomeTitle,
                        style: AppTypography.headingMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        report.screeningOutcomeDescription,
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Domain-wise Observations',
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

                Text(
                  'Recommended Next Steps',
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
