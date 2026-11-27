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

class ProfileTypeSelectionScreen extends StatefulWidget {
  final bool isAddingFromDashboard;

  const ProfileTypeSelectionScreen({
    super.key,
    this.isAddingFromDashboard = false,
  });

  @override
  State<ProfileTypeSelectionScreen> createState() =>
      _ProfileTypeSelectionScreenState();
}

class _ProfileTypeSelectionScreenState
    extends State<ProfileTypeSelectionScreen> {
  ProfileType _selected = ProfileType.parentCaregiver;

  void _continue() {
    context.read<ProfileProvider>().setPendingProfileType(_selected);
    context.push(
      widget.isAddingFromDashboard
          ? '/profile-create?from=manage'
          : '/profile-create',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 520,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'SETUP',
                  title: 'Who is this profile for?',
                  subtitle:
                      'Choose whether you are setting up a profile for a child or for yourself.',
                  showBack: widget.isAddingFromDashboard,
                ),
                const SizedBox(height: 18),
                _ProfileOptionCard(
                  title: 'Parent / Caregiver (Child Profile)',
                  subtitle:
                      'Create and manage a developmental profile for a child or dependent.',
                  badge: 'Recommended for parents & caregivers',
                  isSelected: _selected == ProfileType.parentCaregiver,
                  onTap: () =>
                      setState(() => _selected = ProfileType.parentCaregiver),
                ),
                const SizedBox(height: 14),
                _ProfileOptionCard(
                  title: 'Self-assessment',
                  subtitle:
                      'Manage your own developmental information and screening journey.',
                  isSelected: _selected == ProfileType.selfAssessment,
                  onTap: () =>
                      setState(() => _selected = ProfileType.selfAssessment),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Continue',
                  onPressed: _continue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProfileOptionCard({
    required this.title,
    required this.subtitle,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: title,
      child: Material(
        color: isSelected ? AppColors.mintSageSoft : AppColors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected ? AppColors.obsidian : AppColors.border,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: isSelected
                          ? AppColors.obsidian
                          : AppColors.secondaryText,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.headingSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: Text(
                    subtitle,
                    style: AppTypography.bodySmall,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 30),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmApricotSoft,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: AppColors.obsidian, width: 1.0),
                      ),
                      child: Text(
                        badge!,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.obsidian,
                        ),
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
