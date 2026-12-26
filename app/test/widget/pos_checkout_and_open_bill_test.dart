import 'dart:async';

import 'package:bobkasir/app.dart';
import 'package:bobkasir/core/config/app_config.dart';
import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/database/session_secure_store.dart';
import 'package:bobkasir/core/network/api_client.dart';
import 'package:bobkasir/core/network/api_error.dart';
import 'package:bobkasir/core/network/socket_service.dart';
import 'package:bobkasir/core/platform/barcode_service.dart';
import 'package:bobkasir/core/platform/device_info_port.dart';
import 'package:bobkasir/core/platform/printer_service.dart';
import 'package:bobkasir/core/sync/sync_engine.dart';
import 'package:bobkasir/core/theme/bobkasir_theme.dart';
import 'package:bobkasir/features/auth/state/auth_controller.dart';
import 'package:bobkasir/features/pos/presentation/cart_receipt_panel.dart';
import 'package:bobkasir/features/pos/presentation/pos_screen.dart';
import 'package:bobkasir/features/pos/state/pos_controller.dart';
import 'package:bobkasir/features/shared/widgets/pin_pad_modal.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ApiCall {
  final String method;
  final String path;
  final dynamic data;

  const _ApiCall({
    required this.method,
    required this.path,
    this.data,
  });
}

class _FakeApiClient implements ApiClient {
  final List<_ApiCall> calls = [];
  final Map<String, FutureOr<dynamic> Function(_ApiCall call)> postHandlers = {};
  final Map<String, FutureOr<dynamic> Function(_ApiCall call)> getHandlers = {};

  @override
  Dio get dio => throw UnimplementedError('Dio is mocked in widget tests');

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final call = _ApiCall(method: 'GET', path: path, data: queryParameters);
    calls.add(call);
    if (getHandlers.containsKey(path)) {
      final res = await getHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: res as T,
        statusCode: 200,
      );
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final call = _ApiCall(method: 'POST', path: path, data: data);
    calls.add(call);
    if (postHandlers.containsKey(path)) {
      final res = await postHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: res as T,
        statusCode: 200,
      );
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall(method: 'PATCH', path: path, data: data));
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall(method: 'DELETE', path: path, data: data));
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall(method: 'UPLOAD', path: path, data: extraData));
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 201,
    );
  }
}

class _FakeSocketService implements SocketService {
  final StreamController<SocketEvent> _controller =
      StreamController<SocketEvent>.broadcast();

  @override
  void connect({String? baseUrl, required String accessToken}) {}

  @override
  void disconnect() {}

  @override
  void dispose() => unawaited(_controller.close());

  @override
  Stream<SocketEvent> get events => _controller.stream;

  @override
  bool get isConnected => false;
}

class _FakeDeviceInfoPort implements DeviceInfoPort {
  @override
  String? get cachedFingerprint => 'fp-tablet-pos';

  @override
  Future<String> getDeviceFingerprint() async => 'fp-tablet-pos';

  @override
  Future<String> getDeviceName() async => 'Tablet POS 1';

  @override
  Future<DeviceIdentity> getDeviceIdentity() async => const DeviceIdentity(
        deviceFingerprint: 'fp-tablet-pos',
        deviceName: 'Tablet POS 1',
        platform: 'android',
      );
}

class _RecordingPrinterService implements PrinterService {
  final List<ReceiptPrintPayload> receiptPrints = [];
  final List<KitchenPrintPayload> kitchenPrints = [];
  final List<VoidSlipPrintPayload> voidSlipPrints = [];
  bool connected = true;

  _RecordingPrinterService();

  @override
  Future<bool> connect(String macAddress) async {
    connected = true;
    return true;
  }

  @override
  Future<bool> disconnect() async {
    connected = false;
    return true;
  }

  @override
  Future<bool> isBluetoothEnabled() async => true;

  @override
  Future<bool> isBluetoothPermissionGranted() async => true;

  @override
  Future<bool> isConnected() async => connected;

  @override
  Future<bool> openCashDrawer({int pin = 2}) async => true;

