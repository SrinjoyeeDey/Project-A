import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/selection_card.dart';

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
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Profile Setup'),
        leading: widget.isAddingFromDashboard
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Who is this profile for?',
                  style: AppTypography.headingLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose how you will use Kindred Path. You can add additional profiles anytime.',
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 28),
                SelectionCard(
                  title: 'Parent / Caregiver',
                  subtitle:
                      'Record developmental observations and complete screenings on behalf of a child or dependent.',
                  icon: Icons.family_restroom_rounded,
                  isSelected: _selected == ProfileType.parentCaregiver,
                  onTap: () =>
                      setState(() => _selected = ProfileType.parentCaregiver),
                ),
                const SizedBox(height: 14),
                SelectionCard(
                  title: 'Self Assessment',
                  subtitle:
                      'Complete structured reflections and developmental questionnaires for yourself.',
                  icon: Icons.person_outline_rounded,
                  isSelected: _selected == ProfileType.selfAssessment,
                  onTap: () =>
                      setState(() => _selected = ProfileType.selfAssessment),
                ),
                const SizedBox(height: 32),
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
