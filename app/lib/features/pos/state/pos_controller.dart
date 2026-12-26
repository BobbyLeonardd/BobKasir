import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_error.dart';
import '../../../core/platform/printer_service.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/crypto_offline.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/timezone.dart';
import '../../auth/state/auth_controller.dart';

final posClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final posCategoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(appDatabaseProvider).watchCategories();
});

final posAllProductsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(appDatabaseProvider).watchProducts();
});

final posVariantGroupsStreamProvider =
    StreamProvider<List<VariantGroupWithDetails>>((ref) {
  return ref.watch(appDatabaseProvider).watchVariantGroups();
});

final posProductVariantGroupsProvider =
    StreamProvider.family<List<VariantGroupWithDetails>, String>((ref, productId) {
  return ref.watch(appDatabaseProvider).watchVariantGroups(productId: productId);
});

final posReceiptSettingsStreamProvider =
    StreamProvider<ReceiptSettingsLocalData?>((ref) {
  return ref.watch(appDatabaseProvider).watchReceiptSettings();
});

final posOpenBillsStreamProvider = StreamProvider<List<Order>>((ref) {
  return ref.watch(appDatabaseProvider).watchOrders(status: 'open');
});

@immutable
class PosCartLineOption {
  final String optionId;
  final String groupName;
  final String optionName;
  final int extraPrice;
  final int extraCostPrice;

  const PosCartLineOption({
    required this.optionId,
    required this.groupName,
    required this.optionName,
    this.extraPrice = 0,
    this.extraCostPrice = 0,
  });

  BillItemOption toBillItemOption() => BillItemOption(
        id: optionId,
        name: optionName,
        extraPrice: extraPrice,
        extraCostPrice: extraCostPrice,
      );
}

@immutable
class PosCartLine {
  final String lineId;
  final String? productId;
  final String productName;
  final String unit;
  final double qty;
  final int unitPrice;
  final int? unitCostPrice;
  final List<PosCartLineOption> options;
  final String? discountType;
  final int discountValue;
  final String? notes;
  final bool isSaved;
  final bool isVoided;
  final String? voidReason;
  final bool allowDecimalQty;
  final bool isOpenPrice;

  const PosCartLine({
    required this.lineId,
    this.productId,
    required this.productName,
    this.unit = 'pcs',
    required this.qty,
    required this.unitPrice,
    this.unitCostPrice,
    this.options = const [],
    this.discountType,
    this.discountValue = 0,
    this.notes,
    this.isSaved = false,
    this.isVoided = false,
    this.voidReason,
    this.allowDecimalQty = false,
    this.isOpenPrice = false,
  });

  int get optionsExtraPrice =>
      options.fold<int>(0, (sum, opt) => sum + opt.extraPrice);

  int get effectiveUnitPrice => unitPrice + optionsExtraPrice;

  int get grossLineTotal =>
      roundJs(roundDecimalQty(qty) * effectiveUnitPrice);

  int get discountAmount =>
      computeDiscount(grossLineTotal, discountType, discountValue);

  int get lineTotal => math.max(0, grossLineTotal - discountAmount);

  String get mergeSignature {
    final optIds = options.map((o) => o.optionId).toList()..sort();
    return [
      productId ?? '',
      unitPrice,
      optIds.join(','),
      discountType ?? '',
      discountValue,
      notes ?? '',
    ].join('|');
  }

  PosCartLine copyWith({
    double? qty,
    int? unitPrice,
    String? discountType,
    bool clearDiscount = false,
    int? discountValue,
    String? notes,
    bool clearNotes = false,
    bool? isSaved,
    bool? isVoided,
    String? voidReason,
  }) {
    return PosCartLine(
      lineId: lineId,
      productId: productId,
      productName: productName,
      unit: unit,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCostPrice: unitCostPrice,
      options: options,
      discountType: clearDiscount ? null : (discountType ?? this.discountType),
      discountValue: clearDiscount ? 0 : (discountValue ?? this.discountValue),
      notes: clearNotes ? null : (notes ?? this.notes),
      isSaved: isSaved ?? this.isSaved,
      isVoided: isVoided ?? this.isVoided,
      voidReason: voidReason ?? this.voidReason,
      allowDecimalQty: allowDecimalQty,
      isOpenPrice: isOpenPrice,
    );
  }

  BillItemInput toBillItemInput() => BillItemInput(
        id: lineId,
        name: productName,
        qty: qty,
        unitPrice: unitPrice,
        unitCostPrice: unitCostPrice ?? 0,
        options: options.map((o) => o.toBillItemOption()).toList(),
        discountType: discountType,
        discountValue: discountValue,
      );
}

@immutable
class PosCartState {
  final String? activeOpenBillId;
  final String? activeOpenBillReceiptNumber;
  final bool isOrderKitchenPrinted;
  final String orderType;
  final String tableNumber;
  final String customerName;
  final String notes;
  final String? discountType;
  final int discountValue;
  final int dpDeduction;
  final String? discountApprovalToken;
  final bool discountApprovedOffline;
  final List<PosCartLine> lines;
  final BillTotals totals;
  final String? selectedCategoryId;
  final String searchQuery;
  final bool isSubmitting;
  final String? errorMessage;
  final String? infoMessage;

  const PosCartState({
    this.activeOpenBillId,
    this.activeOpenBillReceiptNumber,
    this.isOrderKitchenPrinted = false,
    this.orderType = 'dine_in',
    this.tableNumber = '',
    this.customerName = '',
    this.notes = '',
    this.discountType,
    this.discountValue = 0,
    this.dpDeduction = 0,
    this.discountApprovalToken,
    this.discountApprovedOffline = false,
    this.lines = const [],
    this.totals = const BillTotals(
      subtotal: 0,
      itemDiscountTotal: 0,
      discountAmount: 0,
      serviceAmount: 0,
      taxAmount: 0,
      taxInclusive: false,
      roundingAmount: 0,
      totalAmount: 0,
      dpDeduction: 0,
      amountDue: 0,
      netSales: 0,
      totalCostAmount: 0,
      calculatedItems: [],
    ),
    this.selectedCategoryId,
    this.searchQuery = '',
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  });

  bool get isOpenBillLoaded => activeOpenBillId != null;

  List<PosCartLine> get activeLines =>
      lines.where((l) => !l.isVoided).toList();

  List<PosCartLine> get unsavedActiveLines =>
      lines.where((l) => !l.isVoided && !l.isSaved).toList();

  bool get hasActiveItems => activeLines.isNotEmpty;

  double get totalItemCount => activeLines.fold<double>(
        0,
        (sum, line) => roundDecimalQty(sum + line.qty),
      );

  String get formattedItemCount =>
      EscPosReceiptFormatter.formatQty(totalItemCount);