  @override
  Future<bool> printBytes(
    List<int> bytes, {
    int chunkSize = 512,
    int chunkDelayMs = 20,
  }) async =>
      true;

  @override
  Future<bool> printDashboardSummary(DashboardSummaryPrintPayload payload) async =>
      true;

  @override
  Future<bool> printKitchenTicket(KitchenPrintPayload payload) async {
    kitchenPrints.add(payload);
    return true;
  }

  @override
  Future<bool> printRasterChunks(
    List<List<int>> chunks, {
    int chunkDelayMs = 25,
  }) async =>
      true;

  @override
  Future<bool> printReceipt(
    ReceiptPrintPayload payload, {
    PrintMode mode = PrintMode.escPosText,
  }) async {
    receiptPrints.add(payload);
    return true;
  }

  @override
  Future<bool> printShiftReport(ShiftReportPrintPayload payload) async => true;

  @override
  Future<bool> printTestSlip({
    String storeName = 'BobKasir',
    PaperWidth paperWidth = PaperWidth.mm58,
    String timezone = 'Asia/Jakarta',
  }) async =>
      true;

  @override
  Future<bool> printVoidSlip(VoidSlipPrintPayload payload) async {
    voidSlipPrints.add(payload);
    return true;
  }

  @override
  Future<List<PrinterDeviceInfo>> scanPairedDevices() async => const [];
}

class _TestBarcodeService extends MobileBarcodeService {
  final StreamController<String> _manualController =
      StreamController<String>.broadcast();

  @override
  Stream<String> get hidBarcodes =>
      StreamGroupMerge.merge([super.hidBarcodes, _manualController.stream]);

  void emitBarcode(String code) {
    _manualController.add(code);
  }

  @override
  void dispose() {
    unawaited(_manualController.close());
    super.dispose();
  }
}

class StreamGroupMerge {
  static Stream<T> merge<T>(List<Stream<T>> streams) {
    final controller = StreamController<T>.broadcast();
    final subs = <StreamSubscription<T>>[];
    for (final s in streams) {
      subs.add(s.listen(controller.add, onError: controller.addError));
    }
    controller.onCancel = () {
      for (final sub in subs) {
        sub.cancel();
      }
    };
    return controller.stream;
  }
}

