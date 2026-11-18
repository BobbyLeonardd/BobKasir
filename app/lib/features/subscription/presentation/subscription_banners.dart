import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_router.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../state/subscription_controller.dart';

/// Subtle banner displayed during 7-day trial period.
class SubscriptionTrialBanner extends ConsumerWidget {
  const SubscriptionTrialBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(subscriptionGuardProvider);
    if (!guard.isTrial || guard.isGrace || guard.isLocked) {
      return const SizedBox.shrink();
    }

    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Container(
      key: const Key('banner_subscription_trial'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hourglass_bottom_rounded, size: 18, color: colors.accent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Uji Coba 7 Hari · Sisa ${guard.daysRemaining} hari',
                  style: BobKasirTextStyles.tabular(
                    Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => GoRouter.maybeOf(context)?.go(AppRoutes.subscription),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: colors.accent,
            ),
            child: const Text('Lihat Paket'),
          ),
        ],
      ),
    );
  }
}

/// Prominent warning banner displayed during the 2-day grace period.
class SubscriptionGraceBanner extends ConsumerWidget {
  const SubscriptionGraceBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(subscriptionGuardProvider);
    if (!guard.isGrace || guard.isLocked) {
      return const SizedBox.shrink();
    }

    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Container(
      key: const Key('banner_subscription_grace'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        border: Border(bottom: BorderSide(color: colors.danger, width: 1.4)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, size: 20, color: colors.danger),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Masa tenggang langganan aktif. Perpanjang sebelum transaksi kasir dikunci.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => GoRouter.maybeOf(context)?.go(AppRoutes.subscription),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: colors.danger,
              foregroundColor: colors.onDanger,
            ),
            child: const Text('Perpanjang Paket'),
          ),
        ],
      ),
    );
  }
}

/// Reusable locked POS Checkout guard card with explicit "Perpanjang Paket" CTA.
class SubscriptionLockedView extends ConsumerWidget {
  const SubscriptionLockedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final guard = ref.watch(subscriptionGuardProvider);

    return Center(
      key: const Key('view_subscription_locked'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SerratedReceiptCard(
            showFooter: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.surfaceAlt,
                        borderRadius: BobKasirRadii.badgeRadius,
                        border: Border.all(color: colors.danger),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.lock_outline, color: colors.danger),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transaksi Kasir Terkunci',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: colors.text,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            guard.lockReason ??
                                'Masa aktif paket atau verifikasi offline telah habis.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.muted,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: colors.divider, height: 1),
                const SizedBox(height: 14),
                Text(
                  'Riwayat pesanan (read-only), pengaturan toko, dan ekspor cadangan offline (.json) tetap dapat diakses kapan saja.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.text,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  key: const Key('locked_renew_cta_btn'),
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    router?.go(AppRoutes.subscription);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: const Text('Perpanjang Paket'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          GoRouter.maybeOf(context)?.go(AppRoutes.orders),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Riwayat Pesanan'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          GoRouter.maybeOf(context)?.go(AppRoutes.settings),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Pengaturan & Cadangan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
