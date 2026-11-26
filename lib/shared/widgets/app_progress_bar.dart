import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class AppProgressBar extends StatelessWidget {
  final double progress;
  final String? leftLabel;
  final String? rightLabel;

  const AppProgressBar({
    super.key,
    required this.progress,
    this.leftLabel,
    this.rightLabel,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leftLabel != null || rightLabel != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (leftLabel != null)
                Text(leftLabel!, style: AppTypography.labelMedium),
              if (rightLabel != null)
                Text(
                  rightLabel!,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primaryTealDark,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 8,
            backgroundColor: AppColors.warmCream,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
          ),
        ),
      ],
    );
  }
}
