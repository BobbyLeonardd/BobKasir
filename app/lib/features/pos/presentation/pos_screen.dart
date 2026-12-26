import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/platform/barcode_service.dart';
import '../../../core/platform/printer_service.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/theme/bobkasir_theme.dart';
import '../../../core/theme/receipt_motif.dart';
import '../../../core/utils/money.dart';
import '../../shared/widgets/numpad_kasir.dart';
import '../../shared/widgets/pin_pad_modal.dart';
import '../../shared/widgets/state_views.dart';
import '../../subscription/presentation/subscription_banners.dart';
import '../../subscription/state/subscription_controller.dart';
import '../state/pos_controller.dart';
import 'cart_receipt_panel.dart';
import 'open_bills_sheet.dart';
import 'product_grid.dart';
import 'variant_item_modal.dart';

typedef PosPaymentSheetBuilder = Widget Function(
  BuildContext context,
  PosCartState cart,
  PosController controller,
);

class PosScreen extends ConsumerStatefulWidget {
  final PosPaymentSheetBuilder? paymentSheetBuilder;

  const PosScreen({
    super.key,
    this.paymentSheetBuilder,
  });

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<String>? _hidSub;
  String _openingCashRaw = '';
  final TextEditingController _shiftNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    final barcodeSvc = ref.read(barcodeServiceProvider);
    _hidSub = barcodeSvc.hidBarcodes.listen(_onBarcodeDetected);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _hidSub?.cancel();
    _searchController.dispose();
    _shiftNotesController.dispose();
    super.dispose();
  }

  bool _onHardwareKey(KeyEvent event) {
    if (!mounted) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    ref.read(barcodeServiceProvider).handleKeyEvent(event);
    return false;
  }

  Future<void> _onBarcodeDetected(String code) async {
    if (!mounted) return;
    final clean = code.trim();
    if (clean.isEmpty) return;

    if (_searchController.text.trim() == clean) {
      _searchController.clear();
      ref.read(posControllerProvider.notifier).setSearchQuery('');
    }

    final controller = ref.read(posControllerProvider.notifier);
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      _showFeedback('Buka shift kasir terlebih dahulu sebelum scan barcode.');
      return;
    }

    final product = await ref.read(appDatabaseProvider).findProductByBarcode(clean);
    if (!mounted) return;
    if (product == null) {
      controller.showError('Produk dengan kode "$clean" tidak ditemukan.');
      return;
    }

    await _handleProductSelection(product, fromBarcode: true);
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleProductSelection(
    Product product, {
    bool fromBarcode = false,
  }) async {
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      _showFeedback('Buka shift kasir terlebih dahulu sebelum menambah item.');
      return;
    }

    final groups = await ref
        .read(appDatabaseProvider)
        .getVariantGroups(productId: product.id);
    if (!mounted) return;

    final controller = ref.read(posControllerProvider.notifier);
    final needsModal =
        groups.isNotEmpty || product.allowDecimalQty || product.isOpenPrice;

    if (!needsModal) {
      final ok = await controller.addProductToCart(product: product, qty: 1.0);
      if (ok && fromBarcode) {
        controller.showInfo('${product.name} (+1) ditambahkan.');
      }
      return;
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
    final isKasir = role != 'owner' && role != 'manager';

    final result = await VariantItemModal.show(
      context,
      product: product,
      variantGroups: groups,
      cashierMaxDiscountPct: settings?.cashierMaxDiscountPct ?? 10.0,
      isKasir: isKasir,
      verifySupervisorPin: controller.verifySupervisorPin,
    );
    if (result == null || !mounted) return;

    await controller.addProductToCart(
      product: product,
      qty: result.qty,
      customUnitPrice: result.customUnitPrice,
      selectedOptions: result.selectedOptions,
      discountType: result.discountType,
      discountValue: result.discountValue,
      notes: result.notes,
      approvalToken: result.approvalToken,
      approvedOffline: result.approvedOffline,
    );
  }

  Future<void> _openCameraScanner() async {
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      _showFeedback('Buka shift kasir terlebih dahulu sebelum scan barcode.');
      return;
    }

    final barcodeSvc = ref.read(barcodeServiceProvider);
    final scanned = await showDialog<String>(
      context: context,
      builder: (ctx) => _CameraScannerDialog(barcodeService: barcodeSvc),
    );
    if (scanned != null && scanned.trim().isNotEmpty && mounted) {
      await _onBarcodeDetected(scanned);
    }
  }

  Future<void> _handleVoidSavedLine(PosCartLine line) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _VoidReasonDialog(line: line),
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
    final controller = ref.read(posControllerProvider.notifier);

    if (role == 'owner' || role == 'manager') {
      final err = await controller.voidSavedOpenBillItem(
        itemId: line.lineId,
        reason: reason,
      );
      if (err != null && mounted) {
        _showFeedback(err);
      }
      return;
    }

    await PinPadModal.show(
      context,
      title: 'Otorisasi Void Item',
      subtitle:
          'Masukkan PIN Manager atau Owner untuk membatalkan ${line.productName}.',
      onVerify: (pin) => controller.voidSavedOpenBillItem(
        itemId: line.lineId,
        reason: reason,
        supervisorPin: pin,
      ),
    );
  }

  Future<void> _openOpenBillsSheet() async {
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final controller = ref.read(posControllerProvider.notifier);
    await OpenBillsSheet.show(
      context,
      enableTablesOrderType: settings?.enableTablesOrderType ?? true,
      enableKitchenReceipt: settings?.enableKitchenReceipt ?? true,
      timezone: settings?.timezone ?? 'Asia/Jakarta',
      onLoadOpenBill: controller.loadOpenBill,
      onPrintKitchen: (orderId) => controller.printKitchenForOrderId(orderId),
    );
  }

  Future<void> _openMobileReceiptSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Consumer(
        builder: (context, modalRef, _) {
          final colors = Theme.of(context).extension<BobKasirColors>() ??
              BobKasirColors.light;
          final cart = modalRef.watch(posControllerProvider);
          final controller = modalRef.read(posControllerProvider.notifier);
          final session =
              modalRef.watch(activeSessionStreamProvider).asData?.value;
          final settings =
              modalRef.watch(storeSettingsStreamProvider).asData?.value;
          final activeShift =
              modalRef.watch(activeShiftStreamProvider).asData?.value;
          final openBillsCount =
              modalRef.watch(posOpenBillsStreamProvider).asData?.value.length ??
                  0;
          final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
          final isKasir = role != 'owner' && role != 'manager';

          return SafeArea(
            child: Container(
              key: const Key('pos_mobile_receipt_sheet'),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.88,
              ),
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(BobKasirRadii.card),
                ),
                border: Border.all(color: colors.border, width: 1.5),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  12,
                  12,
                  12,
                  12 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: CartReceiptPanel(
                  cart: cart,
                  hasOpenShift: activeShift != null,
                  enableTablesOrderType:
                      settings?.enableTablesOrderType ?? true,
                  enableKitchenReceipt:
                      settings?.enableKitchenReceipt ?? true,
                  openBillsCount: openBillsCount,
                  cashierMaxDiscountPct:
                      settings?.cashierMaxDiscountPct ?? 10.0,
                  isKasir: isKasir,
                  isModalSheet: true,
                  onOrderTypeChanged: controller.setOrderType,
                  onTableNumberChanged: controller.setTableNumber,
                  onCustomerNameChanged: controller.setCustomerName,
                  onOrderNotesChanged: controller.setOrderNotes,
                  onUpdateLineQty: controller.updateDraftLineQty,
                  onRemoveLine: controller.removeDraftLine,
                  onVoidSavedLine: _handleVoidSavedLine,
                  onVerifySupervisorPin: controller.verifySupervisorPin,
                  onApplyDiscount: controller.applyOrderDiscount,
                  onOpenBillsTap: () async {
                    Navigator.of(sheetCtx).pop();
                    await _openOpenBillsSheet();
                  },
                  onNewBillTap: controller.startNewBill,
                  onSaveOpenBillTap: () async {
                    await controller.saveOpenBill();
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  },
                  onPrintKitchenTap: controller.printKitchenForCurrentCart,
                  onPayTap: () async {
                    Navigator.of(sheetCtx).pop();
                    await _openCheckoutSheet();
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCheckoutSheet() async {
    final cart = ref.read(posControllerProvider);
    final controller = ref.read(posControllerProvider.notifier);
    if (ref.read(activeShiftStreamProvider).asData?.value == null) {
      _showFeedback('Buka shift kasir terlebih dahulu sebelum membayar.');
      return;
    }
    if (!cart.hasActiveItems) return;

    if (widget.paymentSheetBuilder != null) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => widget.paymentSheetBuilder!(ctx, cart, controller),
      );
      return;
    }

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final enableKitchen = settings?.enableKitchenReceipt ?? true;
    final enableTables = settings?.enableTablesOrderType ?? true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final colors = Theme.of(sheetCtx).extension<BobKasirColors>() ??
            BobKasirColors.light;
        final theme = Theme.of(sheetCtx);
        final totals = cart.totals;

        return SafeArea(
          child: Container(
            key: const Key('pos_checkout_summary_sheet'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(BobKasirRadii.card),
              ),
              border: Border.all(color: colors.border, width: 1.5),
            ),
            child: SingleChildScrollView(
              child: SerratedReceiptCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ringkasan Pembayaran',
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
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    if (enableTables) ...[
                      Text(
                        '${EscPosReceiptFormatter.orderTypeLabel(cart.orderType)}${cart.tableNumber.trim().isNotEmpty ? ' · Meja ${cart.tableNumber.trim()}' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Divider(color: colors.divider, height: 1),
                    const SizedBox(height: 8),
                    for (final line in cart.activeLines) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${EscPosReceiptFormatter.formatQty(line.qty)} ${line.unit} ${line.productName}',
                              style: BobKasirTextStyles.tabular(
                                theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            formatRupiah(line.lineTotal),
                            style: BobKasirTextStyles.tabular(
                              theme.textTheme.bodyMedium?.copyWith(
                                color: colors.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    const SizedBox(height: 8),
                    Divider(color: colors.divider, height: 1),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Tagihan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(totals.amountDue),
                          style: BobKasirTextStyles.tabular(
                            theme.textTheme.titleLarge?.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            await controller.saveOpenBill();
                            if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          child: const Text('Simpan Bill'),
                        ),
                        if (enableKitchen)
                          OutlinedButton(
                            onPressed: () async {
                              await controller.printKitchenForCurrentCart();
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            child: const Text('Cetak Dapur'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      key: const Key('pos_checkout_confirm_cash_btn'),
                      onPressed: () async {
                        final ok = await controller.completeQuickCashCheckout();
                        if (ok && sheetCtx.mounted) {
                          Navigator.of(sheetCtx).pop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 52),
                      ),
                      child: Text(
                        'Bayar Tunai Pas · ${formatRupiah(totals.amountDue)}',
                        style: BobKasirTextStyles.tabular(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subGuard = ref.watch(subscriptionGuardProvider);
    if (subGuard.isLocked) {
      return const SubscriptionLockedView();
    }

    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final activeShiftAsync = ref.watch(activeShiftStreamProvider);
    final session = ref.watch(activeSessionStreamProvider).asData?.value;
    final settings = ref.watch(storeSettingsStreamProvider).asData?.value;
    final categoriesAsync = ref.watch(posCategoriesStreamProvider);
    final productsAsync = ref.watch(posAllProductsStreamProvider);
    final openBillsCount =
        ref.watch(posOpenBillsStreamProvider).asData?.value.length ?? 0;
    final cart = ref.watch(posControllerProvider);
    final controller = ref.read(posControllerProvider.notifier);

    if (activeShiftAsync.isLoading && !activeShiftAsync.hasValue) {
      return const LoadingStateView(message: 'Memeriksa status shift kasir...');
    }

    if (activeShiftAsync.hasError) {
      return ErrorStateView(
        message: 'Gagal memeriksa status shift: ${activeShiftAsync.error}',
        onRetry: () => ref.invalidate(activeShiftStreamProvider),
      );
    }

    final activeShift = activeShiftAsync.asData?.value;
    if (activeShift == null) {
      return _buildOpenShiftGate(context, colors, cart, controller);
    }

    final enableTables = settings?.enableTablesOrderType ?? true;
    final enableKitchen = settings?.enableKitchenReceipt ?? true;
    final lowStockThreshold = settings?.lowStockThreshold ?? 5.0;
    final cashierMaxDiscountPct = settings?.cashierMaxDiscountPct ?? 10.0;
    final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
    final isKasir = role != 'owner' && role != 'manager';

    final allProducts = productsAsync.asData?.value ?? const <Product>[];
    final queryLower = cart.searchQuery.trim().toLowerCase();
    final filteredProducts = allProducts.where((p) {
      if (p.status == 'archived') return false;
      if (cart.selectedCategoryId != null &&
          p.categoryId != cart.selectedCategoryId) {
        return false;
      }
      if (queryLower.isNotEmpty) {
        final nameMatch = p.name.toLowerCase().contains(queryLower);
        final skuMatch = (p.sku ?? '').toLowerCase().contains(queryLower);
        if (!nameMatch && !skuMatch) return false;
      }
      return true;
    }).toList();

    final categories = categoriesAsync.asData?.value ?? const <Category>[];

    return Container(
      key: const Key('page_pos'),
      color: colors.bg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isPhone = width < 600.0;
          final isWide = width > 960.0;
          final rightPanelWidth = isWide ? 390.0 : 320.0;
          final catalogWidth =
              isPhone ? width : (width - rightPanelWidth - 28.0);
          final crossAxisCount = isPhone
              ? 2
              : isWide
                  ? (catalogWidth >= 680.0 ? 4 : 3)
                  : (catalogWidth >= 480.0 ? 3 : 2);

          final catalogSection = Padding(
            padding: EdgeInsets.fromLTRB(
              isPhone ? 12 : 16,
              12,
              isPhone ? 12 : 8,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (cart.errorMessage != null || cart.infoMessage != null) ...[
                  _PosFeedbackBanner(
                    message: cart.errorMessage ?? cart.infoMessage!,
                    isError: cart.errorMessage != null,
                    colors: colors,
                    onDismiss: controller.clearMessages,
                  ),
                  const SizedBox(height: 8),
                ],
                _CatalogToolbar(
                  searchController: _searchController,
                  hasQuery: cart.searchQuery.isNotEmpty,
                  showOpenBillsButton: isPhone,
                  openBillsCount: openBillsCount,
                  onSearchChanged: controller.setSearchQuery,
                  onClearSearch: () {
                    _searchController.clear();
                    controller.setSearchQuery('');
                  },
                  onScanBarcodeTap: _openCameraScanner,
                  onOpenBillsTap: _openOpenBillsSheet,
                ),
                const SizedBox(height: 10),
                _CategoryChipsRow(
                  categories: categories,
                  selectedCategoryId: cart.selectedCategoryId,
                  onSelected: controller.setCategoryFilter,
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: PosProductGrid(
                    products: filteredProducts,
                    isLoading:
                        productsAsync.isLoading && !productsAsync.hasValue,
                    errorMessage: productsAsync.hasError
                        ? 'Gagal memuat katalog: ${productsAsync.error}'
                        : null,
                    hasActiveFilter: cart.selectedCategoryId != null ||
                        cart.searchQuery.trim().isNotEmpty,
                    enabled: true,
                    crossAxisCount: crossAxisCount,
                    lowStockThreshold: lowStockThreshold,
                    onProductTap: _handleProductSelection,
                    onClearFilter: () {
                      _searchController.clear();
                      controller.clearCatalogFilters();
                    },
                    onRetrySync: () => ref.read(syncEngineProvider).syncNow(),
                  ),
                ),
              ],
            ),
          );

          if (isPhone) {
            return Column(
              children: [
                Expanded(child: catalogSection),
                MobileCompactReceiptBar(
                  cart: cart,
                  hasOpenShift: true,
                  onDetailsTap: _openMobileReceiptSheet,
                  onPayTap: _openCheckoutSheet,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: catalogSection),
              Container(
                width: rightPanelWidth,
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
                child: CartReceiptPanel(
                  cart: cart,
                  hasOpenShift: true,
                  enableTablesOrderType: enableTables,
                  enableKitchenReceipt: enableKitchen,
                  openBillsCount: openBillsCount,
                  cashierMaxDiscountPct: cashierMaxDiscountPct,
                  isKasir: isKasir,
                  onOrderTypeChanged: controller.setOrderType,
                  onTableNumberChanged: controller.setTableNumber,
                  onCustomerNameChanged: controller.setCustomerName,
                  onOrderNotesChanged: controller.setOrderNotes,
                  onUpdateLineQty: controller.updateDraftLineQty,
                  onRemoveLine: controller.removeDraftLine,
                  onVoidSavedLine: _handleVoidSavedLine,
                  onVerifySupervisorPin: controller.verifySupervisorPin,
                  onApplyDiscount: controller.applyOrderDiscount,
                  onOpenBillsTap: _openOpenBillsSheet,
                  onNewBillTap: controller.startNewBill,
                  onSaveOpenBillTap: () => controller.saveOpenBill(),
                  onPrintKitchenTap: controller.printKitchenForCurrentCart,
                  onPayTap: _openCheckoutSheet,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOpenShiftGate(
    BuildContext context,
    BobKasirColors colors,
    PosCartState cart,
    PosController controller,
  ) {
    final theme = Theme.of(context);
    final openingCash = int.tryParse(_openingCashRaw) ?? 0;

    return Container(
      key: const Key('page_pos'),
      color: colors.bg,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SerratedReceiptCard(
              key: const Key('pos_open_shift_card'),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BobKasirRadii.badgeRadius,
                          border: Border.all(color: colors.warning),
                        ),
                        child: Icon(
                          Icons.point_of_sale_outlined,
                          color: colors.warning,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Buka Shift Kasir',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Masukkan modal awal laci kasir sebelum menambah produk atau memproses pembayaran.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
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
                            'Modal Awal Laci',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              formatRupiah(openingCash),
                              key: const Key('pos_open_shift_cash_display'),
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
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _shiftNotesController,
                    maxLength: 200,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Shift (Opsional)',
                      hintText: 'Contoh: Shift pagi kasir depan',
                      counterText: '',
                      isDense: true,
                    ),
                  ),
                  if (cart.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      cart.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  NumpadKasir(
                    value: _openingCashRaw,
                    supportsDecimal: false,
                    showQuickCash: false,
                    enabled: !cart.isSubmitting,
                    onChanged: (next) => setState(() => _openingCashRaw = next),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    key: const Key('pos_open_shift_submit_btn'),
                    onPressed: cart.isSubmitting
                        ? null
                        : () => controller.openShift(
                              openingCash: openingCash,
                              notes: _shiftNotesController.text,
                            ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 52),
                    ),
                    child: cart.isSubmitting
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onAccent,
                            ),
                          )
                        : const Text('Buka Shift'),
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

class _CatalogToolbar extends StatelessWidget {
  final TextEditingController searchController;
  final bool hasQuery;
  final bool showOpenBillsButton;
  final int openBillsCount;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onScanBarcodeTap;
  final VoidCallback onOpenBillsTap;

  const _CatalogToolbar({
    required this.searchController,
    required this.hasQuery,
    required this.showOpenBillsButton,
    required this.openBillsCount,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onScanBarcodeTap,
    required this.onOpenBillsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200, maxWidth: 420),
          child: TextField(
            key: const Key('pos_search_input'),
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              labelText: 'Cari produk atau SKU',
              hintText: 'Ketik nama produk atau barcode...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: hasQuery
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close),
                    )
                  : null,
              isDense: true,
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const Key('pos_scan_barcode_btn'),
          onPressed: onScanBarcodeTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.qr_code_scanner_outlined, size: 19),
          label: const Text('Scan Barcode'),
        ),
        if (showOpenBillsButton)
          OutlinedButton(
            key: const Key('pos_open_bills_btn'),
            onPressed: onOpenBillsTap,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(
              'Bill Terbuka ($openBillsCount)',
              style: BobKasirTextStyles.tabular(),
            ),
          ),
      ],
    );
  }
}

class _CategoryChipsRow extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  const _CategoryChipsRow({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CategoryChip(
            label: 'Semua',
            selected: selectedCategoryId == null,
            colors: colors,
            onTap: () => onSelected(null),
          ),
          for (final cat in categories) ...[
            const SizedBox(width: 8),
            _CategoryChip(
              label: cat.name,
              selected: selectedCategoryId == cat.id,
              colors: colors,
              onTap: () => onSelected(cat.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final BobKasirColors colors;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        backgroundColor: selected ? colors.text : colors.surface,
        foregroundColor: selected ? colors.surface : colors.text,
        side: BorderSide(color: selected ? colors.text : colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.buttonRadius,
        ),
      ),
      child: Text(label),
    );
  }
}

class _PosFeedbackBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final BobKasirColors colors;
  final VoidCallback onDismiss;

  const _PosFeedbackBanner({
    required this.message,
    required this.isError,
    required this.colors,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isError ? colors.danger : colors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BobKasirRadii.buttonRadius,
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 18,
            color: borderColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          IconButton(
            tooltip: 'Tutup pesan',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onDismiss,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}

class _VoidReasonDialog extends StatefulWidget {
  final PosCartLine line;

  const _VoidReasonDialog({required this.line});

  @override
  State<_VoidReasonDialog> createState() => _VoidReasonDialogState();
}

class _VoidReasonDialogState extends State<_VoidReasonDialog> {
  final TextEditingController _reasonController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _confirm() {
    final clean = _reasonController.text.trim();
    if (clean.isEmpty) {
      setState(() => _errorText = 'Alasan pembatalan wajib diisi.');
      return;
    }
    Navigator.of(context).pop(clean);
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;
    final theme = Theme.of(context);

    return Dialog(
      key: const Key('pos_void_reason_dialog'),
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.danger, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Void Item Open Bill',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${EscPosReceiptFormatter.formatQty(widget.line.qty)} ${widget.line.unit} ${widget.line.productName} (${formatRupiah(widget.line.lineTotal)})',
                style: BobKasirTextStyles.tabular(
                  theme.textTheme.bodyMedium?.copyWith(
                    color: colors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in const [
                    'Salah input kasir',
                    'Tamu batal pesan',
                    'Bahan habis di dapur',
                  ])
                    OutlinedButton(
                      onPressed: () {
                        _reasonController.text = preset;
                        setState(() => _errorText = null);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(preset),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('pos_void_reason_input'),
                controller: _reasonController,
                maxLength: 200,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Alasan Pembatalan (Wajib)',
                  hintText: 'Tulis alasan mengapa item dibatalkan...',
                  errorText: _errorText,
                ),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('pos_void_reason_confirm_btn'),
                      onPressed: _confirm,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: colors.danger,
                        foregroundColor: colors.onDanger,
                      ),
                      child: const Text('Konfirmasi Void'),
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

class _CameraScannerDialog extends StatefulWidget {
  final BarcodeService barcodeService;

  const _CameraScannerDialog({required this.barcodeService});

  @override
  State<_CameraScannerDialog> createState() => _CameraScannerDialogState();
}

class _CameraScannerDialogState extends State<_CameraScannerDialog> {
  late final MobileScannerController _scannerController;
  final TextEditingController _manualSkuController = TextEditingController();
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _scannerController = widget.barcodeService.createCameraController();
  }

  @override
  void dispose() {
    _manualSkuController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _completeWithCode(String code) {
    if (_handled) return;
    final clean = code.trim();
    if (clean.isEmpty) return;
    _handled = true;
    Navigator.of(context).pop(clean);
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<BobKasirColors>() ?? BobKasirColors.light;

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BobKasirRadii.cardRadius,
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Scan Barcode Produk',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                    onPressed: () => Navigator.of(context).pop(null),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BobKasirRadii.cardRadius,
                child: SizedBox(
                  height: 220,
                  child: MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      final val =
                          widget.barcodeService.extractFirstValue(capture);
                      if (val != null) {
                        _completeWithCode(val);
                      }
                    },
                    errorBuilder: (_, error) => Container(
                      color: colors.surfaceAlt,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Kamera belum tersedia (${error.errorCode.name}). Ketik kode barcode di bawah ini.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('pos_manual_barcode_input'),
                      controller: _manualSkuController,
                      decoration: const InputDecoration(
                        labelText: 'Atau ketik kode barcode / SKU',
                        isDense: true,
                      ),
                      onSubmitted: _completeWithCode,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const Key('pos_manual_barcode_submit_btn'),
                    onPressed: () =>
                        _completeWithCode(_manualSkuController.text),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Cari'),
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
