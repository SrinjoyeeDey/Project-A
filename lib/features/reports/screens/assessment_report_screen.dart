import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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

class AssessmentReportScreen extends StatefulWidget {
  final String reportId;

  const AssessmentReportScreen({super.key, required this.reportId});

  @override
  State<AssessmentReportScreen> createState() => _AssessmentReportScreenState();
}

class _AssessmentReportScreenState extends State<AssessmentReportScreen> {
  int _selectedTab = 0;

  static const _tabs = ['Score', 'Domains', 'Context', 'Next Steps'];

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final report = assessment.getReportById(widget.reportId) ??
        (assessment.reports.isNotEmpty ? assessment.reports.first : null);

    if (report == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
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
      backgroundColor: Colors.transparent,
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
            maxWidth: 640,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Compact Header Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.2),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              report.profileName,
                              style: AppTypography.headingLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mintSage,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              report.professionalReviewStatus,
                              style: AppTypography.labelMedium.copyWith(
                                fontSize: 11,
                                color: AppColors.obsidian,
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
                      const SizedBox(height: 4),
                      Text(
                        report.instrumentPlaceholder,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Horizontal Pill Tabs (Orange + Dark highlight)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_tabs.length, (index) {
                      final isSelected = _selectedTab == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Semantics(
                          button: true,
                          selected: isSelected,
                          label: '${_tabs[index]} tab',
                          child: InkWell(
                            onTap: () => setState(() => _selectedTab = index),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.warmApricot
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.obsidian,
                                  width: isSelected ? 1.35 : 1.0,
                                ),
                              ),
                              child: Text(
                                _tabs[index],
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: AppColors.obsidian,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                // Active Tab Body
                if (_selectedTab == 0)
                  _buildScoreSummaryTab(context, report)
                else if (_selectedTab == 1)
                  _buildDomainsTab(report)
                else if (_selectedTab == 2)
                  _buildContextTab(report)
                else
                  _buildNextStepsTab(context, report),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreSummaryTab(BuildContext context, dynamic report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.obsidian, width: 1.2),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    color: AppColors.obsidian,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '1. Original ISAA Score & Printed Band',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.obsidian,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${report.isaaTotalScore}',
                    style: AppTypography.displayLarge.copyWith(
                      color: AppColors.obsidian,
                    ),
                  ),
                  Text(
                    ' / ${report.isaaMaxScore}',
                    style: AppTypography.headingMedium.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintSageSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.obsidian,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        'Printed Band: ${report.isaaPrintedBandLabel}',
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 11.5,
                          color: AppColors.obsidian,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                report.screeningOutcomeDescription,
                style: AppTypography.bodySmall,
              ),
              if (report.isaaDomainScores.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                ...report.isaaDomainScores.map<Widget>(
                  (ds) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${ds.domainTitle} (${ds.itemCount} items)',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.5,
                              color: AppColors.obsidian,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${ds.score} / ${ds.maxScore}',
                          style: AppTypography.labelLarge.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _selectedTab = 1),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  foregroundColor: AppColors.obsidian,
                  backgroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.obsidian, width: 1.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('View Domains'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _selectedTab = 3),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  backgroundColor: AppColors.obsidian,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Next Steps'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDomainsTab(dynamic report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ISAA Domain-wise Observations',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 10),
        ...report.domainObservations.map<Widget>(
          (obs) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DomainObservationCard(observation: obs),
          ),
        ),
      ],
    );
  }

  Widget _buildContextTab(dynamic report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.obsidian, width: 1.15),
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
                      .map<Widget>(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.sectionTitle,
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.questionPrompt,
                                style: AppTypography.labelLarge,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.answerDisplay,
                                style: AppTypography.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              const Divider(),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildNextStepsTab(BuildContext context, dynamic report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3. Professional Observations',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.mintSageSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.obsidian, width: 1.15),
          ),
          child: Text(
            report.professionalObservations,
            style: AppTypography.bodyMedium,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '4. Recommended Next Steps',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.obsidian, width: 1.15),
          ),
          child: Column(
            children: report.recommendedNextSteps
                .map<Widget>(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppColors.forestGreen,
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
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/find-support'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.obsidian,
              backgroundColor: AppColors.mintSageSoft,
              side: const BorderSide(
                color: AppColors.obsidian,
                width: 1.25,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.place_outlined, size: 20),
            label: Text(
              'Find Support: Nearby Specialists & Care Centres',
              style: AppTypography.labelLarge.copyWith(fontSize: 13.5),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(height: 12),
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
      ],
    );
  }
}