  PosCartState copyWith({
    String? activeOpenBillId,
    bool clearOpenBill = false,
    String? activeOpenBillReceiptNumber,
    bool? isOrderKitchenPrinted,
    String? orderType,
    String? tableNumber,
    String? customerName,
    String? notes,
    String? discountType,
    bool clearDiscount = false,
    int? discountValue,
    int? dpDeduction,
    String? discountApprovalToken,
    bool clearDiscountApproval = false,
    bool? discountApprovedOffline,
    List<PosCartLine>? lines,
    BillTotals? totals,
    String? selectedCategoryId,
    bool clearSelectedCategory = false,
    String? searchQuery,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return PosCartState(
      activeOpenBillId:
          clearOpenBill ? null : (activeOpenBillId ?? this.activeOpenBillId),
      activeOpenBillReceiptNumber: clearOpenBill
          ? null
          : (activeOpenBillReceiptNumber ?? this.activeOpenBillReceiptNumber),
      isOrderKitchenPrinted: clearOpenBill
          ? false
          : (isOrderKitchenPrinted ?? this.isOrderKitchenPrinted),
      orderType: orderType ?? this.orderType,
      tableNumber: tableNumber ?? this.tableNumber,
      customerName: customerName ?? this.customerName,
      notes: notes ?? this.notes,
      discountType:
          clearDiscount ? null : (discountType ?? this.discountType),
      discountValue: clearDiscount ? 0 : (discountValue ?? this.discountValue),
      dpDeduction: dpDeduction ?? this.dpDeduction,
      discountApprovalToken: clearDiscountApproval
          ? null
          : (discountApprovalToken ?? this.discountApprovalToken),
      discountApprovedOffline: clearDiscountApproval
          ? false
          : (discountApprovedOffline ?? this.discountApprovedOffline),
      lines: lines ?? this.lines,
      totals: totals ?? this.totals,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}

class SupervisorPinCheckResult {
  final bool ok;
  final String? approvalToken;
  final String? approverId;
  final String? approverName;
  final bool verifiedOffline;
  final String? errorMessage;

  const SupervisorPinCheckResult({
    required this.ok,
    this.approvalToken,
    this.approverId,
    this.approverName,
    this.verifiedOffline = false,
    this.errorMessage,
  });
}

class PosController extends Notifier<PosCartState> {
  static const _uuid = Uuid();

  @override
  PosCartState build() {
    ref.listen<AsyncValue<StoreSettingsLocalData?>>(
      storeSettingsStreamProvider,
      (_, next) {
        final settings = next.asData?.value;
        if (settings == null) return;
        final nextOrderType =
            (!settings.enableTablesOrderType && !state.isOpenBillLoaded)
                ? 'reguler'
                : state.orderType;
        state = state.copyWith(
          orderType: nextOrderType,
          totals: _recalculateTotals(
            lines: state.lines,
            discountType: state.discountType,
            discountValue: state.discountValue,
            dpDeduction: state.dpDeduction,
            settings: settings,
          ),
        );
      },
    );

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final defaultType =
        (settings?.enableTablesOrderType ?? true) ? 'dine_in' : 'reguler';
    return PosCartState(orderType: defaultType);
  }

  AppDatabase get _db => ref.read(appDatabaseProvider);
  DateTime get _nowUtc => ref.read(posClockProvider)().toUtc();

  TaxServiceSettings _taxSettingsFrom(StoreSettingsLocalData? settings) {
    if (settings == null) return const TaxServiceSettings();
    return TaxServiceSettings(
      taxEnabled: settings.taxEnabled,
      taxRate: settings.taxRate,
      taxInclusive: settings.taxInclusive,
      serviceEnabled: settings.serviceEnabled,
      serviceRate: settings.serviceRate,
      roundingUnit: settings.roundingUnit,
    );
  }

  BillTotals _recalculateTotals({
    required List<PosCartLine> lines,
    String? discountType,
    int discountValue = 0,
    int dpDeduction = 0,
    StoreSettingsLocalData? settings,
  }) {
    final effectiveSettings =
        settings ?? ref.read(storeSettingsStreamProvider).asData?.value;
    final activeInputs = lines
        .where((l) => !l.isVoided)
        .map((l) => l.toBillItemInput())
        .toList();
    return calculateBillTotals(
      BillCalcInput(
        items: activeInputs,
        discountType: discountType,
        discountValue: discountValue,
        dpDeduction: dpDeduction,
      ),
      _taxSettingsFrom(effectiveSettings),
    );
  }

  void _applyStateWithTotals(PosCartState next) {
    state = next.copyWith(
      totals: _recalculateTotals(
        lines: next.lines,
        discountType: next.discountType,
        discountValue: next.discountValue,
        dpDeduction: next.dpDeduction,
      ),
    );
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  void showInfo(String message) {
    state = state.copyWith(infoMessage: message, clearError: true);
  }

  void showError(String message) {
    state = state.copyWith(errorMessage: message, clearInfo: true);
  }

  void setCategoryFilter(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) {
      state = state.copyWith(clearSelectedCategory: true);
    } else {
      state = state.copyWith(selectedCategoryId: categoryId);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearCatalogFilters() {
    state = state.copyWith(clearSelectedCategory: true, searchQuery: '');
  }

  void setOrderType(String orderType) {
    state = state.copyWith(orderType: orderType);
  }

  void setTableNumber(String tableNumber) {
    state = state.copyWith(tableNumber: tableNumber);
  }

  void setCustomerName(String customerName) {
    state = state.copyWith(customerName: customerName);
  }

  void setOrderNotes(String notes) {
    state = state.copyWith(notes: notes);
  }

  void startNewBill() {
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final defaultType =
        (settings?.enableTablesOrderType ?? true) ? 'dine_in' : 'reguler';
    state = PosCartState(
      orderType: defaultType,
      selectedCategoryId: state.selectedCategoryId,
      searchQuery: state.searchQuery,
    );
  }

  bool doesDiscountExceedKasirLimit({
    String? orderDiscountType,
    int orderDiscountValue = 0,
    List<PosCartLine>? linesOverride,
  }) {
    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
    if (role == 'owner' || role == 'manager') return false;

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final maxPct = settings?.cashierMaxDiscountPct ?? 10.0;
    final lines = (linesOverride ?? state.lines).where((l) => !l.isVoided).toList();
    final totals = _recalculateTotals(
      lines: lines,
      discountType: orderDiscountType,
      discountValue: orderDiscountValue,
      dpDeduction: state.dpDeduction,
      settings: settings,
    );

    if (totals.subtotal > 0) {
      final orderPct = (totals.discountAmount / totals.subtotal) * 100.0;
      if (orderPct > maxPct + 0.001) return true;
    }

    for (final item in totals.calculatedItems) {
      final gross = item.lineTotal + item.discountAmount;
      if (gross > 0) {
        final pct = (item.discountAmount / gross) * 100.0;
        if (pct > maxPct + 0.001) return true;
      }
    }
    return false;
  }

  Future<SupervisorPinCheckResult> verifySupervisorPin({
    required String pin,
    required String action,
  }) async {
    final cleanPin = pin.trim();
    if (!RegExp(r'^\d{4,6}$').hasMatch(cleanPin)) {
      return const SupervisorPinCheckResult(
        ok: false,
        errorMessage: 'PIN supervisor harus 4 sampai 6 digit.',
      );
    }

    final isOnline = ref.read(connectivityStatusProvider);
    if (isOnline) {
      try {
        final res = await ref.read(apiClientProvider).post<dynamic>(
          '/api/auth/verify-supervisor-pin',
          data: {
            'pin': cleanPin,
            'action': action,
          },
        );
        final map = res.data is Map
            ? Map<String, dynamic>.from(res.data as Map)
            : <String, dynamic>{};
        final token = map['approvalToken']?.toString();
        final approver = map['approver'] is Map
            ? Map<String, dynamic>.from(map['approver'] as Map)
            : <String, dynamic>{};
        if (token != null && token.isNotEmpty) {
          return SupervisorPinCheckResult(
            ok: true,
            approvalToken: token,
            approverId: approver['id']?.toString(),
            approverName: approver['name']?.toString(),
            verifiedOffline: false,
          );
        }
      } on AppApiException catch (e) {
        if (!e.isNetworkError) {
          return SupervisorPinCheckResult(
            ok: false,
            errorMessage: e.message,
          );
        }
      } on Exception catch (_) {
        // Network issue: fall through to offline verifier.
      }
    }

    final staffList = await _db.select(_db.staffDirectory).get();
    for (final member in staffList) {
      final role = member.role.toLowerCase();
      if (member.status == 'active' &&
          (role == 'owner' || role == 'manager') &&
          verifyOfflinePinVerifier(cleanPin, member.pinOfflineVerifier)) {
        return SupervisorPinCheckResult(
          ok: true,
          approvalToken: null,
          approverId: member.id,
          approverName: member.name,
          verifiedOffline: true,
        );
      }
    }

    return const SupervisorPinCheckResult(
      ok: false,
      errorMessage: 'PIN Manager atau Owner tidak valid.',
    );
  }

  void applyOrderDiscount({
    String? discountType,
    int discountValue = 0,
    String? approvalToken,
    bool approvedOffline = false,
  }) {
    final normalizedType =
        (discountValue <= 0 || discountType == null) ? null : discountType;
    final next = state.copyWith(
      discountType: normalizedType,
      discountValue: normalizedType == null ? 0 : discountValue,
      clearDiscount: normalizedType == null,
      discountApprovalToken: approvalToken,
      discountApprovedOffline: approvedOffline,
      clearDiscountApproval:
          approvalToken == null && !approvedOffline,
      clearError: true,
    );
    _applyStateWithTotals(next);
  }

  Future<bool> openShift({
    required int openingCash,
    String? notes,
  }) async {
    if (openingCash < 0) {
      state = state.copyWith(
        errorMessage: 'Modal awal kas laci tidak boleh negatif.',
      );
      return false;
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final storeId = session?.activeStoreId;
    final userId = session?.activeUserId;
    final deviceId = session?.activeDeviceId;
    if (storeId == null ||
        storeId.isEmpty ||
        userId == null ||
        userId.isEmpty ||
        deviceId == null ||
        deviceId.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Sesi perangkat tidak ditemukan. Silakan masuk ulang.',
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final nowUtc = _nowUtc;
      final shiftId = _uuid.v4();
      final cleanNotes = notes?.trim();

      await _db.transaction(() async {
        await _db.into(_db.shifts).insert(
          ShiftsCompanion.insert(
            id: shiftId,
            storeId: storeId,
            userId: userId,
            deviceId: deviceId,
            openingCash: openingCash,
            openedAt: nowUtc,
            status: const Value('open'),
            notes: Value(
              cleanNotes != null && cleanNotes.isNotEmpty ? cleanNotes : null,
            ),
          ),
        );

        await _db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: _uuid.v4(),
            kind: 'sync_push',
            entityType: 'shift',
            entityId: shiftId,
            action: 'create',
            payloadJson: jsonEncode({
              'id': shiftId,
              'userId': userId,
              'deviceId': deviceId,
              'openingCash': openingCash,
              'openedAt': nowUtc.toIso8601String(),
              'status': 'open',
              if (cleanNotes != null && cleanNotes.isNotEmpty)
                'notes': cleanNotes,
            }),
            clientUpdatedAt: nowUtc,
            status: 'pending',
            createdAt: nowUtc,
          ),
        );
      });

      await ref.read(syncEngineProvider).refreshCounts();
      state = state.copyWith(
        isSubmitting: false,
        infoMessage: 'Shift kasir dibuka dengan modal ${formatRupiah(openingCash)}.',
      );
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal membuka shift: $e',
      );
      return false;
    }
  }

  Future<bool> addProductToCart({
    required Product product,
    double qty = 1.0,
    int? customUnitPrice,
    List<PosCartLineOption> selectedOptions = const [],
    String? discountType,
    int discountValue = 0,
    String? notes,
    String? approvalToken,
    bool approvedOffline = false,
  }) async {
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      state = state.copyWith(
        errorMessage: 'Buka shift kasir terlebih dahulu sebelum menambah item.',
      );
      return false;
    }

    final double cleanQty;
    try {
      cleanQty = roundDecimalQty(qty);
    } on FormatException {
      state = state.copyWith(errorMessage: 'Jumlah item tidak valid.');
      return false;
    }
    if (cleanQty <= 0) {
      state = state.copyWith(errorMessage: 'Jumlah item harus lebih dari nol.');
      return false;
    }

    final unitPrice = product.isOpenPrice
        ? (customUnitPrice ?? product.sellPrice)
        : product.sellPrice;
    final cleanNote = notes?.trim();
    final effectiveNote =
        cleanNote != null && cleanNote.isNotEmpty ? cleanNote : null;
    final effectiveDiscType =
        (discountValue > 0 && discountType != null) ? discountType : null;
    final effectiveDiscVal = effectiveDiscType != null ? discountValue : 0;

    final candidate = PosCartLine(
      lineId: _uuid.v4(),
      productId: product.id,
      productName: product.name,
      unit: product.unit,
      qty: cleanQty,
      unitPrice: unitPrice,
      unitCostPrice: product.costPrice,
      options: selectedOptions,
      discountType: effectiveDiscType,
      discountValue: effectiveDiscVal,
      notes: effectiveNote,
      isSaved: false,
      allowDecimalQty: product.allowDecimalQty,
      isOpenPrice: product.isOpenPrice,
    );

    final updatedLines = List<PosCartLine>.from(state.lines);
    final matchIndex = updatedLines.indexWhere(
      (l) => !l.isSaved && !l.isVoided && l.mergeSignature == candidate.mergeSignature,
    );

    if (matchIndex >= 0) {
      final existing = updatedLines[matchIndex];
      updatedLines[matchIndex] = existing.copyWith(
        qty: roundDecimalQty(existing.qty + cleanQty),
      );
    } else {
      updatedLines.add(candidate);
    }

    String? infoMsg;
    if (product.trackStock && product.stockQty <= 0) {
      infoMsg =
          'Stok ${product.name} sedang habis, transaksi tetap dicatat lokal.';
    }

    final nextState = state.copyWith(
      lines: updatedLines,
      discountApprovalToken: approvalToken ?? state.discountApprovalToken,
      discountApprovedOffline:
          approvedOffline || state.discountApprovedOffline,
      clearError: true,
      infoMessage: infoMsg,
      clearInfo: infoMsg == null,
    );
    _applyStateWithTotals(nextState);
    return true;
  }

  bool updateDraftLineQty(String lineId, double nextQty) {
    final idx = state.lines.indexWhere((l) => l.lineId == lineId);
    if (idx < 0) return false;
    final target = state.lines[idx];
    if (target.isVoided) return false;

    if (target.isSaved) {
      if (nextQty <= target.qty) {
        state = state.copyWith(
          errorMessage:
              'Item Open Bill yang sudah disimpan atau dicetak dapur tidak bisa dikurangi langsung. Gunakan Void Item.',
        );
        return false;
      }

      // Appending extra qty on a saved Open Bill creates a new unsaved draft line
      // matching backend PATCH /api/orders/:id (itemsToAdd).
      final delta = roundDecimalQty(nextQty - target.qty);
      final updatedLines = List<PosCartLine>.from(state.lines)
        ..add(
          PosCartLine(
            lineId: _uuid.v4(),
            productId: target.productId,
            productName: target.productName,
            unit: target.unit,
            qty: delta,
            unitPrice: target.unitPrice,
            unitCostPrice: target.unitCostPrice,
            options: target.options,
            discountType: target.discountType,
            discountValue: target.discountValue,
            notes: target.notes,
            isSaved: false,
            allowDecimalQty: target.allowDecimalQty,
            isOpenPrice: target.isOpenPrice,
          ),
        );
      _applyStateWithTotals(state.copyWith(lines: updatedLines, clearError: true));
      return true;
    }

    final double cleanQty;
    try {
      cleanQty = roundDecimalQty(nextQty);
    } on FormatException {
      return false;
    }

    final updatedLines = List<PosCartLine>.from(state.lines);
    if (cleanQty <= 0) {
      updatedLines.removeAt(idx);
    } else {
      updatedLines[idx] = target.copyWith(qty: cleanQty);
    }
    _applyStateWithTotals(state.copyWith(lines: updatedLines, clearError: true));
    return true;
  }

  bool removeDraftLine(String lineId) {
    final idx = state.lines.indexWhere((l) => l.lineId == lineId);
    if (idx < 0) return false;
    final target = state.lines[idx];
    if (target.isSaved) {
      state = state.copyWith(
        errorMessage:
            'Item Open Bill yang sudah disimpan tidak bisa dihapus langsung. Gunakan Void Item.',
      );
      return false;
    }
    final updatedLines = List<PosCartLine>.from(state.lines)..removeAt(idx);
    _applyStateWithTotals(state.copyWith(lines: updatedLines, clearError: true));
    return true;
  }

  Future<void> loadOpenBill(String orderId) async {
    final order = await (_db.select(_db.orders)
          ..where((o) => o.id.equals(orderId)))
        .getSingleOrNull();
    if (order == null) {
      state = state.copyWith(errorMessage: 'Open Bill tidak ditemukan.');
      return;
    }

    final items = await (_db.select(_db.orderItems)
          ..where((i) => i.orderId.equals(orderId)))
        .get();
    final isSavedOrder = order.isSavedOpenBill || order.kitchenPrintedAt != null;

    final loadedLines = <PosCartLine>[];
    for (final item in items) {
      final opts = await (_db.select(_db.orderItemOptions)
            ..where((o) => o.orderItemId.equals(item.id)))
          .get();
      Product? product;
      if (item.productId != null) {
        product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId!)))
            .getSingleOrNull();
      }
      loadedLines.add(
        PosCartLine(
          lineId: item.id,
          productId: item.productId,
          productName: item.productName,
          unit: item.unit,
          qty: item.qty,
          unitPrice: item.unitPrice,
          unitCostPrice: item.unitCostPrice,
          options: opts
              .map(
                (o) => PosCartLineOption(
                  optionId: o.id,
                  groupName: o.variantGroupName,
                  optionName: o.variantOptionName,
                  extraPrice: o.extraPrice,
                  extraCostPrice: o.extraCostPrice ?? 0,
                ),
              )
              .toList(),
          discountType: item.discountType,
          discountValue: item.discountValue,
          notes: item.notes,
          isSaved: isSavedOrder,
          isVoided: item.isVoided,
          voidReason: item.voidReason,
          allowDecimalQty: product?.allowDecimalQty ?? false,
          isOpenPrice: product?.isOpenPrice ?? false,
        ),
      );
    }

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final defaultOrderType =
        (settings?.enableTablesOrderType ?? true) ? 'dine_in' : 'reguler';

