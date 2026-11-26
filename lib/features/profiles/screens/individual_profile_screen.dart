import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../models/profile_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/app_dropdown.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _historyCtrl = TextEditingController();

  DateTime? _dob;
  String _gender = AppConstants.genders.first;
  String _language = AppConstants.languages.first;
  String _relationship = AppConstants.caregiverRelationships.first;
  String _schoolStatus = AppConstants.schoolOccupationStatuses[1];

  IndividualProfile? _editingProfile;
  late ProfileType _profileType;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProfileProvider>();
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
      _notesCtrl.text = p.additionalInfo ?? '';
      _historyCtrl.text = p.developmentalHistory ?? '';
    } else {
      _profileType = provider.pendingProfileType;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _notesCtrl.dispose();
    _historyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _dob ??
        DateTime(
          _profileType == ProfileType.selfAssessment ? now.year - 24 : now.year - 4,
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
              primary: AppColors.primaryTeal,
              onPrimary: AppColors.white,
              onSurface: AppColors.deepNavy,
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
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date of birth.')),
      );
      return;
    }

    final provider = context.read<ProfileProvider>();
    final isParent = _profileType == ProfileType.parentCaregiver;

    if (_editingProfile != null) {
      final updated = _editingProfile!.copyWith(
        fullName: _nameCtrl.text.trim(),
        dateOfBirth: _dob,
        gender: _gender,
        preferredLanguage: _language,
        relationship: isParent ? _relationship : null,
        schoolOrOccupationStatus: isParent ? _schoolStatus : null,
        additionalInfo: isParent ? _notesCtrl.text.trim() : null,
        developmentalHistory: !isParent ? _historyCtrl.text.trim() : null,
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
      additionalInfo: isParent ? _notesCtrl.text.trim() : null,
      developmentalHistory: !isParent ? _historyCtrl.text.trim() : null,
      createdAt: DateTime.now(),
    );

    provider.setPendingProfileDraft(draft);
    context.push(widget.fromManage ? '/consent?from=manage' : '/consent');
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          isEditing
              ? 'edit profile'
              : (isParent ? 'child / dependent details' : 'personal details'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.obsidian, width: 1.25),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintSage,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.obsidian, width: 1.1),
                      ),
                      child: Text(
                        isParent ? 'dependent profile' : 'self profile',
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isParent
                          ? 'tell us about the individual'
                          : 'tell us about yourself',
                      style: AppTypography.headingMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isParent
                          ? 'This helps tailor age-appropriate screening observations and reports.'
                          : 'This helps personalize your self-assessment experience.',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: isParent ? "Individual's full name" : 'Full name',
                      hint: isParent ? 'e.g. Maya Lin' : 'e.g. Jordan Rivera',
                      controller: _nameCtrl,
                      validator: AppValidators.fullName,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Date of birth',
                      hint: 'Select date of birth',
                      controller: _dobCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      validator: (v) =>
                          AppValidators.requiredField(v, 'Date of birth'),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                    ),
                    if (_dob != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSage,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cake_outlined,
                              size: 16,
                              color: AppColors.softSageDark,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Calculated age: ${AppDateUtils.calculateAgeLabel(_dob!)}',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.softSageDark,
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
                    const SizedBox(height: 16),
                    AppDropdown<String>(
                      label: 'Preferred language',
                      value: _language,
                      items: AppConstants.languages
                          .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _language = v);
                      },
                    ),
                    if (isParent) ...[
                      const SizedBox(height: 16),
                      AppDropdown<String>(
                        label: 'Relationship with caregiver',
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
                        label: 'School / occupation status',
                        value: _schoolStatus,
                        items: AppConstants.schoolOccupationStatuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _schoolStatus = v);
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Additional information (optional)',
                        hint:
                            'Interests, communication preferences, or notes for context...',
                        controller: _notesCtrl,
                        maxLines: 3,
                      ),
                    ] else ...[
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Relevant developmental history (optional)',
                        hint:
                            'Share any prior evaluations, sensory preferences, or context you wish to keep...',
                        controller: _historyCtrl,
                        maxLines: 4,
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: isEditing ? 'Save Changes' : 'Continue to Consent',
                      onPressed: _submit,
                    ),
                    if (isEditing) ...[
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Delete Profile',
                        foregroundColor: AppColors.error,
                        borderColor: AppColors.error.withValues(alpha: 0.4),
                        onPressed: _confirmDelete,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
