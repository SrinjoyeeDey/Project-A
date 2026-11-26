import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ActivityItemTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final String type;
  final bool isLast;

  const ActivityItemTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    this.isLast = false,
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

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 38,
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                  child: Icon(icon, size: 18, color: fg),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(time, style: AppTypography.caption),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: AppTypography.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
