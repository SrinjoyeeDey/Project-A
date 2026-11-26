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
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/warm_illustrations.dart';
import '../widgets/activity_item_tile.dart';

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

    final session = assessmentProvider.activeSession;
    final hasSavedDraft = session != null &&
        activeProfile != null &&
        session.profileId == activeProfile.id;
    final totalQuestions = assessmentProvider.instrument.questions.length;
    final draftProgress = hasSavedDraft
        ? ((session.currentQuestionIndex + 1) / totalQuestions).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Greeting + Settings Avatar
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                            activeProfile != null
                                ? 'Supporting ${activeProfile.fullName}\'s developmental journey'
                                : 'Take things one calm observation at a time.',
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
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryTeal.withValues(alpha: 0.4),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 21,
                          backgroundColor: AppColors.deepNavy,
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'K',
                            style: AppTypography.headingSmall.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Hero Child Profile + Primary Screening CTA Card
                if (activeProfile != null)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                    decoration: BoxDecoration(
                      color: AppColors.warmCream,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const ParentChildEmblem(size: 54),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Active Profile',
                                      style: AppTypography.labelMedium.copyWith(
                                        fontSize: 11,
                                        color: AppColors.primaryTealDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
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
                            OutlinedButton.icon(
                              onPressed: () => context.go('/profiles'),
                              icon: const Icon(
                                Icons.swap_horiz_rounded,
                                size: 18,
                              ),
                              label: const Text('Switch'),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.white,
                                foregroundColor: AppColors.deepNavy,
                                side: const BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Start New Assessment',
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => context.push('/assessment-intro'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),

                // Two-Column Bento Action Tiles (Mobile & Desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (hasSavedDraft) {
                            context.push('/questionnaire');
                          } else {
                            context.push('/assessment-intro');
                          }
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: Container(
                          padding:
                              const EdgeInsets.all(AppSpacing.cardPadding),
                          decoration: BoxDecoration(
                            color: AppColors.softSage,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.bookmark_border_rounded,
                                      size: 20,
                                      color: AppColors.softSageDark,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (hasSavedDraft)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'In Progress',
                                        style:
                                            AppTypography.labelMedium.copyWith(
                                          fontSize: 11,
                                          color: AppColors.softSageDark,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Continue Saved Assessment',
                                style: AppTypography.headingSmall.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (hasSavedDraft) ...[
                                AppProgressBar(
                                  progress: draftProgress,
                                  leftLabel:
                                      'Q${session.currentQuestionIndex + 1}/$totalQuestions',
                                  rightLabel:
                                      '${(draftProgress * 100).round()}%',
                                ),
                              ] else
                                Text(
                                  'Auto-saves as you go.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.bodyText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go('/reports'),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: Container(
                          padding:
                              const EdgeInsets.all(AppSpacing.cardPadding),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.softCoralLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.insights_rounded,
                                      size: 20,
                                      color: AppColors.softCoral,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${assessmentProvider.reports.length}',
                                    style: AppTypography.headingMedium.copyWith(
                                      color: AppColors.deepNavy,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Screening Reports',
                                style: AppTypography.headingSmall.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'View summaries for your care team.',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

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
                const SizedBox(height: 18),

                // Helpful Resources
                SectionHeader(
                  title: 'Helpful Resources',
                  actionLabel: 'Explore',
                  onActionTap: () => context.go('/help'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 162,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DummyData.helpfulResources.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final res = DummyData.helpfulResources[index];
                      return InkWell(
                        onTap: () => context.go('/help'),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: Container(
                          width: 264,
                          padding: const EdgeInsets.all(AppSpacing.cardPadding),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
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
                              Row(
                                children: [
                                  const Icon(
                                    Icons.menu_book_outlined,
                                    size: 14,
                                    color: AppColors.primaryTealDark,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    res['readTime']!,
                                    style: AppTypography.caption,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Recent Activity Timeline
                const SectionHeader(title: 'Recent Activity'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    children: [
                      for (int i = 0;
                          i < DummyData.recentActivities.length;
                          i++)
                        ActivityItemTile(
                          title: DummyData.recentActivities[i]['title']!,
                          subtitle: DummyData.recentActivities[i]['subtitle']!,
                          time: DummyData.recentActivities[i]['time']!,
                          type: DummyData.recentActivities[i]['type']!,
                          isLast: i == DummyData.recentActivities.length - 1,
                        ),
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
