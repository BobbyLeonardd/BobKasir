import 'package:flutter/material.dart';

import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);

    return Scaffold(
      key: const Key('page_splash'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BobKasirRadii.cardRadius,
                    border: Border.all(color: colors.border),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.point_of_sale_rounded,
                    size: 32,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'BobKasir',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'by BobbyCompany',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared responsive card frame for Auth screens so mobile and wide tablets stay focused.
class AuthPageFrame extends StatelessWidget {
  final Key pageKey;
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final String backLabel;

  const AuthPageFrame({
    super.key,
    required this.pageKey,
    required this.title,
    required this.subtitle,
    required this.child,
    this.onBack,
    this.backLabel = 'Kembali ke Masuk',
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);

    return Scaffold(
      key: pageKey,
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onBack != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onBack,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: colors.text,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(backLabel),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SerratedReceiptCard(
                    showFooter: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Divider(color: colors.divider, height: 1),
                        const SizedBox(height: 16),
                        child,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared inline status banner for error and informational messages on Auth forms.
class AuthMessageBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const AuthMessageBanner({
    super.key,
    required this.message,
    this.isError = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final tone = isError ? colors.danger : colors.success;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: BobKasirRadii.buttonRadius,
          border: Border.all(color: tone, width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              size: 18,
              color: tone,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
