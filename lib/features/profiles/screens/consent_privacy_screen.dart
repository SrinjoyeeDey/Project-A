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
  bool _understood = true;
  bool _dataSharing = false;
  bool _guardianConsent = true;

  Future<void> _completeSetup() async {
    final provider = context.read<ProfileProvider>();
    final isParent = (provider.pendingProfileDraft?.profileType ??
            provider.pendingProfileType) ==
        ProfileType.parentCaregiver;

    if (!_understood) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm you have read and understood the privacy information.',
          ),
        ),
      );
      return;
    }

    await provider.finalizePendingProfile(
      ConsentSettings(
        dataCollectionConsent: _understood,
        dataSharingConsent: _dataSharing,
        guardianConsent: isParent ? _guardianConsent : false,
        anonymizedResearchConsent: false,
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
                const FigmaPageHeader(
                  sectionTag: 'BEFORE YOU BEGIN',
                  title: 'Consent & privacy',
                  subtitle:
                      'Please review how assessment information is collected and used.',
                  showBack: true,
                ),
                const SizedBox(height: 16),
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
                      Text(
                        'Your responses are shared only with authorised people involved in your care journey.',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'This questionnaire is a screening-support tool, not a diagnosis.',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'You can review your answers before submission.',
                        style: AppTypography.bodySmall.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => setState(() => _understood = !_understood),
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _understood,
                        activeColor: AppColors.primaryTeal,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (v) =>
                            setState(() => _understood = v ?? false),
                      ),
                      Expanded(
                        child: Text(
                          'I have read and understood the information above.',
                          style: AppTypography.labelLarge.copyWith(
                            fontSize: 12,
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isParent)
                  InkWell(
                    onTap: () =>
                        setState(() => _guardianConsent = !_guardianConsent),
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _guardianConsent,
                          activeColor: AppColors.primaryTeal,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          onChanged: (v) =>
                              setState(() => _guardianConsent = v ?? false),
                        ),
                        Expanded(
                          child: Text(
                            'I confirm I am the parent/legal guardian or authorized caregiver.',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12,
                              color: AppColors.deepNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                InkWell(
                  onTap: () => setState(() => _dataSharing = !_dataSharing),
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _dataSharing,
                        activeColor: AppColors.primaryTeal,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (v) =>
                            setState(() => _dataSharing = v ?? false),
                      ),
                      Expanded(
                        child: Text(
                          'Allow exporting screening summaries for my care team.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Agree & continue',
                  onPressed: _completeSetup,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Privacy Policy (Demo)'),
                        content: const Text(
                          'In this demonstration, all profile and assessment records are stored locally on your device via SharedPreferences and are never transmitted to an external server.',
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
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text(
                    'Read full privacy policy',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 11,
                      color: AppColors.primaryTeal,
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
