import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/network/api_client.dart';
import 'package:bobkasir/core/network/api_error.dart';
import 'package:bobkasir/core/sync/sync_engine.dart';

class ApiCallLog {
  final String method;
  final String path;
  final dynamic data;
  final Map<String, dynamic>? queryParameters;

  const ApiCallLog({
    required this.method,
    required this.path,
    this.data,
    this.queryParameters,
  });

  @override
  String toString() => '$method $path (data: $data, query: $queryParameters)';
}

class FakeApiClient implements ApiClient {
  final List<ApiCallLog> callLogs = [];
  final Map<String, dynamic Function(ApiCallLog call)> getHandlers = {};
  final Map<String, dynamic Function(ApiCallLog call)> postHandlers = {};
  final Map<String, dynamic Function(ApiCallLog call)> patchHandlers = {};
  final Map<String, dynamic Function(ApiCallLog call)> deleteHandlers = {};
  final Map<String, dynamic Function(ApiCallLog call)> uploadHandlers = {};

  @override
  Dio get dio => throw UnimplementedError('Dio instance not used in fake');

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final call = ApiCallLog(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
    );
    callLogs.add(call);

    if (getHandlers.containsKey(path)) {
      final res = getHandlers[path]!(call);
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
    final call = ApiCallLog(
      method: 'POST',
      path: path,
      data: data,
      queryParameters: queryParameters,
    );
    callLogs.add(call);

    if (postHandlers.containsKey(path)) {
      final res = postHandlers[path]!(call);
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
    final call = ApiCallLog(
      method: 'PATCH',
      path: path,
      data: data,
      queryParameters: queryParameters,
    );
    callLogs.add(call);

    if (patchHandlers.containsKey(path)) {
      final res = patchHandlers[path]!(call);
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
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final call = ApiCallLog(
      method: 'DELETE',
      path: path,
      data: data,
      queryParameters: queryParameters,
    );
    callLogs.add(call);

    if (deleteHandlers.containsKey(path)) {
      final res = deleteHandlers[path]!(call);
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
  Future<Response<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
    CancelToken? cancelToken,
  }) async {
    final call = ApiCallLog(
      method: 'UPLOAD',
      path: path,
      data: {'filePath': filePath, 'fieldName': fieldName, ...?extraData},
    );
    callLogs.add(call);

    if (uploadHandlers.containsKey(path)) {
      final res = uploadHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: res as T,
        statusCode: 201,
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: {'url': 'https://api.bobkasir.test/uploads/test.png'} as T,
      statusCode: 201,
    );
  }
}

void main() {
  late AppDatabase db;
  late FakeApiClient fakeApi;
  late SyncEngine syncEngine;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    fakeApi = FakeApiClient();
    syncEngine = SyncEngine(
      db: db,
      apiClient: fakeApi,
      clock: () => DateTime.parse('2026-11-15T12:00:00Z'),
    );

    await db.upsertSession(
      LocalSessionsCompanion.insert(
        id: const Value('active'),
        activeStoreId: const Value('store-test-1'),
        activeUserId: const Value('user-test-1'),
        activeDeviceId: const Value('dev-test-1'),
        activeUserRole: const Value('owner'),
        activeStoreName: const Value('Toko Uji Sync'),
        lastSyncSeq: const Value(0),
        hppHydrated: const Value(false),
      ),
    );

    // Default pull handler returns empty delta with same seq
    fakeApi.getHandlers['/api/sync/pull'] = (call) => {
          'fullSync': false,
          'currentSeq': 10,
          'nextSeq': 10,
          'hasMore': false,
          'subscriptionToken': 'header.payload.signature',
          'staffPinDirectory': [],
          'changes': [],
        };
  });

  tearDown(() async {
    await db.close();
  });

