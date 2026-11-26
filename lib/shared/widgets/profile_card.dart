import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/profile_model.dart';

class ProfileCard extends StatelessWidget {
  final IndividualProfile profile;
  final bool isActive;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onHistory;

  const ProfileCard({
    super.key,
    required this.profile,
    this.isActive = false,
    this.onTap,
    this.onEdit,
    this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final isParent = profile.profileType == ProfileType.parentCaregiver;

    return Material(
      color: isActive ? AppColors.primaryTealLight.withValues(alpha: 0.55) : AppColors.white,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: isActive ? AppColors.primaryTeal : AppColors.border,
              width: isActive ? 1.6 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: isParent
                        ? AppColors.warmCream
                        : AppColors.softSage,
                    child: Text(
                      profile.initials,
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                profile.fullName,
                                style: AppTypography.headingSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTeal,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Active',
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${profile.ageLabel} • ${isParent ? (profile.relationship ?? 'Caregiver') : 'Self-Assessment'}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (onEdit != null || onHistory != null) ...[
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (onHistory != null)
                      TextButton.icon(
                        onPressed: onHistory,
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('History'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepNavy,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    const Spacer(),
                    if (onEdit != null)
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryTealDark,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
