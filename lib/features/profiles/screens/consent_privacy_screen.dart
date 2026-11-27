import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ConsentPrivacyScreen extends StatefulWidget {
  final bool fromManage;

  const ConsentPrivacyScreen({super.key, this.fromManage = false});

  @override
  State<ConsentPrivacyScreen> createState() => _ConsentPrivacyScreenState();
}

class _ConsentPrivacyScreenState extends State<ConsentPrivacyScreen> {
  bool _sensitiveDataConsent = false;
  bool _guardianConsent = false;
  bool _audioVideoConsent = false;
  bool _dataSharingConsent = false;
  bool _showRequiredError = false;

  Future<void> _completeSetup() async {
    final provider = context.read<ProfileProvider>();
    final isParent = (provider.pendingProfileDraft?.profileType ??
            provider.pendingProfileType) ==
        ProfileType.parentCaregiver;

    final missingRequired =
        !_sensitiveDataConsent || (isParent && !_guardianConsent);

    if (missingRequired) {
      setState(() => _showRequiredError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm the required consent items marked with * to continue.',
          ),
        ),
      );
      return;
    }

    await provider.finalizePendingProfile(
      ConsentSettings(
        dataCollectionConsent: _sensitiveDataConsent,
        dataSharingConsent: _dataSharingConsent,
        guardianConsent: isParent ? _guardianConsent : false,
        anonymizedResearchConsent: _audioVideoConsent,
      ),
    );

    if (mounted) {
      context.go(widget.fromManage ? '/profiles' : '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final isParent = (provider.pendingProfileDraft?.profileType ??
            provider.pendingProfileType) ==
        ProfileType.parentCaregiver;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 560,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'CONSENT & PRIVACY',
                  title: 'Consent & privacy',
                  subtitle:
                      'Please review and choose your preferences separately. Required items are marked *.',
                  showBack: true,
                ),
                const SizedBox(height: 16),

                // Honest local-storage & clinical scope notice
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.mintSageSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How your information is handled (Prototype Notice)',
                        style: AppTypography.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '• In this frontend prototype, profile and screening records are stored locally on your device and are not sent to an external server.\n'
                        '• Kindred Path is a screening-support tool, not a standalone medical diagnosis.\n'
                        '• You can update or delete profiles anytime from Child Profiles.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _ConsentOptionTile(
                  title: 'Sensitive developmental information *',
                  subtitle:
                      'I consent to recording developmental observations and screening responses locally on this device.',
                  badge: 'Required',
                  value: _sensitiveDataConsent,
                  onChanged: (v) => setState(() {
                    _sensitiveDataConsent = v;
                    if (_sensitiveDataConsent) _showRequiredError = false;
                  }),
                ),

                if (isParent) ...[
                  const SizedBox(height: 10),
                  _ConsentOptionTile(
                    title: 'Parent or legal guardian confirmation *',
                    subtitle:
                        'I confirm I am the parent, legal guardian, or authorized caregiver for this child.',
                    badge: 'Required',
                    value: _guardianConsent,
                    onChanged: (v) => setState(() {
                      _guardianConsent = v;
                      if (_guardianConsent) _showRequiredError = false;
                    }),
                  ),
                ],

                const SizedBox(height: 10),
                _ConsentOptionTile(
                  title: 'Audio or video observation notes',
                  subtitle:
                      'Optional preference to allow future audio/video observation attachments if enabled.',
                  badge: 'Optional',
                  value: _audioVideoConsent,
                  onChanged: (v) => setState(() => _audioVideoConsent = v),
                ),

                const SizedBox(height: 10),
                _ConsentOptionTile(
                  title: 'Shareable care-team summary export',
                  subtitle:
                      'Allow generating summary reports that you choose to share with a clinician.',
                  badge: 'Optional',
                  value: _dataSharingConsent,
                  onChanged: (v) => setState(() => _dataSharingConsent = v),
                ),

                if (_showRequiredError) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Please accept all required (*) consent options to complete setup.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Save Profile & Continue',
                  onPressed: _completeSetup,
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Privacy Information'),
                          content: const Text(
                            'In this frontend demonstration, all profile and assessment records are saved locally on your device via SharedPreferences and are never transmitted to a remote server.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text(
                      'View local privacy details',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ConsentOptionTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isRequired = badge == 'Required';

    return Semantics(
      toggled: value,
      label: '$title. $badge.',
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: value ? AppColors.mintSageSoft : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: value ? AppColors.obsidian : AppColors.border,
              width: value ? 1.35 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                activeColor: AppColors.obsidian,
                onChanged: (v) => onChanged(v ?? false),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(title, style: AppTypography.labelLarge),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isRequired
                                ? AppColors.warmApricotSoft
                                : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isRequired
                                  ? AppColors.obsidian
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            badge,
                            style: AppTypography.labelMedium.copyWith(
                              fontSize: 11,
                              color: AppColors.obsidian,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
