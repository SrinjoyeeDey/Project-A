import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ReportsHistoryScreen extends StatefulWidget {
  const ReportsHistoryScreen({super.key});

  @override
  State<ReportsHistoryScreen> createState() => _ReportsHistoryScreenState();
}

class _ReportsHistoryScreenState extends State<ReportsHistoryScreen> {
  String _filterProfileId = 'all';

  @override
  Widget build(BuildContext context) {
    final assessmentProvider = context.watch<AssessmentProvider>();
    final profiles = context.watch<ProfileProvider>().profiles;
    final allReports = assessmentProvider.reports;

    final filteredReports = _filterProfileId == 'all'
        ? allReports
        : allReports.where((r) => r.profileId == _filterProfileId).toList();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Reports History')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Review completed screening summaries and export copies for your care team.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All Profiles'),
                        selected: _filterProfileId == 'all',
                        selectedColor: AppColors.primaryTealLight,
                        onSelected: (_) =>
                            setState(() => _filterProfileId = 'all'),
                      ),
                      const SizedBox(width: 8),
                      ...profiles.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(p.fullName),
                            selected: _filterProfileId == p.id,
                            selectedColor: AppColors.primaryTealLight,
                            onSelected: (_) =>
                                setState(() => _filterProfileId = p.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (filteredReports.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.description_outlined,
                    title: 'No reports found',
                    description:
                        'Completed assessments for this profile will appear here.',
                    actionLabel: 'Start Assessment',
                    onAction: () => context.push('/assessment-intro'),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredReports.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final report = filteredReports[index];
                      return ReportCard(
                        report: report,
                        onView: () => context.push('/report/${report.id}'),
                        onDownload: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Demo PDF exported for ${report.profileName}',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
