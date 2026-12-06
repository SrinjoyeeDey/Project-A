import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/profile_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/assessment_intake_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../models/caregiver_questionnaire.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class AssessmentSectionsScreen extends StatefulWidget {
  const AssessmentSectionsScreen({super.key});

  @override
  State<AssessmentSectionsScreen> createState() =>
      _AssessmentSectionsScreenState();
}

class _AssessmentSectionsScreenState extends State<AssessmentSectionsScreen> {
  String? _loadedProfileId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final active = context.read<ProfileProvider>().activeProfile;
      if (active != null) {
        _loadedProfileId = active.id;
        context.read<AssessmentProvider>().loadDraftForProfile(active.id);
      }
    });
  }

  Future<void> _navigateToStep(
    BuildContext context,
    AssessmentProvider assessment,
    IndividualProfile? activeProfile,
    int targetStep,
  ) async {
    if (activeProfile != null &&
        (assessment.activeSession == null ||
            assessment.activeSession!.profileId != activeProfile.id)) {
      await assessment.startNewAssessment(activeProfile.id);
    }
    await assessment.goToStep(targetStep);
    if (context.mounted) {
      context.push('/questionnaire');
    }
  }

  String _formatDateTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${AppDateUtils.formatShortDate(dt)} at $hour:$min $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final assessment = context.watch<AssessmentProvider>();
    final intake = context.watch<AssessmentIntakeProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final activeProfile = profileProvider.activeProfile;
    final domains = assessment.instrument.domains;

    if (activeProfile != null && _loadedProfileId != activeProfile.id) {
      _loadedProfileId = activeProfile.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<AssessmentProvider>().loadDraftForProfile(
            activeProfile.id,
          );
        }
      });
    }

    final session = assessment.activeSession;
    final hasSessionForChild =
        session != null &&
        activeProfile != null &&
        session.profileId == activeProfile.id;

    final childReports = activeProfile != null
        ? assessment.reportsForProfile(activeProfile.id)
        : const [];

    // Accurate status computation from actual state
    String overallStatus;
    IconData statusIcon;
    Color statusBg;
    if (hasSessionForChild) {
      final isaaDone = assessment.isaaAnsweredCount;
      overallStatus = isaaDone >= 40 ? 'Ready for Review' : 'In Progress';
      statusIcon = isaaDone >= 40
          ? Icons.fact_check_outlined
          : Icons.pending_actions_rounded;
      statusBg = isaaDone >= 40
          ? AppColors.mintSage
          : AppColors.warmApricotSoft;
    } else if (childReports.isNotEmpty) {
      final latest = childReports.first;
      final isPendingReview = latest.professionalReviewStatus
          .toLowerCase()
          .contains('pending');
      overallStatus = isPendingReview ? 'Awaiting Review' : 'Completed';
      statusIcon = isPendingReview
          ? Icons.hourglass_top_rounded
          : Icons.check_circle_outline_rounded;
      statusBg = isPendingReview
          ? AppColors.warmApricotSoft
          : AppColors.mintSage;
    } else {
      overallStatus = 'Not Started';
      statusIcon = Icons.radio_button_unchecked_rounded;
      statusBg = AppColors.surfaceMuted;
    }

    final totalSteps = assessment.totalSteps;
    final isaaDone = hasSessionForChild ? assessment.isaaAnsweredCount : 0;
    final suppDone = hasSessionForChild
        ? assessment.supplementaryAnsweredCount
        : 0;
    final totalAnswered = isaaDone + suppDone;
    final progress = totalSteps > 0 ? (totalAnswered / totalSteps) : 0.0;
    final remainingCount = (totalSteps - totalAnswered).clamp(0, totalSteps);
    final estMinutes = ((remainingCount * 25) / 60).ceil();

    int offset = 0;
    final domainOffsets = <String, int>{};
    for (final d in domains) {
      domainOffsets[d.id] = offset;
      offset += d.questions.length;
    }

    final isDesktop = MediaQuery.sizeOf(context).width >= 860;
    final profileId = activeProfile?.id ?? '';
    final intakeSections = <_AssessmentInputSection>[
      _AssessmentInputSection(
        title: 'Parent / caregiver questionnaire',
        subtitle:
            '${intake.questionnaireAnsweredCount(profileId, caregiverPrompts.length)} of ${caregiverPrompts.length} prompts answered',
        icon: Icons.checklist_rounded,
        route: '/assessment-questionnaire',
        status: intake.questionnaireStatus(profileId, caregiverPrompts.length),
      ),
      _AssessmentInputSection(
        title: 'Images & visual observations',
        subtitle: _selectionSummary(
          intake.mediaFor(profileId, IntakeMediaKind.image).length,
          'image',
          'photos from your gallery',
        ),
        icon: Icons.photo_library_outlined,
        route: '/assessment-media/image',
        status: intake.mediaStatus(profileId, IntakeMediaKind.image),
      ),
      _AssessmentInputSection(
        title: 'Video observations',
        subtitle: _selectionSummary(
          intake.mediaFor(profileId, IntakeMediaKind.video).length,
          'video',
          'clips from your gallery',
        ),
        icon: Icons.video_library_outlined,
        route: '/assessment-media/video',
        status: intake.mediaStatus(profileId, IntakeMediaKind.video),
      ),
      _AssessmentInputSection(
        title: 'Voice & speech samples',
        subtitle: _selectionSummary(
          intake.mediaFor(profileId, IntakeMediaKind.audio).length,
          'audio sample',
          'recordings from your device',
        ),
        icon: Icons.graphic_eq_rounded,
        route: '/assessment-media/audio',
        status: intake.mediaStatus(profileId, IntakeMediaKind.audio),
      ),
      _AssessmentInputSection(
        title: 'Developmental history',
        subtitle: 'Milestones, observations and previous assessments',
        icon: Icons.history_edu_outlined,
        route: '/assessment-history',
        status: intake.historyStatus(profileId),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: isDesktop ? 28 : 104),
          child: ResponsiveContainer(
            maxWidth: 740,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FigmaPageHeader(
                  sectionTag: 'PROGRESS CENTRE',
                  title: 'Your child’s assessment',
                  subtitle:
                      'Choose any section to add observations, or continue your existing questionnaire.',
                  showBack: true,
                ),
                const SizedBox(height: 16),
                Text(
                  'Share observations and background',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete these sections in any order. Your selections stay on this device.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 11),
                ...intakeSections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _AssessmentInputCard(
                      section: section,
                      onTap: () {
                        if (activeProfile == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Add a child profile to save this section.',
                              ),
                            ),
                          );
                          return;
                        }
                        context.push(section.route);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 1. ASSESSMENT OVERVIEW CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.obsidian, width: 1.25),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeProfile != null
                                      ? '${activeProfile.fullName} (${activeProfile.ageLabel})'
                                      : 'No child profile selected',
                                  style: AppTypography.headingSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  hasSessionForChild
                                      ? 'Saved locally on device • ${_formatDateTime(session.updatedAt)}'
                                      : 'Not started on this device',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  statusIcon,
                                  size: 14,
                                  color: AppColors.obsidian,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  overallStatus,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.obsidian,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final answeredLabel = Text(
                            '$totalAnswered of $totalSteps questions answered',
                            style: AppTypography.labelLarge,
                          );
                          final timeLabel = Text(
                            '~$estMinutes min remaining',
                            style: AppTypography.caption,
                          );
                          if (constraints.maxWidth < 360) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                answeredLabel,
                                if (remainingCount > 0) ...[
                                  const SizedBox(height: 3),
                                  timeLabel,
                                ],
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: answeredLabel),
                              if (remainingCount > 0) timeLabel,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.progressTrack,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.forestGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: hasSessionForChild
                                  ? 'Resume Assessment'
                                  : 'Start Assessment',
                              icon: hasSessionForChild
                                  ? Icons.play_arrow_rounded
                                  : Icons.assignment_add,
                              onPressed: () => _navigateToStep(
                                context,
                                assessment,
                                activeProfile,
                                hasSessionForChild
                                    ? session.currentStepIndex
                                    : 0,
                              ),
                            ),
                          ),
                          if (hasSessionForChild) ...[
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    context.push('/assessment-review'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.obsidian,
                                  side: const BorderSide(
                                    color: AppColors.obsidian,
                                    width: 1.25,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.fact_check_outlined,
                                  size: 18,
                                ),
                                label: const Text('Review'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 2. SECTION-WISE PROGRESS
                Text(
                  'Section-wise Progress',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap any section to jump directly to its questions. Your saved responses are preserved.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 12),

                ...domains.map((domain) {
                  final startStep = domainOffsets[domain.id] ?? 0;
                  final endStep = startStep + domain.questions.length - 1;
                  final totalInDomain = domain.questions.length;
                  final answeredInDomain = hasSessionForChild
                      ? domain.questions
                            .where(
                              (q) =>
                                  session
                                      .isaaResponses[q.id]
                                      ?.selectedOptionIds
                                      .isNotEmpty ??
                                  false,
                            )
                            .length
                      : 0;
                  final remainingInDomain = totalInDomain - answeredInDomain;
                  final isCurrent =
                      hasSessionForChild &&
                      session.currentStepIndex >= startStep &&
                      session.currentStepIndex <= endStep;
                  final isComplete = answeredInDomain == totalInDomain;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _SectionProgressCard(
                      indexLabel: domain.displayOrder.toString().padLeft(
                        2,
                        '0',
                      ),
                      title: domain.shortTitle,
                      answered: answeredInDomain,
                      remaining: remainingInDomain,
                      total: totalInDomain,
                      isComplete: isComplete,
                      isCurrent: isCurrent,
                      onTap: () => _navigateToStep(
                        context,
                        assessment,
                        activeProfile,
                        startStep,
                      ),
                    ),
                  );
                }),

                // Supplementary Context Section (Section 07)
                _SectionProgressCard(
                  indexLabel: '07',
                  title: 'Additional Developmental Context',
                  answered: suppDone,
                  remaining:
                      assessment.supplementaryQuestions.length - suppDone,
                  total: assessment.supplementaryQuestions.length,
                  isComplete:
                      suppDone == assessment.supplementaryQuestions.length,
                  isCurrent:
                      hasSessionForChild &&
                      session.currentStepIndex >=
                          assessment.isaaQuestions.length,
                  onTap: () => _navigateToStep(
                    context,
                    assessment,
                    activeProfile,
                    assessment.isaaQuestions.length,
                  ),
                ),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionProgressCard extends StatelessWidget {
  final String indexLabel;
  final String title;
  final int answered;
  final int remaining;
  final int total;
  final bool isComplete;
  final bool isCurrent;
  final VoidCallback onTap;

  const _SectionProgressCard({
    required this.indexLabel,
    required this.title,
    required this.answered,
    required this.remaining,
    required this.total,
    required this.isComplete,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = isComplete
        ? 'Completed'
        : (isCurrent ? 'Current' : (answered > 0 ? 'Incomplete' : 'Pending'));
    final statusIcon = isComplete
        ? Icons.check_circle_rounded
        : (isCurrent
              ? Icons.play_circle_outline_rounded
              : (answered > 0
                    ? Icons.timelapse_rounded
                    : Icons.radio_button_unchecked_rounded));
    final bgColor = isComplete
        ? AppColors.mintSageSoft
        : (isCurrent ? AppColors.warmApricotSoft : AppColors.white);

    return Semantics(
      button: true,
      label:
          'Section $indexLabel: $title. $statusLabel. $answered of $total answered.',
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCurrent || isComplete
                    ? AppColors.obsidian
                    : AppColors.border,
                width: isCurrent ? 1.4 : 1.1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.obsidian, width: 1.0),
                  ),
                  child: Text(
                    indexLabel,
                    style: AppTypography.labelLarge.copyWith(fontSize: 12.5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$answered answered • $remaining remaining',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.obsidian, width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: AppColors.obsidian),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 11,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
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

String _selectionSummary(int count, String item, String emptyText) => count == 0
    ? 'Select $emptyText'
    : '$count ${count == 1 ? item : '${item}s'} selected on this device';

class _AssessmentInputSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final IntakeStatus status;

  const _AssessmentInputSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.status,
  });
}

class _AssessmentInputCard extends StatelessWidget {
  final _AssessmentInputSection section;
  final VoidCallback onTap;

  const _AssessmentInputCard({required this.section, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (label, background) = switch (section.status) {
      IntakeStatus.notStarted => ('Not Started', AppColors.surfaceMuted),
      IntakeStatus.inProgress => ('In Progress', AppColors.warmApricotSoft),
      IntakeStatus.completed => ('Completed', AppColors.mintSage),
    };

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.mintSageSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(section.icon, color: AppColors.forestGreen),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(section.title, style: AppTypography.labelLarge),
                    const SizedBox(height: 2),
                    Text(section.subtitle, style: AppTypography.caption),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.obsidian,
                    fontSize: 10.5,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
