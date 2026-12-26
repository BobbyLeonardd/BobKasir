import 'package:flutter/material.dart';

import '../../../core/platform/printer_service.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../../../core/utils/money.dart';
import '../../shared/widgets/numpad_kasir.dart';
import '../../shared/widgets/pin_pad_modal.dart';
import '../state/pos_controller.dart';

class CartReceiptPanel extends StatefulWidget {
  final PosCartState cart;
  final bool hasOpenShift;
  final bool enableTablesOrderType;
  final bool enableKitchenReceipt;
  final int openBillsCount;
  final double cashierMaxDiscountPct;
  final bool isKasir;
  final bool isModalSheet;
  final ValueChanged<String> onOrderTypeChanged;
  final ValueChanged<String> onTableNumberChanged;
  final ValueChanged<String> onCustomerNameChanged;
  final ValueChanged<String> onOrderNotesChanged;
  final void Function(String lineId, double nextQty) onUpdateLineQty;
  final ValueChanged<String> onRemoveLine;
  final Future<void> Function(PosCartLine line) onVoidSavedLine;
  final Future<SupervisorPinCheckResult> Function({
    required String pin,
    required String action,
  }) onVerifySupervisorPin;
  final void Function({
    String? discountType,
    int discountValue,
    String? approvalToken,
    bool approvedOffline,
  }) onApplyDiscount;
  final VoidCallback onOpenBillsTap;
  final VoidCallback onNewBillTap;
  final VoidCallback onSaveOpenBillTap;
  final VoidCallback onPrintKitchenTap;
  final VoidCallback onPayTap;

  const CartReceiptPanel({
    super.key,
    required this.cart,
    required this.hasOpenShift,
    required this.enableTablesOrderType,
    required this.enableKitchenReceipt,
    required this.openBillsCount,
    required this.cashierMaxDiscountPct,
    required this.isKasir,
    this.isModalSheet = false,
    required this.onOrderTypeChanged,
    required this.onTableNumberChanged,
    required this.onCustomerNameChanged,
    required this.onOrderNotesChanged,
    required this.onUpdateLineQty,
    required this.onRemoveLine,
    required this.onVoidSavedLine,
    required this.onVerifySupervisorPin,
    required this.onApplyDiscount,
    required this.onOpenBillsTap,
    required this.onNewBillTap,
    required this.onSaveOpenBillTap,
    required this.onPrintKitchenTap,
    required this.onPayTap,
  });

  @override
  State<CartReceiptPanel> createState() => _CartReceiptPanelState();
}

