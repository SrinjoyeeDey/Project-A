import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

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
    final userName = user?.fullName.split(' ').first ?? 'Priya';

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
    final totalSteps = assessmentProvider.totalSteps;
    final draftProgress = hasSavedDraft
        ? ((session.currentStepIndex + 1) / totalSteps).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'HOME',
                  title: '${_greeting()}, $userName',
                  subtitle: 'A little progress, one step at a time.',
                  trailing: InkWell(
                    onTap: () => context.push('/settings'),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.settings_outlined,
                        size: 18,
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Active profile card (exact Figma 08 · Parent Dashboard)
                if (activeProfile != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22.5,
                              backgroundColor: AppColors.softSage,
                              child: Text(
                                activeProfile.initials,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.deepNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeProfile.fullName,
                                    style: AppTypography.labelLarge.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${activeProfile.ageLabel} · Active profile',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        InkWell(
                          onTap: () => context.go('/profiles'),
                          child: Text(
                            'View profile details →',
                            style: AppTypography.labelLarge.copyWith(
                              fontSize: 11,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),

                // YOUR NEXT STEP card (#EAF4F1)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTealLight,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR NEXT STEP',
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Start an assessment',
                        style: AppTypography.headingMedium.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Complete the ISAA-based questionnaire and additional developmental questions.',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Start assessment',
                        onPressed: () => context.push('/assessment-intro'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Continue Saved Assessment (if draft exists)
                if (hasSavedDraft) ...[
                  InkWell(
                    onTap: () => context.push('/questionnaire'),
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'SAVED PROGRESS',
                                style: AppTypography.labelMedium.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Resume →',
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 11,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AppProgressBar(
                            progress: draftProgress,
                            leftLabel:
                                'Step ${session.currentStepIndex + 1} of $totalSteps',
                            rightLabel: '${(draftProgress * 100).round()}%',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Quick access card (exact Figma 08 · Parent Dashboard)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuickLink(
                        label: 'Profiles',
                        onTap: () => context.go('/profiles'),
                      ),
                      _QuickLink(
                        label: 'Reports',
                        onTap: () => context.go('/reports'),
                      ),
                      _QuickLink(
                        label: 'Resources',
                        onTap: () => context.go('/help'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (recentReports.isNotEmpty) ...[
                  Text(
                    'RECENT REPORTS',
                    style: AppTypography.labelMedium.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...recentReports.map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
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
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: AppTypography.labelLarge.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
      ),
    );
  }
}
