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
    final (String badgeText, Color badgeBg, Color badgeFg) =
        switch (observation.status) {
      DomainStatus.typicalObservation => (
          'Strengths Observed',
          AppColors.softSage,
          AppColors.softSageDark,
        ),
      DomainStatus.monitorClosely => (
          'Monitor & Support',
          AppColors.warmYellowLight,
          AppColors.deepNavy,
        ),
      DomainStatus.followUpSuggested => (
          'Follow-up Helpful',
          AppColors.softCoralLight,
          AppColors.deepNavy,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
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
          Text(observation.summary, style: AppTypography.bodyMedium),
          if (observation.keyNotes.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...observation.keyNotes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: AppColors.primaryTealDark)),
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
