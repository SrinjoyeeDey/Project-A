import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../models/report_model.dart';
import 'exotic_design_primitives.dart';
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
        border: Border.all(color: AppColors.obsidian, width: 1.2),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NotchedAccentTile(
                backgroundColor: AppColors.mintSage,
                borderRadius: 12,
                padding: EdgeInsets.zero,
                height: 40,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: AppColors.obsidian,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                      style: AppTypography.bodySmall.copyWith(fontSize: 11.5),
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onView,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.obsidian,
                    backgroundColor: AppColors.mintSageSoft,
                    side: const BorderSide(
                      color: AppColors.obsidian,
                      width: 1.15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'view report',
                    style: AppTypography.labelLarge.copyWith(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onDownload,
                tooltip: 'Download PDF (Demo)',
                icon: const Icon(
                  Icons.download_outlined,
                  size: 18,
                  color: AppColors.obsidian,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.warmApricotSoft,
                  side: const BorderSide(
                    color: AppColors.obsidian,
                    width: 1.15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
