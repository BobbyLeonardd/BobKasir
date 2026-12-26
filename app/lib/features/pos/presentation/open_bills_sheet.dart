import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/printer_service.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/utils/money.dart';
import '../../shared/widgets/state_views.dart';
import '../state/pos_controller.dart';

class OpenBillsSheet extends ConsumerWidget {
  final bool enableTablesOrderType;
  final bool enableKitchenReceipt;
  final String timezone;
  final Future<void> Function(String orderId) onLoadOpenBill;
  final Future<void> Function(String orderId) onPrintKitchen;

  const OpenBillsSheet({
    super.key,
    required this.enableTablesOrderType,
    required this.enableKitchenReceipt,
    required this.timezone,
    required this.onLoadOpenBill,
    required this.onPrintKitchen,
  });

  static Future<void> show(
    BuildContext context, {
    required bool enableTablesOrderType,
    required bool enableKitchenReceipt,
    required String timezone,
    required Future<void> Function(String orderId) onLoadOpenBill,
    required Future<void> Function(String orderId) onPrintKitchen,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OpenBillsSheet(
        enableTablesOrderType: enableTablesOrderType,
        enableKitchenReceipt: enableKitchenReceipt,
        timezone: timezone,
        onLoadOpenBill: onLoadOpenBill,
        onPrintKitchen: onPrintKitchen,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final openBillsAsync = ref.watch(posOpenBillsStreamProvider);

    return SafeArea(
      child: Container(
        key: const Key('open_bills_sheet'),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(BobKasirRadii.card),
          ),
          border: Border.all(color: colors.border, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Bill Terbuka (Open Bill)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(color: colors.divider, height: 1),
            Flexible(
              child: openBillsAsync.when(
                loading: () => const LoadingStateView(
                  message: 'Memuat daftar bill terbuka...',
                ),
                error: (err, _) => ErrorStateView(
                  message: 'Gagal memuat bill terbuka: $err',
                ),
                data: (bills) {
                  if (bills.isEmpty) {
                    return const EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada bill terbuka',
                      message:
                          'Simpan pesanan dengan tombol Simpan Bill untuk melanjutkannya nanti.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    shrinkWrap: true,
                    itemCount: bills.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = bills[index];
                      final metaParts = <String>[
                        EscPosReceiptFormatter.formatStoreDateTime(
                          order.createdAt,
                          timezone,
                        ),
                        if (enableTablesOrderType &&
                            order.orderType != null &&
                            order.orderType!.isNotEmpty)
                          EscPosReceiptFormatter.orderTypeLabel(order.orderType),
                        if (enableTablesOrderType &&
                            order.tableNumber != null &&
                            order.tableNumber!.trim().isNotEmpty)
                          'Meja ${order.tableNumber!.trim()}',
                        if (order.customerName != null &&
                            order.customerName!.trim().isNotEmpty)
                          order.customerName!.trim(),
                      ];

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BobKasirRadii.cardRadius,
                          border: Border.all(color: colors.border, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    order.receiptNumber,
                                    style: BobKasirTextStyles.tabular(
                                      theme.textTheme.titleSmall?.copyWith(
                                        color: colors.text,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceAlt,
                                    borderRadius: BobKasirRadii.badgeRadius,
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Text(
                                    order.kitchenPrintedAt != null
                                        ? 'Sudah Cetak Dapur'
                                        : 'Bill Terbuka',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.text,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              metaParts.join(' · '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  formatRupiah(order.totalAmount),
                                  style: BobKasirTextStyles.tabular(
                                    theme.textTheme.titleMedium?.copyWith(
                                      color: colors.text,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (enableKitchenReceipt)
                                      OutlinedButton(
                                        key: Key(
                                          'open_bill_kitchen_${order.id}',
                                        ),
                                        onPressed: () async {
                                          await onPrintKitchen(order.id);
                                        },
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(48, 48),
                                        ),
                                        child: const Text('Cetak Dapur'),
                                      ),
                                    ElevatedButton(
                                      key: Key('open_bill_load_${order.id}'),
                                      onPressed: () async {
                                        await onLoadOpenBill(order.id);
                                        if (context.mounted) {
                                          Navigator.of(context).pop();
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                      ),
                                      child: const Text('Buka ke Kasir'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
