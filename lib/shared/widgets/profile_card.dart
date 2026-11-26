import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/profile_model.dart';
import 'exotic_design_primitives.dart';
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
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isActive ? AppColors.mintSageSoft : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.obsidian : AppColors.border,
              width: isActive ? 1.35 : 1.05,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  NotchedAccentTile(
                    backgroundColor:
                        isActive ? AppColors.warmApricot : AppColors.mintSage,
                    borderRadius: 12,
                    padding: EdgeInsets.zero,
                    height: 44,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: Text(
                          profile.initials,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.obsidian,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
                          style:
                              AppTypography.headingSmall.copyWith(fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.ageLabel} · ${isParent ? (profile.relationship ?? 'Caregiver') : 'Self'}',
                          style:
                              AppTypography.bodySmall.copyWith(fontSize: 12),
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
                        label: const Text('history'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.obsidian,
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
                        label: const Text('edit'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.obsidian,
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
