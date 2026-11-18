import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_router.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../state/auth_controller.dart';
import 'splash_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateTo(String route) {
    ref.read(authControllerProvider.notifier).clearMessages();
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(route);
    }
  }

  Future<void> _submitEmailLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  Future<void> _submitGoogleLogin() async {
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final authState = ref.watch(authControllerProvider);

    return AuthPageFrame(
      pageKey: const Key('page_login'),
      title: 'BobKasir v0.4',
      subtitle: 'by BobbyCompany · Sistem kasir offline-first untuk UMKM',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.errorMessage != null) ...[
              AuthMessageBanner(
                key: const Key('login_error_banner'),
                message: authState.errorMessage!,
              ),
              const SizedBox(height: 12),
            ],
            if (authState.infoMessage != null) ...[
              AuthMessageBanner(
                message: authState.infoMessage!,
                isError: false,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              key: const Key('login_email_field'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'kasir@tokoanda.id',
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
              key: const Key('login_password_field'),
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              enabled: !authState.isLoading,
              onFieldSubmitted: (_) => _submitEmailLogin(),
              decoration: InputDecoration(
                labelText: 'Kata Sandi',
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
                if (val == null || val.isEmpty) {
                  return 'Kata sandi wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('login_forgot_link'),
                onPressed: authState.isLoading
                    ? null
                    : () => _navigateTo(AppRoutes.forgotPassword),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.accent,
                ),
                child: const Text('Lupa kata sandi?'),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              key: const Key('login_submit_btn'),
              onPressed: authState.isLoading ? null : _submitEmailLogin,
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
                  : const Text('Masuk'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('login_google_btn'),
              onPressed: authState.isLoading ? null : _submitGoogleLogin,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
              label: const Text('Masuk dengan Google'),
            ),
            const SizedBox(height: 16),
            Divider(color: colors.border),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  key: const Key('login_register_link'),
                  onPressed: authState.isLoading
                      ? null
                      : () => _navigateTo(AppRoutes.register),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.text,
                  ),
                  child: const Text('Daftar Toko Baru'),
                ),
                TextButton(
                  key: const Key('login_invite_link'),
                  onPressed: authState.isLoading
                      ? null
                      : () => _navigateTo(AppRoutes.acceptInvite),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.accent,
                  ),
                  child: const Text('Terima Undangan Staf'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