  group('SyncEngine Unit Tests (Task 8)', () {
    test(
      '1. FIFO outbox [shift:create, order:create, cash_movement rest_replay, shift:close] batches push, then replay, then push in exact order; stops FIFO tail on transient error',
      () async {
        // Enqueue 4 outbox rows in exact sequence
        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-shift-create',
            kind: 'sync_push',
            entityType: 'shift',
            entityId: 'shift-1',
            action: 'shift:create',
            payloadJson: '{"id":"shift-1","openingCash":100000}',
            clientUpdatedAt: DateTime.parse('2026-11-15T08:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T08:00:00Z'),
          ),
        );

        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-order-create',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-1',
            action: 'order:create',
            payloadJson: '{"id":"ord-1","items":[{"productId":"p-1","qty":1}]}',
            clientUpdatedAt: DateTime.parse('2026-11-15T08:05:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T08:05:00Z'),
          ),
        );

        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-cm-replay',
            kind: 'rest_replay',
            entityType: 'cash_movement',
            entityId: 'cm-1',
            action: 'cash_movement',
            endpoint: const Value('/api/shifts/shift-1/cash-movements'),
            method: const Value('POST'),
            payloadJson: '{"type":"cash_in","amount":50000,"reason":"Modal tambahan"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T08:10:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T08:10:00Z'),
          ),
        );

        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-shift-close',
            kind: 'sync_push',
            entityType: 'shift',
            entityId: 'shift-1',
            action: 'shift:close',
            payloadJson: '{"id":"shift-1","status":"closed","countedCash":150000}',
            clientUpdatedAt: DateTime.parse('2026-11-15T08:15:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T08:15:00Z'),
          ),
        );

        // Configure POST /api/sync/push to reconcile
        fakeApi.postHandlers['/api/sync/push'] = (call) {
          final mutations = (call.data['mutations'] as List);
          return {
            'results': mutations.map((m) => {
              'mutationId': m['mutationId'],
              'status': 'applied',
              'seq': 100,
            }).toList(),
          };
        };

        // Configure POST /api/shifts/shift-1/cash-movements to succeed
        fakeApi.postHandlers['/api/shifts/shift-1/cash-movements'] = (call) {
          return {'movement': {'id': 'cm-1'}};
        };

        await syncEngine.syncNow();

        // Verify call order:
        // 1. POST /api/sync/push with 2 items (mut-shift-create & mut-order-create)
        // 2. POST /api/shifts/shift-1/cash-movements with cm-1
        // 3. POST /api/sync/push with 1 item (mut-shift-close)
        // 4. GET /api/sync/pull (pull deltas)
        expect(fakeApi.callLogs.length, 4);

        expect(fakeApi.callLogs[0].method, 'POST');
        expect(fakeApi.callLogs[0].path, '/api/sync/push');
        final firstPushMutations = fakeApi.callLogs[0].data['mutations'] as List;
        expect(firstPushMutations.length, 2);
        expect(firstPushMutations[0]['mutationId'], 'mut-shift-create');
        expect(firstPushMutations[1]['mutationId'], 'mut-order-create');

        expect(fakeApi.callLogs[1].method, 'POST');
        expect(fakeApi.callLogs[1].path, '/api/shifts/shift-1/cash-movements');
        expect(fakeApi.callLogs[1].data['amount'], 50000);

        expect(fakeApi.callLogs[2].method, 'POST');
        expect(fakeApi.callLogs[2].path, '/api/sync/push');
        final secondPushMutations = fakeApi.callLogs[2].data['mutations'] as List;
        expect(secondPushMutations.length, 1);
        expect(secondPushMutations[0]['mutationId'], 'mut-shift-close');

        expect(fakeApi.callLogs[3].method, 'GET');
        expect(fakeApi.callLogs[3].path, '/api/sync/pull');

        // All outbox items should now be removed from sync_outbox
        final pendingAfter = await db.getPendingOutboxFifo();
        expect(pendingAfter, isEmpty);

        // --- SUB-TEST: Transient network error stops FIFO tail immediately ---
        fakeApi.callLogs.clear();

        // Enqueue item A, item B (network fails), and item C (must NOT be sent)
        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-fail-cm',
            kind: 'rest_replay',
            entityType: 'cash_movement',
            entityId: 'cm-2',
            action: 'cash_movement',
            endpoint: const Value('/api/shifts/shift-1/cash-movements'),
            method: const Value('POST'),
            payloadJson: '{"type":"cash_out","amount":20000,"reason":"Beli es"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T09:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T09:00:00Z'),
          ),
        );

        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-blocked-shift-close',
            kind: 'sync_push',
            entityType: 'shift',
            entityId: 'shift-1',
            action: 'shift:close',
            payloadJson: '{"id":"shift-1","status":"closed"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T09:05:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T09:05:00Z'),
          ),
        );

        // Make cash-movements throw transient network error
        fakeApi.postHandlers['/api/shifts/shift-1/cash-movements'] = (call) {
          throw AppApiException.network(message: 'Connection timeout');
        };

        await syncEngine.syncNow();

        // Verify: only cm-2 was attempted; mut-blocked-shift-close was NEVER sent
        expect(fakeApi.callLogs.length, 1);
        expect(fakeApi.callLogs[0].path, '/api/shifts/shift-1/cash-movements');

        // Verify status: mut-fail-cm has retryCount == 1, mut-blocked-shift-close has retryCount == 0
        final outboxRows = await db.getPendingOutboxFifo();
        expect(outboxRows.length, 2);
        expect(outboxRows[0].mutationId, 'mut-fail-cm');
        expect(outboxRows[0].retryCount, 1);
        expect(outboxRows[1].mutationId, 'mut-blocked-shift-close');
        expect(outboxRows[1].retryCount, 0);

        // Engine surfaces connectivity == false
        expect(syncEngine.status.connectivity, isFalse);
      },
    );

    test(
      '2. Partial sync/push results isolate needs_approval (discount_override); calling resolveNeedsApproval injects approvalToken and succeeds',
      () async {
        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-item-1',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-101',
            action: 'order:create',
            payloadJson: '{"id":"ord-101"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T10:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T10:00:00Z'),
          ),
        );

        final needsApprovalId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-item-2',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-102',
            action: 'order:create',
            payloadJson: '{"id":"ord-102","discountValue":50}',
            clientUpdatedAt: DateTime.parse('2026-11-15T10:01:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T10:01:00Z'),
          ),
        );

        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-item-3',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-103',
            action: 'order:create',
            payloadJson: '{"id":"ord-103"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T10:02:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T10:02:00Z'),
          ),
        );

        fakeApi.postHandlers['/api/sync/push'] = (call) {
          final mutations = call.data['mutations'] as List;
          return {
            'results': mutations.map((m) {
              if (m['mutationId'] == 'mut-item-2') {
                final payload = m['payload'] as Map<String, dynamic>;
                // If approvalToken was provided, server accepts
                if (payload.containsKey('approvalToken')) {
                  return {
                    'mutationId': m['mutationId'],
                    'status': 'applied',
                    'seq': 105,
                  };
                }
                return {
                  'mutationId': m['mutationId'],
                  'status': 'needs_approval',
                  'code': 'SUPERVISOR_APPROVAL_REQUIRED',
                  'message': 'Diskon melebihi batas kasir',
                };
              }
              return {
                'mutationId': m['mutationId'],
                'status': 'applied',
                'seq': 104,
              };
            }).toList(),
          };
        };

        await syncEngine.syncNow();

        // Items 1 and 3 removed; item 2 updated to 'needs_approval'
        final pendingAfter = await db.getPendingOutboxFifo();
        expect(pendingAfter, isEmpty);

        final item2Row = await db.getOutboxItemById(needsApprovalId);
        expect(item2Row, isNotNull);
        expect(item2Row!.status, 'needs_approval');
        expect(item2Row.approvalAction, 'discount_override');
        expect(item2Row.errorCode, 'SUPERVISOR_APPROVAL_REQUIRED');
        expect(syncEngine.status.needsApprovalCount, 1);

        // Setup verify supervisor pin endpoint
        fakeApi.postHandlers['/api/auth/verify-supervisor-pin'] = (call) {
          expect(call.data['pin'], '123456');
          expect(call.data['action'], 'discount_override');
          return {
            'approvalToken': 'test-supervisor-token-xyz',
            'approver': {'id': 'sup-1', 'name': 'Owner Bob', 'role': 'owner'},
          };
        };

        // Resolve needs approval
        await syncEngine.resolveNeedsApproval(needsApprovalId, '123456');

        // Verify item 2 was patched with approvalToken, re-sent, applied, and deleted
        final item2After = await db.getOutboxItemById(needsApprovalId);
        expect(item2After, isNull);
        expect(syncEngine.status.needsApprovalCount, 0);
      },
    );

    test(
      '3. Offline rest_replay void on open bill returning 403 SUPERVISOR_APPROVAL_REQUIRED enters needs_approval (open_bill_void) and resolves cleanly',
      () async {
        final voidOutboxId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-void-open-bill',
            kind: 'rest_replay',
            entityType: 'order_item',
            entityId: 'item-void-1',
            action: 'order_item:void',
            endpoint: const Value('/api/orders/ord-99/items/item-void-1/void'),
            method: const Value('POST'),
            payloadJson: '{"reason":"Salah meja"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T11:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T11:00:00Z'),
          ),
        );

        fakeApi.postHandlers['/api/orders/ord-99/items/item-void-1/void'] = (call) {
          final data = call.data as Map<String, dynamic>;
          if (data['approvalToken'] == 'token-void-approved') {
            return {
              'order': {'id': 'ord-99', 'status': 'open'},
              'printLog': {'id': 'pl-1'},
            };
          }
          throw AppApiException.create(
            statusCode: 403,
            code: 'SUPERVISOR_APPROVAL_REQUIRED',
            message: 'Tindakan ini membutuhkan PIN Owner atau Manager.',
          );
        };

        await syncEngine.syncNow();

        // Row should transition to 'needs_approval' with action 'open_bill_void'
        final voidRow = await db.getOutboxItemById(voidOutboxId);
        expect(voidRow, isNotNull);
        expect(voidRow!.status, 'needs_approval');
        expect(voidRow.approvalAction, 'open_bill_void');
        expect(voidRow.errorCode, 'SUPERVISOR_APPROVAL_REQUIRED');

        fakeApi.postHandlers['/api/auth/verify-supervisor-pin'] = (call) {
          expect(call.data['pin'], '654321');
          expect(call.data['action'], 'open_bill_void');
          return {
            'approvalToken': 'token-void-approved',
            'approver': {'id': 'mgr-1', 'name': 'Manager Lisa', 'role': 'manager'},
          };
        };

        await syncEngine.resolveNeedsApproval(voidOutboxId, '654321');

        // Row should now be resolved and removed
        final voidRowAfter = await db.getOutboxItemById(voidOutboxId);
        expect(voidRowAfter, isNull);
      },
    );

    test(
      '4. hydrateInitialHistory paginates orders and shifts (skipping shifts for kasir); role change kasir->owner resets seq=0 and reloads; file_upload patches subsequent payload URL',
      () async {
        // --- Part A: File Upload updates local entity AND queued outbox payload URL ---
        final fileUploadId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-file-prod',
            kind: 'file_upload',
            entityType: 'product',
            entityId: 'prod-local-1',
            action: 'upload',
            endpoint: const Value('/api/uploads'),
            payloadJson: '{"filePath":"/tmp/prod1.jpg","folder":"products"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T07:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T07:00:00Z'),
          ),
        );

        final prodCreateId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-create-prod-1',
            kind: 'sync_push',
            entityType: 'product',
            entityId: 'prod-local-1',
            action: 'create',
            payloadJson: '{"id":"prod-local-1","name":"Kopi Tubruk","imageUrl":null,"sellPrice":15000}',
            clientUpdatedAt: DateTime.parse('2026-11-15T07:01:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T07:01:00Z'),
          ),
        );

        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-local-1',
            storeId: 'store-test-1',
            name: 'Kopi Tubruk',
            sellPrice: 15000,
            createdAt: DateTime.parse('2026-11-15T07:00:00Z'),
            updatedAt: DateTime.parse('2026-11-15T07:00:00Z'),
          ),
        );

        fakeApi.uploadHandlers['/api/uploads'] = (call) {
          return {'url': 'https://s3.bobkasir.test/products/uuid-prod-1.jpg'};
        };

        String? capturedImageUrl;
        fakeApi.postHandlers['/api/sync/push'] = (call) {
          final mutations = call.data['mutations'] as List;
          final prodMut = mutations.firstWhere((m) => m['mutationId'] == 'mut-create-prod-1');
          capturedImageUrl = prodMut['payload']['imageUrl'] as String?;
          return {
            'results': mutations.map((m) => {'mutationId': m['mutationId'], 'status': 'applied'}).toList(),
          };
        };

        await syncEngine.syncNow();

        // Verify the queued mutation payload had imageUrl injected before push and was applied/deleted
        expect(capturedImageUrl, 'https://s3.bobkasir.test/products/uuid-prod-1.jpg');

        final uploadRow = await db.getOutboxItemById(fileUploadId);
        expect(uploadRow, isNull);

        final prodCreateRow = await db.getOutboxItemById(prodCreateId);
        expect(prodCreateRow, isNull);

        final prodRow = await (db.select(db.products)..where((p) => p.id.equals('prod-local-1'))).getSingle();
        expect(prodRow.imageUrl, 'https://s3.bobkasir.test/products/uuid-prod-1.jpg');

        // --- Part B: hydrateInitialHistory for role == 'kasir' skips /api/shifts and calls /api/shifts/current ---
        fakeApi.callLogs.clear();

        // Update local session to role 'kasir'
        await db.upsertSession(
          LocalSessionsCompanion.insert(
            id: const Value('active'),
            activeStoreId: const Value('store-test-1'),
            activeUserId: const Value('user-kasir-1'),
            activeDeviceId: const Value('dev-test-1'),
            activeUserRole: const Value('kasir'),
            activeStoreName: const Value('Toko Uji Sync'),
            lastSyncSeq: const Value(50),
            hppHydrated: const Value(false),
          ),
        );

        // Configure pull handler for fullReset
        fakeApi.getHandlers['/api/sync/pull'] = (call) {
          final sinceSeq = call.queryParameters?['sinceSeq'];
          if (sinceSeq == 0) {
            return {
              'fullSync': true,
              'currentSeq': 200,
              'nextSeq': 200,
              'hasMore': false,
              'subscriptionToken': 'token.kasir.sig',
              'staffPinDirectory': [
                {'id': 'u-kasir', 'name': 'Kasir A', 'role': 'kasir'}
              ],
              'snapshot': {
                'store': {'id': 'store-test-1', 'name': 'Toko Uji'},
                'storeSettings': {'storeId': 'store-test-1'},
                'receiptSettings': {'storeId': 'store-test-1'},
                'categories': [],
                'variantGroups': [],
                'products': [
                  {
                    'id': 'p-snap-1',
                    'storeId': 'store-test-1',
                    'name': 'Teh Tarik',
                    'sellPrice': 10000,
                    // Note: costPrice is missing/stripped because role is kasir
                  }
                ],
                'activeOrders': [],
                'currentShift': null,
                'reservations': [],
              },
              'changes': [],
            };
          }
          return {
            'fullSync': false,
            'currentSeq': 200,
            'nextSeq': 200,
            'hasMore': false,
            'subscriptionToken': 'token.kasir.sig',
            'staffPinDirectory': [],
            'changes': [],
          };
        };

        // Orders pagination handler (2 pages)
        fakeApi.getHandlers['/api/orders'] = (call) {
          final offset = call.queryParameters?['offset'] as int? ?? 0;
          if (offset == 0) {
            return {
              'orders': List.generate(
                100,
                (i) => {
                  'id': 'ord-page1-$i',
                  'storeId': 'store-test-1',
                  'cashierId': 'user-kasir-1',
                  'receiptNumber': 'REC-1-$i',
                  'status': 'completed',
                  'totalAmount': 20000,
                  'createdAt': '2026-11-15T05:00:00Z',
                  'updatedAt': '2026-11-15T05:00:00Z',
                },
              )
            };
          } else if (offset == 100) {
            return {
              'orders': [
                {
                  'id': 'ord-page2-final',
                  'storeId': 'store-test-1',
                  'cashierId': 'user-kasir-1',
                  'receiptNumber': 'REC-2-0',
                  'status': 'completed',
                  'totalAmount': 25000,
                  'createdAt': '2026-11-15T05:30:00Z',
                  'updatedAt': '2026-11-15T05:30:00Z',
                }
              ]
            };
          }
          return {'orders': []};
        };

        fakeApi.getHandlers['/api/shifts/current'] = (call) => {
              'shift': {
                'id': 'shift-kasir-current',
                'storeId': 'store-test-1',
                'userId': 'user-kasir-1',
                'deviceId': 'dev-test-1',
                'openingCash': 50000,
                'status': 'open',
                'openedAt': '2026-11-15T06:00:00Z',
              },
              'summary': null,
            };

        await syncEngine.hydrateInitialHistory();

        // Verify: GET /api/shifts was NOT called (avoid 403), but /api/shifts/current WAS called
        final calledPaths = fakeApi.callLogs.map((c) => c.path).toList();
        expect(calledPaths.contains('/api/shifts'), isFalse);
        expect(calledPaths.contains('/api/shifts/current'), isTrue);

        // Verify orders were populated into Drift (101 orders)
        final localOrders = await db.select(db.orders).get();
        expect(localOrders.length, 101);

        // Verify product costPrice is NULL for kasir
        final pSnap = await (db.select(db.products)..where((p) => p.id.equals('p-snap-1'))).getSingle();
        expect(pSnap.costPrice, isNull);

        final kasirSession = await (db.select(db.localSessions)..limit(1)).getSingle();
        expect(kasirSession.hppHydrated, isFalse);

        // --- Part C: Role change kasir -> owner forces sinceSeq = 0 full reset ---
        fakeApi.callLogs.clear();

        // Update pull handler for owner (now returns costPrice)
        fakeApi.getHandlers['/api/sync/pull'] = (call) {
          final sinceSeq = call.queryParameters?['sinceSeq'];
          expect(sinceSeq, 0); // Must be forced to 0!
          return {
            'fullSync': true,
            'currentSeq': 250,
            'nextSeq': 250,
            'hasMore': false,
            'subscriptionToken': 'token.owner.sig',
            'staffPinDirectory': [],
            'snapshot': {
              'store': {'id': 'store-test-1', 'name': 'Toko Uji'},
              'storeSettings': {'storeId': 'store-test-1'},
              'receiptSettings': {'storeId': 'store-test-1'},
              'categories': [],
              'variantGroups': [],
              'products': [
                {
                  'id': 'p-snap-1',
                  'storeId': 'store-test-1',
                  'name': 'Teh Tarik',
                  'sellPrice': 10000,
                  'costPrice': 4000, // HPP hydrated!
                }
              ],
              'activeOrders': [],
              'currentShift': null,
              'reservations': [],
            },
            'changes': [],
          };
        };

        await syncEngine.onRoleChangedRefreshIfNeeded('owner');

        // Product now has costPrice == 4000 and session has hppHydrated == true
        final pSnapOwner = await (db.select(db.products)..where((p) => p.id.equals('p-snap-1'))).getSingle();
        expect(pSnapOwner.costPrice, 4000);

        final ownerSession = await (db.select(db.localSessions)..limit(1)).getSingle();
        expect(ownerSession.hppHydrated, isTrue);
      },
    );

    test(
      '5. file_upload patches subsequent rest_replay payload URL before execution',
      () async {
        await db.into(db.storeSettingsLocal).insert(
          StoreSettingsLocalCompanion.insert(
            storeId: 'store-test-1',
            updatedAt: DateTime.parse('2026-11-15T07:00:00Z'),
          ),
        );

        final uploadId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-file-qris',
            kind: 'file_upload',
            entityType: 'store_settings',
            entityId: 'store-test-1',
            action: 'upload',
            endpoint: const Value('/api/uploads'),
            payloadJson: '{"filePath":"/tmp/qris.png","folder":"qris"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T07:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T07:00:00Z'),
          ),
        );

        final replayId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-patch-settings',
            kind: 'rest_replay',
            entityType: 'store_settings',
            entityId: 'store-test-1',
            action: 'store_settings:update',
            endpoint: const Value('/api/store/settings'),
            method: const Value('PATCH'),
            payloadJson: '{"storeQrisImageUrl":null,"taxEnabled":true}',
            clientUpdatedAt: DateTime.parse('2026-11-15T07:01:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T07:01:00Z'),
          ),
        );

        fakeApi.uploadHandlers['/api/uploads'] = (call) {
          return {'url': 'https://s3.bobkasir.test/qris/store-1.png'};
        };

        String? capturedQrisUrl;
        fakeApi.patchHandlers['/api/store/settings'] = (call) {
          capturedQrisUrl = (call.data as Map<String, dynamic>)['storeQrisImageUrl'] as String?;
          return {'settings': {'storeId': 'store-test-1'}};
        };

        await syncEngine.syncNow();

        expect(capturedQrisUrl, 'https://s3.bobkasir.test/qris/store-1.png');
        expect(await db.getOutboxItemById(uploadId), isNull);
        expect(await db.getOutboxItemById(replayId), isNull);
      },
    );

    test(
      '6. Riverpod syncStatusProvider updates reactively across syncNow() idle -> syncing -> synced and error transitions',
      () async {
        final container = ProviderContainer(
          overrides: [
            syncEngineProvider.overrideWithValue(syncEngine),
          ],
        );
        addTearDown(container.dispose);

        final observed = <SyncStatus>[];
        container.listen<SyncStatus>(
          syncStatusProvider,
          (prev, next) => observed.add(next),
          fireImmediately: true,
        );

        expect(observed.length, 1);
        expect(observed.first.isSyncing, isFalse);
        expect(observed.first.lastSyncAt, isNull);
        expect(observed.first.connectivity, isTrue);

        // Success transition: idle -> syncing -> synced
        await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-riverpod-1',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-rp-1',
            action: 'order:create',
            payloadJson: '{"id":"ord-rp-1"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T11:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T11:00:00Z'),
          ),
        );

        fakeApi.postHandlers['/api/sync/push'] = (call) {
          final mutations = call.data['mutations'] as List;
          return {
            'results': mutations.map((m) => {'mutationId': m['mutationId'], 'status': 'applied'}).toList(),
          };
        };

        await container.read(syncEngineProvider).syncNow();

        expect(observed.any((s) => s.isSyncing == true), isTrue);
        expect(observed.last.isSyncing, isFalse);
        expect(observed.last.connectivity, isTrue);
        expect(observed.last.pendingCount, 0);
        expect(observed.last.lastSyncAt, DateTime.parse('2026-11-15T12:00:00Z'));
        expect(container.read(syncStatusProvider).lastSyncAt, DateTime.parse('2026-11-15T12:00:00Z'));

        // Error transition: syncing -> error (connectivity false, lastError set)
        observed.clear();
        fakeApi.getHandlers['/api/sync/pull'] = (call) {
          throw AppApiException.network(message: 'Offline during pull');
        };

        await container.read(syncEngineProvider).syncNow();

        expect(observed.any((s) => s.isSyncing == true), isTrue);
        expect(observed.last.isSyncing, isFalse);
        expect(observed.last.connectivity, isFalse);
        expect(observed.last.lastError, contains('Offline during pull'));
      },
    );

    test(
      '7. StateError and TestFailure inside API mock propagate instead of being swallowed into failed status',
      () async {
        // Case A: StateError inside POST /api/sync/push
        final pushId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-err-push',
            kind: 'sync_push',
            entityType: 'order',
            entityId: 'ord-err-1',
            action: 'order:create',
            payloadJson: '{"id":"ord-err-1"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T11:00:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T11:00:00Z'),
          ),
        );

        fakeApi.postHandlers['/api/sync/push'] = (call) {
          throw StateError('Simulated programming error in mock');
        };

        await expectLater(syncEngine.syncNow(), throwsA(isA<StateError>()));
        final pushRowAfterStateErr = await db.getOutboxItemById(pushId);
        expect(pushRowAfterStateErr, isNotNull);
        expect(pushRowAfterStateErr!.status, 'pending');
        expect(syncEngine.status.isSyncing, isFalse);

        // Case B: TestFailure inside POST /api/sync/push
        fakeApi.postHandlers['/api/sync/push'] = (call) {
          expect('actual', 'expected');
          return {'results': []};
        };

        await expectLater(syncEngine.syncNow(), throwsA(isA<TestFailure>()));
        final pushRowAfterTestFail = await db.getOutboxItemById(pushId);
        expect(pushRowAfterTestFail, isNotNull);
        expect(pushRowAfterTestFail!.status, 'pending');
        expect(syncEngine.status.isSyncing, isFalse);

        // Clean up push item before testing rest_replay & file_upload
        await db.deleteOutboxItem(pushId);

        // Case C: TestFailure inside rest_replay handler
        final replayId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-err-replay',
            kind: 'rest_replay',
            entityType: 'cash_movement',
            entityId: 'cm-err-1',
            action: 'cash_movement',
            endpoint: const Value('/api/shifts/s-1/cash-movements'),
            method: const Value('POST'),
            payloadJson: '{"amount":1000}',
            clientUpdatedAt: DateTime.parse('2026-11-15T11:05:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T11:05:00Z'),
          ),
        );

        fakeApi.postHandlers['/api/shifts/s-1/cash-movements'] = (call) {
          fail('Simulated assertion failure in rest_replay');
        };

        await expectLater(syncEngine.syncNow(), throwsA(isA<TestFailure>()));
        final replayRow = await db.getOutboxItemById(replayId);
        expect(replayRow, isNotNull);
        expect(replayRow!.status, 'pending');

        await db.deleteOutboxItem(replayId);

        // Case D: StateError inside file_upload handler
        final uploadId = await db.enqueueOutboxItem(
          SyncOutboxCompanion.insert(
            mutationId: 'mut-err-upload',
            kind: 'file_upload',
            entityType: 'product',
            entityId: 'p-err-1',
            action: 'upload',
            endpoint: const Value('/api/uploads'),
            payloadJson: '{"filePath":"/tmp/a.jpg","folder":"products"}',
            clientUpdatedAt: DateTime.parse('2026-11-15T11:10:00Z'),
            status: 'pending',
            createdAt: DateTime.parse('2026-11-15T11:10:00Z'),
          ),
        );

        fakeApi.uploadHandlers['/api/uploads'] = (call) {
          throw StateError('Unexpected upload bug');
        };

        await expectLater(syncEngine.syncNow(), throwsA(isA<StateError>()));
        final uploadRow = await db.getOutboxItemById(uploadId);
        expect(uploadRow, isNotNull);
        expect(uploadRow!.status, 'pending');
      },
    );
  });
}
