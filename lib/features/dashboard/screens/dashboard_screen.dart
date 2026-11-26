import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/friendly_mascot.dart';
import '../../../shared/widgets/status_pill.dart';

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
    final progressPct =
        hasSavedDraft ? ((currentStep / totalSteps) * 100).round() : 0;
    final todayLabel = DateFormat('EEEE, MMM d').format(DateTime.now()).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Atmospheric Slate-Blue Hero Header (matching Image 2)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.heroHeaderGradient,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Bar: Grid icon + Bookmark & Settings/Bell icons
                      Row(
                        children: [
                          _TranslucentCircleBtn(
                            icon: Icons.grid_view_rounded,
                            tooltip: 'All sections',
                            onTap: () => context.push('/assessment-sections'),
                          ),
                          const Spacer(),
                          _TranslucentCircleBtn(
                            icon: Icons.bookmark_border_rounded,
                            tooltip: 'Reports',
                            onTap: () => context.go('/reports'),
                          ),
                          const SizedBox(width: 8),
                          _TranslucentCircleBtn(
                            icon: Icons.settings_outlined,
                            tooltip: 'Settings',
                            showBadge: true,
                            onTap: () => context.push('/settings'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        todayLabel,
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white.withValues(alpha: 0.85),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_greeting()}, $userName',
                        style: AppTypography.headingLarge.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        activeProfile != null
                            ? 'ACTIVE PROFILE • ${activeProfile.fullName.toUpperCase()}'
                            : 'DEVELOPMENTAL SCREENING',
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white.withValues(alpha: 0.85),
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasSavedDraft ? '$progressPct%' : '$isaaDone/40',
                                  style: AppTypography.displayLarge.copyWith(
                                    fontSize: 42,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.white,
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeProfile != null
                                      ? '${activeProfile.ageLabel} • ${activeProfile.preferredLanguage}'
                                      : 'ISAA 40 Items',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.white.withValues(alpha: 0.92),
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hasSavedDraft
                                      ? 'STEP $currentStep OF $totalSteps • AUTO-SAVED'
                                      : '40 ISAA ITEMS + 22 CONTEXT ITEMS',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10,
                                    color: AppColors.deepNavy.withValues(alpha: 0.65),
                                    letterSpacing: 0.4,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const FriendlyCompanionMascot(size: 86),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Two Pill CTA Buttons side-by-side
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => context.push(
                                hasSavedDraft
                                    ? '/questionnaire'
                                    : '/assessment-intro',
                              ),
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                height: 46,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  gradient: AppColors.darkSlatePillGradient,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: AppColors.softCardShadow,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 16,
                                      color: AppColors.white,
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        hasSavedDraft
                                            ? 'RESUME DRAFT'
                                            : 'START SCREENING',
                                        style: AppTypography.labelMedium.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                          letterSpacing: 0.4,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () => context.go('/profiles'),
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                height: 46,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 17,
                                      color: AppColors.deepNavy,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'SWITCH PROFILE',
                                        style: AppTypography.labelMedium.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.deepNavy,
                                          letterSpacing: 0.4,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Body Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Two-Column Bento Metric Cards (matching VERIFIED / AI ANSWERS)
                  Row(
                    children: [
                      Expanded(
                        child: _BentoMetricCard(
                          label: 'ISAA ITEMS',
                          icon: Icons.verified_outlined,
                          value: '$isaaDone / 40',
                          subtitle: '6 DOMAINS',
                          bars: const [
                            0.25,
                            0.35,
                            0.45,
                            0.55,
                            0.65,
                            0.78,
                            0.90,
                            1.0,
                          ],
                          onTap: () => context.push('/assessment-intro'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _BentoMetricCard(
                          label: 'REPORTS',
                          icon: Icons.auto_awesome_outlined,
                          value: '${reports.length}',
                          subtitle: 'READY FOR REVIEW',
                          bars: const [
                            0.20,
                            0.45,
                            0.70,
                            1.0,
                            0.80,
                            0.55,
                            0.35,
                            0.25,
                          ],
                          onTap: () => context.go('/reports'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Continue observations / Recent Reports header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Continue observations',
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 17,
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/reports'),
                        child: Text(
                          'VIEW ALL',
                          style: AppTypography.labelMedium.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondaryText,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Saved Draft Card (if active)
                  if (hasSavedDraft)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ObservationListTile(
                        icon: Icons.edit_note_rounded,
                        title: '${activeProfile.fullName} — ISAA Draft',
                        subtitle:
                            'STEP $currentStep OF $totalSteps • $isaaDone/40 ISAA',
                        pillLabel: 'In Progress',
                        pillTone: StatusPillTone.lavender,
                        trailingTime: 'Saved',
                        onTap: () => context.push('/questionnaire'),
                      ),
                    ),

                  // Recent Reports List
                  ...reports.take(3).map(
                        (report) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ObservationListTile(
                            icon: Icons.check_circle_outline_rounded,
                            title: '${report.profileName} — ISAA Summary',
                            subtitle:
                                'SCORE ${report.isaaTotalScore}/${report.isaaMaxScore} • ${report.isaaPrintedBandLabel.toUpperCase()}',
                            pillLabel: 'Verified',
                            pillTone: StatusPillTone.lime,
                            trailingTime:
                                AppDateUtils.formatShortDate(report.assessmentDate),
                            onTap: () => context.push('/report/${report.id}'),
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TranslucentCircleBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showBadge;

  const _TranslucentCircleBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.25),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(icon, size: 18, color: AppColors.white),
            ),
            if (showBadge)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BentoMetricCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final String subtitle;
  final List<double> bars;
  final VoidCallback onTap;

  const _BentoMetricCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.subtitle,
    required this.bars,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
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
                    label,
                    style: AppTypography.labelMedium.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, size: 16, color: AppColors.deepNavy),
              ],
            ),
            const SizedBox(height: 12),
            MiniSparkBars(values: bars),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppTypography.headingLarge.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.deepNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                letterSpacing: 0.4,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ObservationListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String pillLabel;
  final StatusPillTone pillTone;
  final String trailingTime;
  final VoidCallback onTap;

  const _ObservationListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.pillLabel,
    required this.pillTone,
    required this.trailingTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primaryTealLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: AppColors.deepNavy),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepNavy,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusPill(label: pillLabel, tone: pillTone),
                const SizedBox(height: 4),
                Text(
                  trailingTime,
                  style: AppTypography.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
