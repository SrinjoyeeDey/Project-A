import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../models/profile_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/app_progress_bar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/secondary_button.dart';

class IndividualProfileScreen extends StatefulWidget {
  final String? editProfileId;
  final bool fromManage;

  const IndividualProfileScreen({
    super.key,
    this.editProfileId,
    this.fromManage = false,
  });

  @override
  State<IndividualProfileScreen> createState() =>
      _IndividualProfileScreenState();
}

class _IndividualProfileScreenState extends State<IndividualProfileScreen> {
  static const _draftKey = 'kp_ui_profile_wizard_draft';

  final _step1FormKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _milestonesCtrl = TextEditingController();
  final _priorEvalNotesCtrl = TextEditingController();
  final _historyCtrl = TextEditingController();

  int _step = 0; // 0: Details, 1: Language & Comm, 2: Background, 3: Review

  DateTime? _dob;
  String _gender = AppConstants.genders.first;
  String _language = AppConstants.languages.first;
  String _relationship = AppConstants.caregiverRelationships.first;
  String _schoolStatus = AppConstants.schoolOccupationStatuses[1];
  String _commMethod = AppConstants.communicationMethods.first;
  bool _voiceAssistance = false;
  String _commPattern = AppConstants.communicationPatterns.first;
  String _priorEvalStatus = AppConstants.priorEvaluationStatuses.first;

  IndividualProfile? _editingProfile;
  late ProfileType _profileType;
  bool _hasResumedDraft = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProfileProvider>();
    final settings = context.read<SettingsProvider>();

    if (AppConstants.languages.contains(settings.language)) {
      _language = settings.language;
    }

    if (widget.editProfileId != null) {
      _editingProfile = provider.getById(widget.editProfileId!);
    }

