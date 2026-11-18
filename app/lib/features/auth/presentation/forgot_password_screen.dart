import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_router.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../state/auth_controller.dart';
import 'register_screen.dart';
import 'splash_screen.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isResetStep = false;
  bool _obscurePassword = true;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  void _backToLogin() {
    ref.read(authControllerProvider.notifier).clearMessages();
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(AppRoutes.login);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _requestOtp() async {
    FocusScope.of(context).unfocus();
    if (!_requestFormKey.currentState!.validate()) return;

    final ok = await ref.read(authControllerProvider.notifier).forgotPassword(
          email: _emailController.text.trim(),
        );
    if (!mounted || !ok) return;

    setState(() => _isResetStep = true);
    _startCooldown(60);
  }

  Future<void> _resendOtp() async {
    if (_cooldownSeconds > 0) return;
    final ok = await ref.read(authControllerProvider.notifier).resendOtp(
          email: _emailController.text.trim(),
          purpose: 'reset_password',
        );
    if (mounted && ok) {
      _startCooldown(60);
    }
  }

  Future<void> _submitReset() async {
    FocusScope.of(context).unfocus();
    if (!_resetFormKey.currentState!.validate()) return;

    final ok = await ref.read(authControllerProvider.notifier).resetPassword(
          email: _emailController.text.trim(),
          otp: _otpController.text.trim(),
          newPassword: _newPasswordController.text,
        );
    if (!mounted || !ok) return;

    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final authState = ref.watch(authControllerProvider);

    return AuthPageFrame(
      pageKey: const Key('page_forgot_password'),
      title: 'Reset Kata Sandi',
      subtitle: _isResetStep
          ? 'Masukkan kode OTP 6 digit dari email beserta kata sandi baru.'
          : 'Masukkan email terdaftar untuk menerima kode OTP reset.',
      onBack: _backToLogin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (authState.errorMessage != null) ...[
            AuthMessageBanner(message: authState.errorMessage!),
            const SizedBox(height: 12),
          ],
          if (authState.infoMessage != null) ...[
            AuthMessageBanner(
              message: authState.infoMessage!,
              isError: false,
            ),
            const SizedBox(height: 12),
          ],
          if (!_isResetStep)
            Form(
              key: _requestFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('forgot_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    enabled: !authState.isLoading,
                    onFieldSubmitted: (_) => _requestOtp(),
                    decoration: const InputDecoration(
                      labelText: 'Email Akun',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.isEmpty || !trimmed.contains('@')) {
                        return 'Masukkan alamat email yang valid.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('forgot_send_btn'),
                    onPressed: authState.isLoading ? null : _requestOtp,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: authState.isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onAccent,
                            ),
                          )
                        : const Text('Kirim Kode OTP'),
                  ),
                ],
              ),
            )
          else
            Form(
              key: _resetFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('forgot_otp_field'),
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textInputAction: TextInputAction.next,
                    enabled: !authState.isLoading,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: BobKasirTextStyles.tabular(
                      Theme.of(context).textTheme.titleMedium,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Kode OTP (6 digit)',
                      counterText: '',
                      prefixIcon: Icon(Icons.pin_outlined),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length != 6) {
                        return 'Masukkan 6 digit kode OTP.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('forgot_new_password_field'),
                    controller: _newPasswordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    enabled: !authState.isLoading,
                    onFieldSubmitted: (_) => _submitReset(),
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Baru (min. 8 karakter)',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.length < 8) {
                        return 'Kata sandi minimal 8 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('forgot_reset_btn'),
                    onPressed: authState.isLoading ? null : _submitReset,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Simpan Kata Sandi'),
                  ),
                  const SizedBox(height: 8),
                  OtpCooldownButton(
                    buttonKey: const Key('forgot_resend_otp_btn'),
                    secondsRemaining: _cooldownSeconds,
                    isLoading: authState.isLoading,
                    onPressed: _resendOtp,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
