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
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account Information', style: AppTypography.headingSmall),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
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

                Text('Language Preferences', style: AppTypography.headingSmall),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: AppDropdown<String>(
                    label: 'App display language',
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

                Text('Notifications & Privacy',
                    style: AppTypography.headingSmall),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          'Assessment check-in reminders',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Gentle reminders to complete saved drafts',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.assessmentReminders,
                        activeTrackColor: AppColors.primaryTeal,
                        onChanged: settings.setAssessmentReminders,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Report availability alerts',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Notify when new screening summaries are ready',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.reportAlerts,
                        activeTrackColor: AppColors.primaryTeal,
                        onChanged: settings.setReportAlerts,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Anonymized research opt-in',
                          style: AppTypography.labelLarge,
                        ),
                        subtitle: Text(
                          'Share non-identifying screening patterns (demo toggle)',
                          style: AppTypography.bodySmall,
                        ),
                        value: settings.anonymizedResearch,
                        activeTrackColor: AppColors.primaryTeal,
                        onChanged: settings.setAnonymizedResearch,
                      ),
                      const Divider(),
                      SwitchListTile.adaptive(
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
                        activeTrackColor: AppColors.primaryTeal,
                        onChanged: (val) => context
                            .read<AssessmentProvider>()
                            .setProfessionalApplicabilityVerified(val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                SecondaryButton(
                  label: 'Log out',
                  icon: Icons.logout_rounded,
                  foregroundColor: AppColors.error,
                  borderColor: AppColors.error.withValues(alpha: 0.4),
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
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
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(color: AppColors.deepNavy),
        ),
      ],
    );
  }
}
