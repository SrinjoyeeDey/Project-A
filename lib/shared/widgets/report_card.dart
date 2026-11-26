import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../models/report_model.dart';
import 'status_pill.dart';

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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryTealLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 17,
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.profileName,
                      style: AppTypography.headingSmall.copyWith(fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'ISAA ${report.isaaTotalScore}/${report.isaaMaxScore} · ${AppDateUtils.formatShortDate(report.assessmentDate)}',
                      style: AppTypography.bodySmall.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: report.completionStatus,
                tone: StatusPillTone.lime,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onView,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepNavy,
                    backgroundColor: AppColors.frostedBlue,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('View Report'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onDownload,
                tooltip: 'Download PDF (Demo)',
                icon: const Icon(
                  Icons.download_outlined,
                  size: 18,
                  color: AppColors.deepNavy,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.neutralBadgeBg,
                  shape: const CircleBorder(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
