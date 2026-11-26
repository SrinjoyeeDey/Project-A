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

class ProfileHistoryScreen extends StatelessWidget {
  final String profileId;

  const ProfileHistoryScreen({super.key, required this.profileId});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().getById(profileId);
    final reports =
        context.watch<AssessmentProvider>().reportsForProfile(profileId);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          profile != null ? '${profile.fullName} • History' : 'Profile History',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profile != null) ...[
                  Text(
                    '${profile.ageLabel} • ${profile.preferredLanguage}',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (reports.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.assignment_outlined,
                    title: 'No assessments yet',
                    description:
                        'Start a new screening observation to generate a structured summary report.',
                    actionLabel: 'Start Assessment',
                    onAction: () => context.push('/assessment-intro'),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: reports.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final report = reports[index];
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
