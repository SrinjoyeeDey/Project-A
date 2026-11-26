import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class SelectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool isSelected;
  final bool isMultiSelect;
  final VoidCallback onTap;

  const SelectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.isSelected,
    this.isMultiSelect = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.mintSageSoft : AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.obsidian : AppColors.border,
              width: isSelected ? 1.35 : 1.05,
            ),
          ),
          child: Row(
            children: [
              _SelectionIndicator(
                isSelected: isSelected,
                isMultiSelect: isMultiSelect,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.labelLarge.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.obsidian,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.mintSage
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: AppColors.obsidian, width: 1.1)
                        : null,
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? AppColors.obsidian
                        : AppColors.secondaryText,
                    size: 17,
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

class _SelectionIndicator extends StatelessWidget {
  final bool isSelected;
  final bool isMultiSelect;

  const _SelectionIndicator({
    required this.isSelected,
    required this.isMultiSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (isMultiSelect) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.obsidian : AppColors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.obsidian : AppColors.secondaryText,
            width: 1.35,
          ),
        ),
        child: isSelected
            ? const Icon(Icons.check_rounded, size: 13, color: AppColors.white)
            : null,
      );
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.obsidian : AppColors.white,
        border: Border.all(
          color: isSelected ? AppColors.obsidian : AppColors.secondaryText,
          width: 1.35,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.mintSage,
                ),
              ),
            )
          : null,
    );
  }
}
