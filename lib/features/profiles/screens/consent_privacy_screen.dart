import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../widgets/consent_toggle_tile.dart';

class ConsentPrivacyScreen extends StatefulWidget {
  final bool fromManage;

  const ConsentPrivacyScreen({super.key, this.fromManage = false});

  @override
  State<ConsentPrivacyScreen> createState() => _ConsentPrivacyScreenState();
}

class _ConsentPrivacyScreenState extends State<ConsentPrivacyScreen> {
  bool _dataCollection = true;
  bool _dataSharing = false;
  bool _guardianConsent = true;
  bool _anonymizedResearch = false;

  Future<void> _completeSetup() async {
    final provider = context.read<ProfileProvider>();
    final isParent = (provider.pendingProfileDraft?.profileType ??
            provider.pendingProfileType) ==
        ProfileType.parentCaregiver;

    if (!_dataCollection) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data collection consent is required to record screening responses.',
          ),
        ),
      );
      return;
    }

    if (isParent && !_guardianConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm parent/guardian consent for this profile.',
          ),
        ),
      );
      return;
    }

    await provider.finalizePendingProfile(
      ConsentSettings(
        dataCollectionConsent: _dataCollection,
        dataSharingConsent: _dataSharing,
        guardianConsent: isParent ? _guardianConsent : false,
        anonymizedResearchConsent: _anonymizedResearch,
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
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Consent & Privacy')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your privacy, your control',
                  style: AppTypography.headingLarge,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.warmCream,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.deepNavy,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'In this demo, all profile details and screening responses remain locally on your device. You can review or adjust these permissions anytime in Settings.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ConsentToggleTile(
                  title: 'Data collection & local storage',
                  description:
                      'Allow Kindred Path to store profile details and screening responses so you can pause, resume, and generate summary reports.',
                  value: _dataCollection,
                  isRequired: true,
                  onChanged: (v) => setState(() => _dataCollection = v),
                ),
                const SizedBox(height: 12),
                if (isParent) ...[
                  ConsentToggleTile(
                    title: 'Parent or legal guardian confirmation',
                    description:
                        'Confirm that you are a parent, legal guardian, or authorized caregiver recording observations for this individual.',
                    value: _guardianConsent,
                    isRequired: true,
                    onChanged: (v) => setState(() => _guardianConsent = v),
                  ),
                  const SizedBox(height: 12),
                ],
                ConsentToggleTile(
                  title: 'Care-team report sharing',
                  description:
                      'Enable exporting and sharing formatted screening summaries with your pediatrician, therapist, or educator.',
                  value: _dataSharing,
                  onChanged: (v) => setState(() => _dataSharing = v),
                ),
                const SizedBox(height: 12),
                ConsentToggleTile(
                  title: 'Anonymized developmental insights',
                  description:
                      'Optional permission for future anonymized, non-identifying research to improve screening accessibility.',
                  value: _anonymizedResearch,
                  onChanged: (v) => setState(() => _anonymizedResearch = v),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Save & Continue to Dashboard',
                  onPressed: _completeSetup,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
