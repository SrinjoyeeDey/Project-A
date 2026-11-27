import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/profile_model.dart';
import '../../../providers/assessment_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_card.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class ProfileHistoryScreen extends StatefulWidget {
  final String profileId;

  const ProfileHistoryScreen({super.key, required this.profileId});

  @override
  State<ProfileHistoryScreen> createState() => _ProfileHistoryScreenState();
}

class _ProfileHistoryScreenState extends State<ProfileHistoryScreen> {
  int _selectedTab = 0; // 0: Reports, 1: Developmental History, 2: Documents

  // Developmental History local form state (persisted per-child in SharedPreferences)
  bool _hasBirthNotes = false;
  final _birthNotesCtrl = TextEditingController();
  final _milestonesCtrl = TextEditingController();
  final _speechSocialCtrl = TextEditingController();
  final _behaviourSensoryCtrl = TextEditingController();
  final _motorDailyCtrl = TextEditingController();
  final _concernsCtrl = TextEditingController();
  bool _hasPriorConsultations = false;
  final _priorConsultationsCtrl = TextEditingController();
  bool _historySavedLocally = false;

  // Document management state (honest frontend prototype state)
  bool _documentConsentConfirmed = false;
  final Map<String, _StagedDocument?> _documents = {
    'prev_assessment': null,
    'medical_records': null,
    'therapy_reports': null,
    'hearing_vision': null,
    'milestone_notes': null,
  };

  static const List<_DocumentSpec> _documentSpecs = [
    _DocumentSpec(
      id: 'prev_assessment',
      title: 'Previous Developmental Assessment Reports',
      description:
          'Earlier screening summaries, ISAA/ADOS records, or school observation reports.',
      whyUseful:
          'Helps clinicians compare developmental progress over time.',
      requiredLabel: 'Optional',
      acceptedFormats: 'PDF, JPG, PNG • Max 10 MB',
    ),
    _DocumentSpec(
      id: 'medical_records',
      title: 'Medical & Consultation Records',
      description:
          'Relevant paediatrician notes, discharge summaries, or specialist letters.',
      whyUseful:
          'Provides medical context such as birth history or ongoing care.',
      requiredLabel: 'Optional',
      acceptedFormats: 'PDF, JPG, PNG • Max 10 MB',
    ),
    _DocumentSpec(
      id: 'therapy_reports',
      title: 'Speech & Occupational Therapy Reports',
      description:
          'Progress notes or therapy plans from speech-language or occupational therapists.',
      whyUseful:
          'Highlights current communication, motor, and sensory support strategies.',
      requiredLabel: 'Optional',
      acceptedFormats: 'PDF, JPG, PNG • Max 10 MB',
    ),
    _DocumentSpec(
      id: 'hearing_vision',
      title: 'Hearing & Vision Evaluation Reports',
      description:
          'Audiology or paediatric eye exam results, if previously completed.',
      whyUseful:
          'Helps clinicians consider hearing or vision factors during evaluation.',
      requiredLabel: 'Optional',
      acceptedFormats: 'PDF, JPG, PNG • Max 10 MB',
    ),
    _DocumentSpec(
      id: 'milestone_notes',
      title: 'Milestone & Home Observation Records',
      description:
          'Personal notes, milestone checklists, or teacher observation summaries.',
      whyUseful:
          'Captures everyday strengths and routines across home and school.',
      requiredLabel: 'Optional',
      acceptedFormats: 'PDF, TXT, JPG, PNG • Max 10 MB',
    ),
  ];

  String get _historyPrefsKey => 'kp_ui_dev_history_${widget.profileId}';

  @override
  void initState() {
    super.initState();
    _loadLocalHistory();
  }

