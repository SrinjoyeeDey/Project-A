import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum StatusPillTone {
  lime, // Verified / Complete (Soft Mint #E6F6ED + green check)
  lavender, // In Progress / Needs Review (Soft Amber #FDF3DF)
  neutral, // Neutral / Info (Ice-Blue #E7F0FA)
  dark, // Dark Slate pill
}

class StatusPill extends StatelessWidget {
  final String label;
  final StatusPillTone tone;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusPillTone.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData? defaultIcon) = switch (tone) {
      StatusPillTone.lime => (
          AppColors.verifiedBg,
          AppColors.verifiedInk,
          Icons.check_circle_outline_rounded,
        ),
      StatusPillTone.lavender => (
          AppColors.amberBg,
          AppColors.amberInk,
          Icons.schedule_rounded,
        ),
      StatusPillTone.neutral => (
          AppColors.infoBg,
          AppColors.infoInk,
          null,
        ),
      StatusPillTone.dark => (
          AppColors.primaryTeal,
          AppColors.white,
          null,
        ),
    };

    final effectiveIcon = icon ?? defaultIcon;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (effectiveIcon != null) ...[
            Icon(effectiveIcon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter pill tabs matching the reference "ALL · 48 | CARDS | AI ANSWERS | DOCS" control.
class SegmentedPillTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SegmentedPillTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isSelected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient:
                      isSelected ? AppColors.darkSlatePillGradient : null,
                  color: isSelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tabs[i],
                  style: AppTypography.labelMedium.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.white
                        : AppColors.secondaryText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Minimal vertical bar sparkline matching the VERIFIED / AI ANSWERS cards in the reference.
class MiniSparkBars extends StatelessWidget {
  final List<double> values;
  final Color color;

  const MiniSparkBars({
    super.key,
    this.values = const [0.22, 0.30, 0.38, 0.45, 0.56, 0.68, 0.80, 0.94],
    this.color = AppColors.deepNavy,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final v = values[i].clamp(0.15, 1.0);
          return Padding(
            padding: EdgeInsets.only(right: i < values.length - 1 ? 3 : 0),
            child: Container(
              width: 3,
              height: 28 * v,
              decoration: BoxDecoration(
                color: i >= values.length - 2
                    ? color
                    : color.withValues(alpha: 0.35 + (i * 0.07)),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}
