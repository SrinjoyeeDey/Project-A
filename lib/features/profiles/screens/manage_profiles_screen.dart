import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/profile_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ManageProfilesScreen extends StatelessWidget {
  const ManageProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final profiles = profileProvider.profiles;
    final activeId = profileProvider.activeProfile?.id;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Manage Profiles'),
        actions: [
          IconButton(
            tooltip: 'Add profile',
            onPressed: () => context.push('/profile-type?from=manage'),
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tap any profile to switch your active view, edit details, or inspect individual assessment history.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                if (profiles.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.people_outline_rounded,
                    title: 'No profiles added yet',
                    description:
                        'Create a Parent/Caregiver or Self-Assessment profile to begin.',
                    actionLabel: 'Add Profile',
                    onAction: () => context.push('/profile-type?from=manage'),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: profiles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final profile = profiles[index];
                      return ProfileCard(
                        profile: profile,
                        isActive: profile.id == activeId,
                        onTap: () {
                          profileProvider.switchProfile(profile.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Switched active profile to ${profile.fullName}',
                              ),
                            ),
                          );
                        },
                        onEdit: () =>
                            context.push('/profile-edit/${profile.id}'),
                        onHistory: () =>
                            context.push('/profile-history/${profile.id}'),
                      );
                    },
                  ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Add Another Profile',
                  icon: Icons.add_rounded,
                  onPressed: () => context.push('/profile-type?from=manage'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
