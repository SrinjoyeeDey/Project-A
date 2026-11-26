import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../widgets/auth_layout.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _resendCooldown = 30;
  Timer? _timer;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _resendCooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendCooldown = 0);
      } else {
        if (mounted) setState(() => _resendCooldown -= 1);
      }
    });
  }

  Future<void> _verify() async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyOtp(_otpCtrl.text);
    if (!mounted) return;

    if (ok) {
      context.go('/profile-type');
    } else {
      setState(() => _errorText = 'Please enter a valid 6-digit verification code.');
    }
  }

  Future<void> _showChangeContactDialog() async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: auth.pendingOtpContact);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change registered contact', style: AppTypography.headingSmall),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Email or mobile number',
            hintText: 'Enter updated contact',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Update & Resend'),
          ),
        ],
      ),
    );

    if (updated != null && updated.isNotEmpty && mounted) {
      await auth.updatePendingContact(updated);
      _startCooldown();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification code sent to $updated')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final contact = auth.pendingOtpContact.isNotEmpty
        ? auth.pendingOtpContact
        : 'your registered contact';

    return AuthLayout(
      showBackButton: true,
      onBack: () => context.go('/register'),
      title: 'Verify your contact',
      subtitle: 'Enter the 6-digit verification code sent to $contact.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warmCream,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.deepNavy,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Demo mode: enter ${AppConstants.demoOtpCode} (or any 6 digits) to continue.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.deepNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '6-digit verification code',
              style: AppTypography.labelLarge,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.headingLarge.copyWith(letterSpacing: 10),
              decoration: InputDecoration(
                counterText: '',
                hintText: '••••••',
                hintStyle: AppTypography.headingLarge.copyWith(
                  color: AppColors.secondaryText.withValues(alpha: 0.4),
                  letterSpacing: 10,
                ),
                errorText: _errorText,
              ),
              validator: (val) {
                if (val == null || val.trim().length != 6) {
                  return 'Enter all 6 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Verify & Continue',
              isLoading: auth.isLoading,
              onPressed: _verify,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _resendCooldown == 0
                      ? () {
                          _startCooldown();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('New demo code sent to $contact'),
                            ),
                          );
                        }
                      : null,
                  child: Text(
                    _resendCooldown == 0
                        ? 'Resend OTP'
                        : 'Resend in ${_resendCooldown}s',
                    style: AppTypography.labelLarge.copyWith(
                      color: _resendCooldown == 0
                          ? AppColors.primaryTealDark
                          : AppColors.secondaryText,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _showChangeContactDialog,
                  child: Text(
                    'Change contact',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.deepNavy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SecondaryButton(
              label: 'Auto-fill demo code (${AppConstants.demoOtpCode})',
              onPressed: () {
                _otpCtrl.text = AppConstants.demoOtpCode;
                setState(() => _errorText = null);
              },
            ),
          ],
        ),
      ),
    );
  }
}
