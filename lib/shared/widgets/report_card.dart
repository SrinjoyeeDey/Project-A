import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../models/report_model.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onView;
  final VoidCallback onDownload;

  const ReportCard({
    super.key,
    required this.report,
    required this.onView,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.softSage,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  report.completionStatus,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.softSageDark,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                AppDateUtils.formatShortDate(report.assessmentDate),
                style: AppTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            report.profileName,
            style: AppTypography.headingSmall,
          ),
          const SizedBox(height: 4),
          Text(
            report.screeningOutcomeTitle,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.primaryTealDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report.instrumentPlaceholder,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onView,
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('View Report'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepNavy,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: onDownload,
                tooltip: 'Download PDF (Demo)',
                icon: const Icon(
                  Icons.download_outlined,
                  color: AppColors.primaryTealDark,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryTealLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
