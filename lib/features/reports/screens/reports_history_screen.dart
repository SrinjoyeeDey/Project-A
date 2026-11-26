import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ReportsHistoryScreen extends StatefulWidget {
  const ReportsHistoryScreen({super.key});

  @override
  State<ReportsHistoryScreen> createState() => _ReportsHistoryScreenState();
}

class _ReportsHistoryScreenState extends State<ReportsHistoryScreen> {
  String? _filterProfileId;

  @override
  Widget build(BuildContext context) {
    final assessmentProvider = context.watch<AssessmentProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final profiles = profileProvider.profiles;
    final activeProfile = profileProvider.activeProfile;
    final allReports = assessmentProvider.reports;
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    final effectiveFilter =
        _filterProfileId ?? activeProfile?.id ?? 'all';

    final filteredReports = effectiveFilter == 'all'
        ? allReports
        : allReports.where((r) => r.profileId == effectiveFilter).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: isDesktop ? 24 : 96),
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'REPORTS',
                  title: 'Assessment Reports',
                  subtitle:
                      'Review completed screening summaries and export copies for your care team.',
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ...profiles.map(
                        (p) {
                          final isSelected = effectiveFilter == p.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                p.fullName,
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: AppColors.obsidian,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.warmApricot,
                              backgroundColor: AppColors.white,
                              checkmarkColor: AppColors.obsidian,
                              side: BorderSide(
                                color: AppColors.obsidian,
                                width: isSelected ? 1.35 : 1.0,
                              ),
                              onSelected: (_) =>
                                  setState(() => _filterProfileId = p.id),
                            ),
                          );
                        },
                      ),
                      ChoiceChip(
                        label: Text(
                          'All Children',
                          style: AppTypography.labelLarge.copyWith(
                            fontSize: 13.5,
                            fontWeight: effectiveFilter == 'all'
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.obsidian,
                          ),
                        ),
                        selected: effectiveFilter == 'all',
                        selectedColor: AppColors.warmApricot,
                        backgroundColor: AppColors.white,
                        checkmarkColor: AppColors.obsidian,
                        side: BorderSide(
                          color: AppColors.obsidian,
                          width: effectiveFilter == 'all' ? 1.35 : 1.0,
                        ),
                        onSelected: (_) =>
                            setState(() => _filterProfileId = 'all'),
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
                        'Completed assessments for this child profile will appear here.',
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
