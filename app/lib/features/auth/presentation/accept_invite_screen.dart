import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_router.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../state/auth_controller.dart';
import 'splash_screen.dart';

class AcceptInviteScreen extends ConsumerStatefulWidget {
  const AcceptInviteScreen({super.key});

  @override
  ConsumerState<AcceptInviteScreen> createState() => _AcceptInviteScreenState();
}

class _AcceptInviteScreenState extends ConsumerState<AcceptInviteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pinController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _pinController.dispose();
    super.dispose();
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

  Future<void> _submitInvite() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).acceptInvite(
          email: _emailController.text.trim(),
          otp: _otpController.text.trim(),
          password: _passwordController.text.isEmpty
              ? null
              : _passwordController.text,
          pin: _pinController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final authState = ref.watch(authControllerProvider);

    return AuthPageFrame(
      pageKey: const Key('page_accept_invite'),
      title: 'Aktivasi Undangan Staf',
      subtitle:
          'Masukkan email, OTP undangan dari Owner, kata sandi, dan PIN kasir (4-6 digit).',
      onBack: _backToLogin,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.errorMessage != null) ...[
              AuthMessageBanner(message: authState.errorMessage!),
              const SizedBox(height: 12),
            ],
            TextFormField(
              key: const Key('invite_email_field'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              decoration: const InputDecoration(
                labelText: 'Email Undangan',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (val) {
                final trimmed = val?.trim() ?? '';
                if (trimmed.isEmpty || !trimmed.contains('@')) {
                  return 'Masukkan email yang valid.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('invite_otp_field'),
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: BobKasirTextStyles.tabular(
                Theme.of(context).textTheme.bodyLarge,
              ),
              decoration: const InputDecoration(
                labelText: 'Kode OTP Undangan (6 digit)',
                counterText: '',
                prefixIcon: Icon(Icons.mark_email_read_outlined),
              ),
              validator: (val) {
                if (val == null || val.trim().length != 6) {
                  return 'Kode OTP wajib 6 digit.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('invite_password_field'),
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              decoration: InputDecoration(
                labelText: 'Kata Sandi Baru (min. 8 karakter)',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('invite_pin_field'),
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              textInputAction: TextInputAction.done,
              enabled: !authState.isLoading,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onFieldSubmitted: (_) => _submitInvite(),
              style: BobKasirTextStyles.tabular(
                Theme.of(context).textTheme.bodyLarge,
              ),
              decoration: const InputDecoration(
                labelText: 'PIN Kasir (4-6 digit angka)',
                counterText: '',
                prefixIcon: Icon(Icons.dialpad_rounded),
              ),
              validator: (val) {
                final trimmed = val?.trim() ?? '';
                if (!RegExp(r'^\d{4,6}$').hasMatch(trimmed)) {
                  return 'PIN harus 4 sampai 6 digit angka.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('invite_submit_btn'),
              onPressed: authState.isLoading ? null : _submitInvite,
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
                  : const Text('Aktifkan Akun Staf'),
            ),
          ],
        ),
      ),
    );
  }
}
