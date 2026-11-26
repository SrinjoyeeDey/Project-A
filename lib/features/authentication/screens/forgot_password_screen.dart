import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _contactFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _contactCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _codeSent = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _contactCtrl.dispose();
    _codeCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!(_contactFormKey.currentState?.validate() ?? false)) return;
    await context.read<AuthProvider>().sendResetCode(_contactCtrl.text);
    if (mounted) {
      setState(() => _codeSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Demo verification code (${AppConstants.demoOtpCode}) sent to ${_contactCtrl.text.trim()}',
          ),
        ),
      );
    }
  }

  Future<void> _resetPassword() async {
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthProvider>().resetPassword(_newPassCtrl.text);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated. You can now sign in.'),
        ),
      );
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return AuthLayout(
      showBackButton: true,
      onBack: () => context.go('/login'),
      title: _codeSent ? 'Reset your password' : 'Recover your account',
      subtitle: _codeSent
          ? 'Enter the verification code sent to ${_contactCtrl.text.trim()} and choose a new password.'
          : 'Enter your registered email address or mobile number to receive a verification code.',
      child: !_codeSent
          ? Form(
              key: _contactFormKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Email or mobile number',
                    hint: 'elena@example.com or 555 014 8821',
                    controller: _contactCtrl,
                    validator: AppValidators.emailOrPhone,
                    prefixIcon:
                        const Icon(Icons.mark_email_read_outlined, size: 20),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Send verification code',
                    isLoading: isLoading,
                    onPressed: _sendCode,
                  ),
                ],
              ),
            )
          : Form(
              key: _resetFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warmCream,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.inputRadius),
                    ),
                    child: Text(
                      'Demo code: ${AppConstants.demoOtpCode} (or any 6 digits)',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Verification code', style: AppTypography.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: '6-digit code',
                    ),
                    validator: (val) =>
                        (val == null || val.length != 6) ? 'Enter 6 digits' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'New password',
                    hint: 'At least 8 characters with letters & numbers',
                    controller: _newPassCtrl,
                    validator: AppValidators.password,
                    obscureText: _obscureNew,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureNew = !_obscureNew),
                      icon: Icon(
                        _obscureNew
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Confirm new password',
                    hint: 'Re-enter your new password',
                    controller: _confirmPassCtrl,
                    validator: (val) =>
                        AppValidators.confirmPassword(val, _newPassCtrl.text),
                    obscureText: _obscureConfirm,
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
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Reset password',
                    isLoading: isLoading,
                    onPressed: _resetPassword,
                  ),
                ],
              ),
            ),
    );
  }
}
