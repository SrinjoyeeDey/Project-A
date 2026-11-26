import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'SETTINGS',
                  title: 'Settings & Accessibility',
                  subtitle:
                      'Customize text size, contrast, language, and privacy controls.',
                  showBack: true,
                ),
                const SizedBox(height: 22),

                // 1. Accessibility Section (Real, functional controls)
                Text('Accessibility', style: AppTypography.headingMedium),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.2),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Text size', style: AppTypography.labelLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Adjusts reading size across all screens and questions.',
                        style: AppTypography.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: TextScalePreference.values.map((pref) {
                          final selected = settings.textScale == pref;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: pref != TextScalePreference.extraLarge
                                    ? 8
                                    : 0,
                              ),
                              child: Semantics(
                                button: true,
                                selected: selected,
                                label: '${pref.label} text size',
                                child: InkWell(
                                  onTap: () => settings.setTextScale(pref),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    constraints:
                                        const BoxConstraints(minHeight: 48),
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.mintSage
                                          : AppColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.obsidian
                                            : AppColors.border,
                                        width: selected ? 1.4 : 1.0,
                                      ),
                                    ),
                                    child: Text(
                                      pref.label,
                                      style: AppTypography.labelLarge.copyWith(
                                        fontSize: 13.5,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const Divider(height: 24),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'High contrast mode',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Stronger borders and darker text for clarity',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.highContrast,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setHighContrast,
                      ),
                      const Divider(height: 16),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Reduced motion',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Minimizes screen transitions and animations',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.reducedMotion,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setReducedMotion,
                      ),
                      const Divider(height: 16),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Simplified dashboard',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Focuses Home on your active screening and latest report',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.simplifiedMode,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setSimplifiedMode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 2. Account Information
                Text('Account Information', style: AppTypography.headingMedium),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AccountRow(
                        label: 'Name',
                        value: user?.fullName ?? 'Demo Caregiver',
                      ),
                      const Divider(height: 20),
                      _AccountRow(
                        label: 'Email',
                        value: user?.email ?? 'caregiver@example.com',
                      ),
                      const Divider(height: 20),
                      _AccountRow(
                        label: 'Mobile',
                        value: user?.formattedPhone ?? '+1 555 014 8821',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 3. Language Preferences
                Text('Language', style: AppTypography.headingMedium),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.15),
                  ),
                  child: AppDropdown<String>(
                    label: 'Preferred display language',
                    value: AppConstants.languages.contains(settings.language)
                        ? settings.language
                        : AppConstants.languages.first,
                    items: AppConstants.languages
                        .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        settings.setLanguage(val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Language set to $val')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 22),

                // 4. Notifications & Privacy
                Text('Notifications & Privacy',
                    style: AppTypography.headingMedium),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.15),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Assessment check-in reminders',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Gentle reminders to complete saved drafts',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.assessmentReminders,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setAssessmentReminders,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Report availability alerts',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Notify when new screening summaries are ready',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.reportAlerts,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setReportAlerts,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Anonymized research opt-in',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Share non-identifying screening patterns (demo toggle)',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.anonymizedResearch,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: settings.setAnonymizedResearch,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Clinician applicability verified (Demo)',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Simulates authorized professional verification of ISAA age eligibility',
                          style: AppTypography.bodySmall,
                        ),
                        value: context
                            .watch<AssessmentProvider>()
                            .isApplicabilityVerified,
                        activeTrackColor: AppColors.forestGreen,
                        onChanged: (val) => context
                            .read<AssessmentProvider>()
                            .setProfessionalApplicabilityVerified(val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 5. Help & Support link
                SecondaryButton(
                  label: 'Open Parent Guides & Support',
                  icon: Icons.menu_book_outlined,
                  onPressed: () => context.go('/help'),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Log out',
                  icon: Icons.logout_rounded,
                  foregroundColor: AppColors.error,
                  borderColor: AppColors.error,
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final String label;
  final String value;

  const _AccountRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTypography.bodySmall),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: AppTypography.labelLarge,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
