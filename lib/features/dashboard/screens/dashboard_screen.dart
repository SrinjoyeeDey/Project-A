import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/profile_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/exotic_design_primitives.dart';
import '../../../shared/widgets/primary_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _loadedProfileId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final active = context.read<ProfileProvider>().activeProfile;
      if (active != null) {
        _loadedProfileId = active.id;
        context.read<AssessmentProvider>().loadDraftForProfile(active.id);
      }
    });
  }

  Future<void> _handleSwitchProfile(
    BuildContext context,
    IndividualProfile target,
    bool hasActiveDraft,
    String? currentName,
  ) async {
    final profileProvider = context.read<ProfileProvider>();
    final assessmentProvider = context.read<AssessmentProvider>();

    if (profileProvider.activeProfile?.id == target.id) return;

    if (hasActiveDraft && currentName != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.obsidian, width: 1.25),
          ),
          title: Text(
            'Switch child profile?',
            style: AppTypography.headingSmall,
          ),
          content: Text(
            'Your in-progress assessment responses for $currentName are saved automatically and will be preserved when you return. Switch active view to ${target.fullName}?',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'Cancel',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.obsidian,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Switch Child'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await profileProvider.switchProfile(target.id);
    _loadedProfileId = target.id;
    await assessmentProvider.loadDraftForProfile(target.id);
  }

  void _openProfileSwitcher(
    BuildContext context,
    List<IndividualProfile> profiles,
    IndividualProfile activeProfile,
    bool hasSavedDraft,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select child profile',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Switch the active child to view their screening progress and reports.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 14),
              ...profiles.map((p) {
                final isSelected = p.id == activeProfile.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _handleSwitchProfile(
                        context,
                        p,
                        hasSavedDraft,
                        activeProfile.fullName,
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 58),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.mintSageSoft
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.obsidian
                              : AppColors.border,
                          width: isSelected ? 1.35 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.mintSage
                                  : AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              p.initials,
                              style: AppTypography.labelLarge.copyWith(
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.fullName,
                                  style: AppTypography.labelLarge,
                                ),
                                Text(
                                  p.ageLabel,
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mintSage,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.obsidian,
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                'Selected',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.obsidian,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go('/profiles');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.obsidian,
                    side: const BorderSide(
                      color: AppColors.obsidian,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                  label: const Text('Manage Child Profiles'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final assessmentProvider = context.watch<AssessmentProvider>();
    final settings = context.watch<SettingsProvider>();

    final profiles = profileProvider.profiles;
    final activeProfile = profileProvider.activeProfile;
    final userName = auth.currentUser?.fullName.split(' ').first ?? 'Parent';

    // Ensure draft stays synced if active profile changed elsewhere (e.g. Profiles tab)
    if (activeProfile != null && _loadedProfileId != activeProfile.id) {
      _loadedProfileId = activeProfile.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context
              .read<AssessmentProvider>()
              .loadDraftForProfile(activeProfile.id);
        }
      });
    }

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 860;

    // 5. EMPTY STATE when parent has no child profiles yet
    if (profiles.isEmpty || activeProfile == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DashboardTopBar(isDesktop: isDesktop),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.obsidian,
                          width: 1.25,
                        ),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.mintSage,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: 1.25,
                              ),
                            ),
                            child: const Icon(
                              Icons.child_care_outlined,
                              size: 28,
                              color: AppColors.forestGreen,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            "Let's begin with your child's profile.",
                            style: AppTypography.headingMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Add a child profile under your caregiver account to start developmental screening, track progress, and save reports.',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.secondaryText,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          PrimaryButton(
                            label: 'Add Child Profile',
                            icon: Icons.person_add_alt_1_outlined,
                            onPressed: () =>
                                context.push('/profile-type?from=manage'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Strict per-child isolation: ONLY show activeProfile's draft & reports
    final session = assessmentProvider.activeSession;
    final hasSavedDraft =
        session != null && session.profileId == activeProfile.id;
    final isaaDone = hasSavedDraft ? assessmentProvider.isaaAnsweredCount : 0;
    final currentStep = hasSavedDraft ? session.currentStepIndex + 1 : 0;
    final totalSteps = assessmentProvider.totalSteps;
    final lastSaved = hasSavedDraft ? session.updatedAt : null;

    final childReports = assessmentProvider.reportsForProfile(activeProfile.id);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isDesktop ? 32 : 18,
            isDesktop ? 22 : 14,
            isDesktop ? 32 : 18,
            isDesktop ? 32 : 104,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A. Header
                  _DashboardTopBar(isDesktop: isDesktop),
                  if (!isDesktop) const SizedBox(height: 14),

                  // B. Welcome Section
                  Text(
                    'Welcome, $userName',
                    style: AppTypography.headingLarge.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Viewing screening progress and records for ${activeProfile.fullName}.',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: 18),

                  // C. Selected Child Profile (Single Child Focus + Switcher)
                  _SelectedChildBar(
                    profile: activeProfile,
                    totalProfiles: profiles.length,
                    onSwitchTap: () => _openProfileSwitcher(
                      context,
                      profiles,
                      activeProfile,
                      hasSavedDraft,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // D. Active Assessment (for selected child only)
                              _ActiveAssessmentCard(
                                profile: activeProfile,
                                hasSavedDraft: hasSavedDraft,
                                isaaDone: isaaDone,
                                currentStep: currentStep,
                                totalSteps: totalSteps,
                                lastSaved: lastSaved,
                              ),
                              const SizedBox(height: 16),
                              // E. Quick Access
                              const _QuickAccessGrid(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 5,
                          child: _RecentActivitySection(
                            childName: activeProfile.fullName,
                            reports: childReports,
                            simplifiedMode: settings.simplifiedMode,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ActiveAssessmentCard(
                      profile: activeProfile,
                      hasSavedDraft: hasSavedDraft,
                      isaaDone: isaaDone,
                      currentStep: currentStep,
                      totalSteps: totalSteps,
                      lastSaved: lastSaved,
                    ),
                    const SizedBox(height: 16),
                    const _QuickAccessGrid(),
                    const SizedBox(height: 20),
                    _RecentActivitySection(
                      childName: activeProfile.fullName,
                      reports: childReports,
                      simplifiedMode: settings.simplifiedMode,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardTopBar extends StatelessWidget {
  final bool isDesktop;

  const _DashboardTopBar({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    if (isDesktop) return const SizedBox.shrink();

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.mintSage,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.obsidian, width: 1.25),
          ),
          alignment: Alignment.center,
          child: const FourPointSparkle(size: 14),
        ),
        const SizedBox(width: 10),
        Text(
          'Kindred Path',
          style: AppTypography.headingSmall.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No new notifications at this time.'),
              ),
            );
          },
          style: IconButton.styleFrom(
            minimumSize: const Size(44, 44),
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.obsidian, width: 1.2),
          ),
          icon: const Icon(
            Icons.notifications_none_rounded,
            size: 20,
            color: AppColors.obsidian,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Settings & Accessibility',
          onPressed: () => context.push('/settings'),
          style: IconButton.styleFrom(
            minimumSize: const Size(44, 44),
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.obsidian, width: 1.2),
          ),
          icon: const Icon(
            Icons.settings_outlined,
            size: 20,
            color: AppColors.obsidian,
          ),
        ),
      ],
    );
  }
}

class _SelectedChildBar extends StatelessWidget {
  final IndividualProfile profile;
  final int totalProfiles;
  final VoidCallback onSwitchTap;

  const _SelectedChildBar({
    required this.profile,
    required this.totalProfiles,
    required this.onSwitchTap,
  });

  @override
  Widget build(BuildContext context) {
    final shortId = profile.id.replaceAll('prof_', '').toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.obsidian, width: 1.25),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.mintSage,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.obsidian, width: 1.15),
            ),
            child: Text(
              profile.initials,
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  style: AppTypography.headingSmall.copyWith(fontSize: 17.5),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.ageLabel} · ID #$shortId',
                  style: AppTypography.bodySmall.copyWith(fontSize: 13.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Switch child profile',
            child: InkWell(
              onTap: onSwitchTap,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.mintSageSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.obsidian, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalProfiles > 1 ? 'Switch child' : 'Manage',
                      style: AppTypography.labelLarge.copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.obsidian,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveAssessmentCard extends StatelessWidget {
  final IndividualProfile profile;
  final bool hasSavedDraft;
  final int isaaDone;
  final int currentStep;
  final int totalSteps;
  final DateTime? lastSaved;

  const _ActiveAssessmentCard({
    required this.profile,
    required this.hasSavedDraft,
    required this.isaaDone,
    required this.currentStep,
    required this.totalSteps,
    required this.lastSaved,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (isaaDone / 40).clamp(0.0, 1.0);
    final savedText = lastSaved != null
        ? 'Last saved ${AppDateUtils.formatShortDate(lastSaved!)}'
        : 'Not started yet';

    return ObsidianHeroCard(
      eyebrow: 'ISAA Screening • ${profile.fullName}',
      metric: '$isaaDone / 40',
      badgeText: hasSavedDraft ? 'In progress' : 'Ready to start',
      bottomLeft: hasSavedDraft
          ? 'Step $currentStep of $totalSteps • $savedText'
          : '40 structured items across 6 domains',
      bottomRight: profile.ageLabel,
      footerRow: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.white,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.forestGreen),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => context.push(
                hasSavedDraft ? '/questionnaire' : '/assessment-intro',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warmApricot,
                foregroundColor: AppColors.obsidian,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.obsidian, width: 1.25),
                ),
              ),
              icon: Icon(
                hasSavedDraft
                    ? Icons.play_arrow_rounded
                    : Icons.assignment_add,
                size: 20,
              ),
              label: Text(
                hasSavedDraft ? 'Resume Assessment' : 'Start Assessment',
                style: AppTypography.button.copyWith(color: AppColors.obsidian),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick access', style: AppTypography.headingSmall),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickShortcutTile(
                icon: Icons.assignment_outlined,
                label: 'Assessments',
                onTap: () => context.go('/assessments'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickShortcutTile(
                icon: Icons.analytics_outlined,
                label: 'Reports',
                onTap: () => context.go('/reports'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickShortcutTile(
                icon: Icons.people_outline_rounded,
                label: 'Child Profiles',
                onTap: () => context.go('/profiles'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickShortcutTile(
                icon: Icons.menu_book_outlined,
                label: 'Parent Guides',
                onTap: () => context.go('/help'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        NotchedAccentTile(
          backgroundColor: AppColors.mintSageSoft,
          borderRadius: 16,
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          onTap: () => context.push('/find-support'),
          child: Row(
            children: [
              const Icon(
                Icons.place_outlined,
                size: 20,
                color: AppColors.forestGreen,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Find Support',
                      style: AppTypography.labelLarge.copyWith(fontSize: 14.5),
                    ),
                    Text(
                      'Explore developmental specialists and care centres near you',
                      style: AppTypography.caption.copyWith(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColors.obsidian,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NotchedAccentTile(
      backgroundColor: AppColors.white,
      borderRadius: 16,
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.forestGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.secondaryText,
          ),
        ],
      ),
    );
  }
}

class _RecentActivitySection extends StatelessWidget {
  final String childName;
  final List<dynamic> reports;
  final bool simplifiedMode;

  const _RecentActivitySection({
    required this.childName,
    required this.reports,
    required this.simplifiedMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.obsidian, width: 1.2),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent activity for $childName',
                  style: AppTypography.headingSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/reports'),
                child: Text(
                  'All reports',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.forestGreen,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (reports.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'No completed assessments recorded for $childName yet.',
                style: AppTypography.bodySmall,
              ),
            )
          else
            ...reports.take(simplifiedMode ? 1 : 3).map(
                  (r) => InkWell(
                    onTap: () => context.push('/report/${r.id}'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.divider),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ISAA Score ${r.isaaTotalScore}/${r.isaaMaxScore}',
                                  style: AppTypography.labelLarge.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${r.isaaPrintedBandLabel} · ${r.professionalReviewStatus}',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            AppDateUtils.formatShortDate(r.assessmentDate),
                            style: AppTypography.caption.copyWith(fontSize: 13),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
