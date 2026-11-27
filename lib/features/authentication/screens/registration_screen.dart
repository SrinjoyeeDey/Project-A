import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../widgets/auth_layout.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String _countryCode = '+1';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);
    if (!formValid || !_acceptedTerms) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      countryCode: _countryCode,
      phoneNumber: _phoneCtrl.text,
    );

    if (ok && mounted) {
      context.go('/otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return AuthLayout(
      sectionTag: 'STEP 1 • ACCOUNT',
      title: 'Create your account',
      subtitle:
          'Set up your caregiver account. Fields marked * are required. In this prototype, records are saved locally on your device.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Already have an account? ', style: AppTypography.bodyMedium),
          TextButton(
            onPressed: () => context.go('/login'),
            child: Text(
              'Sign in',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.primaryTealDark,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Full name *',
              hint: 'e.g. Elena Vance',
              controller: _nameCtrl,
              validator: AppValidators.fullName,
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Email address *',
              hint: 'elena@example.com',
              controller: _emailCtrl,
              validator: AppValidators.email,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            Text(
              'Mobile number *',
              style: AppTypography.labelLarge.copyWith(color: AppColors.deepNavy),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 114,
                  child: DropdownButtonFormField<String>(
                    initialValue: _countryCode,
                    isExpanded: true,
                    iconSize: 20,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 16,
                      ),
                    ),
                    items: AppConstants.countryCodes
                        .map(
                          (code) => DropdownMenuItem(
                            value: code,
                            child: Text(code, style: AppTypography.bodyLarge),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _countryCode = val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _phoneCtrl,
                    validator: AppValidators.phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: AppTypography.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: '555 014 8821',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password *',
              hint: 'At least 8 characters with letters & numbers',
              controller: _passwordCtrl,
              validator: AppValidators.password,
              obscureText: _obscurePassword,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirm password *',
              hint: 'Re-enter your password',
              controller: _confirmCtrl,
              validator: (val) =>
                  AppValidators.confirmPassword(val, _passwordCtrl.text),
              obscureText: _obscureConfirm,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => setState(() {
                _acceptedTerms = !_acceptedTerms;
                if (_acceptedTerms) _showTermsError = false;
              }),
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: AppColors.primaryTeal,
                      onChanged: (val) => setState(() {
                        _acceptedTerms = val ?? false;
                        if (_acceptedTerms) _showTermsError = false;
                      }),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'I agree to the Terms of Service and Privacy Policy, and understand this tool provides screening observations rather than a medical diagnosis.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.bodyText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showTermsError) ...[
              const SizedBox(height: 4),
              Text(
                'Please accept the Terms and Privacy Policy to continue.',
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Create account',
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
