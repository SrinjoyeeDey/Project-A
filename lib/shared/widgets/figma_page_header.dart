import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Exact Figma top brand + overline + 24px title + 12px subtitle header.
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
                borderRadius: BorderRadius.circular(15),
                child: const Padding(
                  padding: EdgeInsets.only(right: 8, top: 4, bottom: 4),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.deepNavy,
                  ),
                ),
              ),
            ],
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.primaryTeal,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CARE & DEVELOPMENT',
                    style: AppTypography.labelMedium.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepNavy,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Text(
                    'A supportive space for every journey',
                    style: AppTypography.caption.copyWith(
                      fontSize: 9,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 18),
        Text(
          sectionTag.toUpperCase(),
          style: AppTypography.labelMedium.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.secondaryText,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}
