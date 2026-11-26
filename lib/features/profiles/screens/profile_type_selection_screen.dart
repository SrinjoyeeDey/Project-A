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
                FigmaPageHeader(
                  sectionTag: 'SET UP YOUR SPACE',
                  title: 'Who is this for?',
                  subtitle: 'Select how you will use the application.',
                  showBack: widget.isAddingFromDashboard,
                ),
                const SizedBox(height: 18),
                _FigmaProfileOptionCard(
                  title: 'Parent / Caregiver',
                  subtitle:
                      'Create and manage a profile for a child or dependent.',
                  badge: 'Recommended for parents and caregivers',
                  isSelected: _selected == ProfileType.parentCaregiver,
                  onTap: () =>
                      setState(() => _selected = ProfileType.parentCaregiver),
                ),
                const SizedBox(height: 14),
                _FigmaProfileOptionCard(
                  title: 'Self-assessment',
                  subtitle:
                      'Manage your own developmental information and assessment journey.',
                  isSelected: _selected == ProfileType.selfAssessment,
                  onTap: () =>
                      setState(() => _selected = ProfileType.selfAssessment),
                ),
                const SizedBox(height: 22),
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

class _FigmaProfileOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _FigmaProfileOptionCard({
    required this.title,
    required this.subtitle,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryTealLight : AppColors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: isSelected ? AppColors.primaryTeal : AppColors.border,
              width: isSelected ? 2.0 : 1.0,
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
                    size: 18,
                    color: isSelected
                        ? AppColors.primaryTeal
                        : AppColors.secondaryText,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: AppTypography.headingSmall.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(fontSize: 12),
              ),
              if (badge != null) ...[
                const SizedBox(height: 8),
                Text(
                  badge!,
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: 11,
                    color: AppColors.primaryTeal,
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
