import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/activity_item_tile.dart';
import '../widgets/quick_action_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final active = context.read<ProfileProvider>().activeProfile;
      if (active != null) {
        context.read<AssessmentProvider>().loadDraftForProfile(active.id);
      }
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final assessmentProvider = context.watch<AssessmentProvider>();

    final user = auth.currentUser;
    final activeProfile = profileProvider.activeProfile;
    final userName = user?.fullName.split(' ').first ?? 'Caregiver';

    final profileReports = activeProfile != null
        ? assessmentProvider.reportsForProfile(activeProfile.id)
        : assessmentProvider.reports;
    final recentReports = (profileReports.isNotEmpty
            ? profileReports
            : assessmentProvider.reports)
        .take(2)
        .toList();

    final hasSavedDraft = assessmentProvider.activeSession != null &&
        activeProfile != null &&
        assessmentProvider.activeSession!.profileId == activeProfile.id;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting & Profile Avatar
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greeting()}, $userName',
                            style: AppTypography.headingLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Take things one calm observation at a time.',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () => context.push('/settings'),
                      borderRadius: BorderRadius.circular(24),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.deepNavy,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'K',
                          style: AppTypography.headingSmall.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Individual Profile Card
                if (activeProfile != null)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                    decoration: BoxDecoration(
                      color: AppColors.warmCream,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.white,
                          child: Text(
                            activeProfile.initials,
                            style: AppTypography.headingMedium.copyWith(
                              color: AppColors.primaryTealDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active Profile',
                                style: AppTypography.labelMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeProfile.fullName,
                                style: AppTypography.headingMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${activeProfile.ageLabel} • ${activeProfile.preferredLanguage}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.bodyText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/profiles'),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.deepNavy,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Switch'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // Start New & Continue Saved Assessment Cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 620;
                    final startCard = QuickActionCard(
                      title: 'Start New Assessment',
                      subtitle:
                          'Begin a structured demo developmental observation (~6–8 min).',
                      icon: Icons.play_circle_outline_rounded,
                      backgroundColor: AppColors.primaryTealLight,
                      accentColor: AppColors.primaryTealDark,
                      badgeText: 'Demo',
                      onTap: () => context.push('/assessment-intro'),
                    );

                    final continueCard = QuickActionCard(
                      title: hasSavedDraft
                          ? 'Continue Saved Assessment'
                          : 'Saved Assessment Drafts',
                      subtitle: hasSavedDraft
                          ? 'Resume at question ${(assessmentProvider.activeSession!.currentQuestionIndex + 1)} of ${assessmentProvider.instrument.questions.length}.'
                          : 'Your in-progress answers save automatically so you can pause anytime.',
                      icon: Icons.bookmark_border_rounded,
                      backgroundColor: AppColors.white,
                      accentColor: AppColors.softCoral,
                      badgeText: hasSavedDraft ? 'In Progress' : null,
                      onTap: () async {
                        if (activeProfile == null) return;
                        if (hasSavedDraft) {
                          context.push('/questionnaire');
                        } else {
                          context.push('/assessment-intro');
                        }
                      },
                    );

                    if (isWide) {
                      return Row(
                        children: [
                          Expanded(child: startCard),
                          const SizedBox(width: 14),
                          Expanded(child: continueCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        startCard,
                        const SizedBox(height: 12),
                        continueCard,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 26),

                // Previous Reports
                SectionHeader(
                  title: 'Previous Reports',
                  actionLabel: 'View all',
                  onActionTap: () => context.go('/reports'),
                ),
                const SizedBox(height: 12),
                ...recentReports.map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ReportCard(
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
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Helpful Resources
                SectionHeader(
                  title: 'Helpful Resources',
                  actionLabel: 'Explore',
                  onActionTap: () => context.go('/help'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DummyData.helpfulResources.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final res = DummyData.helpfulResources[index];
                      return InkWell(
                        onTap: () => context.go('/help'),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: Container(
                          width: 260,
                          padding: const EdgeInsets.all(AppSpacing.cardPadding),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warmYellowLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  res['category']!,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.deepNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                res['title']!,
                                style: AppTypography.headingSmall.copyWith(
                                  fontSize: 15,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              Text(
                                res['readTime']!,
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 26),

                // Recent Activity
                const SectionHeader(title: 'Recent Activity'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0;
                          i < DummyData.recentActivities.length;
                          i++) ...[
                        ActivityItemTile(
                          title: DummyData.recentActivities[i]['title']!,
                          subtitle: DummyData.recentActivities[i]['subtitle']!,
                          time: DummyData.recentActivities[i]['time']!,
                          type: DummyData.recentActivities[i]['type']!,
                        ),
                        if (i < DummyData.recentActivities.length - 1) ...[
                          const SizedBox(height: 14),
                          const Divider(),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ],
                  ),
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
