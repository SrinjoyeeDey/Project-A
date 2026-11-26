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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  report.profileName,
                  style: AppTypography.headingSmall.copyWith(fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusPill(
                label: report.completionStatus,
                tone: StatusPillTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'ISAA ${report.isaaTotalScore}/${report.isaaMaxScore} · ${AppDateUtils.formatShortDate(report.assessmentDate)}',
            style: AppTypography.bodySmall.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onView,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepNavy,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
