import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ActivityItemTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final String type;

  const ActivityItemTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color bg;
    final Color fg;

    switch (type) {
      case 'report':
        icon = Icons.description_outlined;
        bg = AppColors.softSage;
        fg = AppColors.softSageDark;
        break;
      case 'profile':
        icon = Icons.person_outline_rounded;
        bg = AppColors.warmCream;
        fg = AppColors.deepNavy;
        break;
      default:
        icon = Icons.edit_note_rounded;
        bg = AppColors.primaryTealLight;
        fg = AppColors.primaryTealDark;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTypography.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(time, style: AppTypography.caption),
      ],
    );
  }
}
