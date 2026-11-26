import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/profile_model.dart';
import 'status_pill.dart';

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
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? AppColors.activeBorder : AppColors.border,
              width: isActive ? 1.4 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.neutralBadgeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      profile.initials,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: AppTypography.headingSmall.copyWith(fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.ageLabel} · ${isParent ? (profile.relationship ?? 'Caregiver') : 'Self'}',
                          style: AppTypography.bodySmall.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: isActive ? 'ACTIVE' : 'SAVED',
                    tone: isActive
                        ? StatusPillTone.lime
                        : StatusPillTone.lavender,
                  ),
                ],
              ),
              if (onEdit != null || onHistory != null) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (onHistory != null)
                      TextButton.icon(
                        onPressed: onHistory,
                        icon: const Icon(Icons.history_rounded, size: 16),
                        label: const Text('History'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepNavy,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    const Spacer(),
                    if (onEdit != null)
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepNavy,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