class _CartReceiptPanelState extends State<CartReceiptPanel> {
  late final TextEditingController _tableController;
  late final TextEditingController _customerController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _tableController = TextEditingController(text: widget.cart.tableNumber);
    _customerController = TextEditingController(text: widget.cart.customerName);
    _notesController = TextEditingController(text: widget.cart.notes);
  }

  @override
  void didUpdateWidget(covariant CartReceiptPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tableController.text != widget.cart.tableNumber) {
      _tableController.text = widget.cart.tableNumber;
    }
    if (_customerController.text != widget.cart.customerName) {
      _customerController.text = widget.cart.customerName;
    }
    if (_notesController.text != widget.cart.notes) {
      _notesController.text = widget.cart.notes;
    }
  }

  @override
  void dispose() {
    _tableController.dispose();
    _customerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _openDiscountDialog() async {
    final result = await showDialog<_DiscountDialogResult>(
      context: context,
      builder: (_) => _PosDiscountDialog(
        initialType: widget.cart.discountType,
        initialValue: widget.cart.discountValue,
        subtotal: widget.cart.totals.subtotal,
        cashierMaxDiscountPct: widget.cashierMaxDiscountPct,
        isKasir: widget.isKasir,
        verifySupervisorPin: widget.onVerifySupervisorPin,
      ),
    );
    if (result == null) return;
    widget.onApplyDiscount(
      discountType: result.discountType,
      discountValue: result.discountValue,
      approvalToken: result.approvalToken,
      approvedOffline: result.approvedOffline,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final cart = widget.cart;
    final totals = cart.totals;
    final canAct = widget.hasOpenShift && cart.hasActiveItems && !cart.isSubmitting;

    final bodyContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  cart.isOpenBillLoaded ? 'Open Bill Aktif' : 'Struk Aktif',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (cart.activeOpenBillReceiptNumber != null)
                  Text(
                    cart.activeOpenBillReceiptNumber!,
                    style: BobKasirTextStyles.tabular(
                      theme.textTheme.bodySmall?.copyWith(
                        color: colors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: const Key('pos_open_bills_btn'),
                  onPressed: widget.onOpenBillsTap,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Text(
                    'Bill Terbuka (${widget.openBillsCount})',
                    style: BobKasirTextStyles.tabular(),
                  ),
                ),
                if (cart.isOpenBillLoaded || cart.lines.isNotEmpty)
                  OutlinedButton(
                    key: const Key('pos_new_bill_btn'),
                    onPressed: widget.onNewBillTap,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Baru'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (widget.enableTablesOrderType) ...[
          Wrap(
            key: const Key('pos_order_type_selector'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in const [
                ('dine_in', 'Makan di Tempat'),
                ('takeaway', 'Bungkus'),
                ('delivery', 'Delivery'),
                ('reguler', 'Reguler'),
              ])
                OutlinedButton(
                  key: Key('pos_order_type_${entry.$1}'),
                  onPressed: () => widget.onOrderTypeChanged(entry.$1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: cart.orderType == entry.$1
                        ? colors.text
                        : colors.surface,
                    foregroundColor: cart.orderType == entry.$1
                        ? colors.surface
                        : colors.text,
                    side: BorderSide(
                      color: cart.orderType == entry.$1
                          ? colors.text
                          : colors.border,
                    ),
                  ),
                  child: Text(entry.$2),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            if (widget.enableTablesOrderType) ...[
              Expanded(
                child: TextField(
                  key: const Key('pos_table_number_input'),
                  controller: _tableController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Meja',
                    hintText: 'Contoh: 04',
                    isDense: true,
                  ),
                  onChanged: widget.onTableNumberChanged,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              flex: widget.enableTablesOrderType ? 2 : 1,
              child: TextField(
                key: const Key('pos_customer_name_input'),
                controller: _customerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Customer (Opsional)',
                  hintText: 'Contoh: Budi',
                  isDense: true,
                ),
                onChanged: widget.onCustomerNameChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Divider(color: colors.divider, height: 1),
        const SizedBox(height: 8),
        if (cart.lines.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 28,
                  color: colors.muted,
                ),
                const SizedBox(height: 6),
                Text(
                  'Keranjang masih kosong',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ketuk produk di katalog atau scan barcode untuk memulai.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cart.lines.length,
            separatorBuilder: (_, _) => Divider(color: colors.divider, height: 1),
            itemBuilder: (_, idx) => _buildCartLineRow(
              context,
              colors,
              cart.lines[idx],
            ),
          ),
        const SizedBox(height: 8),
        Divider(color: colors.divider, height: 1),
        const SizedBox(height: 10),
        _SummaryRow(
          label: 'Subtotal (${cart.formattedItemCount} item)',
          value: formatRupiah(totals.subtotal),
          colors: colors,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Diskon',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                  OutlinedButton(
                    key: const Key('pos_discount_btn'),
                    onPressed: widget.hasOpenShift && cart.hasActiveItems
                        ? _openDiscountDialog
                        : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Text(
                      totals.discountAmount > 0 ? 'Ubah Diskon' : 'Atur Diskon',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              totals.discountAmount > 0
                  ? '-${formatRupiah(totals.discountAmount)}'
                  : formatRupiah(0),
              style: BobKasirTextStyles.tabular(
                theme.textTheme.bodySmall?.copyWith(
                  color: totals.discountAmount > 0 ? colors.danger : colors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (totals.dpDeduction > 0) ...[
          const SizedBox(height: 4),
          _SummaryRow(
            label: 'Potongan DP',
            value: '-${formatRupiah(totals.dpDeduction)}',
            colors: colors,
          ),
        ],
        if (totals.serviceAmount > 0) ...[
          const SizedBox(height: 4),
          _SummaryRow(
            label: 'Service',
            value: formatRupiah(totals.serviceAmount),
            colors: colors,
          ),
        ],
        if (totals.taxAmount > 0) ...[
          const SizedBox(height: 4),
          _SummaryRow(
            label: totals.taxInclusive ? 'Pajak (Inklusif)' : 'Pajak',
            value: formatRupiah(totals.taxAmount),
            colors: colors,
          ),
        ],
        if (totals.roundingAmount != 0) ...[
          const SizedBox(height: 4),
          _SummaryRow(
            label: 'Pembulatan',
            value: formatRupiah(totals.roundingAmount),
            colors: colors,
          ),
        ],
        const SizedBox(height: 8),
        Divider(color: colors.divider, height: 1),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Total Bayar',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  formatRupiah(totals.amountDue),
                  key: const Key('pos_cart_total_amount'),
                  style: BobKasirTextStyles.tabular(
                    theme.textTheme.titleLarge?.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('pos_save_open_bill_btn'),
                onPressed: canAct ? widget.onSaveOpenBillTap : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Simpan Bill',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (widget.enableKitchenReceipt) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: const Key('pos_print_kitchen_btn'),
                  onPressed: canAct ? widget.onPrintKitchenTap : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Cetak Dapur',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          key: const Key('pos_pay_cta_btn'),
          onPressed: canAct ? widget.onPayTap : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(48, 52),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Bayar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(totals.amountDue),
                style: BobKasirTextStyles.tabular(),
              ),
            ],
          ),
        ),
      ],
    );

    final card = SerratedReceiptCard(
      padding: const EdgeInsets.all(14),
      showFooter: true,
      child: bodyContent,
    );
    if (widget.isModalSheet) return card;
    return SingleChildScrollView(child: card);
  }

  Widget _buildCartLineRow(
    BuildContext context,
    BobKasirColors colors,
    PosCartLine line,
  ) {
    final theme = Theme.of(context);
    final qtyText =
        '${EscPosReceiptFormatter.formatQty(line.qty)} ${line.unit}';

    if (line.isVoided) {
      return Padding(
        key: Key('cart_line_${line.lineId}'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: BobKasirRadii.badgeRadius,
                    border: Border.all(color: colors.danger),
                  ),
                  child: Text(
                    'VOID',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${line.productName} ($qtyText)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.muted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ),
            if (line.voidReason != null && line.voidReason!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Alasan: ${line.voidReason}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.danger,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      key: Key('cart_line_${line.lineId}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          line.productName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (line.isSaved)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceAlt,
                              borderRadius: BobKasirRadii.badgeRadius,
                              border: Border.all(color: colors.border),
                            ),
                            child: Text(
                              'Tersimpan',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$qtyText x ${formatRupiah(line.effectiveUnitPrice)}',
                      style: BobKasirTextStyles.tabular(
                        theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ),
                    if (line.options.isNotEmpty)
                      Text(
                        line.options.map((o) => '+ ${o.optionName}').join(', '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    if (line.discountAmount > 0)
                      Text(
                        'Diskon item: -${formatRupiah(line.discountAmount)}',
                        style: BobKasirTextStyles.tabular(
                          theme.textTheme.bodySmall?.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                    if (line.notes != null && line.notes!.trim().isNotEmpty)
                      Text(
                        'Catatan: ${line.notes}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(line.lineTotal),
                style: BobKasirTextStyles.tabular(
                  theme.textTheme.titleSmall?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                key: Key('cart_line_dec_${line.lineId}'),
                tooltip: line.isSaved
                    ? 'Tidak dapat dikurangi (gunakan Void Item)'
                    : 'Kurangi jumlah',
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: colors.surfaceAlt,
                  shape: RoundedRectangleBorder(
                    borderRadius: BobKasirRadii.buttonRadius,
                    side: BorderSide(color: colors.border),
                  ),
                ),
                onPressed: (!line.isSaved && widget.hasOpenShift)
                    ? () => widget.onUpdateLineQty(
                          line.lineId,
                          roundDecimalQty(line.qty - 1),
                        )
                    : null,
                icon: const Icon(Icons.remove, size: 18),
              ),
              Text(
                EscPosReceiptFormatter.formatQty(line.qty),
                style: BobKasirTextStyles.tabular(
                  theme.textTheme.titleSmall?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: Key('cart_line_inc_${line.lineId}'),
                tooltip: 'Tambah jumlah',
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: colors.surfaceAlt,
                  shape: RoundedRectangleBorder(
                    borderRadius: BobKasirRadii.buttonRadius,
                    side: BorderSide(color: colors.border),
                  ),
                ),
                onPressed: widget.hasOpenShift &&
                        (!line.isSaved || line.productId != null)
                    ? () => widget.onUpdateLineQty(
                          line.lineId,
                          roundDecimalQty(line.qty + 1),
                        )
                    : null,
                icon: const Icon(Icons.add, size: 18),
              ),
              if (line.isSaved)
                OutlinedButton.icon(
                  key: Key('cart_line_void_${line.lineId}'),
                  onPressed: widget.hasOpenShift
                      ? () => widget.onVoidSavedLine(line)
                      : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.danger,
                    side: BorderSide(color: colors.danger, width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: Icon(Icons.block_outlined, size: 17, color: colors.danger),
                  label: const Text('Void Item'),
                )
              else
                IconButton(
                  key: Key('cart_line_remove_${line.lineId}'),
                  tooltip: 'Hapus item',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  style: IconButton.styleFrom(
                    foregroundColor: colors.danger,
                    shape: RoundedRectangleBorder(
                      borderRadius: BobKasirRadii.buttonRadius,
                      side: BorderSide(color: colors.danger),
                    ),
                  ),
                  onPressed: widget.hasOpenShift
                      ? () => widget.onRemoveLine(line.lineId)
                      : null,
                  icon: Icon(Icons.delete_outline, color: colors.danger, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class MobileCompactReceiptBar extends StatelessWidget {
  final PosCartState cart;
  final bool hasOpenShift;
  final VoidCallback onDetailsTap;
  final VoidCallback onPayTap;

  const MobileCompactReceiptBar({
    super.key,
    required this.cart,
    required this.hasOpenShift,
    required this.onDetailsTap,
    required this.onPayTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final canPay = hasOpenShift && cart.hasActiveItems && !cart.isSubmitting;
    final summaryLabel =
        '${cart.formattedItemCount} item · ${formatRupiah(cart.totals.amountDue)}';

    return Container(
      key: const Key('pos_mobile_cart_bar'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.border, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onDetailsTap,
              borderRadius: BobKasirRadii.buttonRadius,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summaryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BobKasirTextStyles.tabular(
                        theme.textTheme.titleSmall?.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      cart.isOpenBillLoaded
                          ? 'Open Bill ${cart.activeOpenBillReceiptNumber ?? ''}'
                          : 'Ketuk untuk rincian struk',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            key: const Key('pos_mobile_details_btn'),
            onPressed: onDetailsTap,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Rincian'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            key: const Key('pos_mobile_pay_btn'),
            onPressed: canPay ? onPayTap : null,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final BobKasirColors colors;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final style = BobKasirTextStyles.tabular(
      Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.text,
            fontWeight: FontWeight.w600,
          ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: colors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: style),
      ],
    );
  }
}

class _DiscountDialogResult {
  final String? discountType;
  final int discountValue;
  final String? approvalToken;
  final bool approvedOffline;

  const _DiscountDialogResult({
    this.discountType,
    this.discountValue = 0,
    this.approvalToken,
    this.approvedOffline = false,
  });
}

class _PosDiscountDialog extends StatefulWidget {
  final String? initialType;
  final int initialValue;
  final int subtotal;
  final double cashierMaxDiscountPct;
  final bool isKasir;
  final Future<SupervisorPinCheckResult> Function({
    required String pin,
    required String action,
  }) verifySupervisorPin;

  const _PosDiscountDialog({
    required this.initialType,
    required this.initialValue,
    required this.subtotal,
    required this.cashierMaxDiscountPct,
    required this.isKasir,
    required this.verifySupervisorPin,
  });

  @override
  State<_PosDiscountDialog> createState() => _PosDiscountDialogState();
}

class _PosDiscountDialogState extends State<_PosDiscountDialog> {
  late String _selectedType;
  late String _rawValue;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? 'nominal';
    _rawValue = widget.initialValue > 0 ? widget.initialValue.toString() : '';
  }

  Future<void> _apply() async {
    final val = int.tryParse(_rawValue) ?? 0;
    if (val <= 0) {
      Navigator.of(context).pop(const _DiscountDialogResult());
      return;
    }

    if (_selectedType == 'percent' && val > 100) {
      setState(() => _errorText = 'Diskon persen maksimal 100%.');
      return;
    }

    String? approvalToken;
    var approvedOffline = false;

    if (widget.isKasir && widget.subtotal > 0) {
      final discAmt = computeDiscount(widget.subtotal, _selectedType, val);
      final pct = (discAmt / widget.subtotal) * 100.0;
      if (pct > widget.cashierMaxDiscountPct + 0.001) {
        SupervisorPinCheckResult? checkResult;
        final verifiedPin = await PinPadModal.show(
          context,
          title: 'Otorisasi Diskon Bill',
          subtitle:
              'Diskon melebihi batas kasir (${widget.cashierMaxDiscountPct.toStringAsFixed(0)}%). Masukkan PIN Manager atau Owner.',
          onVerify: (pin) async {
            final res = await widget.verifySupervisorPin(
              pin: pin,
              action: 'discount_override',
            );
            if (!res.ok) {
              return res.errorMessage ?? 'PIN supervisor tidak valid.';
            }
            checkResult = res;
            return null;
          },
        );
        if (!mounted || verifiedPin == null || checkResult == null) return;
        approvalToken = checkResult!.approvalToken;
        approvedOffline = checkResult!.verifiedOffline;
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop(
      _DiscountDialogResult(
        discountType: _selectedType,
        discountValue: val,
        approvalToken: approvalToken,
        approvedOffline: approvedOffline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);
    final parsedVal = int.tryParse(_rawValue) ?? 0;
    final previewDiscount =
        computeDiscount(widget.subtotal, _selectedType, parsedVal);

    return Dialog(
      key: const Key('pos_discount_dialog'),
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Atur Diskon Bill',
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
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('pos_discount_nominal_chip'),
                      onPressed: () => setState(() {
                        _selectedType = 'nominal';
                        _errorText = null;
                      }),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: _selectedType == 'nominal'
                            ? colors.text
                            : colors.surface,
                        foregroundColor: _selectedType == 'nominal'
                            ? colors.surface
                            : colors.text,
                      ),
                      child: const Text('Nominal (Rp)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('pos_discount_percent_chip'),
                      onPressed: () => setState(() {
                        _selectedType = 'percent';
                        _errorText = null;
                      }),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: _selectedType == 'percent'
                            ? colors.text
                            : colors.surface,
                        foregroundColor: _selectedType == 'percent'
                            ? colors.surface
                            : colors.text,
                      ),
                      child: const Text('Persen (%)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: BobKasirRadii.inputRadius,
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _selectedType == 'percent'
                            ? '$parsedVal%'
                            : formatRupiah(parsedVal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BobKasirTextStyles.tabular(
                          theme.textTheme.titleMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Potongan: -${formatRupiah(previewDiscount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BobKasirTextStyles.tabular(
                          theme.textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              NumpadKasir(
                value: _rawValue,
                supportsDecimal: false,
                showQuickCash: false,
                onChanged: (next) => setState(() {
                  _rawValue = next;
                  _errorText = null;
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context)
                        .pop(const _DiscountDialogResult()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Hapus Diskon'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('pos_discount_apply_btn'),
                      onPressed: _apply,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Terapkan Diskon'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
