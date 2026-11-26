import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/friendly_mascot.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0; // 0 = observations, 1 = reports, 2 = guides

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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final assessmentProvider = context.watch<AssessmentProvider>();

    final activeProfile = profileProvider.activeProfile;
    final userName = auth.currentUser?.fullName.split(' ').first ?? 'Caregiver';

    final profileReports = activeProfile != null
        ? assessmentProvider.reportsForProfile(activeProfile.id)
        : assessmentProvider.reports;
    final reports =
        profileReports.isNotEmpty ? profileReports : assessmentProvider.reports;

    final session = assessmentProvider.activeSession;
    final hasSavedDraft = session != null &&
        activeProfile != null &&
        session.profileId == activeProfile.id;
    final isaaDone = assessmentProvider.isaaAnsweredCount;
    final totalSteps = assessmentProvider.totalSteps;
    final currentStep = hasSavedDraft ? session.currentStepIndex + 1 : 0;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Minimal Editorial Top Bar
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.deepNavy, width: 1.3),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'kindred path',
                    style: AppTypography.headingSmall.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => context.push('/settings'),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.deepNavy),
                      ),
                      child: Text(
                        userName.toLowerCase(),
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Mint-Sage Outer Hero Container (#DDF4D6) wrapping Deep Ink Card (#111315)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.mintSage,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    // Deep Ink Summary Card (#111315)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.deepNavy,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeProfile != null
                                ? '${activeProfile.fullName} just updated screening'
                                : 'ISAA Developmental Screening',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12,
                              color: AppColors.placeholderText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$isaaDone / 40',
                                style: AppTypography.displayLarge.copyWith(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                hasSavedDraft ? '+saved' : '+ready',
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 13,
                                  color: AppColors.mintSage,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                activeProfile != null
                                    ? '#${activeProfile.id.replaceAll('prof_', '').toUpperCase()}'
                                    : '#ISAA_40',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.placeholderText,
                                ),
                              ),
                              Text(
                                activeProfile?.ageLabel ?? 'All ages',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.placeholderText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Apricot (+) & Outlined White Action Tiles + Friendly Flame Mascot
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => context.push(
                                hasSavedDraft
                                    ? '/questionnaire'
                                    : '/assessment-intro',
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 64,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.warmApricot,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: AppColors.deepNavy,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        hasSavedDraft
                                            ? Icons.play_arrow_rounded
                                            : Icons.add_rounded,
                                        size: 16,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        hasSavedDraft ? 'resume' : 'start',
                                        style: AppTypography.labelLarge.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.deepNavy,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () => context.go('/profiles'),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 64,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.deepNavy,
                                    width: 1.1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 18,
                                      color: AppColors.deepNavy,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'profiles',
                                        style: AppTypography.labelLarge.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.deepNavy,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const FriendlyCompanionMascot(size: 64),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Clean Text-Only Editorial Category Tabs (matching food / shopping / investments)
              Row(
                children: [
                  _TextTab(
                    label: 'observations',
                    selected: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                  const SizedBox(width: 18),
                  _TextTab(
                    label: 'reports',
                    selected: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                  const SizedBox(width: 18),
                  _TextTab(
                    label: 'guides',
                    selected: _selectedTab == 2,
                    onTap: () => setState(() => _selectedTab = 2),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Minimal Hairline-Divided List Rows (matching the $324,32 / $54,50 rows)
              if (_selectedTab == 0) ...[
                if (hasSavedDraft)
                  _EditorialListRow(
                    title: '${activeProfile.fullName} — ISAA Draft',
                    subtitle: 'Step $currentStep of $totalSteps • $isaaDone/40 items',
                    trailing: 'in progress',
                    accentBg: AppColors.warmApricotSoft,
                    onTap: () => context.push('/questionnaire'),
                  ),
                _EditorialListRow(
                  title: 'Start new ISAA assessment',
                  subtitle: '40 original items + 22 context questions',
                  trailing: '6 domains',
                  accentBg: AppColors.mintSage,
                  onTap: () => context.push('/assessment-intro'),
                ),
                _EditorialListRow(
                  title: 'Browse six ISAA domains',
                  subtitle: 'Social, emotional, speech, behaviour, sensory, cognitive',
                  trailing: 'view all',
                  onTap: () => context.push('/assessment-sections'),
                ),
                ...reports.take(2).map(
                      (r) => _EditorialListRow(
                        title: '${r.profileName} • ${r.isaaTotalScore}/${r.isaaMaxScore}',
                        subtitle: 'Printed band: ${r.isaaPrintedBandLabel}',
                        trailing: AppDateUtils.formatShortDate(r.assessmentDate),
                        onTap: () => context.push('/report/${r.id}'),
                      ),
                    ),
              ] else if (_selectedTab == 1) ...[
                ...reports.map(
                  (r) => _EditorialListRow(
                    title: '${r.profileName} — ISAA Report',
                    subtitle:
                        'Score ${r.isaaTotalScore}/${r.isaaMaxScore} • ${r.isaaPrintedBandLabel}',
                    trailing: AppDateUtils.formatShortDate(r.assessmentDate),
                    accentBg: AppColors.mintSage,
                    onTap: () => context.push('/report/${r.id}'),
                  ),
                ),
              ] else ...[
                ...DummyData.helpfulResources.map(
                  (res) => _EditorialListRow(
                    title: res['title']!,
                    subtitle: res['category']!,
                    trailing: res['readTime']!,
                    onTap: () => context.go('/help'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TextTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TextTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.headingSmall.copyWith(
              fontSize: 16,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.deepNavy : AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 4),
          if (selected)
            Container(
              width: 18,
              height: 2.5,
              decoration: BoxDecoration(
                color: AppColors.deepNavy,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          else
            const SizedBox(height: 2.5),
        ],
      ),
    );
  }
}

class _EditorialListRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailing;
  final Color? accentBg;
  final VoidCallback onTap;

  const _EditorialListRow({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.headingSmall.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepNavy,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (accentBg != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  trailing,
                  style: AppTypography.labelMedium.copyWith(
                    fontSize: 11,
                    color: AppColors.deepNavy,
                  ),
                ),
              )
            else
              Text(
                trailing,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
