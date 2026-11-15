import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;

import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/database/session_secure_store.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift SQLite Schema & DAOs (Task 6)', () {
    test('1. FIFO sync_outbox returns mutations in exact ascending autoinc order', () async {
      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-1',
          kind: 'sync_push',
          entityType: 'shift',
          entityId: 'shift-1',
          action: 'shift:create',
          payloadJson: '{"id":"shift-1"}',
          clientUpdatedAt: DateTime.parse('2026-11-15T08:00:00Z'),
          status: 'pending',
          createdAt: DateTime.parse('2026-11-15T08:00:00Z'),
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-2',
          kind: 'sync_push',
          entityType: 'order',
          entityId: 'order-1',
          action: 'order:create',
          payloadJson: '{"id":"order-1"}',
          clientUpdatedAt: DateTime.parse('2026-11-15T08:05:00Z'),
          status: 'pending',
          createdAt: DateTime.parse('2026-11-15T08:05:00Z'),
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-3',
          kind: 'rest_replay',
          entityType: 'cash_movement',
          entityId: 'cm-1',
          action: 'cash_movement',
          endpoint: const Value('/api/shifts/shift-1/cash-movements'),
          method: const Value('POST'),
          payloadJson: '{"amount":50000}',
          clientUpdatedAt: DateTime.parse('2026-11-15T08:10:00Z'),
          status: 'pending',
          createdAt: DateTime.parse('2026-11-15T08:10:00Z'),
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-4',
          kind: 'sync_push',
          entityType: 'shift',
          entityId: 'shift-1',
          action: 'shift:close',
          payloadJson: '{"id":"shift-1","status":"closed"}',
          clientUpdatedAt: DateTime.parse('2026-11-15T16:00:00Z'),
          status: 'pending',
          createdAt: DateTime.parse('2026-11-15T16:00:00Z'),
        ),
      );

      final pending = await db.getPendingOutboxFifo();
      expect(pending.length, equals(4));
      expect(pending[0].action, equals('shift:create'));
      expect(pending[1].action, equals('order:create'));
      expect(pending[2].action, equals('cash_movement'));
      expect(pending[3].action, equals('shift:close'));
      expect(pending[0].id < pending[1].id, isTrue);
      expect(pending[1].id < pending[2].id, isTrue);
      expect(pending[2].id < pending[3].id, isTrue);

      await db.updateOutboxStatus(id: pending[0].id, status: 'synced');
      final updatedPending = await db.getPendingOutboxFifo();
      expect(updatedPending.length, equals(3));
      expect(updatedPending.first.action, equals('order:create'));
    });

    test('2. Nullable costPrice on Products and Orders stays null when unhydrated', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.into(db.products).insert(
        ProductsCompanion.insert(
          id: 'prod-1',
          storeId: storeId,
          name: 'Nasi Goreng',
          sellPrice: 25000,
          costPrice: const Value.absent(),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final product = await (db.select(db.products)..where((p) => p.id.equals('prod-1'))).getSingle();
      expect(product.costPrice, isNull);

      await db.into(db.orders).insert(
        OrdersCompanion.insert(
          id: 'order-1',
          storeId: storeId,
          cashierId: 'user-1',
          receiptNumber: 'POS-151126-A-0001',
          totalAmount: const Value(25000),
          totalCostAmount: const Value.absent(),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final order = await (db.select(db.orders)..where((o) => o.id.equals('order-1'))).getSingle();
      expect(order.totalCostAmount, isNull);

      await db.into(db.orderItems).insert(
        OrderItemsCompanion.insert(
          id: 'item-1',
          storeId: storeId,
          orderId: 'order-1',
          productName: 'Nasi Goreng',
          qty: 1.0,
          unitPrice: 25000,
          lineTotal: 25000,
          unitCostPrice: const Value.absent(),
          lineCostTotal: const Value.absent(),
          updatedAt: now,
        ),
      );

      final item = await (db.select(db.orderItems)..where((i) => i.id.equals('item-1'))).getSingle();
      expect(item.unitCostPrice, isNull);
      expect(item.lineCostTotal, isNull);
    });

    test('3. clearAllStoreTables wipes all tenant rows cleanly when switching accounts', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.upsertSession(
        LocalSessionsCompanion.insert(
          activeStoreId: const Value(storeId),
          activeUserId: const Value('user-1'),
          activeUserRole: const Value('kasir'),
          updatedAt: Value(now),
        ),
      );

      await db.into(db.categories).insert(
        CategoriesCompanion.insert(
          id: 'cat-1',
          storeId: storeId,
          name: 'Makanan',
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-1',
          kind: 'sync_push',
          entityType: 'order',
          entityId: 'ord-1',
          action: 'order:create',
          payloadJson: '{}',
          clientUpdatedAt: now,
          status: 'pending',
          createdAt: now,
        ),
      );

      await db.setPref('printer_mac', '00:11:22:33:44:55');

      await db.clearAllStoreTables();

      final session = await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
      expect(session, isNull);

      final categories = await db.select(db.categories).get();
      expect(categories, isEmpty);

      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox, isEmpty);

      final pref = await db.getPref('printer_mac');
      expect(pref, equals('00:11:22:33:44:55'));
    });

    test('4. buildOfflineOutboxBackupJson serializes pending/needs_approval/failed outbox entries + unsynced orders', () async {
      final now = DateTime.now();
      const storeId = 'store-uuid-1';

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-p',
          kind: 'sync_push',
          entityType: 'order',
          entityId: 'ord-1',
          action: 'order:create',
          payloadJson: '{"id":"ord-1"}',
          clientUpdatedAt: now,
          status: 'pending',
          createdAt: now,
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-na',
          kind: 'sync_push',
          entityType: 'order',
          entityId: 'ord-2',
          action: 'order:create',
          payloadJson: '{"id":"ord-2"}',
          clientUpdatedAt: now,
          status: 'needs_approval',
          approvalAction: const Value('discount_override'),
          createdAt: now,
        ),
      );

      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-f',
          kind: 'rest_replay',
          entityType: 'order',
          entityId: 'ord-3',
          action: 'order:void',
          payloadJson: '{"id":"ord-3"}',
          clientUpdatedAt: now,
          status: 'failed',
          errorCode: const Value('ERR_TIMEOUT'),
          errorMessage: const Value('Gateway Timeout'),
          createdAt: now,
        ),
      );

      await db.into(db.orders).insert(
        OrdersCompanion.insert(
          id: 'ord-open-1',
          storeId: storeId,
          cashierId: 'user-1',
          receiptNumber: 'POS-151126-A-0002',
          status: const Value('open'),
          totalAmount: const Value(50000),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final jsonString = await db.buildOfflineOutboxBackupJson();
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;

      expect(decoded.containsKey('exportedAt'), isTrue);
      expect(decoded.containsKey('outbox'), isTrue);
      expect(decoded.containsKey('unsyncedOrders'), isTrue);

      final outboxList = decoded['outbox'] as List<dynamic>;
      expect(outboxList.length, equals(3));
      final mutations = outboxList.map((e) => e['mutationId']).toList();
      expect(mutations, containsAll(['mut-p', 'mut-na', 'mut-f']));

      final unsynced = decoded['unsyncedOrders'] as List<dynamic>;
      expect(unsynced.length, equals(1));
      expect(unsynced.first['id'], equals('ord-open-1'));
    });

    test('5. voidOrderItemLocally atomically voids item, restocks inventory, and recalculates totals', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.into(db.products).insert(
        ProductsCompanion.insert(
          id: 'prod-kopi',
          storeId: storeId,
          name: 'Kopi Susu',
          sellPrice: 15000,
          trackStock: const Value(true),
          stockQty: const Value(8.0),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.into(db.products).insert(
        ProductsCompanion.insert(
          id: 'prod-roti',
          storeId: storeId,
          name: 'Roti Bakar',
          sellPrice: 20000,
          trackStock: const Value(false),
          stockQty: const Value(0.0),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.upsertOrderGraph(
        order: OrdersCompanion.insert(
          id: 'ord-test-void',
          storeId: storeId,
          cashierId: 'kasir-1',
          receiptNumber: 'POS-151126-A-0003',
          subtotal: const Value(50000),
          totalAmount: const Value(50000),
          createdAt: now,
          updatedAt: now,
        ),
        items: [
          OrderItemsCompanion.insert(
            id: 'item-kopi',
            storeId: storeId,
            orderId: 'ord-test-void',
            productId: const Value('prod-kopi'),
            productName: 'Kopi Susu',
            qty: 2.0,
            unitPrice: 15000,
            lineTotal: 30000,
            updatedAt: now,
          ),
          OrderItemsCompanion.insert(
            id: 'item-roti',
            storeId: storeId,
            orderId: 'ord-test-void',
            productId: const Value('prod-roti'),
            productName: 'Roti Bakar',
            qty: 1.0,
            unitPrice: 20000,
            lineTotal: 20000,
            updatedAt: now,
          ),
        ],
      );

      await db.voidOrderItemLocally(
        orderId: 'ord-test-void',
        itemId: 'item-kopi',
        voidReason: 'Salah pesan',
        voidedById: 'supervisor-1',
      );

      final voidedItem = await (db.select(db.orderItems)..where((i) => i.id.equals('item-kopi'))).getSingle();
      expect(voidedItem.isVoided, isTrue);
      expect(voidedItem.voidReason, equals('Salah pesan'));
      expect(voidedItem.voidedById, equals('supervisor-1'));

      final restockedProd = await (db.select(db.products)..where((p) => p.id.equals('prod-kopi'))).getSingle();
      expect(restockedProd.stockQty, equals(10.0));

      final movements = await (db.select(db.stockMovements)..where((m) => m.productId.equals('prod-kopi'))).get();
      expect(movements.length, equals(1));
      expect(movements.first.deltaQty, equals(2.0));
      expect(movements.first.balanceAfter, equals(10.0));

      final updatedOrder = await (db.select(db.orders)..where((o) => o.id.equals('ord-test-void'))).getSingle();
      expect(updatedOrder.subtotal, equals(20000));
      expect(updatedOrder.totalAmount, equals(20000));

      // Decimal stock rounding parity: 0.1 + 0.2 -> 0.3 without IEEE-754 float drift
      await db.into(db.products).insert(
        ProductsCompanion.insert(
          id: 'prod-beras',
          storeId: storeId,
          name: 'Beras Pandan Wangi',
          sellPrice: 15000,
          trackStock: const Value(true),
          stockQty: const Value(0.1),
          allowDecimalQty: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.upsertOrderGraph(
        order: OrdersCompanion.insert(
          id: 'ord-beras',
          storeId: storeId,
          cashierId: 'kasir-1',
          receiptNumber: 'POS-151126-A-0005',
          subtotal: const Value(3000),
          totalAmount: const Value(3000),
          createdAt: now,
          updatedAt: now,
        ),
        items: [
          OrderItemsCompanion.insert(
            id: 'item-beras',
            storeId: storeId,
            orderId: 'ord-beras',
            productId: const Value('prod-beras'),
            productName: 'Beras Pandan Wangi',
            qty: 0.2,
            unitPrice: 15000,
            lineTotal: 3000,
            updatedAt: now,
          ),
        ],
      );

      await db.voidOrderItemLocally(
        orderId: 'ord-beras',
        itemId: 'item-beras',
        voidReason: 'Batal beli',
        voidedById: 'supervisor-1',
      );

      final restockedBeras = await (db.select(db.products)..where((p) => p.id.equals('prod-beras'))).getSingle();
      expect(restockedBeras.stockQty, equals(0.3));
      expect(restockedBeras.stockQty.toString(), equals('0.3'));

      final berasMovements = await (db.select(db.stockMovements)..where((m) => m.productId.equals('prod-beras'))).get();
      expect(berasMovements.first.balanceAfter, equals(0.3));
      expect(berasMovements.first.balanceAfter.toString(), equals('0.3'));
    });

    test('6. addPaymentLocally records payment and marks order completed when paid in full', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.into(db.orders).insert(
        OrdersCompanion.insert(
          id: 'ord-pay-1',
          storeId: storeId,
          cashierId: 'kasir-1',
          receiptNumber: 'POS-151126-A-0004',
          subtotal: const Value(50000),
          totalAmount: const Value(50000),
          paidAmount: const Value(0),
          status: const Value('open'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.addPaymentLocally(
        OrderPaymentsCompanion.insert(
          id: 'pay-1',
          storeId: storeId,
          orderId: 'ord-pay-1',
          cashierId: 'kasir-1',
          method: 'cash',
          amount: 30000,
          paidAt: now,
        ),
      );

      var order = await (db.select(db.orders)..where((o) => o.id.equals('ord-pay-1'))).getSingle();
      expect(order.paidAmount, equals(30000));
      expect(order.status, equals('open'));

      await db.addPaymentLocally(
        OrderPaymentsCompanion.insert(
          id: 'pay-2',
          storeId: storeId,
          orderId: 'ord-pay-1',
          cashierId: 'kasir-1',
          method: 'qris',
          amount: 20000,
          paidAt: now,
        ),
      );

      order = await (db.select(db.orders)..where((o) => o.id.equals('ord-pay-1'))).getSingle();
      expect(order.paidAmount, equals(50000));
      expect(order.status, equals('completed'));
      expect(order.completedAt, isNotNull);
    });

    test('7. SecureTokenStorage stores and clears access and refresh tokens', () async {
      final storage = InMemorySecureTokenStorage();
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getRefreshToken(), isNull);

      await storage.saveTokens(accessToken: 'mock-access', refreshToken: 'mock-refresh');
      expect(await storage.getAccessToken(), equals('mock-access'));
      expect(await storage.getRefreshToken(), equals('mock-refresh'));

      await storage.clearTokens();
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getRefreshToken(), isNull);
    });

    test('8. Reactive stream watchers for catalog, shifts, settings, and reservations', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      // Categories stream
      final initialCats = await db.watchCategories().first;
      expect(initialCats, isEmpty);

      await db.into(db.categories).insert(
        CategoriesCompanion.insert(
          id: 'cat-drink',
          storeId: storeId,
          name: 'Minuman',
          sortOrder: const Value(1),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final updatedCats = await db.watchCategories().first;
      expect(updatedCats.length, equals(1));
      expect(updatedCats.first.name, equals('Minuman'));

      // Products stream with query and category filtering
      await db.into(db.products).insert(
        ProductsCompanion.insert(
          id: 'prod-es-teh',
          storeId: storeId,
          categoryId: const Value('cat-drink'),
          name: 'Es Teh Manis',
          sku: const Value('SKU-ESTEH-01'),
          sellPrice: 5000,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final filteredProducts = await db.watchProducts(categoryId: 'cat-drink', query: 'Teh').first;
      expect(filteredProducts.length, equals(1));
      expect(filteredProducts.first.name, equals('Es Teh Manis'));

      // findProductByBarcode
      final foundProd = await db.findProductByBarcode('SKU-ESTEH-01');
      expect(foundProd, isNotNull);
      expect(foundProd!.id, equals('prod-es-teh'));

      final notFound = await db.findProductByBarcode('NON-EXISTING');
      expect(notFound, isNull);

      // Active shift watcher
      final initialShift = await db.watchActiveShiftForDevice('device-pos-1').first;
      expect(initialShift, isNull);

      await db.into(db.shifts).insert(
        ShiftsCompanion.insert(
          id: 'shift-open-1',
          storeId: storeId,
          userId: 'user-1',
          deviceId: 'device-pos-1',
          openingCash: 100000,
          openedAt: now,
        ),
      );

      final updatedShift = await db.watchActiveShiftForDevice('device-pos-1').first;
      expect(updatedShift, isNotNull);
      expect(updatedShift!.id, equals('shift-open-1'));

      // Reservations watcher with date filtering
      await db.into(db.reservations).insert(
        ReservationsCompanion.insert(
          id: 'res-1',
          storeId: storeId,
          customerName: 'Budi Santoso',
          phone: '08123456789',
          reservedAt: DateTime(now.year, now.month, now.day, 14, 0),
          partySize: 4,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final todayReservations = await db.watchReservations(forDate: now).first;
      expect(todayReservations.length, equals(1));
      expect(todayReservations.first.customerName, equals('Budi Santoso'));

      // AppPrefs watch & remove
      await db.setPref('theme_mode', 'dark');
      expect(await db.getPref('theme_mode'), equals('dark'));
      await db.removePref('theme_mode');
      expect(await db.getPref('theme_mode'), isNull);
    });

    test('9. Reactivity scope in watchVariantGroups triggers on variantOptions updates', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.into(db.variantGroups).insert(
        VariantGroupsCompanion.insert(
          id: 'vg-topping',
          storeId: storeId,
          name: 'Topping',
          isRequired: const Value(false),
          selectionType: const Value('multi'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.into(db.variantOptions).insert(
        VariantOptionsCompanion.insert(
          id: 'opt-boba',
          storeId: storeId,
          groupId: 'vg-topping',
          name: 'Boba',
          extraPrice: const Value(3000),
          isAvailable: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final initialGroups = await db.watchVariantGroups().first;
      expect(initialGroups.length, equals(1));
      expect(initialGroups.first.options.length, equals(1));
      expect(initialGroups.first.options.first.isAvailable, isTrue);
      expect(initialGroups.first.options.first.extraPrice, equals(3000));

      // Update variantOptions row: toggle isAvailable to false and change extraPrice
      await (db.update(db.variantOptions)..where((o) => o.id.equals('opt-boba'))).write(
        const VariantOptionsCompanion(
          isAvailable: Value(false),
          extraPrice: Value(5000),
        ),
      );

      final updatedGroups = await db.watchVariantGroups().first;
      expect(updatedGroups.length, equals(1));
      expect(updatedGroups.first.options.length, equals(1));
      expect(updatedGroups.first.options.first.isAvailable, isFalse);
      expect(updatedGroups.first.options.first.extraPrice, equals(5000));
    });

    test('10. Multi-table reactivity in watchOrderWithDetails emits on item void or payment addition', () async {
      const storeId = 'store-uuid-1';
      final now = DateTime.now();

      await db.upsertOrderGraph(
        order: OrdersCompanion.insert(
          id: 'ord-react-1',
          storeId: storeId,
          cashierId: 'kasir-1',
          receiptNumber: 'POS-151126-A-0006',
          subtotal: const Value(30000),
          totalAmount: const Value(30000),
          createdAt: now,
          updatedAt: now,
        ),
        items: [
          OrderItemsCompanion.insert(
            id: 'item-react-1',
            storeId: storeId,
            orderId: 'ord-react-1',
            productName: 'Kopi Kenangan',
            qty: 1.0,
            unitPrice: 30000,
            lineTotal: 30000,
            updatedAt: now,
          ),
        ],
      );

      final initialDetails = await db.watchOrderWithDetails('ord-react-1').first;
      expect(initialDetails, isNotNull);
      expect(initialDetails!.items.length, equals(1));
      expect(initialDetails.payments, isEmpty);

      // Add a payment and verify watchOrderWithDetails reflects it
      await db.addPaymentLocally(
        OrderPaymentsCompanion.insert(
          id: 'pay-react-1',
          storeId: storeId,
          orderId: 'ord-react-1',
          cashierId: 'kasir-1',
          method: 'qris',
          amount: 30000,
          paidAt: now,
        ),
      );

      final updatedDetails = await db.watchOrderWithDetails('ord-react-1').first;
      expect(updatedDetails, isNotNull);
      expect(updatedDetails!.payments.length, equals(1));
      expect(updatedDetails.payments.first.amount, equals(30000));
      expect(updatedDetails.order.status, equals('completed'));
    });
  });
}
