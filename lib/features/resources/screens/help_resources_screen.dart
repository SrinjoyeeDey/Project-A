import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class HelpResourcesScreen extends StatelessWidget {
  const HelpResourcesScreen({super.key});

  void _openArticleSheet(BuildContext context, Map<String, String> article) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mintSage,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.obsidian, width: 1.0),
                ),
                child: Text(
                  '${article['category']} • ${article['readTime']}',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.obsidian,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                article['title'] ?? '',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 14),
              Text(
                article['summary'] ?? '',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mintSageSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Clinical note: These guides are designed for parent and caregiver support. Always discuss developmental observations with a qualified pediatrician or specialist.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.obsidian,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: isDesktop ? 24 : 96),
          child: ResponsiveContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'GUIDES & SUPPORT',
                  title: 'Parent Guides & Support',
                  subtitle:
                      'Clear explanations of the screening process, key terms, and recommended next steps.',
                ),
                const SizedBox(height: 18),

                // Process & Clinical Scope Overview
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.mintSage,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.obsidian, width: 1.25),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Understanding the Screening Process',
                        style: AppTypography.headingSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Every child processes social communication, sensory input, and routines in their own way. Structured observation helps caregivers and clinicians understand strengths and areas where tailored support can help.',
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/support-chat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.obsidian,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline_rounded,
                              size: 18),
                          label: const Text('Ask Support Assistant'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Key Terms Explained',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.obsidian, width: 1.15),
                  ),
                  child: const Column(
                    children: [
                      _GlossaryRow(
                        term: 'ISAA (40 Items)',
                        definition:
                            'Indian Scale for Assessment of Autism: a standardized 40-item observational scale across 6 developmental domains.',
                      ),
                      Divider(height: 20),
                      _GlossaryRow(
                        term: 'Printed Score Band',
                        definition:
                            'Reference score range printed on the ISAA record. It is a screening indicator, not a standalone diagnosis.',
                      ),
                      Divider(height: 20),
                      _GlossaryRow(
                        term: 'Next Steps',
                        definition:
                            'Share your completed summary report with a pediatrician, developmental specialist, or clinical psychologist for formal evaluation.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Educational Guides',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 12),
                ...DummyData.helpfulResources.map(
                  (res) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _openArticleSheet(context, res),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.obsidian,
                            width: 1.15,
                          ),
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
                                      color: AppColors.forestGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    res['title'] ?? '',
                                    style: AppTypography.headingSmall.copyWith(
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    res['summary'] ?? '',
                                    style: AppTypography.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 20,
                              color: AppColors.obsidian,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlossaryRow extends StatelessWidget {
  final String term;
  final String definition;

  const _GlossaryRow({required this.term, required this.definition});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(term, style: AppTypography.labelLarge),
        const SizedBox(height: 3),
        Text(definition, style: AppTypography.bodySmall),
      ],
    );
  }
}
