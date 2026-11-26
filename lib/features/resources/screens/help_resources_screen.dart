import 'package:flutter/material.dart';
import '../../../core/constants/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/mascot_banner.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class HelpResourcesScreen extends StatelessWidget {
  const HelpResourcesScreen({super.key});

  void _openArticleSheet(BuildContext context, Map<String, String> article) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warmYellowLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  article['category']!,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.deepNavy,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(article['title']!, style: AppTypography.headingLarge),
              const SizedBox(height: 6),
              Text(article['readTime']!, style: AppTypography.caption),
              const SizedBox(height: 16),
              Text(article['content']!, style: AppTypography.bodyLarge),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Help & Resources')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppSpacing.dashboardMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MascotBanner(
                  title: 'Friendly Parent Guide',
                  message:
                      'Explore bite-sized guides, everyday transition tips, and answers to common screening questions.',
                ),
                const SizedBox(height: 16),
                // Understanding Developmental Differences
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingExpanded),
                  decoration: BoxDecoration(
                    color: AppColors.softSage,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Understanding Developmental Differences',
                        style: AppTypography.headingMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Every individual processes social communication, sensory input, and routines in their own way. Structured observation helps caregivers and clinicians understand strengths and areas where gentle support can make daily life easier.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Parent Guidance & Educational Articles',
                  style: AppTypography.headingSmall,
                ),
                const SizedBox(height: 12),
                ...DummyData.helpfulResources.map(
                  (res) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _openArticleSheet(context, res),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.cardPadding),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${res['category']} • ${res['readTime']}',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: AppColors.primaryTealDark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    res['title']!,
                                    style: AppTypography.headingSmall.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    res['summary']!,
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Professional Support Info
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.warmCream,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.medical_services_outlined,
                            color: AppColors.deepNavy,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Professional Support',
                              style: AppTypography.headingSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'If you have questions about developmental milestones or screening observations, reach out to your pediatrician, family physician, or local early-intervention / developmental clinic.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text('Frequently Asked Questions',
                    style: AppTypography.headingSmall),
                const SizedBox(height: 12),
                ...DummyData.faqs.map(
                  (faq) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ExpansionTile(
                        shape: const Border(),
                        title: Text(
                          faq['q']!,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.deepNavy,
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Text(faq['a']!, style: AppTypography.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
