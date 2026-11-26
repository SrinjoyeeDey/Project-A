import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/status_pill.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0; // 0 = In progress, 1 = Completed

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
    final totalSteps = assessmentProvider.totalSteps;
    final currentStep = hasSavedDraft ? session.currentStepIndex + 1 : 0;
    final draftProgress =
        hasSavedDraft ? (currentStep / totalSteps).clamp(0.0, 1.0) : 0.0;
    final isaaDone = assessmentProvider.isaaAnsweredCount;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: Title + rounded-square ⋮ button
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Screenings',
                      style: AppTypography.headingLarge.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push('/settings'),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Segmented pill tabs ("In progress" / "Completed")
              SegmentedPillTabs(
                tabs: const ['In progress', 'Completed'],
                selectedIndex: _selectedTab,
                onChanged: (idx) => setState(() => _selectedTab = idx),
              ),
              const SizedBox(height: 16),

              if (_selectedTab == 0) ...[
                // Compact top card with Lavender pill ("READY")
                InkWell(
                  onTap: () => context.push('/assessment-intro'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Start an assessment',
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ISAA 40 Items + 22 Context Items',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusPill(
                          label: 'READY',
                          tone: StatusPillTone.lavender,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Signature Expanded Active Card with 1.4px Charcoal Black border
                if (activeProfile != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.activeBorder,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${activeProfile.fullName} → ISAA',
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Profile ID #${activeProfile.id.replaceAll('prof_', '').toUpperCase()}',
                          style: AppTypography.bodySmall.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: StatusPill(
                            label: hasSavedDraft ? 'IN PROGRESS' : 'NOT STARTED',
                            tone: hasSavedDraft
                                ? StatusPillTone.lime
                                : StatusPillTone.lavender,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppProgressBar(progress: draftProgress),
                        const SizedBox(height: 16),

                        // 4-Column Metadata Row (matching Sender / Departured / Distance / Weight)
                        Row(
                          children: [
                            _MetaCell(
                              label: 'Caregiver',
                              value: userName,
                            ),
                            _MetaCell(
                              label: 'Age',
                              value: activeProfile.ageLabel,
                            ),
                            _MetaCell(
                              label: 'ISAA',
                              value: '$isaaDone / 40',
                            ),
                            _MetaCell(
                              label: 'Step',
                              value: hasSavedDraft
                                  ? '$currentStep/$totalSteps'
                                  : '0/$totalSteps',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Caregiver / Profile row with two circular icon buttons
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.neutralBadgeBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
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
                                    activeProfile.relationship ?? 'Caregiver',
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    activeProfile.fullName,
                                    style: AppTypography.labelLarge.copyWith(
                                      fontSize: 13,
                                      color: AppColors.deepNavy,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            _CircleActionBtn(
                              icon: Icons.swap_horiz_rounded,
                              tooltip: 'Switch profile',
                              onTap: () => context.go('/profiles'),
                            ),
                            const SizedBox(width: 8),
                            _CircleActionBtn(
                              icon: Icons.play_arrow_rounded,
                              tooltip: 'Resume or start',
                              onTap: () => context.push(
                                hasSavedDraft
                                    ? '/questionnaire'
                                    : '/assessment-intro',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: hasSavedDraft
                              ? 'Continue saved assessment'
                              : 'Start assessment',
                          onPressed: () => context.push(
                            hasSavedDraft
                                ? '/questionnaire'
                                : '/assessment-intro',
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),

                // Compact recent reports list (matching Dresden / Helsinki / Warsaw rows)
                ...reports.take(3).map(
                      (report) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => context.push('/report/${report.id}'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${report.profileName} → Report',
                                        style:
                                            AppTypography.labelLarge.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.deepNavy,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'ISAA Score ${report.isaaTotalScore}/${report.isaaMaxScore} · ${report.isaaPrintedBandLabel}',
                                        style: AppTypography.bodySmall.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusPill(
                                  label: report.completionStatus,
                                  tone: StatusPillTone.neutral,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              ] else ...[
                // Completed Tab
                ...reports.map(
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
    );
  }
}

class _MetaCell extends StatelessWidget {
  final String label;
  final String value;

  const _MetaCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.labelLarge.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.deepNavy,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CircleActionBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleActionBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 18, color: AppColors.deepNavy),
        ),
      ),
    );
  }
}
