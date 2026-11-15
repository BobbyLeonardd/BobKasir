import 'package:flutter/material.dart';

import '../../../core/theme/bobkasir_theme.dart';

class LoadingStateView extends StatelessWidget {
  final String message;
  final EdgeInsetsGeometry padding;

  const LoadingStateView({
    super.key,
    this.message = 'Memuat data...',
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colors.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.muted,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  const EmptyStateView({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: BobKasirRadii.cardRadius,
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: Icon(icon, size: 28, color: colors.text),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.muted,
                    ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;
  final EdgeInsetsGeometry padding;

  const ErrorStateView({
    super.key,
    this.title = 'Gagal memuat data',
    required this.message,
    this.retryLabel = 'Coba Lagi',
    this.onRetry,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BobKasirRadii.cardRadius,
              border: Border.all(color: colors.danger, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 32,
                  color: colors.danger,
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(retryLabel),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final int pendingCount;
  final VoidCallback? onSyncTap;

  const OfflineBanner({
    super.key,
    this.pendingCount = 0,
    this.onSyncTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    final detailText = pendingCount > 0
        ? 'Perangkat offline. $pendingCount data menunggu dikirim ke server.'
        : 'Perangkat sedang offline. Transaksi tetap berjalan lokal.';

    return _StatusBanner(
      borderColor: colors.border,
      borderWidth: 1,
      icon: Icons.cloud_off_outlined,
      iconSize: 18,
      iconColor: colors.text,
      message: detailText,
      messageStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.text,
            fontWeight: FontWeight.w600,
          ),
      actionSpacing: 8,
      action: onSyncTap == null
          ? null
          : OutlinedButton(
              onPressed: onSyncTap,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('Coba Sinkron'),
            ),
    );
  }
}

class ApprovalRequiredBanner extends StatelessWidget {
  final int pendingApprovalCount;
  final VoidCallback? onAuthorizeTap;

  const ApprovalRequiredBanner({
    super.key,
    required this.pendingApprovalCount,
    this.onAuthorizeTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return _StatusBanner(
      bannerKey: const Key('shell_sync_approval_banner'),
      borderColor: colors.warning,
      borderWidth: 1.5,
      icon: Icons.verified_user_outlined,
      iconSize: 20,
      iconColor: colors.warning,
      message:
          'Perlu otorisasi supervisor ($pendingApprovalCount antrean sinkron)',
      messageStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.text,
            fontWeight: FontWeight.w700,
          ),
      actionSpacing: 12,
      action: ElevatedButton.icon(
        key: const Key('shell_sync_approval_btn'),
        onPressed: onAuthorizeTap,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        icon: const Icon(Icons.lock_open_outlined, size: 18),
        label: const Text('Otorisasi Sinkron'),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final Key? bannerKey;
  final Color borderColor;
  final double borderWidth;
  final IconData icon;
  final double iconSize;
  final Color iconColor;
  final String message;
  final TextStyle? messageStyle;
  final double actionSpacing;
  final Widget? action;

  const _StatusBanner({
    this.bannerKey,
    required this.borderColor,
    required this.borderWidth,
    required this.icon,
    required this.iconSize,
    required this.iconColor,
    required this.message,
    required this.messageStyle,
    required this.actionSpacing,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    final messageRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: iconSize, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: messageStyle,
          ),
        ),
      ],
    );

    return Container(
      key: bannerKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BobKasirRadii.buttonRadius,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: action == null
          ? messageRow
          : LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                final stackVertically =
                    constraints.maxWidth < 460.0 * textScale.clamp(1.0, 2.0);
                if (stackVertically) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      messageRow,
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: action,
                      ),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: messageRow),
                    SizedBox(width: actionSpacing),
                    action!,
                  ],
                );
              },
            ),
    );
  }
}