    final nextState = state.copyWith(
      activeOpenBillId: order.id,
      activeOpenBillReceiptNumber: order.receiptNumber,
      isOrderKitchenPrinted: order.kitchenPrintedAt != null,
      orderType: order.orderType ?? defaultOrderType,
      tableNumber: order.tableNumber ?? '',
      customerName: order.customerName ?? '',
      notes: order.notes ?? '',
      discountType: order.discountType,
      discountValue: order.discountValue,
      clearDiscount: order.discountType == null || order.discountValue <= 0,
      dpDeduction: order.dpDeduction,
      clearDiscountApproval: true,
      lines: loadedLines,
      clearError: true,
    );
    _applyStateWithTotals(nextState);
  }

  Future<String> _nextReceiptNumber(DateTime nowUtc, String timezone) async {
    final prefCode = await _db.getPref('device_code');
    final deviceCode =
        (prefCode != null && prefCode.trim().isNotEmpty) ? prefCode.trim() : 'A';
    final ymd = formatStoreDateKey(nowUtc, timezone);
    final ddmmyy =
        '${ymd.substring(8, 10)}${ymd.substring(5, 7)}${ymd.substring(2, 4)}';
    final prefix = 'POS-$ddmmyy-$deviceCode-';
    final existing = await (_db.select(_db.orders)
          ..where((o) => o.receiptNumber.like('$prefix%')))
        .get();
    var maxSeq = 0;
    for (final row in existing) {
      final tail = row.receiptNumber.substring(prefix.length);
      final seq = int.tryParse(tail) ?? 0;
      if (seq > maxSeq) maxSeq = seq;
    }
    return buildReceiptNumber(nowUtc, timezone, deviceCode, maxSeq + 1);
  }

  Future<void> _deductStockLocally({
    required String storeId,
    required String userId,
    required String orderId,
    required String reason,
    required List<PosCartLine> linesToDeduct,
    required DateTime nowUtc,
  }) async {
    for (final line in linesToDeduct) {
      if (line.productId == null) continue;
      final prod = await (_db.select(_db.products)
            ..where((p) => p.id.equals(line.productId!)))
          .getSingleOrNull();
      if (prod == null || !prod.trackStock) continue;
      final nextStock = roundDecimalQty(prod.stockQty - line.qty);
      await (_db.update(_db.products)..where((p) => p.id.equals(prod.id))).write(
        ProductsCompanion(
          stockQty: Value(nextStock),
          updatedAt: Value(nowUtc),
        ),
      );
      await _db.into(_db.stockMovements).insert(
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          storeId: storeId,
          productId: prod.id,
          userId: userId,
          orderId: Value(orderId),
          type: 'sale',
          deltaQty: -line.qty,
          balanceAfter: nextStock,
          reason: Value(reason),
          createdAt: nowUtc,
        ),
      );
    }
  }

  Map<String, dynamic> _encodeLineForOrderApi(PosCartLine line) {
    return {
      'id': line.lineId,
      'productId': line.productId,
      'qty': line.qty,
      if (line.isOpenPrice) 'unitPrice': line.unitPrice,
      'selectedOptionIds': line.options.map((o) => o.optionId).toList(),
      if (line.discountType != null) 'discountType': line.discountType,
      if (line.discountType != null) 'discountValue': line.discountValue,
      if (line.notes != null && line.notes!.trim().isNotEmpty)
        'notes': line.notes!.trim(),
    };
  }

  List<OrderItemsCompanion> _buildOrderItemCompanions({
    required String storeId,
    required String orderId,
    required List<PosCartLine> lines,
    required BillTotals totals,
    required bool hasHydratedHpp,
    required DateTime nowUtc,
  }) {
    return [
      for (var i = 0; i < lines.length; i++)
        OrderItemsCompanion.insert(
          id: lines[i].lineId,
          storeId: storeId,
          orderId: orderId,
          productId: Value(lines[i].productId),
          productName: lines[i].productName,
          unit: Value(lines[i].unit),
          qty: totals.calculatedItems[i].qty,
          unitPrice: totals.calculatedItems[i].unitPrice,
          unitCostPrice: lines[i].unitCostPrice != null
              ? Value(lines[i].unitCostPrice)
              : const Value.absent(),
          discountType: Value(lines[i].discountType),
          discountValue: Value(lines[i].discountValue),
          discountAmount: Value(totals.calculatedItems[i].discountAmount),
          lineTotal: totals.calculatedItems[i].lineTotal,
          lineCostTotal: hasHydratedHpp
              ? Value(totals.calculatedItems[i].lineCostTotal)
              : const Value.absent(),
          notes: Value(lines[i].notes),
          isVoided: const Value(false),
          updatedAt: nowUtc,
        ),
    ];
  }

  List<OrderItemOptionsCompanion> _buildOrderOptionCompanions({
    required String storeId,
    required List<PosCartLine> lines,
  }) {
    return [
      for (final line in lines)
        for (final opt in line.options)
          OrderItemOptionsCompanion.insert(
            id: _uuid.v4(),
            storeId: storeId,
            orderItemId: line.lineId,
            variantGroupName: opt.groupName,
            variantOptionName: opt.optionName,
            extraPrice: Value(opt.extraPrice),
            extraCostPrice: Value(opt.extraCostPrice),
          ),
    ];
  }

  Future<({String orderId, String receiptNumber, BillTotals totals})>
      _persistNewOrderLocally({
    required String storeId,
    required String userId,
    required String? deviceId,
    required String shiftId,
    required bool hasHydratedHpp,
    required StoreSettingsLocalData? settings,
    required List<PosCartLine> activeLines,
    required bool saveAsOpenBill,
    required bool includeCashPayment,
    required DateTime nowUtc,
  }) async {
    final timezone = settings?.timezone ?? 'Asia/Jakarta';
    final orderId = _uuid.v4();
    final receiptNumber = await _nextReceiptNumber(nowUtc, timezone);
    final totals = _recalculateTotals(
      lines: activeLines,
      discountType: state.discountType,
      discountValue: state.discountValue,
      dpDeduction: state.dpDeduction,
      settings: settings,
    );
    final needsApproval = doesDiscountExceedKasirLimit(
          orderDiscountType: state.discountType,
          orderDiscountValue: state.discountValue,
        ) &&
        state.discountApprovalToken == null;

    final showTables = settings?.enableTablesOrderType ?? true;
    final orderTypeVal = showTables ? state.orderType : 'reguler';
    final tableVal = showTables && state.tableNumber.trim().isNotEmpty
        ? state.tableNumber.trim()
        : null;
    final customerVal =
        state.customerName.trim().isNotEmpty ? state.customerName.trim() : null;
    final notesVal =
        state.notes.trim().isNotEmpty ? state.notes.trim() : null;
    final paymentAmount = includeCashPayment ? totals.amountDue : 0;

    await _db.transaction(() async {
      await _db.upsertOrderGraph(
        order: OrdersCompanion.insert(
          id: orderId,
          storeId: storeId,
          shiftId: Value(shiftId),
          cashierId: userId,
          deviceId: Value(deviceId),
          receiptNumber: receiptNumber,
          status: Value(includeCashPayment ? 'completed' : 'open'),
          orderType: Value(orderTypeVal),
          tableNumber: Value(tableVal),
          customerName: Value(customerVal),
          notes: Value(notesVal),
          isSavedOpenBill: Value(saveAsOpenBill),
          subtotal: Value(totals.subtotal),
          discountType: Value(state.discountType),
          discountValue: Value(state.discountValue),
          discountAmount: Value(totals.discountAmount),
          dpDeduction: Value(totals.dpDeduction),
          serviceAmount: Value(totals.serviceAmount),
          taxAmount: Value(totals.taxAmount),
          taxInclusive: Value(totals.taxInclusive),
          roundingAmount: Value(totals.roundingAmount),
          totalAmount: Value(totals.totalAmount),
          paidAmount: Value(paymentAmount),
          totalCostAmount:
              hasHydratedHpp ? Value(totals.totalCostAmount) : const Value.absent(),
          completedAt:
              includeCashPayment ? Value(nowUtc) : const Value.absent(),
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
        items: _buildOrderItemCompanions(
          storeId: storeId,
          orderId: orderId,
          lines: activeLines,
          totals: totals,
          hasHydratedHpp: hasHydratedHpp,
          nowUtc: nowUtc,
        ),
        options: _buildOrderOptionCompanions(
          storeId: storeId,
          lines: activeLines,
        ),
        payments: [
          if (includeCashPayment && paymentAmount > 0)
            OrderPaymentsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              orderId: orderId,
              shiftId: Value(shiftId),
              cashierId: userId,
              partIndex: const Value(1),
              method: 'cash',
              amount: paymentAmount,
              receivedAmount: Value(paymentAmount),
              changeAmount: const Value(0),
              paidAt: nowUtc,
            ),
        ],
      );

      await _deductStockLocally(
        storeId: storeId,
        userId: userId,
        orderId: orderId,
        reason: 'Penjualan $receiptNumber',
        linesToDeduct: activeLines,
        nowUtc: nowUtc,
      );

      await _db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: _uuid.v4(),
          kind: 'sync_push',
          entityType: 'order',
          entityId: orderId,
          action: 'create',
          status: needsApproval ? 'needs_approval' : 'pending',
          approvalAction: needsApproval
              ? const Value('discount_override')
              : const Value.absent(),
          payloadJson: jsonEncode({
            'id': orderId,
            'receiptNumber': receiptNumber,
            'orderType': orderTypeVal,
            'tableNumber': ?tableVal,
            'customerName': ?customerVal,
            'notes': ?notesVal,
            if (state.discountType != null) 'discountType': state.discountType,
            if (state.discountType != null)
              'discountValue': state.discountValue,
            'saveAsOpenBill': saveAsOpenBill,
            if (state.discountApprovalToken != null)
              'approvalToken': state.discountApprovalToken,
            'items': activeLines.map(_encodeLineForOrderApi).toList(),
            if (includeCashPayment && paymentAmount > 0)
              'payments': [
                {
                  'method': 'cash',
                  'amount': paymentAmount,
                  'receivedAmount': paymentAmount,
                }
              ],
            'createdAt': nowUtc.toIso8601String(),
          }),
          clientUpdatedAt: nowUtc,
          createdAt: nowUtc,
        ),
      );
    });

    return (orderId: orderId, receiptNumber: receiptNumber, totals: totals);
  }

  Future<String?> saveOpenBill({bool keepLoaded = false}) async {
    if (state.isOpenBillLoaded) {
      final ok = await appendToOpenBill();
      return ok ? state.activeOpenBillId : null;
    }

    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      state = state.copyWith(
        errorMessage: 'Buka shift kasir terlebih dahulu sebelum menyimpan bill.',
      );
      return null;
    }

    final activeLines = state.activeLines;
    if (activeLines.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Tambahkan minimal 1 item ke keranjang.',
      );
      return null;
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final storeId = session?.activeStoreId;
    final userId = session?.activeUserId;
    if (storeId == null || userId == null) {
      state = state.copyWith(errorMessage: 'Sesi aktif tidak ditemukan.');
      return null;
    }

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final hasHydratedHpp =
        session?.hppHydrated == true && (session?.activeUserRole == 'owner');

    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final created = await _persistNewOrderLocally(
        storeId: storeId,
        userId: userId,
        deviceId: session?.activeDeviceId,
        shiftId: activeShift.id,
        hasHydratedHpp: hasHydratedHpp,
        settings: settings,
        activeLines: activeLines,
        saveAsOpenBill: true,
        includeCashPayment: false,
        nowUtc: _nowUtc,
      );

      await ref.read(syncEngineProvider).refreshCounts();
      if (keepLoaded) {
        await loadOpenBill(created.orderId);
        state = state.copyWith(
          isSubmitting: false,
          infoMessage: 'Open Bill ${created.receiptNumber} tersimpan.',
        );
      } else {
        startNewBill();
        state = state.copyWith(
          isSubmitting: false,
          infoMessage: 'Open Bill ${created.receiptNumber} tersimpan.',
        );
      }
      return created.orderId;
    } on Exception catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal menyimpan Open Bill: $e',
      );
      return null;
    }
  }

  Future<bool> appendToOpenBill() async {
    final orderId = state.activeOpenBillId;
    if (orderId == null) return false;

    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      state = state.copyWith(
        errorMessage: 'Buka shift kasir terlebih dahulu.',
      );
      return false;
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final storeId = session?.activeStoreId;
    final userId = session?.activeUserId;
    if (storeId == null || userId == null) return false;

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final unsaved = state.unsavedActiveLines;
    final allActive = state.activeLines;
    if (allActive.isEmpty) {
      state = state.copyWith(errorMessage: 'Open Bill tidak memiliki item aktif.');
      return false;
    }

    final needsApproval = doesDiscountExceedKasirLimit(
          orderDiscountType: state.discountType,
          orderDiscountValue: state.discountValue,
        ) &&
        state.discountApprovalToken == null;

    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final nowUtc = _nowUtc;
      final totals = _recalculateTotals(
        lines: allActive,
        discountType: state.discountType,
        discountValue: state.discountValue,
        dpDeduction: state.dpDeduction,
        settings: settings,
      );
      final showTables = settings?.enableTablesOrderType ?? true;
      final tableVal =
          showTables && state.tableNumber.trim().isNotEmpty
              ? state.tableNumber.trim()
              : null;
      final customerVal =
          state.customerName.trim().isNotEmpty ? state.customerName.trim() : null;
      final notesVal =
          state.notes.trim().isNotEmpty ? state.notes.trim() : null;
      final hasHydratedHpp =
          session?.hppHydrated == true && (session?.activeUserRole == 'owner');

      // Calculate only the newly appended items via money.dart so each OrderItem has exact line totals.
      final unsavedTotals = _recalculateTotals(
        lines: unsaved,
        settings: settings,
      );

      await _db.transaction(() async {
        await (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(
          OrdersCompanion(
            tableNumber: Value(tableVal),
            customerName: Value(customerVal),
            notes: Value(notesVal),
            isSavedOpenBill: const Value(true),
            subtotal: Value(totals.subtotal),
            discountAmount: Value(totals.discountAmount),
            serviceAmount: Value(totals.serviceAmount),
            taxAmount: Value(totals.taxAmount),
            taxInclusive: Value(totals.taxInclusive),
            roundingAmount: Value(totals.roundingAmount),
            totalAmount: Value(totals.totalAmount),
            totalCostAmount:
                hasHydratedHpp ? Value(totals.totalCostAmount) : const Value.absent(),
            updatedAt: Value(nowUtc),
          ),
        );

        for (final itemComp in _buildOrderItemCompanions(
          storeId: storeId,
          orderId: orderId,
          lines: unsaved,
          totals: unsavedTotals,
          hasHydratedHpp: hasHydratedHpp,
          nowUtc: nowUtc,
        )) {
          await _db.into(_db.orderItems).insert(itemComp);
        }
        for (final optComp in _buildOrderOptionCompanions(
          storeId: storeId,
          lines: unsaved,
        )) {
          await _db.into(_db.orderItemOptions).insert(optComp);
        }

        if (unsaved.isNotEmpty) {
          await _deductStockLocally(
            storeId: storeId,
            userId: userId,
            orderId: orderId,
            reason: 'Tambah item ${state.activeOpenBillReceiptNumber ?? orderId}',
            linesToDeduct: unsaved,
            nowUtc: nowUtc,
          );
        }

        await _db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: _uuid.v4(),
            kind: 'rest_replay',
            entityType: 'order',
            entityId: orderId,
            action: 'order:append',
            endpoint: Value('/api/orders/$orderId'),
            method: const Value('PATCH'),
            status: needsApproval ? 'needs_approval' : 'pending',
            approvalAction: needsApproval
                ? const Value('discount_override')
                : const Value.absent(),
            payloadJson: jsonEncode({
              if (unsaved.isNotEmpty)
                'itemsToAdd': unsaved.map(_encodeLineForOrderApi).toList(),
              'tableNumber': tableVal,
              'customerName': customerVal,
              'notes': notesVal,
              if (state.discountApprovalToken != null)
                'approvalToken': state.discountApprovalToken,
            }),
            clientUpdatedAt: nowUtc,
            createdAt: nowUtc,
          ),
        );
      });

      await ref.read(syncEngineProvider).refreshCounts();
      await loadOpenBill(orderId);
      state = state.copyWith(
        isSubmitting: false,
        infoMessage: 'Perubahan Open Bill disimpan.',
      );
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal memperbarui Open Bill: $e',
      );
      return false;
    }
  }

  /// Voids a saved Open Bill line with reason, Supervisor PIN (for kasir),
  /// local restock/recalculation, `void_slip` print log + thermal print,
  /// and queued `POST /api/orders/:orderId/items/:itemId/void` outbox mutation.
  Future<String?> voidSavedOpenBillItem({
    required String itemId,
    required String reason,
    String? supervisorPin,
  }) async {
    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      return 'Alasan pembatalan item wajib diisi.';
    }

    final orderId = state.activeOpenBillId;
    if (orderId == null) {
      return 'Tidak ada Open Bill yang sedang dimuat.';
    }

    final order = await (_db.select(_db.orders)
          ..where((o) => o.id.equals(orderId)))
        .getSingleOrNull();
    final item = await (_db.select(_db.orderItems)
          ..where((i) => i.id.equals(itemId)))
        .getSingleOrNull();
    if (order == null || item == null) {
      return 'Item Open Bill tidak ditemukan.';
    }
    if (item.isVoided) {
      return 'Item ini sudah dibatalkan sebelumnya.';
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final storeId = session?.activeStoreId ?? order.storeId;
    final cashierId = session?.activeUserId ?? order.cashierId;
    final cashierName = session?.activeUserName ?? 'Kasir';
    final role = (session?.activeUserRole ?? 'kasir').toLowerCase();
    final isKasir = role != 'owner' && role != 'manager';

    var approverId = cashierId;
    String? approverName;
    String? approvalToken;
    var needsApprovalQueue = false;

    if (isKasir) {
      if (supervisorPin == null || supervisorPin.trim().isEmpty) {
        return 'PIN Manager atau Owner wajib diisi.';
      }
      final pinCheck = await verifySupervisorPin(
        pin: supervisorPin,
        action: 'open_bill_void',
      );
      if (!pinCheck.ok) {
        return pinCheck.errorMessage ?? 'PIN supervisor tidak valid.';
      }
      approvalToken = pinCheck.approvalToken;
      approverId = pinCheck.approverId ?? approverId;
      approverName = pinCheck.approverName;
      needsApprovalQueue = pinCheck.verifiedOffline;
    }

    final itemOptions = await (_db.select(_db.orderItemOptions)
          ..where((o) => o.orderItemId.equals(itemId)))
        .get();
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final receiptSettings =
        ref.read(posReceiptSettingsStreamProvider).asData?.value;
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    final nowUtc = _nowUtc;

    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      await _db.voidOrderItemLocally(
        orderId: orderId,
        itemId: itemId,
        voidReason: cleanReason,
        voidedById: approverId,
        voidedAt: nowUtc,
      );

      final existingVoidLogs = await (_db.select(_db.printLogs)
            ..where(
              (l) =>
                  l.orderId.equals(orderId) &
                  l.printType.equals(kPrintTypeVoidSlip),
            ))
          .get();

      await _db.into(_db.printLogs).insert(
        PrintLogsCompanion.insert(
          id: _uuid.v4(),
          storeId: storeId,
          orderId: Value(orderId),
          shiftId: Value(activeShift?.id ?? order.shiftId),
          userId: cashierId,
          deviceId: Value(session?.activeDeviceId ?? order.deviceId),
          printType: kPrintTypeVoidSlip,
          copyNumber: Value(existingVoidLogs.length + 1),
          createdAt: nowUtc,
        ),
      );

      await _db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: _uuid.v4(),
          kind: 'rest_replay',
          entityType: 'order',
          entityId: orderId,
          action: 'order:void_item',
          endpoint: Value('/api/orders/$orderId/items/$itemId/void'),
          method: const Value('POST'),
          approvalAction: isKasir
              ? const Value('open_bill_void')
              : const Value.absent(),
          status: needsApprovalQueue ? 'needs_approval' : 'pending',
          payloadJson: jsonEncode({
            'reason': cleanReason,
            'approvalToken': ?approvalToken,
          }),
          clientUpdatedAt: nowUtc,
          createdAt: nowUtc,
        ),
      );

      await ref.read(printerServiceProvider).printVoidSlip(
            VoidSlipPrintPayload(
              storeName: receiptSettings?.headerStoreName ??
                  session?.activeStoreName ??
                  'BobKasir',
              receiptNumber: order.receiptNumber,
              voidedAtUtc: nowUtc,
              timezone: settings?.timezone ?? 'Asia/Jakarta',
              cashierName: cashierName,
              approvedByName: approverName,
              tableNumber: order.tableNumber,
              orderType: order.orderType,
              customerName: order.customerName,
              item: ReceiptItemLine(
                productName: item.productName,
                qty: item.qty,
                unit: item.unit,
                unitPrice: item.unitPrice,
                lineTotal: item.lineTotal,
                options: itemOptions.map((o) => o.variantOptionName).toList(),
                notes: item.notes,
                isVoided: true,
              ),
              voidReason: cleanReason,
            ),
          );

      await ref.read(syncEngineProvider).refreshCounts();
      await loadOpenBill(orderId);
      state = state.copyWith(
        isSubmitting: false,
        infoMessage: 'Item ${item.productName} dibatalkan dan stok dipulihkan.',
      );
      return null;
    } on Exception catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal membatalkan item: $e',
      );
      return 'Gagal membatalkan item: $e';
    }
  }

  Future<bool> printKitchenForCurrentCart() async {
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    if (settings != null && !settings.enableKitchenReceipt) {
      return false;
    }

    final hadUnsavedItems = state.unsavedActiveLines.isNotEmpty;
    final wasAlreadyPrinted = state.isOrderKitchenPrinted;
    final itemsToPrint = state.isOpenBillLoaded && hadUnsavedItems
        ? state.unsavedActiveLines
        : state.activeLines;

    if (itemsToPrint.isEmpty) {
      state = state.copyWith(errorMessage: 'Belum ada item untuk dicetak ke dapur.');
      return false;
    }

    String? orderId = state.activeOpenBillId;
    if (orderId == null) {
      orderId = await saveOpenBill(keepLoaded: true);
    } else if (hadUnsavedItems) {
      final ok = await appendToOpenBill();
      if (!ok) return false;
    }

    if (orderId == null) return false;
    return printKitchenForOrderId(
      orderId,
      itemsOverride: itemsToPrint,
      isAdditionalItems: wasAlreadyPrinted && hadUnsavedItems,
      isReprint: wasAlreadyPrinted && !hadUnsavedItems,
    );
  }

  Future<bool> printKitchenForOrderId(
    String orderId, {
    List<PosCartLine>? itemsOverride,
    bool? isAdditionalItems,
    bool? isReprint,
  }) async {
    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    if (settings != null && !settings.enableKitchenReceipt) {
      return false;
    }

    final order = await (_db.select(_db.orders)
          ..where((o) => o.id.equals(orderId)))
        .getSingleOrNull();
    if (order == null) return false;

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final receiptSettings =
        ref.read(posReceiptSettingsStreamProvider).asData?.value;
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    final storeId = session?.activeStoreId ?? order.storeId;
    final userId = session?.activeUserId ?? order.cashierId;
    final nowUtc = _nowUtc;

    final List<ReceiptItemLine> receiptItems;
    if (itemsOverride != null) {
      receiptItems = itemsOverride
          .where((l) => !l.isVoided)
          .map(
            (l) => ReceiptItemLine(
              productName: l.productName,
              qty: l.qty,
              unit: l.unit,
              unitPrice: l.unitPrice,
              lineTotal: l.lineTotal,
              options: l.options.map((o) => o.optionName).toList(),
              notes: l.notes,
            ),
          )
          .toList();
    } else {
      final dbItems = await (_db.select(_db.orderItems)
            ..where((i) => i.orderId.equals(orderId) & i.isVoided.equals(false)))
          .get();
      receiptItems = [];
      for (final i in dbItems) {
        final opts = await (_db.select(_db.orderItemOptions)
              ..where((o) => o.orderItemId.equals(i.id)))
            .get();
        receiptItems.add(
          ReceiptItemLine(
            productName: i.productName,
            qty: i.qty,
            unit: i.unit,
            unitPrice: i.unitPrice,
            lineTotal: i.lineTotal,
            options: opts.map((o) => o.variantOptionName).toList(),
            notes: i.notes,
          ),
        );
      }
    }

    final existingKitchenLogs = await (_db.select(_db.printLogs)
          ..where(
            (l) =>
                l.orderId.equals(orderId) &
                l.printType.equals(kPrintTypeKitchen),
          ))
        .get();

    final reprintFlag = isReprint ?? existingKitchenLogs.isNotEmpty;
    final additionalFlag = isAdditionalItems ?? false;

    await _db.transaction(() async {
      await _db.into(_db.printLogs).insert(
        PrintLogsCompanion.insert(
          id: _uuid.v4(),
          storeId: storeId,
          orderId: Value(orderId),
          shiftId: Value(activeShift?.id ?? order.shiftId),
          userId: userId,
          deviceId: Value(session?.activeDeviceId ?? order.deviceId),
          printType: kPrintTypeKitchen,
          copyNumber: Value(existingKitchenLogs.length + 1),
          createdAt: nowUtc,
        ),
      );

      await (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(
          isSavedOpenBill: const Value(true),
          kitchenPrintedAt: order.kitchenPrintedAt == null
              ? Value(nowUtc)
              : const Value.absent(),
          updatedAt: Value(nowUtc),
        ),
      );

      await _db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: _uuid.v4(),
          kind: 'rest_replay',
          entityType: 'order',
          entityId: orderId,
          action: 'order:print_log',
          endpoint: Value('/api/orders/$orderId/print-logs'),
          method: const Value('POST'),
          payloadJson: jsonEncode({'printType': kPrintTypeKitchen}),
          clientUpdatedAt: nowUtc,
          status: 'pending',
          createdAt: nowUtc,
        ),
      );
    });

    await ref.read(printerServiceProvider).printKitchenTicket(
          KitchenPrintPayload(
            storeName: receiptSettings?.headerStoreName ??
                session?.activeStoreName ??
                'BobKasir',
            receiptNumber: order.receiptNumber,
            createdAtUtc: order.createdAt,
            timezone: settings?.timezone ?? 'Asia/Jakarta',
            cashierName: session?.activeUserName,
            orderType: order.orderType,
            tableNumber: order.tableNumber,
            customerName: order.customerName,
            notes: order.notes,
            items: receiptItems,
            isReprint: reprintFlag,
            isAdditionalItems: additionalFlag,
          ),
        );

    await ref.read(syncEngineProvider).refreshCounts();
    if (state.activeOpenBillId == orderId) {
      await loadOpenBill(orderId);
    }
    state = state.copyWith(
      infoMessage: 'Struk dapur ${order.receiptNumber} dicetak.',
    );
    return true;
  }

  Future<bool> completeQuickCashCheckout() async {
    final activeShift = ref.read(activeShiftStreamProvider).asData?.value;
    if (activeShift == null) {
      state = state.copyWith(
        errorMessage: 'Buka shift kasir terlebih dahulu.',
      );
      return false;
    }

    final activeLines = state.activeLines;
    if (activeLines.isEmpty) {
      state = state.copyWith(errorMessage: 'Keranjang masih kosong.');
      return false;
    }

    final session = ref.read(activeSessionStreamProvider).asData?.value;
    final storeId = session?.activeStoreId;
    final userId = session?.activeUserId;
    if (storeId == null || userId == null) return false;

    final settings = ref.read(storeSettingsStreamProvider).asData?.value;
    final receiptSettings =
        ref.read(posReceiptSettingsStreamProvider).asData?.value;
    final timezone = settings?.timezone ?? 'Asia/Jakarta';
    final nowUtc = _nowUtc;
    final showTables = settings?.enableTablesOrderType ?? true;
    final orderTypeVal = showTables ? state.orderType : 'reguler';
    final tableVal = showTables && state.tableNumber.trim().isNotEmpty
        ? state.tableNumber.trim()
        : null;
    final customerVal =
        state.customerName.trim().isNotEmpty ? state.customerName.trim() : null;
    final notesVal = state.notes.trim().isNotEmpty ? state.notes.trim() : null;
    final hasHydratedHpp =
        session?.hppHydrated == true && (session?.activeUserRole == 'owner');

    if (state.isOpenBillLoaded) {
      final orderId = state.activeOpenBillId!;
      if (state.unsavedActiveLines.isNotEmpty) {
        final appended = await appendToOpenBill();
        if (!appended) return false;
      }
      final order = await (_db.select(_db.orders)
            ..where((o) => o.id.equals(orderId)))
          .getSingle();
      final remainingDue = math.max(
        0,
        order.totalAmount - order.dpDeduction - order.paidAmount,
      );
      final existingPayments = await (_db.select(_db.orderPayments)
            ..where((p) => p.orderId.equals(orderId)))
          .get();

      state = state.copyWith(isSubmitting: true, clearError: true);
      try {
        await _db.transaction(() async {
          if (remainingDue > 0) {
            await _db.addPaymentLocally(
              OrderPaymentsCompanion.insert(
                id: _uuid.v4(),
                storeId: storeId,
                orderId: orderId,
                shiftId: Value(activeShift.id),
                cashierId: userId,
                partIndex: Value(existingPayments.length + 1),
                method: 'cash',
                amount: remainingDue,
                receivedAmount: Value(remainingDue),
                changeAmount: const Value(0),
                paidAt: nowUtc,
              ),
            );
            await _db.enqueueOutboxItem(
              SyncOutboxCompanion.insert(
                mutationId: _uuid.v4(),
                kind: 'rest_replay',
                entityType: 'order',
                entityId: orderId,
                action: 'order:payment',
                endpoint: Value('/api/orders/$orderId/payments'),
                method: const Value('POST'),
                payloadJson: jsonEncode({
                  'method': 'cash',
                  'amount': remainingDue,
                  'receivedAmount': remainingDue,
                }),
                clientUpdatedAt: nowUtc,
                status: 'pending',
                createdAt: nowUtc,
              ),
            );
          }
        });

        await ref.read(syncEngineProvider).refreshCounts();
        startNewBill();
        state = state.copyWith(
          isSubmitting: false,
          infoMessage: 'Pembayaran ${order.receiptNumber} lunas.',
        );
        return true;
      } on Exception catch (e) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: 'Gagal menyelesaikan pembayaran: $e',
        );
        return false;
      }
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final created = await _persistNewOrderLocally(
        storeId: storeId,
        userId: userId,
        deviceId: session?.activeDeviceId,
        shiftId: activeShift.id,
        hasHydratedHpp: hasHydratedHpp,
        settings: settings,
        activeLines: activeLines,
        saveAsOpenBill: false,
        includeCashPayment: true,
        nowUtc: nowUtc,
      );
      final totals = created.totals;
      final receiptNumber = created.receiptNumber;
      final paymentAmount = totals.amountDue;

      await ref.read(printerServiceProvider).printReceipt(
            ReceiptPrintPayload(
              storeName: receiptSettings?.headerStoreName ??
                  session?.activeStoreName ??
                  'BobKasir',
              address: receiptSettings?.address,
              phone: receiptSettings?.phone,
              footerText: receiptSettings?.footerText,
              receiptNumber: receiptNumber,
              createdAtUtc: nowUtc,
              timezone: timezone,
              cashierName: session?.activeUserName,
              orderType: orderTypeVal,
              tableNumber: tableVal,
              customerName: customerVal,
              notes: notesVal,
              items: [
                for (var i = 0; i < activeLines.length; i++)
                  ReceiptItemLine(
                    productName: activeLines[i].productName,
                    qty: totals.calculatedItems[i].qty,
                    unit: activeLines[i].unit,
                    unitPrice: totals.calculatedItems[i].unitPrice,
                    lineTotal: totals.calculatedItems[i].lineTotal,
                    options:
                        activeLines[i].options.map((o) => o.optionName).toList(),
                    discountAmount: totals.calculatedItems[i].discountAmount,
                    notes: activeLines[i].notes,
                  ),
              ],
              subtotal: totals.subtotal,
              discountAmount: totals.discountAmount,
              dpDeduction: totals.dpDeduction,
              serviceAmount: totals.serviceAmount,
              taxAmount: totals.taxAmount,
              taxInclusive: totals.taxInclusive,
              roundingAmount: totals.roundingAmount,
              totalAmount: totals.totalAmount,
              paidAmount: paymentAmount,
              payments: [
                if (paymentAmount > 0)
                  ReceiptPaymentLine(
                    method: 'cash',
                    amount: paymentAmount,
                    receivedAmount: paymentAmount,
                  ),
              ],
              showCashierName: receiptSettings?.showCashierName ?? true,
              showTableNumber:
                  showTables && (receiptSettings?.showTableNumber ?? true),
              showOrderType:
                  showTables && (receiptSettings?.showOrderType ?? true),
              showCustomerName: receiptSettings?.showCustomerName ?? true,
              showTaxDetail: receiptSettings?.showTaxDetail ?? true,
            ),
          );

      await ref.read(syncEngineProvider).refreshCounts();
      startNewBill();
      state = state.copyWith(
        isSubmitting: false,
        infoMessage: 'Pembayaran $receiptNumber lunas.',
      );
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal memproses pembayaran: $e',
      );
      return false;
    }
  }
}

final posControllerProvider =
    NotifierProvider<PosController, PosCartState>(PosController.new);
