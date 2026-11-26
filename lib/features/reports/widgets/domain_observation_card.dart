import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/report_model.dart';

class DomainObservationCard extends StatelessWidget {
  final DomainObservation observation;

  const DomainObservationCard({super.key, required this.observation});

  @override
  Widget build(BuildContext context) {
    final (String badgeText, Color badgeBg, Color badgeFg, int activeLevel) =
        switch (observation.status) {
      DomainStatus.typicalObservation => (
          'Strengths Observed',
          AppColors.softSage,
          AppColors.softSageDark,
          1,
        ),
      DomainStatus.monitorClosely => (
          'Monitor & Support',
          AppColors.warmYellowLight,
          AppColors.deepNavy,
          2,
        ),
      DomainStatus.followUpSuggested => (
          'Follow-up Helpful',
          AppColors.softCoralLight,
          AppColors.deepNavy,
          3,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  observation.domainName,
                  style: AppTypography.headingSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: AppTypography.labelMedium.copyWith(color: badgeFg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 3-segment visual observation spectrum
          Row(
            children: [
              _SegmentBar(
                active: activeLevel >= 1,
                color: AppColors.softSageDark,
              ),
              const SizedBox(width: 6),
              _SegmentBar(
                active: activeLevel >= 2,
                color: AppColors.warmYellow,
              ),
              const SizedBox(width: 6),
              _SegmentBar(
                active: activeLevel >= 3,
                color: AppColors.softCoral,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(observation.summary, style: AppTypography.bodyMedium),
          if (observation.keyNotes.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...observation.keyNotes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(color: AppColors.primaryTealDark),
                    ),
                    Expanded(
                      child: Text(note, style: AppTypography.bodySmall),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentBar extends StatelessWidget {
  final bool active;
  final Color color;

  const _SegmentBar({required this.active, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: active ? color : AppColors.offWhite,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