AppDatabase _createMemoryDb() {
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

Future<void> _seedBaseStore(
  AppDatabase db, {
  String role = 'kasir',
  String userId = 'user-kasir-1',
  String userName = 'Rina Kasir',
  bool withOpenShift = true,
  bool enableTablesOrderType = true,
  bool enableKitchenReceipt = true,
  double cashierMaxDiscountPct = 10.0,
  bool taxEnabled = false,
  double taxRate = 11.0,
}) async {
  final now = DateTime.parse('2026-11-18T08:00:00Z');
  await db.upsertSession(
    LocalSessionsCompanion.insert(
      id: const Value('active'),
      activeStoreId: const Value('store-1'),
      activeUserId: Value(userId),
      activeDeviceId: const Value('dev-1'),
      activeUserRole: Value(role),
      activeUserName: Value(userName),
      activeStoreName: const Value('Kedai Terakota'),
      activeUserEmail: const Value('kasir@kedai.id'),
      subscriptionPlan: const Value('monthly'),
      subscriptionStatus: const Value('active'),
      lastServerTimeIso: Value(now.toIso8601String()),
      lastOnlineAtIso: Value(now.toIso8601String()),
      lastObservedWallIso: Value(now.toIso8601String()),
      currentPeriodEndsAtIso:
          Value(now.add(const Duration(days: 30)).toIso8601String()),
      graceEndsAtIso:
          Value(now.add(const Duration(days: 32)).toIso8601String()),
    ),
  );

  await db.into(db.storeSettingsLocal).insertOnConflictUpdate(
    StoreSettingsLocalCompanion.insert(
      storeId: 'store-1',
      enableTablesOrderType: Value(enableTablesOrderType),
      enableKitchenReceipt: Value(enableKitchenReceipt),
      enableReservations: const Value(false),
      timezone: const Value('Asia/Jakarta'),
      taxEnabled: Value(taxEnabled),
      taxRate: Value(taxRate),
      cashierMaxDiscountPct: Value(cashierMaxDiscountPct),
      updatedAt: now,
    ),
  );

  await db.into(db.receiptSettingsLocal).insertOnConflictUpdate(
    ReceiptSettingsLocalCompanion.insert(
      storeId: 'store-1',
      headerStoreName: const Value('Kedai Terakota'),
      updatedAt: now,
    ),
  );

  // Supervisor PIN '123456' node scrypt verifier from offline_crypto_test.dart
  const ownerVerifier =
      'scrypt\$a1b2c3d4e5f60718293a4b5c6d7e8f90\$bf6bdd1693dc31289e14d0eca9d8dd21d9e5d6945a99a798b2bbd904873d4578';

  await db.into(db.staffDirectory).insertOnConflictUpdate(
    StaffDirectoryCompanion.insert(
      id: 'user-owner-1',
      storeId: 'store-1',
      name: 'Budi Owner',
      role: 'owner',
      status: const Value('active'),
      pinOfflineVerifier: const Value(ownerVerifier),
      updatedAt: Value(now),
    ),
  );

  await db.into(db.staffDirectory).insertOnConflictUpdate(
    StaffDirectoryCompanion.insert(
      id: 'user-kasir-1',
      storeId: 'store-1',
      name: 'Rina Kasir',
      role: 'kasir',
      status: const Value('active'),
      updatedAt: Value(now),
    ),
  );

  if (withOpenShift) {
    await db.into(db.shifts).insertOnConflictUpdate(
      ShiftsCompanion.insert(
        id: 'shift-1',
        storeId: 'store-1',
        userId: userId,
        deviceId: 'dev-1',
        openingCash: 100000,
        openedAt: now,
        status: const Value('open'),
      ),
    );
  }
}

void main() {
  group('Task 12 Kasir POS Workspace, Variants & Open Bill Void Protection', () {
    testWidgets(
      '1. Product without imageUrl renders Compact Text Card and turning off enableTablesOrderType & enableKitchenReceipt hides F&B/kitchen controls',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createMemoryDb();
        addTearDown(() => db.close());
        final now = DateTime.parse('2026-11-18T08:00:00Z');

        await _seedBaseStore(
          db,
          enableTablesOrderType: false,
          enableKitchenReceipt: false,
        );

        await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: 'cat-1',
            storeId: 'store-1',
            name: 'Minuman',
            sortOrder: const Value(1),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-kopi',
            storeId: 'store-1',
            categoryId: const Value('cat-1'),
            name: 'Kopi Susu',
            sellPrice: 20000,
            unit: const Value('cup'),
            trackStock: const Value(true),
            stockQty: const Value(12.0),
            imageUrl: const Value(null),
            localImagePath: const Value(null),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final fakeApi = _FakeApiClient();
        final printer = _RecordingPrinterService();
        final barcodeSvc = _TestBarcodeService();
        addTearDown(barcodeSvc.dispose);
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => now,
        );
        addTearDown(syncEngine.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              printerServiceProvider.overrideWithValue(printer),
              barcodeServiceProvider.overrideWithValue(barcodeSvc),
              syncEngineProvider.overrideWithValue(syncEngine),
              posClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const Scaffold(body: PosScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Compact Text Card assertions: 2-letter uppercase initial + stock badge + name + unit + tabular price
        expect(find.text('KS'), findsOneWidget);
        expect(find.textContaining('12 cup'), findsOneWidget);
        expect(find.text('Kopi Susu'), findsOneWidget);
        expect(find.text('Rp20.000'), findsOneWidget);
        expect(find.byType(Image), findsNothing);

        // Retail mode toggles OFF: no table number, no orderType chips, no kitchen print button
        expect(find.byKey(const Key('pos_table_number_input')), findsNothing);
        expect(find.byKey(const Key('pos_order_type_selector')), findsNothing);
        expect(find.byKey(const Key('pos_print_kitchen_btn')), findsNothing);
        expect(find.text('Cetak Dapur'), findsNothing);
        expect(find.text('Nomor Meja'), findsNothing);
      },
    );

    testWidgets(
      '2. Saved Open Bill line disables - decrement; kasir Void Item enforces reason + Supervisor PIN, sets isVoided=true, recalculates total, queues /void, and prints void_slip',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createMemoryDb();
        addTearDown(() => db.close());
        final now = DateTime.parse('2026-11-18T08:00:00Z');

        await _seedBaseStore(
          db,
          role: 'kasir',
          userId: 'user-kasir-1',
          userName: 'Rina Kasir',
          enableTablesOrderType: true,
          enableKitchenReceipt: true,
        );

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-kopi',
            storeId: 'store-1',
            name: 'Kopi Susu',
            sellPrice: 20000,
            unit: const Value('cup'),
            trackStock: const Value(true),
            stockQty: const Value(7.0),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-roti',
            storeId: 'store-1',
            name: 'Roti Bakar',
            sellPrice: 15000,
            unit: const Value('porsi'),
            trackStock: const Value(false),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.upsertOrderGraph(
          order: OrdersCompanion.insert(
            id: 'ord-open-1',
            storeId: 'store-1',
            shiftId: const Value('shift-1'),
            cashierId: 'user-kasir-1',
            deviceId: const Value('dev-1'),
            receiptNumber: 'POS-181126-A-0001',
            status: const Value('open'),
            orderType: const Value('dine_in'),
            tableNumber: const Value('Meja 04'),
            isSavedOpenBill: const Value(true),
            subtotal: const Value(75000),
            totalAmount: const Value(75000),
            createdAt: now,
            updatedAt: now,
          ),
          items: [
            OrderItemsCompanion.insert(
              id: 'item-kopi',
              storeId: 'store-1',
              orderId: 'ord-open-1',
              productId: const Value('prod-kopi'),
              productName: 'Kopi Susu',
              unit: const Value('cup'),
              qty: 3.0,
              unitPrice: 20000,
              lineTotal: 60000,
              updatedAt: now,
            ),
            OrderItemsCompanion.insert(
              id: 'item-roti',
              storeId: 'store-1',
              orderId: 'ord-open-1',
              productId: const Value('prod-roti'),
              productName: 'Roti Bakar',
              unit: const Value('porsi'),
              qty: 1.0,
              unitPrice: 15000,
              lineTotal: 15000,
              updatedAt: now,
            ),
          ],
        );

        final fakeApi = _FakeApiClient();
        fakeApi.postHandlers['/api/auth/verify-supervisor-pin'] = (call) {
          final body = call.data as Map<String, dynamic>;
          if (body['pin'] != '123456') {
            throw const AppApiException(
              403,
              'SUPERVISOR_PIN_REQUIRED',
              'PIN Owner atau Manager tidak valid.',
            );
          }
          return {
            'approvalToken': 'tok-sup-void-1',
            'approver': {'id': 'user-owner-1', 'name': 'Budi Owner', 'role': 'owner'},
          };
        };

        final printer = _RecordingPrinterService();
        final barcodeSvc = _TestBarcodeService();
        addTearDown(barcodeSvc.dispose);
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => now,
        );
        addTearDown(syncEngine.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              printerServiceProvider.overrideWithValue(printer),
              barcodeServiceProvider.overrideWithValue(barcodeSvc),
              syncEngineProvider.overrideWithValue(syncEngine),
              connectivityStatusProvider.overrideWithValue(true),
              posClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const Scaffold(body: PosScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open Bill Terbuka sheet and load ord-open-1
        await tester.tap(find.byKey(const Key('pos_open_bills_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('open_bill_load_ord-open-1')));
        await tester.pumpAndSettle();

        // Check '-' button on saved line 'item-kopi' (qty=3) is disabled
        final decFinder = find.byKey(const Key('cart_line_dec_item-kopi'));
        expect(decFinder, findsOneWidget);
        final decButton = tester.widget<IconButton>(decFinder);
        expect(decButton.onPressed, isNull);

        // No direct delete button on saved line
        expect(find.byKey(const Key('cart_line_remove_item-kopi')), findsNothing);

        // Tap Void Item on item-kopi
        await tester.tap(find.byKey(const Key('cart_line_void_item-kopi')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('pos_void_reason_dialog')), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('pos_void_reason_input')),
          'Tamu batal pesan kopi',
        );
        await tester.tap(find.byKey(const Key('pos_void_reason_confirm_btn')));
        await tester.pumpAndSettle();

        // Kasir must enter Supervisor PIN
        expect(find.byKey(const Key('pin_pad_confirm_btn')), findsOneWidget);
        for (final d in ['1', '2', '3', '4', '5', '6']) {
          await tester.tap(find.byKey(Key('numpad_key_$d')));
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('pin_pad_confirm_btn')));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Verify item-kopi isVoided=true in DB, stock restored to 10.0, order total recalculated to Rp15.000
        final itemRow = await (db.select(db.orderItems)
              ..where((i) => i.id.equals('item-kopi')))
            .getSingle();
        expect(itemRow.isVoided, isTrue);
        expect(itemRow.voidReason, 'Tamu batal pesan kopi');

        final prodRow = await (db.select(db.products)
              ..where((p) => p.id.equals('prod-kopi')))
            .getSingle();
        expect(prodRow.stockQty, 10.0);

        final ordRow = await (db.select(db.orders)
              ..where((o) => o.id.equals('ord-open-1')))
            .getSingle();
        expect(ordRow.subtotal, 15000);
        expect(ordRow.totalAmount, 15000);

        // Verify void_slip print recorded in PrinterService + PrintLogs table
        expect(printer.voidSlipPrints.length, 1);
        expect(printer.voidSlipPrints.first.voidReason, 'Tamu batal pesan kopi');
        final printLogs = await db.select(db.printLogs).get();
        expect(
          printLogs.any((l) => l.orderId == 'ord-open-1' && l.printType == 'void_slip'),
          isTrue,
        );

        // Verify outbox entry queued for POST /api/orders/ord-open-1/items/item-kopi/void
        final outbox = await db.select(db.syncOutbox).get();
        expect(
          outbox.any((o) =>
              o.kind == 'rest_replay' &&
              o.method == 'POST' &&
              o.endpoint == '/api/orders/ord-open-1/items/item-kopi/void'),
          isTrue,
        );
      },
    );

    testWidgets(
      '3. On < 600dp width, bottom compact receipt bar displays "2 item · Rp40.000" and opens full receipt sheet on tap',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createMemoryDb();
        addTearDown(() => db.close());
        final now = DateTime.parse('2026-11-18T08:00:00Z');

        await _seedBaseStore(db);
        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-kopi',
            storeId: 'store-1',
            name: 'Kopi Susu',
            sellPrice: 20000,
            unit: const Value('cup'),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final fakeApi = _FakeApiClient();
        final printer = _RecordingPrinterService();
        final barcodeSvc = _TestBarcodeService();
        addTearDown(barcodeSvc.dispose);
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => now,
        );
        addTearDown(syncEngine.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              printerServiceProvider.overrideWithValue(printer),
              barcodeServiceProvider.overrideWithValue(barcodeSvc),
              syncEngineProvider.overrideWithValue(syncEngine),
              posClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const Scaffold(body: PosScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Kopi Susu twice -> 2 item · Rp40.000
        await tester.tap(find.byKey(const Key('pos_product_card_prod-kopi')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('pos_product_card_prod-kopi')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('pos_mobile_cart_bar')), findsOneWidget);
        expect(find.text('2 item · Rp40.000'), findsOneWidget);
        expect(find.byKey(const Key('pos_mobile_details_btn')), findsOneWidget);
        expect(find.byKey(const Key('pos_mobile_pay_btn')), findsOneWidget);

        // Tap Rincian to open full CartReceiptPanel bottom sheet
        await tester.tap(find.byKey(const Key('pos_mobile_details_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(CartReceiptPanel), findsOneWidget);
        expect(find.byKey(const Key('pos_save_open_bill_btn')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '4. Missing open shift shows inline Buka Shift prompt card with opening cash Numpad and blocks add until shift is opened',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createMemoryDb();
        addTearDown(() => db.close());
        final now = DateTime.parse('2026-11-18T08:00:00Z');

        await _seedBaseStore(db, withOpenShift: false);
        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-kopi',
            storeId: 'store-1',
            name: 'Kopi Susu',
            sellPrice: 20000,
            createdAt: now,
            updatedAt: now,
          ),
        );

        final fakeApi = _FakeApiClient();
        final barcodeSvc = _TestBarcodeService();
        addTearDown(barcodeSvc.dispose);
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => now,
        );
        addTearDown(syncEngine.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              printerServiceProvider.overrideWithValue(_RecordingPrinterService()),
              barcodeServiceProvider.overrideWithValue(barcodeSvc),
              syncEngineProvider.overrideWithValue(syncEngine),
              posClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const Scaffold(body: PosScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('pos_open_shift_card')), findsOneWidget);
        expect(find.text('Buka Shift'), findsWidgets);

        // Verify controller refuses add while no shift is open
        final container = ProviderScope.containerOf(
          tester.element(find.byType(PosScreen)),
        );
        final added = await container
            .read(posControllerProvider.notifier)
            .addProductToCart(
              product: await (db.select(db.products)
                    ..where((p) => p.id.equals('prod-kopi')))
                  .getSingle(),
            );
        expect(added, isFalse);

        // Enter 150000 on opening cash numpad and submit
        await tester.tap(find.byKey(const Key('numpad_key_1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_5')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_0')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_0')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_00')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('pos_open_shift_submit_btn')));
        await tester.pumpAndSettle();

        final shifts = await db.select(db.shifts).get();
        expect(shifts.length, 1);
        expect(shifts.first.openingCash, 150000);
        expect(shifts.first.status, 'open');

        final outbox = await db.select(db.syncOutbox).get();
        expect(
          outbox.any((o) =>
              o.kind == 'sync_push' &&
              o.entityType == 'shift' &&
              o.action == 'create'),
          isTrue,
        );

        // Catalog is now unlocked and product card is visible
        expect(find.byKey(const Key('pos_open_shift_card')), findsNothing);
        expect(find.byKey(const Key('pos_product_card_prod-kopi')), findsOneWidget);
      },
    );

    testWidgets(
      '5. Variant modal validates required single-choice & supports comma decimal qty (1,5 kg) + HID barcode adds +1 + offline discount override queues needs_approval',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createMemoryDb();
        addTearDown(() => db.close());
        final now = DateTime.parse('2026-11-18T08:00:00Z');

        await _seedBaseStore(db, cashierMaxDiscountPct: 10.0);

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-kopi',
            storeId: 'store-1',
            name: 'Kopi Susu',
            sellPrice: 20000,
            sku: const Value('89910001'),
            unit: const Value('cup'),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.into(db.variantGroups).insert(
          VariantGroupsCompanion.insert(
            id: 'vg-size',
            storeId: 'store-1',
            name: 'Ukuran',
            isRequired: const Value(true),
            selectionType: const Value('single'),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await db.into(db.variantOptions).insert(
          VariantOptionsCompanion.insert(
            id: 'opt-large',
            storeId: 'store-1',
            groupId: 'vg-size',
            name: 'Large',
            extraPrice: const Value(5000),
            createdAt: now,
            updatedAt: now,
          ),
        );
        await db.into(db.productVariantGroups).insert(
          ProductVariantGroupsCompanion.insert(
            id: 'pvg-1',
            storeId: 'store-1',
            productId: 'prod-kopi',
            variantGroupId: 'vg-size',
          ),
        );

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-laundry',
            storeId: 'store-1',
            name: 'Cuci Kiloan',
            sellPrice: 10000,
            unit: const Value('kg'),
            allowDecimalQty: const Value(true),
            sku: const Value('89920002'),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-teh',
            storeId: 'store-1',
            name: 'Es Teh',
            sellPrice: 5000,
            sku: const Value('89930003'),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final fakeApi = _FakeApiClient();
        final barcodeSvc = _TestBarcodeService();
        addTearDown(barcodeSvc.dispose);
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => now,
        );
        addTearDown(syncEngine.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              printerServiceProvider.overrideWithValue(_RecordingPrinterService()),
              barcodeServiceProvider.overrideWithValue(barcodeSvc),
              syncEngineProvider.overrideWithValue(syncEngine),
              connectivityStatusProvider.overrideWithValue(false),
              posClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const Scaffold(body: PosScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 5A. Required variant modal check
        await tester.tap(find.byKey(const Key('pos_product_card_prod-kopi')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('variant_modal_submit_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Ukuran'), findsWidgets);
        // Pick Large (+Rp5.000) and submit -> Rp25.000
        await tester.tap(find.textContaining('Large'));
        await tester.pump();
        await tester.tap(find.byKey(const Key('variant_modal_submit_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Rp25.000'), findsWidgets);

        // 5B. Decimal qty 1,5 kg -> Rp15.000
        await tester.tap(find.byKey(const Key('pos_product_card_prod-laundry')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('numpad_clear')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_,')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_5')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('variant_modal_submit_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Rp40.000'), findsWidgets);

        // 5C. HID fast scan for SKU 89930003 adds Es Teh (+5000 -> Rp45.000)
        var ts = DateTime(2026, 11, 18, 10, 0, 0);
        const sku = '89930003';
        for (var i = 0; i < sku.length; i++) {
          barcodeSvc.handleKeyEvent(
            KeyDownEvent(
              physicalKey: PhysicalKeyboardKey.digit8,
              logicalKey: LogicalKeyboardKey(sku.codeUnitAt(i)),
              character: sku[i],
              timeStamp: Duration(milliseconds: i * 15),
            ),
            at: ts,
          );
          ts = ts.add(const Duration(milliseconds: 15));
        }
        barcodeSvc.handleKeyEvent(
          const KeyDownEvent(
            physicalKey: PhysicalKeyboardKey.enter,
            logicalKey: LogicalKeyboardKey.enter,
            timeStamp: Duration(milliseconds: 200),
          ),
          at: ts,
        );
        await tester.pumpAndSettle();
        expect(find.text('Es Teh'), findsWidgets);

        // 5D. Apply 20% discount (> 10% cashierMaxDiscountPct) offline -> verifies PIN 123456 offline -> saves Open Bill -> needs_approval
        final discountBtnFinder = find.byKey(const Key('pos_discount_btn'));
        await tester.ensureVisible(discountBtnFinder);
        await tester.pumpAndSettle();
        await tester.tap(discountBtnFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('pos_discount_percent_chip')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_2')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('numpad_key_0')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('pos_discount_apply_btn')));
        await tester.pumpAndSettle();

        // Offline Supervisor PIN modal pops up
        final pinModalFinder = find.byType(PinPadModal);
        expect(find.byKey(const Key('pin_pad_confirm_btn')), findsOneWidget);
        for (final d in ['1', '2', '3', '4', '5', '6']) {
          await tester.tap(
            find.descendant(
              of: pinModalFinder,
              matching: find.byKey(Key('numpad_key_$d')),
            ),
          );
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('pin_pad_confirm_btn')));
        await tester.pumpAndSettle();

        final saveOpenBillFinder =
            find.byKey(const Key('pos_save_open_bill_btn'));
        await tester.ensureVisible(saveOpenBillFinder);
        await tester.pumpAndSettle();
        await tester.tap(saveOpenBillFinder);
        await tester.pumpAndSettle();

        final outbox = await db.select(db.syncOutbox).get();
        expect(
          outbox.any((o) =>
              o.entityType == 'order' &&
              o.status == 'needs_approval' &&
              o.approvalAction == 'discount_override'),
          isTrue,
        );
      },
    );
  });
}
