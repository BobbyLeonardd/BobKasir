import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../data/auth_repository.dart';

class OnboardingDialog extends ConsumerStatefulWidget {
  final String storeId;
  final String storeName;
  final VoidCallback? onFinished;

  const OnboardingDialog({
    super.key,
    required this.storeId,
    required this.storeName,
    this.onFinished,
  });

  /// Shows the 7-day trial dialog once per store when trial onboarding is unseen.
  static Future<void> showIfUnseen(
    BuildContext context,
    WidgetRef ref, {
    required String storeId,
    required String storeName,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final seen = await repo.isOnboardingSeen(storeId);
    if (seen || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => OnboardingDialog(
        storeId: storeId,
        storeName: storeName,
        onFinished: () {
          if (Navigator.of(ctx).canPop()) {
            Navigator.of(ctx).pop();
          }
        },
      ),
    );
  }

  @override
  ConsumerState<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends ConsumerState<OnboardingDialog> {
  bool _saving = false;

  Future<void> _markSeenAndClose() async {
    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).markOnboardingSeen(widget.storeId);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        widget.onFinished?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: SerratedReceiptCard(
            showFooter: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                        border: Border.all(color: colors.accent),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.verified_outlined,
                        color: colors.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Masa Uji Coba 7 Hari Aktif',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.storeName,
                            style: theme.textTheme.bodySmall?.copyWith(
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
                _TrialFeatureLine(
                  icon: Icons.point_of_sale_outlined,
                  text:
                      'Akses penuh kasir POS, transaksi offline SQLite, manajemen stok, dan cetak struk Bluetooth.',
                ),
                const SizedBox(height: 10),
                _TrialFeatureLine(
                  icon: Icons.devices_outlined,
                  text:
                      'Sinkronisasi real-time antar perangkat tablet dan HP untuk kasir, manager, dan owner.',
                ),
                const SizedBox(height: 10),
                _TrialFeatureLine(
                  icon: Icons.qr_code_2_rounded,
                  text:
                      'Setelah masa uji coba selesai, pilih paket Rp45.000/minggu atau Rp150.000/bulan (Hemat 22%) via DOKU QRIS.',
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  key: const Key('onboarding_continue_btn'),
                  onPressed: _saving ? null : _markSeenAndClose,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  child: const Text('Mulai Pakai BobKasir'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrialFeatureLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TrialFeatureLine({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.text,
                  height: 1.4,
                ),
          ),
        ),
      ],
    );
  }
}