    if (_editingProfile != null) {
      final p = _editingProfile!;
      _profileType = p.profileType;
      _nameCtrl.text = p.fullName;
      _dob = p.dateOfBirth;
      _dobCtrl.text = AppDateUtils.formatDate(p.dateOfBirth);
      _gender = AppConstants.genders.contains(p.gender)
          ? p.gender
          : AppConstants.genders.first;
      _language = AppConstants.languages.contains(p.preferredLanguage)
          ? p.preferredLanguage
          : AppConstants.languages.first;
      if (p.relationship != null &&
          AppConstants.caregiverRelationships.contains(p.relationship)) {
        _relationship = p.relationship!;
      }
      if (p.schoolOrOccupationStatus != null &&
          AppConstants.schoolOccupationStatuses
              .contains(p.schoolOrOccupationStatus)) {
        _schoolStatus = p.schoolOrOccupationStatus!;
      }
      _milestonesCtrl.text = p.additionalInfo ?? '';
      _historyCtrl.text = p.developmentalHistory ?? '';
    } else {
      _profileType = provider.pendingProfileType;
      _loadLocalDraft();
    }
  }

  Future<void> _loadLocalDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || raw.isEmpty || !mounted) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _nameCtrl.text = map['name'] as String? ?? '';
        final dobIso = map['dob'] as String?;
        if (dobIso != null) {
          _dob = DateTime.tryParse(dobIso);
          if (_dob != null) {
            _dobCtrl.text = AppDateUtils.formatDate(_dob!);
          }
        }
        _gender = map['gender'] as String? ?? _gender;
        _language = map['language'] as String? ?? _language;
        _relationship = map['relationship'] as String? ?? _relationship;
        _schoolStatus = map['schoolStatus'] as String? ?? _schoolStatus;
        _commMethod = map['commMethod'] as String? ?? _commMethod;
        _voiceAssistance = map['voiceAssistance'] as bool? ?? false;
        _commPattern = map['commPattern'] as String? ?? _commPattern;
        _priorEvalStatus =
            map['priorEvalStatus'] as String? ?? _priorEvalStatus;
        _priorEvalNotesCtrl.text = map['priorEvalNotes'] as String? ?? '';
        _milestonesCtrl.text = map['milestones'] as String? ?? '';
        _historyCtrl.text = map['history'] as String? ?? '';
        _step = (map['step'] as int? ?? 0).clamp(0, 3);
        _hasResumedDraft = true;
      });
    } catch (_) {
      // Ignore malformed draft
    }
  }

  Future<void> _saveLocalDraft({bool showFeedback = false}) async {
    if (_editingProfile != null) return;
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'name': _nameCtrl.text.trim(),
      'dob': _dob?.toIso8601String(),
      'gender': _gender,
      'language': _language,
      'relationship': _relationship,
      'schoolStatus': _schoolStatus,
      'commMethod': _commMethod,
      'voiceAssistance': _voiceAssistance,
      'commPattern': _commPattern,
      'priorEvalStatus': _priorEvalStatus,
      'priorEvalNotes': _priorEvalNotesCtrl.text.trim(),
      'milestones': _milestonesCtrl.text.trim(),
      'history': _historyCtrl.text.trim(),
      'step': _step,
    });
    await prefs.setString(_draftKey, payload);
    if (showFeedback && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draft saved locally on this device. You can resume anytime.'),
        ),
      );
    }
  }

  Future<void> _clearLocalDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _milestonesCtrl.dispose();
    _priorEvalNotesCtrl.dispose();
    _historyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _dob ??
        DateTime(
          _profileType == ProfileType.selfAssessment
              ? now.year - 24
              : now.year - 4,
          now.month,
          now.day,
        );
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.obsidian,
              onPrimary: AppColors.white,
              onSurface: AppColors.obsidian,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dob = picked;
        _dobCtrl.text = AppDateUtils.formatDate(picked);
      });
      _saveLocalDraft();
    }
  }

  void _nextStep() {
    if (_step == 0) {
      if (!(_step1FormKey.currentState?.validate() ?? false)) return;
      if (_dob == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date of birth.')),
        );
        return;
      }
    }

    if (_step < 3) {
      setState(() => _step++);
      _saveLocalDraft();
    } else {
      _submit();
    }
  }

  void _previousStep() {
    if (_step > 0) {
      setState(() => _step--);
      _saveLocalDraft();
    }
  }

  String _composeAdditionalNotes() {
    final parts = <String>[
      if (_commPattern != AppConstants.communicationPatterns.first)
        'Communication: $_commPattern',
      'Preferred updates: $_commMethod${_voiceAssistance ? ' (Voice assistance on)' : ''}',
      if (_priorEvalStatus != AppConstants.priorEvaluationStatuses.first)
        'Prior evaluation: $_priorEvalStatus'
            '${_priorEvalNotesCtrl.text.trim().isNotEmpty ? ': ${_priorEvalNotesCtrl.text.trim()}' : ''}',
      if (_milestonesCtrl.text.trim().isNotEmpty)
        'Notes & milestones: ${_milestonesCtrl.text.trim()}',
    ];
    return parts.join(' • ');
  }

  Future<void> _submit() async {
    final provider = context.read<ProfileProvider>();
    final settings = context.read<SettingsProvider>();
    final isParent = _profileType == ProfileType.parentCaregiver;

    await settings.setLanguage(_language);

    final compiledNotes =
        isParent ? _composeAdditionalNotes() : _historyCtrl.text.trim();

    if (_editingProfile != null) {
      final updated = _editingProfile!.copyWith(
        fullName: _nameCtrl.text.trim(),
        dateOfBirth: _dob,
        gender: _gender,
        preferredLanguage: _language,
        relationship: isParent ? _relationship : null,
        schoolOrOccupationStatus: isParent ? _schoolStatus : null,
        additionalInfo: isParent ? compiledNotes : null,
        developmentalHistory: !isParent ? compiledNotes : null,
      );
      await provider.updateProfile(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated.')),
        );
        context.pop();
      }
      return;
    }

    final draft = IndividualProfile(
      id: 'prof_${DateTime.now().millisecondsSinceEpoch}',
      profileType: _profileType,
      fullName: _nameCtrl.text.trim(),
      dateOfBirth: _dob!,
      gender: _gender,
      preferredLanguage: _language,
      relationship: isParent ? _relationship : null,
      schoolOrOccupationStatus: isParent ? _schoolStatus : null,
      additionalInfo: isParent ? compiledNotes : null,
      developmentalHistory: !isParent ? compiledNotes : null,
      createdAt: DateTime.now(),
    );

    provider.setPendingProfileDraft(draft);
    await _clearLocalDraft();
    if (mounted) {
      context.push(widget.fromManage ? '/consent?from=manage' : '/consent');
    }
  }

  Future<void> _confirmDelete() async {
    if (_editingProfile == null) return;
    final provider = context.read<ProfileProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete profile?', style: AppTypography.headingSmall),
        content: Text(
          'Are you sure you want to remove ${_editingProfile!.fullName}? Saved local drafts for this profile will no longer be shown.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await provider.deleteProfile(_editingProfile!.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile removed.')),
        );
        context.go('/profiles');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingProfile != null;
    final isParent = _profileType == ProfileType.parentCaregiver;
    final settings = context.watch<SettingsProvider>();

    const stepTitles = [
      'Child & Caregiver Details',
      'Language & Communication',
      'Developmental Background',
      'Review Profile Details',
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          isEditing
              ? 'Edit Profile'
              : (isParent ? 'Child Registration' : 'Personal Profile'),
        ),
        actions: [
          if (!isEditing)
            TextButton.icon(
              onPressed: () => _saveLocalDraft(showFeedback: true),
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save draft'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.forestGreen,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 580,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppProgressBar(
                  progress: (_step + 1) / 4,
                  leftLabel: 'Step ${_step + 1} of 4 • ${stepTitles[_step]}',
                  rightLabel: '${((_step + 1) * 25)}%',
                ),
                if (_hasResumedDraft && !isEditing) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mintSageSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.restore_rounded,
                          size: 16,
                          color: AppColors.forestGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Resumed your locally saved draft.',
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await _clearLocalDraft();
                            setState(() {
                              _nameCtrl.clear();
                              _dob = null;
                              _dobCtrl.clear();
                              _milestonesCtrl.clear();
                              _priorEvalNotesCtrl.clear();
                              _historyCtrl.clear();
                              _step = 0;
                              _hasResumedDraft = false;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.obsidian, width: 1.25),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_step == 0) _buildStep1Details(isParent),
                      if (_step == 1) _buildStep2Communication(settings),
                      if (_step == 2) _buildStep3Background(isParent),
                      if (_step == 3) _buildStep4Review(isParent, settings),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          if (_step > 0) ...[
                            Expanded(
                              child: SecondaryButton(
                                label: 'Previous',
                                onPressed: _previousStep,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            flex: 2,
                            child: PrimaryButton(
                              label: _step == 3
                                  ? (isEditing
                                      ? 'Save Changes'
                                      : 'Continue to Consent')
                                  : 'Continue',
                              onPressed: _nextStep,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (isEditing) ...[
                  const SizedBox(height: 14),
                  SecondaryButton(
                    label: 'Delete Profile',
                    icon: Icons.delete_outline_rounded,
                    foregroundColor: AppColors.error,
                    borderColor: AppColors.error,
                    onPressed: _confirmDelete,
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Details(bool isParent) {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isParent ? 'Tell us about your child' : 'Tell us about yourself',
            style: AppTypography.headingMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Fields marked * are required to tailor age-appropriate screening.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: isParent ? "Child's full name *" : 'Full name *',
            hint: isParent ? 'e.g. Maya Lin' : 'e.g. Jordan Rivera',
            controller: _nameCtrl,
            validator: AppValidators.fullName,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Date of birth *',
            hint: 'Select date of birth',
            controller: _dobCtrl,
            readOnly: true,
            onTap: _pickDate,
            validator: (v) => AppValidators.requiredField(v, 'Date of birth'),
            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
          ),
          if (_dob != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.mintSage,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.obsidian, width: 1.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cake_outlined,
                    size: 16,
                    color: AppColors.obsidian,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Calculated age: ${AppDateUtils.calculateAgeLabel(_dob!)}',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.obsidian,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppDropdown<String>(
            label: 'Gender (optional)',
            value: _gender,
            items: AppConstants.genders
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _gender = v);
            },
          ),
          if (isParent) ...[
            const SizedBox(height: 16),
            AppDropdown<String>(
              label: 'Your relationship to child *',
              value: _relationship,
              items: AppConstants.caregiverRelationships
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _relationship = v);
              },
            ),
            const SizedBox(height: 16),
            AppDropdown<String>(
              label: 'School / care setting (optional)',
              value: _schoolStatus,
              items: AppConstants.schoolOccupationStatuses
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _schoolStatus = v);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep2Communication(SettingsProvider settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Language & communication',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Customize language, update preferences, and reading comfort.',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 18),
        AppDropdown<String>(
          label: 'Preferred language *',
          value: _language,
          items: AppConstants.languages
              .map((l) => DropdownMenuItem(value: l, child: Text(l)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _language = v);
          },
        ),
        const SizedBox(height: 16),
        AppDropdown<String>(
          label: 'Preferred communication method (optional)',
          value: _commMethod,
          items: AppConstants.communicationMethods
              .map((m) => DropdownMenuItem(value: m, child: Text(m)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _commMethod = v);
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Voice assistance & audio prompts',
                  style: AppTypography.labelLarge,
                ),
                subtitle: Text(
                  'Preference for spoken guidance during screening',
                  style: AppTypography.bodySmall,
                ),
                value: _voiceAssistance,
                activeTrackColor: AppColors.forestGreen,
                onChanged: (val) => setState(() => _voiceAssistance = val),
              ),
              const Divider(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Large readable text',
                  style: AppTypography.labelLarge,
                ),
                subtitle: Text(
                  'Increases font size across the app',
                  style: AppTypography.bodySmall,
                ),
                value: settings.textScale != TextScalePreference.standard,
                activeTrackColor: AppColors.forestGreen,
                onChanged: (val) => settings.setTextScale(
                  val ? TextScalePreference.large : TextScalePreference.standard,
                ),
              ),
              const Divider(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'High contrast borders',
                  style: AppTypography.labelLarge,
                ),
                subtitle: Text(
                  'Stronger borders and darker text for clarity',
                  style: AppTypography.bodySmall,
                ),
                value: settings.highContrast,
                activeTrackColor: AppColors.forestGreen,
                onChanged: settings.setHighContrast,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Background(bool isParent) {
    final showEvalDetails =
        _priorEvalStatus != AppConstants.priorEvaluationStatuses.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Developmental background',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'All fields on this step are optional and help provide context for your care team.',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 18),
        if (isParent) ...[
          AppDropdown<String>(
            label: 'Current communication pattern (optional)',
            value: _commPattern,
            items: AppConstants.communicationPatterns
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _commPattern = v);
            },
          ),
          const SizedBox(height: 16),
          AppDropdown<String>(
            label: 'Previous developmental evaluations (optional)',
            value: _priorEvalStatus,
            items: AppConstants.priorEvaluationStatuses
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _priorEvalStatus = v);
            },
          ),
          if (showEvalDetails) ...[
            const SizedBox(height: 14),
            AppTextField(
              label: 'Evaluation details (optional)',
              hint: 'Approximate date, specialist type, or key takeaways...',
              controller: _priorEvalNotesCtrl,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 16),
          AppTextField(
            label: 'Milestones, concerns, or medical notes (optional)',
            hint:
                'Any speech, sensory, or behavioural observations you would like to note...',
            controller: _milestonesCtrl,
            maxLines: 3,
          ),
        ] else ...[
          AppTextField(
            label: 'Relevant developmental history (optional)',
            hint:
                'Share any prior evaluations, sensory preferences, or context you wish to keep...',
            controller: _historyCtrl,
            maxLines: 4,
          ),
        ],
      ],
    );
  }

  Widget _buildStep4Review(bool isParent, SettingsProvider settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review profile details',
          style: AppTypography.headingMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Please confirm these details before continuing to consent and privacy.',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 16),
        _ReviewSectionCard(
          title: 'Child & Caregiver Details',
          onEdit: () => setState(() => _step = 0),
          rows: [
            ('Name', _nameCtrl.text.trim()),
            (
              'Date of birth',
              _dob != null
                  ? '${AppDateUtils.formatDate(_dob!)} (${AppDateUtils.calculateAgeLabel(_dob!)})'
                  : 'Not set'
            ),
            ('Gender', _gender),
            if (isParent) ('Relationship', _relationship),
            if (isParent) ('Setting', _schoolStatus),
          ],
        ),
        const SizedBox(height: 12),
        _ReviewSectionCard(
          title: 'Language & Communication',
          onEdit: () => setState(() => _step = 1),
          rows: [
            ('Language', _language),
            ('Communication', _commMethod),
            ('Voice assistance', _voiceAssistance ? 'Enabled' : 'Off'),
            ('Text size', settings.textScale.label),
          ],
        ),
        const SizedBox(height: 12),
        _ReviewSectionCard(
          title: 'Developmental Background',
          onEdit: () => setState(() => _step = 2),
          rows: isParent
              ? [
                  ('Communication style', _commPattern),
                  ('Prior evaluations', _priorEvalStatus),
                  if (_milestonesCtrl.text.trim().isNotEmpty)
                    ('Notes', _milestonesCtrl.text.trim()),
                ]
              : [
                  (
                    'History',
                    _historyCtrl.text.trim().isEmpty
                        ? 'None provided'
                        : _historyCtrl.text.trim()
                  ),
                ],
        ),
      ],
    );
  }
}

class _ReviewSectionCard extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final List<(String, String)> rows;

  const _ReviewSectionCard({
    required this.title,
    required this.onEdit,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: AppTypography.labelLarge),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(44, 36),
                ),
                child: Text(
                  'Edit',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 12),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 126,
                    child: Text(r.$1, style: AppTypography.bodySmall),
                  ),
                  Expanded(
                    child: Text(r.$2, style: AppTypography.bodyMedium),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
