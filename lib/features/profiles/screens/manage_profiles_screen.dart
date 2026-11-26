import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/profile_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ManageProfilesScreen extends StatelessWidget {
  const ManageProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final assessmentProvider = context.read<AssessmentProvider>();
    final profiles = profileProvider.profiles;
    final activeId = profileProvider.activeProfile?.id;
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: isDesktop ? 24 : 96),
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'CHILD PROFILES',
                  title: 'Child Profiles',
                  subtitle:
                      'Select a child to view their dashboard, edit details, or inspect assessment history.',
                ),
                const SizedBox(height: 18),
                if (profiles.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.child_care_outlined,
                    title: "Let's begin with your child's profile.",
                    description:
                        'Add a child profile under your caregiver account to start developmental screening.',
                    actionLabel: 'Add Child Profile',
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
                        onTap: () async {
                          await profileProvider.switchProfile(profile.id);
                          await assessmentProvider
                              .loadDraftForProfile(profile.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Selected ${profile.fullName} as active child',
                                ),
                              ),
                            );
                          }
                        },
                        onEdit: () =>
                            context.push('/profile-edit/${profile.id}'),
                        onHistory: () =>
                            context.push('/profile-history/${profile.id}'),
                      );
                    },
                  ),
                if (profiles.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Add Another Child Profile',
                    icon: Icons.person_add_alt_1_outlined,
                    onPressed: () => context.push('/profile-type?from=manage'),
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
