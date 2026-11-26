import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'exotic_design_primitives.dart';

/// Crisp editorial page header with 1.25px obsidian border accents and 4-point sparkle mark.
class FigmaPageHeader extends StatelessWidget {
  final String sectionTag;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final bool showBack;
  final VoidCallback? onBack;

  const FigmaPageHeader({
    super.key,
    required this.sectionTag,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.showBack = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (showBack) ...[
              InkWell(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.obsidian, width: 1.25),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.obsidian,
                  ),
                ),
              ),
            ],
            Expanded(
              child: Text(
                title,
                style: AppTypography.headingLarge.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidian,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.mintSage,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.obsidian, width: 1.15),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FourPointSparkle(size: 10),
                    const SizedBox(width: 5),
                    Text(
                      sectionTag,
                      style: AppTypography.labelMedium.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.obsidian,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ],
    );
  }
}
