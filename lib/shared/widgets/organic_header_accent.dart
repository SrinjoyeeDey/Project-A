import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Subtle, calm organic brand mark for Kindred Path (no cartoon elements).
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryTealLight,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: size * 0.16,
            top: size * 0.16,
            child: Container(
              width: size * 0.24,
              height: size * 0.24,
              decoration: const BoxDecoration(
                color: AppColors.warmYellow,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Icon(
            Icons.spa_outlined,
            size: size * 0.54,
            color: AppColors.primaryTealDark,
          ),
        ],
      ),
    );
  }
}
