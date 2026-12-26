import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../utils/money.dart';
import 'tables.dart';

part 'app_database.g.dart';

class VariantGroupWithDetails {
  final VariantGroup group;
  final List<VariantOption> options;

  const VariantGroupWithDetails({
    required this.group,
    required this.options,
  });

  String get id => group.id;
  String get name => group.name;
  bool get isRequired => group.isRequired;
  String get selectionType => group.selectionType;
  int get sortOrder => group.sortOrder;
}

class OrderWithDetails {
  final Order order;
  final List<OrderItem> items;
  final List<OrderPayment> payments;

  const OrderWithDetails({
    required this.order,
    required this.items,
    required this.payments,
  });
}

LazyDatabase openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'bobkasir.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(tables: [
  Stores,
  LocalSessions,
  StaffDirectory,
  Categories,
  VariantGroups,
  VariantOptions,
  Products,
  ProductVariantGroups,
  StockMovements,
  Shifts,
  CashMovements,
  Reservations,
  Orders,
  OrderItems,
  OrderItemOptions,
  OrderPayments,
  CancelRequests,
  StoreSettingsLocal,
  ReceiptSettingsLocal,
  PrintLogs,
  SyncOutbox,
  AppPrefs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? openConnection());

  static const _uuid = Uuid();

  @override
  int get schemaVersion => 1;

  Stream<LocalSession?> watchActiveSession() {
    return (select(localSessions)..limit(1)).watchSingleOrNull();
  }

  Future<void> upsertSession(LocalSessionsCompanion companion) async {
    await into(localSessions).insertOnConflictUpdate(companion);
  }

  Future<void> clearAllStoreTables() async {
    await transaction(() async {
      await delete(localSessions).go();
      await delete(staffDirectory).go();
      await delete(categories).go();
      await delete(variantGroups).go();
      await delete(variantOptions).go();
      await delete(products).go();
      await delete(productVariantGroups).go();
      await delete(stockMovements).go();
      await delete(shifts).go();
      await delete(cashMovements).go();
      await delete(reservations).go();
      await delete(orderItemOptions).go();
      await delete(orderItems).go();
      await delete(orderPayments).go();
      await delete(cancelRequests).go();
      await delete(orders).go();
      await delete(storeSettingsLocal).go();
      await delete(receiptSettingsLocal).go();
      await delete(printLogs).go();
      await delete(syncOutbox).go();
      await delete(stores).go();
    });
  }

  Stream<List<StaffDirectoryData>> watchStaffDirectory() {
    return (select(staffDirectory)..orderBy([(s) => OrderingTerm.asc(s.name)])).watch();
  }

  Stream<List<Category>> watchCategories() {
    return (select(categories)..orderBy([
      (c) => OrderingTerm.asc(c.sortOrder),
      (c) => OrderingTerm.asc(c.name),
    ])).watch();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _buildVariantGroupsQuery({
    String? productId,
  }) {
    final joins = <Join>[
      leftOuterJoin(
        variantOptions,
        variantOptions.groupId.equalsExp(variantGroups.id),
      ),
    ];

    if (productId != null) {
      joins.add(
        innerJoin(
          productVariantGroups,
          productVariantGroups.variantGroupId.equalsExp(variantGroups.id) &
              productVariantGroups.productId.equals(productId),
        ),
      );
    }

    return select(variantGroups).join(joins)
      ..orderBy([
        OrderingTerm.asc(variantGroups.sortOrder),
        OrderingTerm.asc(variantGroups.name),
        OrderingTerm.asc(variantOptions.sortOrder),
        OrderingTerm.asc(variantOptions.name),
      ]);
  }

  List<VariantGroupWithDetails> _mapVariantGroupRows(List<TypedResult> rows) {
    final groupsMap = <String, VariantGroup>{};
    final optionsMap = <String, List<VariantOption>>{};

    for (final row in rows) {
      final group = row.readTable(variantGroups);
      groupsMap.putIfAbsent(group.id, () => group);
      optionsMap.putIfAbsent(group.id, () => []);

      final option = row.readTableOrNull(variantOptions);
      if (option != null) {
        optionsMap[group.id]!.add(option);
      }
    }

    return groupsMap.values.map((g) {
      return VariantGroupWithDetails(
        group: g,
        options: optionsMap[g.id] ?? const [],
      );
    }).toList();
  }

  Stream<List<VariantGroupWithDetails>> watchVariantGroups({String? productId}) {
    return _buildVariantGroupsQuery(productId: productId)
        .watch()
        .map(_mapVariantGroupRows);
  }

  Future<List<VariantGroupWithDetails>> getVariantGroups({String? productId}) async {
    final rows = await _buildVariantGroupsQuery(productId: productId).get();
    return _mapVariantGroupRows(rows);
  }

  Stream<List<Product>> watchProducts({String? categoryId, String? query}) {
    final q = select(products)..where((p) => p.deletedAt.isNull());
    if (categoryId != null && categoryId.isNotEmpty) {
      q.where((p) => p.categoryId.equals(categoryId));
    }
    if (query != null && query.trim().isNotEmpty) {
      final search = '%${query.trim()}%';
      q.where((p) => p.name.like(search) | p.sku.like(search));
    }
    q.orderBy([(p) => OrderingTerm.asc(p.name)]);
    return q.watch();
  }

  Future<Product?> findProductByBarcode(String sku) {
    return (select(products)
          ..where((p) => p.sku.equals(sku) & p.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<StoreSettingsLocalData?> watchStoreSettings() {
    return (select(storeSettingsLocal)..limit(1)).watchSingleOrNull();
  }

  Stream<ReceiptSettingsLocalData?> watchReceiptSettings() {
    return (select(receiptSettingsLocal)..limit(1)).watchSingleOrNull();
  }

  Stream<Shift?> watchActiveShiftForDevice(String deviceId) {
    return (select(shifts)
          ..where((s) => s.deviceId.equals(deviceId) & s.status.equals('open'))
          ..limit(1))
        .watchSingleOrNull();
  }

  Stream<List<Shift>> watchShifts() {
    return (select(shifts)..orderBy([(s) => OrderingTerm.desc(s.openedAt)])).watch();
  }

  Stream<List<Order>> watchOrders({String? shiftId, String? status}) {
    final q = select(orders);
    if (shiftId != null && shiftId.isNotEmpty) {
      q.where((o) => o.shiftId.equals(shiftId));
    }
    if (status != null && status.isNotEmpty) {
      q.where((o) => o.status.equals(status));
    }
    q.orderBy([(o) => OrderingTerm.desc(o.createdAt)]);
    return q.watch();
  }

  Stream<OrderWithDetails?> watchOrderWithDetails(String orderId) {
    final query = select(orders).join([
      leftOuterJoin(orderItems, orderItems.orderId.equalsExp(orders.id)),
      leftOuterJoin(orderPayments, orderPayments.orderId.equalsExp(orders.id)),
    ])..where(orders.id.equals(orderId));

    return query.watch().asyncMap((_) async {
      final order = await (select(orders)..where((o) => o.id.equals(orderId))).getSingleOrNull();
      if (order == null) return null;

      final items = await (select(orderItems)..where((i) => i.orderId.equals(orderId))).get();
      final payments = await (select(orderPayments)..where((p) => p.orderId.equals(orderId))).get();

      return OrderWithDetails(
        order: order,
        items: items,
        payments: payments,
      );
    });
  }

  Stream<List<CancelRequest>> watchPendingCancelRequests() {
    return (select(cancelRequests)
          ..where((c) => c.status.equals('pending'))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .watch();
  }

  Stream<List<Reservation>> watchReservations({DateTime? forDate}) {
    final q = select(reservations);
    if (forDate != null) {
      final startOfDay = DateTime(forDate.year, forDate.month, forDate.day);
      final endOfDay = DateTime(forDate.year, forDate.month, forDate.day, 23, 59, 59, 999);
      q.where((r) =>
          r.reservedAt.isBiggerOrEqualValue(startOfDay) &
          r.reservedAt.isSmallerOrEqualValue(endOfDay));
    }
    q.orderBy([(r) => OrderingTerm.asc(r.reservedAt)]);
    return q.watch();
  }

  Future<void> upsertOrderGraph({
    required OrdersCompanion order,
    required List<OrderItemsCompanion> items,
    List<OrderItemOptionsCompanion> options = const [],
    List<OrderPaymentsCompanion> payments = const [],
  }) async {
    await transaction(() async {
      await into(orders).insertOnConflictUpdate(order);
      for (final item in items) {
        await into(orderItems).insertOnConflictUpdate(item);
      }
      for (final option in options) {
        await into(orderItemOptions).insertOnConflictUpdate(option);
      }
      for (final payment in payments) {
        await into(orderPayments).insertOnConflictUpdate(payment);
      }
    });
  }

  Future<void> voidOrderItemLocally({
    required String orderId,
    required String itemId,
    required String voidReason,
    required String voidedById,
    DateTime? voidedAt,
  }) async {
    final now = voidedAt ?? DateTime.now();

    await transaction(() async {
      final item = await (select(orderItems)..where((i) => i.id.equals(itemId))).getSingleOrNull();
      if (item == null) {
        throw StateError('Item $itemId not found.');
      }
      if (item.isVoided) {
        return;
      }

      await (update(orderItems)..where((i) => i.id.equals(itemId))).write(
        OrderItemsCompanion(
          isVoided: const Value(true),
          voidReason: Value(voidReason),
          voidedById: Value(voidedById),
          voidedAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      if (item.productId != null) {
        final product =
            await (select(products)..where((p) => p.id.equals(item.productId!))).getSingleOrNull();
        if (product != null && product.trackStock) {
          final newStock = roundDecimalQty(product.stockQty + item.qty);
          await (update(products)..where((p) => p.id.equals(product.id))).write(
            ProductsCompanion(
              stockQty: Value(newStock),
              updatedAt: Value(now),
            ),
          );

          final movementId = _uuid.v4();
          await into(stockMovements).insert(
            StockMovementsCompanion.insert(
              id: movementId,
              storeId: item.storeId,
              productId: product.id,
              userId: voidedById,
              orderId: Value(orderId),
              type: 'in',
              deltaQty: item.qty,
              balanceAfter: newStock,
              reason: Value('VOID: $voidReason'),
              createdAt: now,
            ),
          );
        }
      }

      final parentOrder =
          await (select(orders)..where((o) => o.id.equals(orderId))).getSingleOrNull();
      if (parentOrder == null) {
        return;
      }

      final activeItems = await (select(orderItems)
            ..where((i) => i.orderId.equals(orderId) & i.isVoided.equals(false)))
          .get();

      final settings = await (select(storeSettingsLocal)
            ..where((s) => s.storeId.equals(parentOrder.storeId)))
          .getSingleOrNull();

      final billItemInputs = <BillItemInput>[];
      for (final ai in activeItems) {
        final itemOpts =
            await (select(orderItemOptions)..where((o) => o.orderItemId.equals(ai.id))).get();
        billItemInputs.add(
          BillItemInput(
            id: ai.id,
            name: ai.productName,
            qty: ai.qty,
            unitPrice: ai.unitPrice,
            unitCostPrice: ai.unitCostPrice ?? 0,
            discountType: ai.discountType,
            discountValue: ai.discountValue,
            options: itemOpts
                .map((opt) => BillItemOption(
                      id: opt.id,
                      name: opt.variantOptionName,
                      extraPrice: opt.extraPrice,
                      extraCostPrice: opt.extraCostPrice ?? 0,
                    ))
                .toList(),
          ),
        );
      }

      final billInput = BillCalcInput(
        items: billItemInputs,
        discountType: parentOrder.discountType,
        discountValue: parentOrder.discountValue,
        dpDeduction: parentOrder.dpDeduction,
      );

      final taxSettings = settings != null
          ? TaxServiceSettings(
              taxEnabled: settings.taxEnabled,
              taxRate: settings.taxRate,
              taxInclusive: settings.taxInclusive,
              serviceEnabled: settings.serviceEnabled,
              serviceRate: settings.serviceRate,
              roundingUnit: settings.roundingUnit,
            )
          : const TaxServiceSettings();

      final totals = calculateBillTotals(billInput, taxSettings);

      await (update(orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(
          subtotal: Value(totals.subtotal),
          discountAmount: Value(totals.discountAmount),
          serviceAmount: Value(totals.serviceAmount),
          taxAmount: Value(totals.taxAmount),
          taxInclusive: Value(totals.taxInclusive),
          roundingAmount: Value(totals.roundingAmount),
          totalAmount: Value(totals.totalAmount),
          totalCostAmount: parentOrder.totalCostAmount == null
              ? const Value.absent()
              : Value(totals.totalCostAmount),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<void> addPaymentLocally(OrderPaymentsCompanion payment) async {
    await transaction(() async {
      await into(orderPayments).insert(payment);

      final orderId = payment.orderId.value;
      final parentOrder =
          await (select(orders)..where((o) => o.id.equals(orderId))).getSingleOrNull();
      if (parentOrder == null) return;

      final allPayments =
          await (select(orderPayments)..where((p) => p.orderId.equals(orderId))).get();
      final totalPaid = allPayments.fold<int>(0, (sum, p) => sum + p.amount);

      final isFullyPaid = totalPaid >= parentOrder.totalAmount;
      final paidAt = payment.paidAt.present ? payment.paidAt.value : DateTime.now();

      await (update(orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(
          paidAmount: Value(totalPaid),
          status: isFullyPaid ? const Value('completed') : const Value.absent(),
          completedAt: isFullyPaid ? Value(paidAt) : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<int> enqueueOutboxItem(SyncOutboxCompanion item) async {
    return await into(syncOutbox).insert(item);
  }

  Future<List<SyncOutboxData>> getPendingOutboxFifo() async {
    return await (select(syncOutbox)
          ..where((s) => s.status.equals('pending'))
          ..orderBy([(s) => OrderingTerm.asc(s.id)]))
        .get();
  }

  Future<void> updateOutboxStatus({
    required int id,
    required String status,
    String? approvalAction,
    String? errorCode,
    String? errorMessage,
    int? retryCount,
  }) async {
    final companion = SyncOutboxCompanion(
      status: Value(status),
      approvalAction: approvalAction != null ? Value(approvalAction) : const Value.absent(),
      errorCode: errorCode != null ? Value(errorCode) : const Value.absent(),
      errorMessage: errorMessage != null ? Value(errorMessage) : const Value.absent(),
      retryCount: retryCount != null ? Value(retryCount) : const Value.absent(),
    );

    await (update(syncOutbox)..where((s) => s.id.equals(id))).write(companion);
  }

  Future<SyncOutboxData?> getOutboxItemById(int id) async {
    return await (select(syncOutbox)..where((s) => s.id.equals(id))).getSingleOrNull();
  }

  Future<void> deleteOutboxItem(int id) async {
    await (delete(syncOutbox)..where((s) => s.id.equals(id))).go();
  }

  Future<void> deleteOutboxItems(List<int> ids) async {
    if (ids.isEmpty) return;
    await (delete(syncOutbox)..where((s) => s.id.isIn(ids))).go();
  }

  Future<int> countOutboxByStatus(String status) async {
    final countExp = syncOutbox.id.count();
    final query = selectOnly(syncOutbox)
      ..where(syncOutbox.status.equals(status))
      ..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<void> updateOutboxPayload({
    required int id,
    required String payloadJson,
    String? status,
  }) async {
    await (update(syncOutbox)..where((s) => s.id.equals(id))).write(
      SyncOutboxCompanion(
        payloadJson: Value(payloadJson),
        status: status != null ? Value(status) : const Value.absent(),
      ),
    );
  }

  Future<String> buildOfflineOutboxBackupJson() async {
    final outboxEntries = await (select(syncOutbox)
          ..where((s) => s.status.isIn(['pending', 'needs_approval', 'failed']))
          ..orderBy([(s) => OrderingTerm.asc(s.id)]))
        .get();

    final unsyncedOrders =
        await (select(orders)..where((o) => o.status.equals('open'))).get();

    final unsyncedOrdersJson = <Map<String, dynamic>>[];
    for (final ord in unsyncedOrders) {
      final items = await (select(orderItems)..where((i) => i.orderId.equals(ord.id))).get();
      final payments =
          await (select(orderPayments)..where((p) => p.orderId.equals(ord.id))).get();

      unsyncedOrdersJson.add({
        'id': ord.id,
        'storeId': ord.storeId,
        'shiftId': ord.shiftId,
        'cashierId': ord.cashierId,
        'deviceId': ord.deviceId,
        'receiptNumber': ord.receiptNumber,
        'status': ord.status,
        'orderType': ord.orderType,
        'tableNumber': ord.tableNumber,
        'customerName': ord.customerName,
        'notes': ord.notes,
        'subtotal': ord.subtotal,
        'discountAmount': ord.discountAmount,
        'totalAmount': ord.totalAmount,
        'paidAmount': ord.paidAmount,
        'createdAt': ord.createdAt.toIso8601String(),
        'updatedAt': ord.updatedAt.toIso8601String(),
        'items': items
            .map((i) => {
                  'id': i.id,
                  'productId': i.productId,
                  'productName': i.productName,
                  'qty': i.qty,
                  'unitPrice': i.unitPrice,
                  'lineTotal': i.lineTotal,
                  'isVoided': i.isVoided,
                  'voidReason': i.voidReason,
                })
            .toList(),
        'payments': payments
            .map((p) => {
                  'id': p.id,
                  'method': p.method,
                  'amount': p.amount,
                  'paidAt': p.paidAt.toIso8601String(),
                })
            .toList(),
      });
    }

    final outboxJson = outboxEntries
        .map((o) => {
              'id': o.id,
              'mutationId': o.mutationId,
              'kind': o.kind,
              'entityType': o.entityType,
              'entityId': o.entityId,
              'action': o.action,
              'endpoint': o.endpoint,
              'method': o.method,
              'payloadJson': o.payloadJson,
              'clientUpdatedAt': o.clientUpdatedAt.toIso8601String(),
              'status': o.status,
              'approvalAction': o.approvalAction,
              'errorCode': o.errorCode,
              'errorMessage': o.errorMessage,
              'retryCount': o.retryCount,
              'createdAt': o.createdAt.toIso8601String(),
            })
        .toList();

    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '1.0',
      'outbox': outboxJson,
      'unsyncedOrders': unsyncedOrdersJson,
    };

    return jsonEncode(payload);
  }

  Future<String?> getPref(String key) async {
    final row = await (select(appPrefs)..where((p) => p.key.equals(key))).getSingleOrNull();
    return row?.valueJson;
  }

  Future<void> setPref(String key, String valueJson) async {
    await into(appPrefs).insertOnConflictUpdate(
      AppPrefsCompanion(
        key: Value(key),
        valueJson: Value(valueJson),
      ),
    );
  }

  Stream<String?> watchPref(String key) {
    return (select(appPrefs)..where((p) => p.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.valueJson);
  }

  Future<void> removePref(String key) async {
    await (delete(appPrefs)..where((p) => p.key.equals(key))).go();
  }
}