  @override
  void dispose() {
    _birthNotesCtrl.dispose();
    _milestonesCtrl.dispose();
    _speechSocialCtrl.dispose();
    _behaviourSensoryCtrl.dispose();
    _motorDailyCtrl.dispose();
    _concernsCtrl.dispose();
    _priorConsultationsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLocalHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyPrefsKey);
    if (raw == null || raw.isEmpty || !mounted) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _hasBirthNotes = map['hasBirthNotes'] as bool? ?? false;
        _birthNotesCtrl.text = map['birthNotes'] as String? ?? '';
        _milestonesCtrl.text = map['milestones'] as String? ?? '';
        _speechSocialCtrl.text = map['speechSocial'] as String? ?? '';
        _behaviourSensoryCtrl.text = map['behaviourSensory'] as String? ?? '';
        _motorDailyCtrl.text = map['motorDaily'] as String? ?? '';
        _concernsCtrl.text = map['concerns'] as String? ?? '';
        _hasPriorConsultations =
            map['hasPriorConsultations'] as bool? ?? false;
        _priorConsultationsCtrl.text =
            map['priorConsultations'] as String? ?? '';
        _historySavedLocally = true;
      });
    } catch (_) {
      // Ignore malformed local data
    }
  }

  Future<void> _saveLocalHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyPrefsKey,
      jsonEncode({
        'hasBirthNotes': _hasBirthNotes,
        'birthNotes': _birthNotesCtrl.text.trim(),
        'milestones': _milestonesCtrl.text.trim(),
        'speechSocial': _speechSocialCtrl.text.trim(),
        'behaviourSensory': _behaviourSensoryCtrl.text.trim(),
        'motorDaily': _motorDailyCtrl.text.trim(),
        'concerns': _concernsCtrl.text.trim(),
        'hasPriorConsultations': _hasPriorConsultations,
        'priorConsultations': _priorConsultationsCtrl.text.trim(),
      }),
    );
    if (mounted) {
      setState(() => _historySavedLocally = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Developmental history saved locally on this device.'),
        ),
      );
    }
  }

  Future<void> _stageDocumentDialog(_DocumentSpec spec) async {
    if (!_documentConsentConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm the sensitive document privacy consent above before staging a file.',
          ),
        ),
      );
      return;
    }

    final fileNameCtrl = TextEditingController(
      text: '${spec.id}_record.pdf',
    );
    String selectedFormat = 'PDF';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.obsidian, width: 1.25),
          ),
          title: Text(
            'Attach ${spec.title}',
            style: AppTypography.headingSmall,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Accepted: ${spec.acceptedFormats}',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fileNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Document file name',
                  hintText: 'e.g. speech_report_2026.pdf',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['PDF', 'JPG', 'PNG'].map((fmt) {
                  final active = selectedFormat == fmt;
                  return ChoiceChip(
                    label: Text(fmt),
                    selected: active,
                    selectedColor: AppColors.warmApricot,
                    checkmarkColor: AppColors.obsidian,
                    onSelected: (_) =>
                        setDialogState(() => selectedFormat = fmt),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Text(
                'Prototype notice: Backend file storage is not active. This stages the document locally as Pending Upload without claiming server upload.',
                style: AppTypography.caption,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.obsidian,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Stage File'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    final cleanName = fileNameCtrl.text.trim().isEmpty
        ? '${spec.id}_record.${selectedFormat.toLowerCase()}'
        : fileNameCtrl.text.trim();

    setState(() {
      _documents[spec.id] = _StagedDocument(
        fileName: cleanName,
        format: selectedFormat,
        sizeLabel: '1.4 MB',
        status: _UploadState.pendingBackend,
        progress: 0.0,
      );
    });
  }

  void _attemptUpload(_DocumentSpec spec) {
    final current = _documents[spec.id];
    if (current == null) return;

    setState(() {
      _documents[spec.id] = current.copyWith(
        status: _UploadState.failedNoBackend,
        progress: 0.0,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Upload could not complete: remote document storage is not connected in this frontend-only prototype.',
        ),
      ),
    );
  }

  void _previewDocument(_DocumentSpec spec, _StagedDocument doc) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.obsidian, width: 1.25),
        ),
        title: Text(doc.fileName, style: AppTypography.headingSmall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${spec.title}', style: AppTypography.bodySmall),
            const SizedBox(height: 6),
            Text(
              'Format: ${doc.format} • Size: ${doc.sizeLabel}',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Local preview placeholder (${doc.format}). Status: ${doc.status.label}.',
                style: AppTypography.bodySmall,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().getById(widget.profileId);
    final reports = context
        .watch<AssessmentProvider>()
        .reportsForProfile(widget.profileId);

    const tabs = ['Reports', 'History', 'Documents'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'CHILD RECORDS',
                  title: profile != null
                      ? '${profile.fullName} • Records'
                      : 'Child Records',
                  subtitle: profile != null
                      ? '${profile.ageLabel} • ${profile.preferredLanguage}'
                      : 'Assessment history, developmental context, and documents.',
                  showBack: true,
                ),
                const SizedBox(height: 16),

                // Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(tabs.length, (index) {
                      final selected = _selectedTab == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => setState(() => _selectedTab = index),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 42),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.warmApricot
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.obsidian,
                                width: selected ? 1.35 : 1.0,
                              ),
                            ),
                            child: Text(
                              tabs[index],
                              style: AppTypography.labelLarge.copyWith(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                if (_selectedTab == 0)
                  _buildReportsTab(reports)
                else if (_selectedTab == 1)
                  _buildDevelopmentalHistoryTab(profile)
                else
                  _buildDocumentsTab(context),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportsTab(List<dynamic> reports) {
    if (reports.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.assignment_outlined,
        title: 'No assessments yet',
        description:
            'Start a new screening observation to generate a structured summary report.',
        actionLabel: 'Start Assessment',
        onAction: () => context.push('/assessment-intro'),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final report = reports[index];
        return ReportCard(
          report: report,
          onView: () => context.push('/report/${report.id}'),
          onDownload: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Demo PDF exported for ${report.profileName}'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDevelopmentalHistoryTab(IndividualProfile? profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.mintSageSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.obsidian, width: 1.1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.obsidian,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'All fields below are optional. Sharing background context helps clinicians understand your child’s history alongside screening observations. ${_historySavedLocally ? 'Saved locally on this device.' : ''}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.obsidian,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Progressive disclosure sections
        _HistorySectionTile(
          title: '1. Pregnancy, Birth & Early Milestones',
          subtitle: 'Optional notes on birth history and early milestones',
          initiallyExpanded: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Relevant pregnancy or birth history to note?',
                  style: AppTypography.labelLarge,
                ),
                value: _hasBirthNotes,
                activeTrackColor: AppColors.forestGreen,
                onChanged: (v) => setState(() => _hasBirthNotes = v),
              ),
              if (_hasBirthNotes) ...[
                const SizedBox(height: 8),
                AppTextField(
                  label: 'Pregnancy & birth notes (optional)',
                  hint: 'e.g. Premature birth, NICU stay, or early medical notes...',
                  controller: _birthNotesCtrl,
                  maxLines: 2,
                ),
              ],
              const SizedBox(height: 12),
              AppTextField(
                label: 'Early developmental milestones (optional)',
                hint: 'e.g. Sitting, walking, or early responsiveness...',
                controller: _milestonesCtrl,
                maxLines: 2,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        _HistorySectionTile(
          title: '2. Speech, Social & Communication',
          subtitle: 'Language development and everyday interactions',
          child: AppTextField(
            label: 'Speech & social communication notes (optional)',
            hint: 'First words, gestures, eye contact, or peer play...',
            controller: _speechSocialCtrl,
            maxLines: 3,
          ),
        ),
        const SizedBox(height: 10),

        _HistorySectionTile(
          title: '3. Behaviour, Sensory & Motor Skills',
          subtitle: 'Sensory preferences, routines, and daily living activities',
          child: Column(
            children: [
              AppTextField(
                label: 'Behavioural patterns & sensory preferences (optional)',
                hint: 'Sound/texture sensitivities, routines, calming strategies...',
                controller: _behaviourSensoryCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Motor skills & daily living activities (optional)',
                hint: 'Fine/gross motor skills, feeding, dressing, sleep...',
                controller: _motorDailyCtrl,
                maxLines: 2,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        _HistorySectionTile(
          title: '4. Concerns & Previous Consultations',
          subtitle: 'Parent concerns and prior evaluations or therapies',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Main developmental concerns noticed (optional)',
                hint: 'Any questions or observations you wish to highlight...',
                controller: _concernsCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Has your child had prior evaluations or therapies?',
                  style: AppTypography.labelLarge,
                ),
                value: _hasPriorConsultations,
                activeTrackColor: AppColors.forestGreen,
                onChanged: (v) => setState(() => _hasPriorConsultations = v),
              ),
              if (_hasPriorConsultations) ...[
                const SizedBox(height: 8),
                AppTextField(
                  label: 'Evaluations, therapies, or consultations (optional)',
                  hint: 'e.g. Speech therapy since 2025, audiology check...',
                  controller: _priorConsultationsCtrl,
                  maxLines: 2,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Save Developmental History Locally',
          icon: Icons.save_outlined,
          onPressed: _saveLocalHistory,
        ),
      ],
    );
  }

  Widget _buildDocumentsTab(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Privacy & Sensitive Data Consent Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.mintSageSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.obsidian, width: 1.15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy & Document Consent',
                style: AppTypography.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Documents are optional and only used to support discussions with authorised professionals you choose to share with. Server upload is disabled in this frontend prototype.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(
                  () => _documentConsentConfirmed = !_documentConsentConfirmed,
                ),
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  children: [
                    Checkbox(
                      value: _documentConsentConfirmed,
                      activeColor: AppColors.obsidian,
                      onChanged: (v) => setState(
                        () => _documentConsentConfirmed = v ?? false,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'I confirm I am authorised to attach these records for review.',
                        style: AppTypography.labelLarge.copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Desktop Drag-and-Drop / Mobile Quick Picker Zone
        if (isDesktop)
          InkWell(
            onTap: () => _stageDocumentDialog(_documentSpecs.first),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.obsidian, width: 1.2),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.upload_file_outlined,
                    size: 28,
                    color: AppColors.obsidian,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Drag and drop a report here, or click to select a file',
                    style: AppTypography.labelLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Accepted formats: PDF, JPG, PNG • Max 10 MB',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        if (isDesktop) const SizedBox(height: 14),

        ..._documentSpecs.map((spec) {
          final doc = _documents[spec.id];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DocumentCard(
              spec: spec,
              stagedDoc: doc,
              onSelectFile: () => _stageDocumentDialog(spec),
              onAttemptUpload: () => _attemptUpload(spec),
              onPreview:
                  doc != null ? () => _previewDocument(spec, doc) : null,
              onRemove: doc != null
                  ? () => setState(() => _documents[spec.id] = null)
                  : null,
            ),
          );
        }),
      ],
    );
  }
}

class _HistorySectionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final bool initiallyExpanded;

  const _HistorySectionTile({
    required this.title,
    required this.subtitle,
    required this.child,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.obsidian, width: 1.15),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(title, style: AppTypography.labelLarge),
          subtitle: Text(subtitle, style: AppTypography.bodySmall),
          children: [child],
        ),
      ),
    );
  }
}

class _DocumentSpec {
  final String id;
  final String title;
  final String description;
  final String whyUseful;
  final String requiredLabel;
  final String acceptedFormats;

  const _DocumentSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.whyUseful,
    required this.requiredLabel,
    required this.acceptedFormats,
  });
}

