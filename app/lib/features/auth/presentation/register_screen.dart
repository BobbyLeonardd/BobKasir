import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_router.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../state/auth_controller.dart';
import 'splash_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _registerFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();

  final _storeController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isOtpStep = false;
  bool _obscurePassword = true;
  String _registeredEmail = '';
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _storeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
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

  Future<void> _submitRegister() async {
    FocusScope.of(context).unfocus();
    if (!_registerFormKey.currentState!.validate()) return;

    final res = await ref.read(authControllerProvider.notifier).registerOwner(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          storeName: _storeController.text.trim(),
        );
    if (!mounted || res == null) return;

    setState(() {
      _registeredEmail = res.email;
      _isOtpStep = true;
    });
    _startCooldown(60);
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();
    if (!_otpFormKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).verifyRegisterOtp(
          email: _registeredEmail,
          otp: _otpController.text.trim(),
        );
  }

  Future<void> _resendOtp() async {
    if (_cooldownSeconds > 0) return;
    final ok = await ref.read(authControllerProvider.notifier).resendOtp(
          email: _registeredEmail,
          purpose: 'register',
        );
    if (mounted && ok) {
      _startCooldown(60);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final authState = ref.watch(authControllerProvider);

    return AuthPageFrame(
      pageKey: const Key('page_register'),
      title: _isOtpStep ? 'Verifikasi Email Toko' : 'Daftar Toko Baru',
      subtitle: _isOtpStep
          ? 'Masukkan kode OTP 6 digit yang dikirim ke $_registeredEmail'
          : 'Gratis uji coba penuh 7 hari tanpa kartu kredit.',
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
          if (!_isOtpStep)
            Form(
              key: _registerFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('register_store_field'),
                    controller: _storeController,
                    textInputAction: TextInputAction.next,
                    enabled: !authState.isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Nama Toko / Usaha',
                      hintText: 'Contoh: Warung Kopi Nusantara',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length < 2) {
                        return 'Nama toko minimal 2 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('register_name_field'),
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    enabled: !authState.isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap Pemilik',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length < 2) {
                        return 'Nama pemilik minimal 2 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('register_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !authState.isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Email Owner',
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
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('register_password_field'),
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    enabled: !authState.isLoading,
                    onFieldSubmitted: (_) => _submitRegister(),
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi (min. 8 karakter)',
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
                    key: const Key('register_submit_btn'),
                    onPressed: authState.isLoading ? null : _submitRegister,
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
                        : const Text('Daftar & Kirim OTP'),
                  ),
                ],
              ),
            )
          else
            Form(
              key: _otpFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('register_otp_field'),
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    enabled: !authState.isLoading,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: BobKasirTextStyles.tabular(
                      Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                          ),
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
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('register_verify_otp_btn'),
                    onPressed: authState.isLoading ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Verifikasi & Mulai Uji Coba'),
                  ),
                  const SizedBox(height: 8),
                  OtpCooldownButton(
                    buttonKey: const Key('register_resend_otp_btn'),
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

/// Shared 60-second OTP resend cooldown button with tabular countdown digits.
class OtpCooldownButton extends StatelessWidget {
  final Key? buttonKey;
  final int secondsRemaining;
  final bool isLoading;
  final VoidCallback onPressed;

  const OtpCooldownButton({
    super.key,
    this.buttonKey,
    required this.secondsRemaining,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final canResend = secondsRemaining == 0 && !isLoading;

    return TextButton(
      key: buttonKey,
      onPressed: canResend ? onPressed : null,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: colors.accent,
      ),
      child: Text(
        secondsRemaining > 0
            ? 'Kirim Ulang OTP (${secondsRemaining}d)'
            : 'Kirim Ulang OTP',
        style: BobKasirTextStyles.tabular(
          Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
