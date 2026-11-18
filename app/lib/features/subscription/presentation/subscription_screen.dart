import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/timezone.dart';
import '../../auth/state/auth_controller.dart';
import '../../shared/widgets/state_views.dart';
import '../data/subscription_repository.dart';
import '../state/subscription_controller.dart';
import 'qris_checkout_screen.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = ref.read(activeSessionStreamProvider).asData?.value;
      final isOwner = (session?.activeUserRole ?? '').toLowerCase() == 'owner';
      ref
          .read(subscriptionControllerProvider.notifier)
          .loadAll(isOwner: isOwner);
    });
  }

  Future<void> _buyPlan(SubscriptionPlanOption plan) async {
    final payment = await ref
        .read(subscriptionControllerProvider.notifier)
        .startCheckout(plan.id);
    if (!mounted || payment == null) return;
    await _openQrisCheckout(payment);
  }

  Future<void> _openQrisCheckout(SubscriptionPaymentRecord payment) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => QrisCheckoutScreen(payment: payment),
      ),
    );
  }

  String _statusLabel(SubscriptionGuardState guard) {
    if (guard.isLocked) return 'Terkunci';
    if (guard.isGrace) return 'Masa Tenggang';
    if (guard.isTrial) return 'Uji Coba 7 Hari';
    return 'Aktif';
  }

  String _planLabel(String plan) {
    switch (plan.toLowerCase()) {
      case 'weekly':
        return 'Paket Mingguan';
      case 'monthly':
        return 'Paket Bulanan';
      case 'trial':
        return 'Uji Coba Gratis';
      default:
        return 'Belum Berlangganan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final session = ref.watch(activeSessionStreamProvider).asData?.value;
    final settings = ref.watch(storeSettingsStreamProvider).asData?.value;
    final storeTimezone = settings?.timezone ?? 'Asia/Jakarta';
    final guard = ref.watch(subscriptionGuardProvider);
    final uiState = ref.watch(subscriptionControllerProvider);
    final isOwner = (session?.activeUserRole ?? 'kasir').toLowerCase() == 'owner';
    final storeName = session?.activeStoreName ?? 'Toko BobKasir';
    final router = GoRouter.maybeOf(context);

    return Scaffold(
      key: const Key('page_subscription'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Langganan BobKasir'),
        actions: [
          if (!guard.isLocked && router != null)
            TextButton(
              onPressed: () => router.go(AppRoutes.pos),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Ke Kasir'),
            ),
          IconButton(
            tooltip: 'Perbarui status',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: uiState.isLoading
                ? null
                : () => ref
                    .read(subscriptionControllerProvider.notifier)
                    .loadAll(isOwner: isOwner),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SerratedReceiptCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  storeName,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colors.text,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _planLabel(guard.plan),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceAlt,
                                borderRadius: BobKasirRadii.badgeRadius,
                                border: Border.all(
                                  color: guard.isLocked || guard.isGrace
                                      ? colors.danger
                                      : colors.accent,
                                ),
                              ),
                              child: Text(
                                _statusLabel(guard),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: guard.isLocked || guard.isGrace
                                      ? colors.danger
                                      : colors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(color: colors.divider, height: 1),
                        const SizedBox(height: 12),
                        if (guard.lockReason != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              guard.lockReason!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        Text(
                          guard.isLocked
                              ? 'Transaksi baru dibatasi sampai paket diperpanjang. Anda tetap bisa melihat riwayat pesanan, pengaturan, dan ekspor cadangan offline.'
                              : 'Sisa masa aktif: ${guard.daysRemaining} hari.',
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.bodyMedium?.copyWith(
                              color: colors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (uiState.errorMessage != null) ...[
                    ErrorStateView(
                      message: uiState.errorMessage!,
                      onRetry: () => ref
                          .read(subscriptionControllerProvider.notifier)
                          .loadAll(isOwner: isOwner),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (uiState.infoMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceAlt,
                        borderRadius: BobKasirRadii.buttonRadius,
                        border: Border.all(color: colors.success),
                      ),
                      child: Text(
                        uiState.infoMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    'Pilih Paket Langganan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!isOwner) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceAlt,
                        borderRadius: BobKasirRadii.cardRadius,
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        'Pembayaran paket dilakukan melalui akun Owner toko.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 640;
                      final cards = SubscriptionPlanOption.paidPlans
                          .map(
                            (plan) => _PlanCard(
                              plan: plan,
                              enabled: isOwner && !uiState.isLoading,
                              onSelect: () => _buyPlan(plan),
                            ),
                          )
                          .toList();

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 12),
                            Expanded(child: cards[1]),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cards[0],
                          const SizedBox(height: 12),
                          cards[1],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Akses Data & Cadangan Offline',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                key: const Key('subscription_backup_export_btn'),
                                onPressed: uiState.isExportingBackup
                                    ? null
                                    : () => ref
                                        .read(subscriptionControllerProvider
                                            .notifier)
                                        .exportBackupJson(),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                icon: const Icon(Icons.download_outlined),
                                label: const Text('Ekspor Cadangan (.json)'),
                              ),
                              if (router != null) ...[
                                OutlinedButton(
                                  onPressed: () => router.go(AppRoutes.orders),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                  ),
                                  child: const Text('Riwayat Pesanan'),
                                ),
                                OutlinedButton(
                                  onPressed: () => router.go(AppRoutes.settings),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                  ),
                                  child: const Text('Pengaturan Toko'),
                                ),
                              ],
                              TextButton.icon(
                                onPressed: () => ref
                                    .read(authControllerProvider.notifier)
                                    .logout(),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  foregroundColor: colors.danger,
                                ),
                                icon: const Icon(Icons.logout_rounded),
                                label: const Text('Keluar Akun'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Riwayat Tagihan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (uiState.isLoading && uiState.payments.isEmpty)
                    const LoadingStateView(message: 'Memuat riwayat tagihan...')
                  else if (uiState.payments.isEmpty)
                    const EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada tagihan QRIS',
                      message:
                          'Invoice pembayaran DOKU QRIS akan tampil di sini.',
                    )
                  else
                    Column(
                      children: uiState.payments.map((payment) {
                        final localDate = toStoreLocalDate(
                          payment.createdAt,
                          storeTimezone,
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            minVerticalPadding: 12,
                            title: Text(
                              payment.invoiceNumber,
                              style: BobKasirTextStyles.tabular(
                                theme.textTheme.titleSmall?.copyWith(
                                  color: colors.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            subtitle: Text(
                              '${payment.plan == 'weekly' ? 'Mingguan' : 'Bulanan'} · ${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatRupiah(payment.amount),
                                      style: BobKasirTextStyles.tabular(
                                        theme.textTheme.titleSmall?.copyWith(
                                          color: colors.text,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      payment.status.toUpperCase(),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: payment.isPaid
                                            ? colors.success
                                            : colors.accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (!payment.isPaid &&
                                    payment.qrisString.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: 'Buka QRIS',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    onPressed: () => _openQrisCheckout(payment),
                                    icon: const Icon(Icons.qr_code_2_rounded),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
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

class _PlanCard extends StatelessWidget {
  final SubscriptionPlanOption plan;
  final bool enabled;
  final VoidCallback onSelect;

  const _PlanCard({
    required this.plan,
    required this.enabled,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(
          color: plan.badgeText != null ? colors.accent : colors.border,
          width: plan.badgeText != null ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (plan.badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceAlt,
                      borderRadius: BobKasirRadii.badgeRadius,
                      border: Border.all(color: colors.accent),
                    ),
                    child: Text(
                      plan.badgeText!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${formatRupiah(plan.price)} / ${plan.durationLabel}',
              style: BobKasirTextStyles.tabular(
                theme.textTheme.titleLarge?.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              plan.description,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              key: Key('plan_checkout_${plan.id}_btn'),
              onPressed: enabled ? onSelect : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.qr_code_2_rounded),
              label: const Text('Bayar via DOKU QRIS'),
            ),
          ],
        ),
      ),
    );
  }
}