enum _UploadState {
  pendingBackend('Pending upload (local stage)'),
  failedNoBackend('Upload unavailable (no backend)');

  final String label;
  const _UploadState(this.label);
}

class _StagedDocument {
  final String fileName;
  final String format;
  final String sizeLabel;
  final _UploadState status;
  final double progress;

  const _StagedDocument({
    required this.fileName,
    required this.format,
    required this.sizeLabel,
    required this.status,
    required this.progress,
  });

  _StagedDocument copyWith({
    _UploadState? status,
    double? progress,
  }) {
    return _StagedDocument(
      fileName: fileName,
      format: format,
      sizeLabel: sizeLabel,
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final _DocumentSpec spec;
  final _StagedDocument? stagedDoc;
  final VoidCallback onSelectFile;
  final VoidCallback onAttemptUpload;
  final VoidCallback? onPreview;
  final VoidCallback? onRemove;

  const _DocumentCard({
    required this.spec,
    required this.stagedDoc,
    required this.onSelectFile,
    required this.onAttemptUpload,
    this.onPreview,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: stagedDoc != null ? AppColors.obsidian : AppColors.border,
          width: stagedDoc != null ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(spec.title, style: AppTypography.labelLarge),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  spec.requiredLabel,
                  style: AppTypography.labelMedium.copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(spec.description, style: AppTypography.bodySmall),
          const SizedBox(height: 4),
          Text(
            'Why useful: ${spec.whyUseful}',
            style: AppTypography.caption.copyWith(color: AppColors.forestGreen),
          ),
          const SizedBox(height: 4),
          Text(spec.acceptedFormats, style: AppTypography.caption),
          const SizedBox(height: 12),
          if (stagedDoc == null)
            SizedBox(
              height: 44,
              child: OutlinedButton.icon(
                onPressed: onSelectFile,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.obsidian,
                  side: const BorderSide(color: AppColors.obsidian, width: 1.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.attach_file_rounded, size: 18),
                label: const Text('Select Document'),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stagedDoc!.status == _UploadState.failedNoBackend
                    ? AppColors.errorLight
                    : AppColors.warmApricotSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.obsidian, width: 1.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        stagedDoc!.status == _UploadState.failedNoBackend
                            ? Icons.error_outline_rounded
                            : Icons.schedule_rounded,
                        size: 18,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${stagedDoc!.fileName} (${stagedDoc!.format} • ${stagedDoc!.sizeLabel})',
                          style: AppTypography.labelLarge.copyWith(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stagedDoc!.status.label,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (onPreview != null)
                        OutlinedButton(
                          onPressed: onPreview,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            foregroundColor: AppColors.obsidian,
                            backgroundColor: AppColors.white,
                          ),
                          child: const Text('Preview'),
                        ),
                      OutlinedButton(
                        onPressed: onAttemptUpload,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          foregroundColor: AppColors.obsidian,
                          backgroundColor: AppColors.white,
                        ),
                        child: Text(
                          stagedDoc!.status == _UploadState.failedNoBackend
                              ? 'Retry Upload'
                              : 'Upload',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: onSelectFile,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          foregroundColor: AppColors.obsidian,
                          backgroundColor: AppColors.white,
                        ),
                        child: const Text('Replace'),
                      ),
                      if (onRemove != null)
                        TextButton(
                          onPressed: onRemove,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Remove'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
