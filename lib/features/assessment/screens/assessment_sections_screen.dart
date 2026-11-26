import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

/// Exact Figma 12 · Assessment Sections ("Six areas") screen.
class AssessmentSectionsScreen extends StatelessWidget {
  const AssessmentSectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final domains = assessment.instrument.domains;

    int offset = 0;
    final domainOffsets = <String, int>{};
    for (final d in domains) {
      domainOffsets[d.id] = offset;
      offset += d.questions.length;
    }

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'ISAA QUESTIONNAIRE',
                  title: 'Six areas',
                  subtitle: 'Complete each section at your own pace.',
                  showBack: true,
                ),
                const SizedBox(height: 16),
                ...domains.map((domain) {
                  final startStep = domainOffsets[domain.id] ?? 0;
                  final numStr =
                      domain.displayOrder.toString().padLeft(2, '0');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(17),
                      child: InkWell(
                        onTap: () async {
                          await assessment.goToStep(startStep);
                          if (context.mounted) {
                            context.push('/questionnaire');
                          }
                        },
                        borderRadius: BorderRadius.circular(17),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Text(
                                numStr,
                                style: AppTypography.labelLarge.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      domain.shortTitle,
                                      style: AppTypography.labelLarge.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${domain.questions.length} items',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '→',
                                style: AppTypography.headingSmall.copyWith(
                                  fontSize: 16,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Start from Domain 01',
                  onPressed: () async {
                    await assessment.goToStep(0);
                    if (context.mounted) {
                      context.push('/questionnaire');
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
