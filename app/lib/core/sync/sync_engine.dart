import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';
import '../network/api_error.dart';
import '../utils/crypto_offline.dart';

/// Exposes the global synchronization status across the application.
class SyncStatus {
  final bool connectivity;
  final bool isSyncing;
  final int pendingCount;
  final int needsApprovalCount;
  final bool isBackfillingHistory;
  final DateTime? lastSyncAt;
  final String? lastError;

  const SyncStatus({
    this.connectivity = true,
    this.isSyncing = false,
    this.pendingCount = 0,
    this.needsApprovalCount = 0,
    this.isBackfillingHistory = false,
    this.lastSyncAt,
    this.lastError,
  });

  SyncStatus copyWith({
    bool? connectivity,
    bool? isSyncing,
    int? pendingCount,
    int? needsApprovalCount,
    bool? isBackfillingHistory,
    DateTime? lastSyncAt,
    String? lastError,
    bool clearLastError = false,
  }) {
    return SyncStatus(
      connectivity: connectivity ?? this.connectivity,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingCount: pendingCount ?? this.pendingCount,
      needsApprovalCount: needsApprovalCount ?? this.needsApprovalCount,
      isBackfillingHistory: isBackfillingHistory ?? this.isBackfillingHistory,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastError: clearLastError ? null : (lastError ?? this.lastError),
    );
  }

  @override
  String toString() =>
      'SyncStatus(connectivity: $connectivity, isSyncing: $isSyncing, pending: $pendingCount, needsApproval: $needsApprovalCount, isBackfilling: $isBackfillingHistory, lastSyncAt: $lastSyncAt, lastError: $lastError)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncStatus &&
          other.connectivity == connectivity &&
          other.isSyncing == isSyncing &&
          other.pendingCount == pendingCount &&
          other.needsApprovalCount == needsApprovalCount &&
          other.isBackfillingHistory == isBackfillingHistory &&
          other.lastSyncAt == lastSyncAt &&
          other.lastError == lastError;

  @override
  int get hashCode => Object.hash(
        connectivity,
        isSyncing,
        pendingCount,
        needsApprovalCount,
        isBackfillingHistory,
        lastSyncAt,
        lastError,
      );
}

/// Riverpod providers for SyncEngine and reactive SyncStatus.
final syncEngineProvider = Provider<SyncEngine>((ref) {
  throw UnimplementedError('syncEngineProvider must be overridden in ProviderScope');
});

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    final engine = ref.watch(syncEngineProvider);
    void listener() {
      state = engine.status;
    }

    engine.addListener(listener);
    ref.onDispose(() {
      if (!engine.isDisposed) {
        engine.removeListener(listener);
      }
    });
    return engine.status;
  }
}

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(
  SyncStatusNotifier.new,
);

/// Hybrid Chronological FIFO SyncEngine orchestrating local Drift SQLite outbox
/// processing, file uploads, REST replays, supervisor authorization recovery,
/// and delta/snapshot historical hydration.
class SyncEngine extends ChangeNotifier {
  final AppDatabase db;
  final ApiClient apiClient;
  final AppConfig? appConfig;
  final DateTime Function() clock;

  Completer<void>? _syncCompleter;
  SyncStatus _status = const SyncStatus();
  bool _disposed = false;

  SyncEngine({
    required this.db,
    required this.apiClient,
    this.appConfig,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  SyncStatus get status => _status;
  SyncStatus get state => _status;
  bool get isDisposed => _disposed;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _updateStatus(SyncStatus Function(SyncStatus current) updater) {
    if (_disposed) return;
    _status = updater(_status);
    notifyListeners();
  }

  static bool _isTestFailure(Object error) =>
      error.runtimeType.toString().contains('TestFailure');

  Future<void> refreshCounts() async {
    final pending = await db.countOutboxByStatus('pending');
    final needsApproval = await db.countOutboxByStatus('needs_approval');
    _updateStatus((s) => s.copyWith(
          pendingCount: pending,
          needsApprovalCount: needsApproval,
        ));
  }

  /// Single-flight chronological FIFO synchronization trigger.
  Future<void> syncNow() async {
    if (_syncCompleter != null) {
      return _syncCompleter!.future;
    }
    final completer = Completer<void>();
    _syncCompleter = completer;

    bool didComplete = false;
    try {
      _updateStatus((s) => s.copyWith(isSyncing: true, clearLastError: true));
      await refreshCounts();

      // 1. Process local outbox mutations in strict chronological FIFO order
      final hasTransientHalt = await _processOutboxFifo();

      // 2. Pull remote changes only if not halted by network/5xx failure
      if (!hasTransientHalt) {
        await pullSync();
      }
      didComplete = true;
    } on Exception catch (e) {
      if (_isTestFailure(e)) rethrow;
      final isTransient = isTransientError(e);
      _updateStatus((s) => s.copyWith(
            lastError: e.toString(),
            connectivity: isTransient ? false : s.connectivity,
          ));
    } finally {
      await refreshCounts();
      _updateStatus((s) => s.copyWith(
            isSyncing: false,
            lastSyncAt:
                (didComplete && _status.connectivity) ? clock() : s.lastSyncAt,
          ));
      _syncCompleter = null;
      completer.complete();
    }
  }

  Future<List<SyncOutboxData>> _loadPendingOutboxByIds(List<int> ids) {
    if (ids.isEmpty) return Future.value(const []);
    return (db.select(db.syncOutbox)
          ..where((s) => s.id.isIn(ids) & s.status.equals('pending'))
          ..orderBy([(s) => OrderingTerm.asc(s.id)]))
        .get();
  }

  /// Processes `sync_outbox` strictly ascending by autoinc `id`.
  /// Batches consecutive `kind == 'sync_push'` rows while executing `file_upload`
  /// and `rest_replay` sequentially. Stops immediately on transient network/5xx error.
  Future<bool> _processOutboxFifo() async {
    final pendingRows = await db.getPendingOutboxFifo();
    if (pendingRows.isEmpty) return false;

    final groups = <List<SyncOutboxData>>[];
    List<SyncOutboxData>? currentPushGroup;

    for (final row in pendingRows) {
      if (row.kind == 'sync_push') {
        if (currentPushGroup == null) {
          currentPushGroup = [row];
          groups.add(currentPushGroup);
        } else {
          if (currentPushGroup.length < 100) {
            currentPushGroup.add(row);
          } else {
            currentPushGroup = [row];
            groups.add(currentPushGroup);
          }
        }
      } else {
        currentPushGroup = null;
        groups.add([row]);
      }
    }

    for (final group in groups) {
      // Re-fetch latest rows from SQLite so file_upload URL patches are observed.
      final freshGroup =
          await _loadPendingOutboxByIds(group.map((r) => r.id).toList());
      if (freshGroup.isEmpty) continue;

      final first = freshGroup.first;
      if (first.kind == 'file_upload') {
        final halted = await _processFileUpload(first);
        if (halted) return true;
      } else if (first.kind == 'rest_replay') {
        final halted = await _processRestReplay(first);
        if (halted) return true;
      } else if (first.kind == 'sync_push') {
        final halted = await _processSyncPushGroup(freshGroup);
        if (halted) return true;
      }
    }

    return false;
  }

  Future<bool> _processFileUpload(SyncOutboxData row) async {
    try {
      final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
      final filePath = (payload['filePath'] ?? payload['localPath'] ?? payload['path'] ?? '') as String;
      final folder = (payload['folder'] ?? 'products') as String;
      final endpoint = row.endpoint ?? '/api/uploads';

      final res = await apiClient.uploadFile(
        endpoint,
        filePath: filePath,
        extraData: {'folder': folder},
      );

      final resData = res.data;
      final uploadedUrl = (resData is Map)
          ? (resData['url'] ?? (resData['data'] is Map ? resData['data']['url'] : null)) as String?
          : null;

      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        // 1. Update local Drift entity image url
        if (row.entityType == 'product') {
          await (db.update(db.products)..where((p) => p.id.equals(row.entityId))).write(
            ProductsCompanion(
              imageUrl: Value(uploadedUrl),
              updatedAt: Value(clock()),
            ),
          );
        } else if (row.entityType == 'store_settings') {
          await (db.update(db.storeSettingsLocal)..where((s) => s.storeId.equals(row.entityId))).write(
            StoreSettingsLocalCompanion(
              storeQrisImageUrl: Value(uploadedUrl),
              updatedAt: Value(clock()),
            ),
          );
        } else if (row.entityType == 'receipt_settings') {
          await (db.update(db.receiptSettingsLocal)..where((s) => s.storeId.equals(row.entityId))).write(
            ReceiptSettingsLocalCompanion(
              logoUrl: Value(uploadedUrl),
              updatedAt: Value(clock()),
            ),
          );
        }

        // 2. Inject uploadedUrl into subsequent pending outbox rows for this entityId
        final allPending = await db.getPendingOutboxFifo();
        for (final pending in allPending) {
          if (pending.id > row.id &&
              pending.entityId == row.entityId &&
              pending.entityType == row.entityType) {
            try {
              final decoded = jsonDecode(pending.payloadJson);
              if (decoded is Map<String, dynamic>) {
                if (row.entityType == 'product') {
                  decoded['imageUrl'] = uploadedUrl;
                } else if (row.entityType == 'store_settings') {
                  decoded['storeQrisImageUrl'] = uploadedUrl;
                } else if (row.entityType == 'receipt_settings') {
                  decoded['logoUrl'] = uploadedUrl;
                }
                await db.updateOutboxPayload(
                  id: pending.id,
                  payloadJson: jsonEncode(decoded),
                );
              }
            } on FormatException catch (_) {}
          }
        }
      }

      await db.deleteOutboxItem(row.id);
      _updateStatus((s) => s.copyWith(connectivity: true));
      return false;
    } on Exception catch (err) {
      if (_isTestFailure(err)) rethrow;
      if (isTransientError(err)) {
        await db.updateOutboxStatus(
          id: row.id,
          status: 'pending',
          retryCount: row.retryCount + 1,
          errorMessage: err.toString(),
        );
        _updateStatus((s) => s.copyWith(connectivity: false, lastError: err.toString()));
        return true;
      } else {
        await db.updateOutboxStatus(
          id: row.id,
          status: 'failed',
          errorCode: _extractErrorCode(err),
          errorMessage: _extractErrorMessage(err),
        );
        return false;
      }
    }
  }

  Future<bool> _processRestReplay(SyncOutboxData row) async {
    try {
      final endpoint = row.endpoint;
      if (endpoint == null || endpoint.isEmpty) {
        await db.updateOutboxStatus(
          id: row.id,
          status: 'failed',
          errorCode: 'INVALID_ENDPOINT',
          errorMessage: 'Endpoint is missing',
        );
        return false;
      }

      final method = (row.method ?? 'POST').toUpperCase();
      final dynamic body = row.payloadJson.isNotEmpty ? jsonDecode(row.payloadJson) : null;

      if (method == 'POST') {
        await apiClient.post(endpoint, data: body);
      } else if (method == 'PATCH') {
        await apiClient.patch(endpoint, data: body);
      } else if (method == 'DELETE') {
        await apiClient.delete(endpoint, data: body);
      } else if (method == 'GET') {
        await apiClient.get(endpoint, queryParameters: body as Map<String, dynamic>?);
      }

      await db.deleteOutboxItem(row.id);
      _updateStatus((s) => s.copyWith(connectivity: true));
      return false;
    } on Exception catch (err) {
      if (_isTestFailure(err)) rethrow;
      if (isTransientError(err)) {
        await db.updateOutboxStatus(
          id: row.id,
          status: 'pending',
          retryCount: row.retryCount + 1,
          errorMessage: err.toString(),
        );
        _updateStatus((s) => s.copyWith(connectivity: false, lastError: err.toString()));
        return true;
      }

      final statusCode = _extractStatusCode(err);
      final errorCode = _extractErrorCode(err);

      if (statusCode == 403 && errorCode == 'SUPERVISOR_APPROVAL_REQUIRED') {
        await db.updateOutboxStatus(
          id: row.id,
          status: 'needs_approval',
          approvalAction: row.approvalAction ?? 'open_bill_void',
          errorCode: errorCode,
          errorMessage: _extractErrorMessage(err),
        );
        _updateStatus((s) => s.copyWith(connectivity: true));
        return false;
      }

      await db.updateOutboxStatus(
        id: row.id,
        status: 'failed',
        errorCode: errorCode,
        errorMessage: _extractErrorMessage(err),
      );
      return false;
    }
  }

  Future<bool> _processSyncPushGroup(List<SyncOutboxData> group) async {
    try {
      final mutations = group.map((row) {
        String action = row.action;
        if (action.contains(':')) {
          action = action.split(':').last;
        }
        if (action == 'close') action = 'upsert';

        return {
          'mutationId': row.mutationId,
          'entityType': row.entityType,
          'entityId': row.entityId,
          'action': action,
          'clientUpdatedAt': row.clientUpdatedAt.toUtc().toIso8601String(),
          'payload': jsonDecode(row.payloadJson),
        };
      }).toList();

      final res = await apiClient.post('/api/sync/push', data: {'mutations': mutations});
      final resData = res.data;
      final results = (resData is Map && resData['results'] is List)
          ? (resData['results'] as List)
          : <dynamic>[];

      final resultMap = <String, Map<String, dynamic>>{};
      for (final r in results) {
        if (r is Map) {
          resultMap[r['mutationId']?.toString() ?? ''] = r.cast<String, dynamic>();
        }
      }

      for (final row in group) {
        final r = resultMap[row.mutationId];
        if (r == null) {
          continue;
        }

        final status = r['status'] as String? ?? 'error';
        if (status == 'applied' ||
            status == 'duplicate' ||
            status == 'duplicate_entity' ||
            status == 'conflict_ignored' ||
            status == 'not_found') {
          await db.deleteOutboxItem(row.id);
        } else if (status == 'needs_approval') {
          await db.updateOutboxStatus(
            id: row.id,
            status: 'needs_approval',
            approvalAction: row.approvalAction ?? (r['approvalAction'] as String?) ?? 'discount_override',
            errorCode: (r['code'] ?? 'SUPERVISOR_APPROVAL_REQUIRED') as String,
            errorMessage: r['message'] as String?,
          );
        } else {
          await db.updateOutboxStatus(
            id: row.id,
            status: 'failed',
            errorCode: (r['code'] ?? 'REJECTED') as String,
            errorMessage: r['message'] as String?,
          );
        }
      }

      _updateStatus((s) => s.copyWith(connectivity: true));
      return false;
    } on Exception catch (err) {
      if (_isTestFailure(err)) rethrow;
      if (isTransientError(err)) {
        for (final row in group) {
          await db.updateOutboxStatus(
            id: row.id,
            status: 'pending',
            retryCount: row.retryCount + 1,
            errorMessage: err.toString(),
          );
        }
        _updateStatus((s) => s.copyWith(connectivity: false, lastError: err.toString()));
        return true;
      } else {
        for (final row in group) {
          await db.updateOutboxStatus(
            id: row.id,
            status: 'failed',
            errorCode: _extractErrorCode(err),
            errorMessage: _extractErrorMessage(err),
          );
        }
        return false;
      }
    }
  }

  /// Online verification of supervisor PIN for discount overrides or open bill voiding.
  /// Injects signed `approvalToken` into the pending payload and retriggers syncNow().
  Future<void> resolveNeedsApproval(int outboxId, String supervisorPin) async {
    final row = await db.getOutboxItemById(outboxId);
    if (row == null) {
      throw StateError('Outbox item $outboxId not found');
    }

    final action = row.approvalAction ??
        (row.entityType == 'order' ? 'discount_override' : 'open_bill_void');

    final res = await apiClient.post(
      '/api/auth/verify-supervisor-pin',
      data: {
        'pin': supervisorPin,
        'action': action,
      },
    );

    final resData = res.data as Map<String, dynamic>;
    final approvalToken = resData['approvalToken'] as String;

    final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    payload['approvalToken'] = approvalToken;

    await (db.update(db.syncOutbox)..where((s) => s.id.equals(outboxId))).write(
      SyncOutboxCompanion(
        payloadJson: Value(jsonEncode(payload)),
        status: const Value('pending'),
        errorCode: const Value(null),
        errorMessage: const Value(null),
      ),
    );

    await syncNow();
  }

  /// Pulls incremental delta changes or initial snapshot (`sinceSeq = 0`).
  Future<void> pullSync({bool fullReset = false}) async {
    final session = await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    int sinceSeq = fullReset ? 0 : (session?.lastSyncSeq ?? 0);

    bool hasMore = true;
    while (hasMore) {
      final res = await apiClient.get(
        '/api/sync/pull',
        queryParameters: {'sinceSeq': sinceSeq},
      );

      final data = res.data as Map<String, dynamic>;
      final isFullSync = data['fullSync'] as bool? ?? false;
      final nextSeq = (data['nextSeq'] as num?)?.toInt() ?? sinceSeq;
      final currentSeq = (data['currentSeq'] as num?)?.toInt() ?? nextSeq;
      hasMore = data['hasMore'] as bool? ?? false;

      final subToken = data['subscriptionToken'] as String?;
      final staffDir = data['staffPinDirectory'] as List? ?? [];

      final nowIso = clock().toUtc().toIso8601String();

      String? subPlan;
      String? subStatus;
      String? graceEndsIso;
      String? currentPeriodEndsIso;
      String? trialEndsIso;
      String? serverTimeIso;

      if (subToken != null && subToken.isNotEmpty) {
        try {
          final payload = await verifyEd25519SubscriptionToken(
            subToken,
            publicKeyB64: appConfig?.subscriptionPublicKeyB64 ?? '',
            isReleaseMode: appConfig?.isReleaseMode ?? false,
          );
          if (payload != null) {
            subPlan = payload.plan;
            subStatus = payload.status;
            graceEndsIso = payload.graceEndsAt.toUtc().toIso8601String();
            currentPeriodEndsIso = payload.expiresAt.toUtc().toIso8601String();
            trialEndsIso = payload.trialStartedAt?.toUtc().toIso8601String();
            serverTimeIso = payload.serverTime?.toUtc().toIso8601String();
          }
        } on Exception catch (err) {
          if (_isTestFailure(err)) rethrow;
        }
      }

      final userRole = session?.activeUserRole;
      final isOwner = userRole == 'owner';

      if (session != null) {
        await (db.update(db.localSessions)..where((s) => s.id.equals(session.id))).write(
          LocalSessionsCompanion(
            lastSyncSeq: Value(nextSeq),
            subscriptionToken: subToken != null ? Value(subToken) : const Value.absent(),
            subscriptionPlan: subPlan != null ? Value(subPlan) : const Value.absent(),
            subscriptionStatus: subStatus != null ? Value(subStatus) : const Value.absent(),
            graceEndsAtIso: graceEndsIso != null ? Value(graceEndsIso) : const Value.absent(),
            currentPeriodEndsAtIso: currentPeriodEndsIso != null ? Value(currentPeriodEndsIso) : const Value.absent(),
            trialEndsAtIso: trialEndsIso != null ? Value(trialEndsIso) : const Value.absent(),
            lastServerTimeIso: Value(serverTimeIso ?? nowIso),
            lastOnlineAtIso: Value(nowIso),
            lastObservedWallIso: Value(nowIso),
            hppHydrated: isFullSync ? Value(isOwner) : const Value.absent(),
            updatedAt: Value(clock()),
          ),
        );
      }

      for (final staff in staffDir) {
        if (staff is Map<String, dynamic>) {
          final sId = (staff['id'] ?? staff['userId']) as String? ?? '';
          if (sId.isNotEmpty) {
            await db.into(db.staffDirectory).insertOnConflictUpdate(
              StaffDirectoryCompanion(
                id: Value(sId),
                storeId: Value(session?.activeStoreId ?? ''),
                name: Value(staff['name'] as String? ?? ''),
                role: Value(staff['role'] as String? ?? 'kasir'),
                status: Value(staff['status'] as String? ?? 'active'),
                pinOfflineVerifier: Value(staff['pinOfflineVerifier'] as String? ?? staff['verifier'] as String?),
                updatedAt: Value(clock()),
              ),
            );
          }
        }
      }

      if (isFullSync || data['snapshot'] != null) {
        final snapshot = data['snapshot'] as Map<String, dynamic>?;
        if (snapshot != null) {
          await _applySnapshot(snapshot);
        }
      }

      if (data['changes'] is List) {
        final changes = data['changes'] as List;
        for (final ch in changes) {
          if (ch is Map<String, dynamic>) {
            await _applyChange(ch);
          }
        }
      }

      sinceSeq = nextSeq;
      if (sinceSeq >= currentSeq && !hasMore) {
        break;
      }
    }

    _updateStatus((s) => s.copyWith(connectivity: true));
  }

  Future<void> _applySnapshot(Map<String, dynamic> snapshot) async {
    if (snapshot['store'] is Map<String, dynamic>) {
      await upsertStoreFromJson(snapshot['store'] as Map<String, dynamic>);
    }
    if (snapshot['storeSettings'] is Map<String, dynamic>) {
      await upsertStoreSettingsFromJson(snapshot['storeSettings'] as Map<String, dynamic>);
    }
    if (snapshot['receiptSettings'] is Map<String, dynamic>) {
      await upsertReceiptSettingsFromJson(snapshot['receiptSettings'] as Map<String, dynamic>);
    }
    if (snapshot['categories'] is List) {
      for (final c in snapshot['categories'] as List) {
        if (c is Map<String, dynamic>) await upsertCategoryFromJson(c);
      }
    }
    if (snapshot['variantGroups'] is List) {
      for (final vg in snapshot['variantGroups'] as List) {
        if (vg is Map<String, dynamic>) await upsertVariantGroupFromJson(vg);
      }
    }
    if (snapshot['products'] is List) {
      for (final p in snapshot['products'] as List) {
        if (p is Map<String, dynamic>) await upsertProductFromJson(p);
      }
    }
    if (snapshot['activeOrders'] is List) {
      for (final o in snapshot['activeOrders'] as List) {
        if (o is Map<String, dynamic>) await upsertOrderFromJson(o);
      }
    }
    if (snapshot['currentShift'] is Map<String, dynamic>) {
      await upsertShiftFromJson(snapshot['currentShift'] as Map<String, dynamic>);
    }
    if (snapshot['reservations'] is List) {
      for (final r in snapshot['reservations'] as List) {
        if (r is Map<String, dynamic>) await upsertReservationFromJson(r);
      }
    }
  }

  Future<void> _applyChange(Map<String, dynamic> ch) async {
    final entityType = ch['entityType'] as String?;
    final action = ch['action'] as String?;
    final payload = ch['payload'] as Map<String, dynamic>?;
    final entityId = ch['entityId'] as String?;

    if (action == 'delete') {
      if (entityType == 'product' && entityId != null) {
        await (db.update(db.products)..where((p) => p.id.equals(entityId))).write(
          ProductsCompanion(
            deletedAt: Value(clock()),
            updatedAt: Value(clock()),
          ),
        );
      } else if (entityType == 'category' && entityId != null) {
        await (db.delete(db.categories)..where((c) => c.id.equals(entityId))).go();
      } else if (entityType == 'variant_group' && entityId != null) {
        await (db.delete(db.variantGroups)..where((vg) => vg.id.equals(entityId))).go();
        await (db.delete(db.variantOptions)..where((vo) => vo.groupId.equals(entityId))).go();
      } else if (entityType == 'order' && entityId != null) {
        await (db.delete(db.orders)..where((o) => o.id.equals(entityId))).go();
      }
      return;
    }

    if (payload == null) return;

    switch (entityType) {
      case 'order':
        await upsertOrderFromJson(payload);
        break;
      case 'shift':
        await upsertShiftFromJson(payload);
        break;
      case 'cash_movement':
        await upsertCashMovementFromJson(payload);
        break;
      case 'product':
        await upsertProductFromJson(payload);
        break;
      case 'variant_group':
        await upsertVariantGroupFromJson(payload);
        break;
      case 'category':
        await upsertCategoryFromJson(payload);
        break;
      case 'store_settings':
        await upsertStoreSettingsFromJson(payload);
        break;
      case 'receipt_settings':
        await upsertReceiptSettingsFromJson(payload);
        break;
    }
  }

  /// Initial hydration after first login or database clear:
  /// Pulls full snapshot, paginates historical orders, and paginates shifts (role-guarded).
  Future<void> hydrateInitialHistory() async {
    _updateStatus((s) => s.copyWith(isBackfillingHistory: true));
    try {
      await pullSync(fullReset: true);

      final session = await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
      final role = session?.activeUserRole ?? 'kasir';

      // 1. Paginate GET /api/orders?limit=100&offset=...
      int orderOffset = 0;
      const int pageSize = 100;
      while (true) {
        final res = await apiClient.get(
          '/api/orders',
          queryParameters: {'limit': pageSize, 'offset': orderOffset},
        );
        final data = res.data;
        final ordersList = (data is Map && data['orders'] is List)
            ? (data['orders'] as List)
            : <dynamic>[];

        if (ordersList.isEmpty) break;

        for (final ord in ordersList) {
          if (ord is Map<String, dynamic>) {
            await upsertOrderFromJson(ord);
          }
        }

        if (ordersList.length < pageSize) break;
        orderOffset += pageSize;
      }

      // 2. Paginate shifts: only owner and manager have permission
      if (role == 'owner' || role == 'manager') {
        int shiftOffset = 0;
        while (true) {
          final res = await apiClient.get(
            '/api/shifts',
            queryParameters: {
              'limit': pageSize,
              'offset': shiftOffset,
              'includeMovements': 'true',
            },
          );
          final data = res.data;
          final shiftsList = (data is Map && data['shifts'] is List)
              ? (data['shifts'] as List)
              : <dynamic>[];

          if (shiftsList.isEmpty) break;

          for (final sh in shiftsList) {
            if (sh is Map<String, dynamic>) {
              await upsertShiftFromJson(sh);
            }
          }

          if (shiftsList.length < pageSize) break;
          shiftOffset += pageSize;
        }
      } else if (role == 'kasir') {
        // Kasir fetches only their current open shift to avoid 403
        final res = await apiClient.get(
          '/api/shifts/current',
          queryParameters: {'includeMovements': 'true'},
        );
        final data = res.data;
        if (data is Map && data['shift'] is Map<String, dynamic>) {
          await upsertShiftFromJson(data['shift'] as Map<String, dynamic>);
        }
      }
    } finally {
      _updateStatus((s) => s.copyWith(isBackfillingHistory: false));
    }
  }

  /// When active cashier role upgrades to 'owner' and local database lacks HPP values,
  /// forces sinceSeq = 0 full reset to populate cost prices.
  Future<void> onRoleChangedRefreshIfNeeded(String newRole) async {
    final session = await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    if (session == null) return;

    if (newRole == 'owner' && !session.hppHydrated) {
      await (db.update(db.localSessions)..where((s) => s.id.equals(session.id))).write(
        LocalSessionsCompanion(
          activeUserRole: Value(newRole),
          lastSyncSeq: const Value(0),
        ),
      );
      await pullSync(fullReset: true);
    }
  }

  // --- Entity JSON Upsert Handlers (Preserves Nullable HPP & Idempotent) ---

  Future<void> upsertStoreFromJson(Map<String, dynamic> json) async {
    await db.into(db.stores).insertOnConflictUpdate(
      StoresCompanion(
        id: Value(json['id'] as String),
        name: Value(json['name'] as String? ?? ''),
        status: Value(json['status'] as String? ?? 'active'),
        deletionRequestedAt: Value(json['deletionRequestedAt'] != null
            ? DateTime.tryParse(json['deletionRequestedAt'] as String)
            : null),
        deletionScheduledAt: Value(json['deletionScheduledAt'] != null
            ? DateTime.tryParse(json['deletionScheduledAt'] as String)
            : null),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  Future<void> upsertStoreSettingsFromJson(Map<String, dynamic> json) async {
    await db.into(db.storeSettingsLocal).insertOnConflictUpdate(
      StoreSettingsLocalCompanion(
        storeId: Value(json['storeId'] as String? ?? json['id'] as String),
        enableTablesOrderType: Value(json['enableTablesOrderType'] as bool? ?? true),
        enableKitchenReceipt: Value(json['enableKitchenReceipt'] as bool? ?? true),
        enableReservations: Value(json['enableReservations'] as bool? ?? false),
        storeQrisImageUrl: Value(json['storeQrisImageUrl'] as String?),
        timezone: Value(json['timezone'] as String? ?? 'Asia/Jakarta'),
        taxEnabled: Value(json['taxEnabled'] as bool? ?? false),
        taxRate: Value((json['taxRate'] as num?)?.toDouble() ?? 11.0),
        taxInclusive: Value(json['taxInclusive'] as bool? ?? false),
        serviceEnabled: Value(json['serviceEnabled'] as bool? ?? false),
        serviceRate: Value((json['serviceRate'] as num?)?.toDouble() ?? 5.0),
        roundingUnit: Value((json['roundingUnit'] as num?)?.toInt() ?? 0),
        cashierMaxDiscountPct: Value((json['cashierMaxDiscountPct'] as num?)?.toDouble() ?? 10.0),
        cashDiffAlertThreshold: Value((json['cashDiffAlertThreshold'] as num?)?.toInt() ?? 10000),
        lowStockThreshold: Value((json['lowStockThreshold'] as num?)?.toDouble() ?? 5.0),
        txNotifMode: Value(json['txNotifMode'] as String? ?? 'every'),
        txNotifMinAmount: Value((json['txNotifMinAmount'] as num?)?.toInt() ?? 0),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  Future<void> upsertReceiptSettingsFromJson(Map<String, dynamic> json) async {
    await db.into(db.receiptSettingsLocal).insertOnConflictUpdate(
      ReceiptSettingsLocalCompanion(
        storeId: Value(json['storeId'] as String? ?? json['id'] as String),
        logoUrl: Value(json['logoUrl'] as String?),
        headerStoreName: Value(json['headerStoreName'] as String?),
        address: Value(json['address'] as String?),
        phone: Value(json['phone'] as String?),
        footerText: Value(json['footerText'] as String?),
        showCashierName: Value(json['showCashierName'] as bool? ?? true),
        showTableNumber: Value(json['showTableNumber'] as bool? ?? true),
        showOrderType: Value(json['showOrderType'] as bool? ?? true),
        showCustomerName: Value(json['showCustomerName'] as bool? ?? true),
        showTaxDetail: Value(json['showTaxDetail'] as bool? ?? true),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  Future<void> upsertCategoryFromJson(Map<String, dynamic> json) async {
    await db.into(db.categories).insertOnConflictUpdate(
      CategoriesCompanion(
        id: Value(json['id'] as String),
        storeId: Value(json['storeId'] as String? ?? ''),
        name: Value(json['name'] as String? ?? ''),
        sortOrder: Value((json['sortOrder'] as num?)?.toInt() ?? 0),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  Future<void> upsertVariantGroupFromJson(Map<String, dynamic> json) async {
    final groupId = json['id'] as String;
    final storeId = json['storeId'] as String? ?? '';
    await db.into(db.variantGroups).insertOnConflictUpdate(
      VariantGroupsCompanion(
        id: Value(groupId),
        storeId: Value(storeId),
        name: Value(json['name'] as String? ?? ''),
        isRequired: Value(json['isRequired'] as bool? ?? false),
        selectionType: Value(json['selectionType'] as String? ?? 'single'),
        sortOrder: Value((json['sortOrder'] as num?)?.toInt() ?? 0),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );

    if (json['options'] is List) {
      for (final opt in json['options'] as List) {
        if (opt is Map<String, dynamic>) {
          await db.into(db.variantOptions).insertOnConflictUpdate(
            VariantOptionsCompanion(
              id: Value(opt['id'] as String),
              storeId: Value(storeId),
              groupId: Value(groupId),
              name: Value(opt['name'] as String? ?? ''),
              extraPrice: Value((opt['extraPrice'] as num?)?.toInt() ?? 0),
              extraCostPrice: opt.containsKey('extraCostPrice') && opt['extraCostPrice'] != null
                  ? Value((opt['extraCostPrice'] as num).toInt())
                  : const Value.absent(),
              isAvailable: Value(opt['isAvailable'] as bool? ?? true),
              sortOrder: Value((opt['sortOrder'] as num?)?.toInt() ?? 0),
              createdAt: Value(DateTime.tryParse(opt['createdAt'] as String? ?? '') ?? clock()),
              updatedAt: Value(DateTime.tryParse(opt['updatedAt'] as String? ?? '') ?? clock()),
            ),
          );
        }
      }
    }
  }

  Future<void> upsertProductFromJson(Map<String, dynamic> json) async {
    final prodId = json['id'] as String;
    final storeId = json['storeId'] as String? ?? '';
    await db.into(db.products).insertOnConflictUpdate(
      ProductsCompanion(
        id: Value(prodId),
        storeId: Value(storeId),
        categoryId: Value(json['categoryId'] as String?),
        name: Value(json['name'] as String? ?? ''),
        sellPrice: Value((json['sellPrice'] as num?)?.toInt() ?? 0),
        costPrice: json.containsKey('costPrice') && json['costPrice'] != null
            ? Value((json['costPrice'] as num).toInt())
            : const Value.absent(),
        isOpenPrice: Value(json['isOpenPrice'] as bool? ?? false),
        sku: Value(json['sku'] as String?),
        unit: Value(json['unit'] as String? ?? 'pcs'),
        allowDecimalQty: Value(json['allowDecimalQty'] as bool? ?? false),
        trackStock: Value(json['trackStock'] as bool? ?? false),
        stockQty: Value((json['stockQty'] as num?)?.toDouble() ?? 0.0),
        status: Value(json['status'] as String? ?? 'available'),
        imageUrl: Value(json['imageUrl'] as String?),
        description: Value(json['description'] as String?),
        deletedAt: Value(json['deletedAt'] != null ? DateTime.tryParse(json['deletedAt'] as String) : null),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );

    if (json['variantGroups'] is List) {
      for (final vg in json['variantGroups'] as List) {
        if (vg is Map<String, dynamic>) {
          final vgId = vg['variantGroupId'] as String? ?? vg['id'] as String;
          final linkId = vg['id'] as String? ?? '$prodId-$vgId';
          await db.into(db.productVariantGroups).insertOnConflictUpdate(
            ProductVariantGroupsCompanion(
              id: Value(linkId),
              storeId: Value(storeId),
              productId: Value(prodId),
              variantGroupId: Value(vgId),
              sortOrder: Value((vg['sortOrder'] as num?)?.toInt() ?? 0),
            ),
          );
        }
      }
    }
  }

  Future<void> upsertShiftFromJson(Map<String, dynamic> json) async {
    final shiftId = json['id'] as String;
    final storeId = json['storeId'] as String? ?? '';
    await db.into(db.shifts).insertOnConflictUpdate(
      ShiftsCompanion(
        id: Value(shiftId),
        storeId: Value(storeId),
        userId: Value(json['userId'] as String? ?? ''),
        deviceId: Value(json['deviceId'] as String? ?? ''),
        openingCash: Value((json['openingCash'] as num?)?.toInt() ?? 0),
        openedAt: Value(DateTime.tryParse(json['openedAt'] as String? ?? '') ?? clock()),
        closedAt: Value(json['closedAt'] != null ? DateTime.tryParse(json['closedAt'] as String) : null),
        countedCash: Value((json['countedCash'] as num?)?.toInt()),
        expectedCash: Value((json['expectedCash'] as num?)?.toInt()),
        cashDifference: Value((json['cashDifference'] as num?)?.toInt()),
        status: Value(json['status'] as String? ?? 'open'),
        notes: Value(json['notes'] as String?),
      ),
    );

    if (json['cashMovements'] is List) {
      for (final cm in json['cashMovements'] as List) {
        if (cm is Map<String, dynamic>) {
          await upsertCashMovementFromJson(cm);
        }
      }
    }
  }

  Future<void> upsertCashMovementFromJson(Map<String, dynamic> json) async {
    await db.into(db.cashMovements).insertOnConflictUpdate(
      CashMovementsCompanion(
        id: Value(json['id'] as String),
        storeId: Value(json['storeId'] as String? ?? ''),
        shiftId: Value(json['shiftId'] as String?),
        userId: Value(json['userId'] as String? ?? ''),
        orderId: Value(json['orderId'] as String?),
        type: Value(json['type'] as String? ?? 'cash_in'),
        amount: Value((json['amount'] as num?)?.toInt() ?? 0),
        reason: Value(json['reason'] as String? ?? ''),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  Future<void> upsertOrderFromJson(Map<String, dynamic> json) async {
    final orderId = json['id'] as String;
    final storeId = json['storeId'] as String? ?? '';

    final orderCompanion = OrdersCompanion(
      id: Value(orderId),
      storeId: Value(storeId),
      shiftId: Value(json['shiftId'] as String?),
      cashierId: Value(json['cashierId'] as String? ?? ''),
      deviceId: Value(json['deviceId'] as String?),
      reservationId: Value(json['reservationId'] as String?),
      receiptNumber: Value(json['receiptNumber'] as String? ?? ''),
      status: Value(json['status'] as String? ?? 'open'),
      orderType: Value(json['orderType'] as String?),
      tableNumber: Value(json['tableNumber'] as String?),
      customerName: Value(json['customerName'] as String?),
      notes: Value(json['notes'] as String?),
      isSavedOpenBill: Value(json['isSavedOpenBill'] as bool? ?? false),
      kitchenPrintedAt: Value(json['kitchenPrintedAt'] != null
          ? DateTime.tryParse(json['kitchenPrintedAt'] as String)
          : null),
      subtotal: Value((json['subtotal'] as num?)?.toInt() ?? 0),
      discountType: Value(json['discountType'] as String?),
      discountValue: Value((json['discountValue'] as num?)?.toInt() ?? 0),
      discountAmount: Value((json['discountAmount'] as num?)?.toInt() ?? 0),
      dpDeduction: Value((json['dpDeduction'] as num?)?.toInt() ?? 0),
      serviceAmount: Value((json['serviceAmount'] as num?)?.toInt() ?? 0),
      taxAmount: Value((json['taxAmount'] as num?)?.toInt() ?? 0),
      taxInclusive: Value(json['taxInclusive'] as bool? ?? false),
      roundingAmount: Value((json['roundingAmount'] as num?)?.toInt() ?? 0),
      totalAmount: Value((json['totalAmount'] as num?)?.toInt() ?? 0),
      paidAmount: Value((json['paidAmount'] as num?)?.toInt() ?? 0),
      totalCostAmount: json.containsKey('totalCostAmount') && json['totalCostAmount'] != null
          ? Value((json['totalCostAmount'] as num).toInt())
          : const Value.absent(),
      completedAt: Value(json['completedAt'] != null ? DateTime.tryParse(json['completedAt'] as String) : null),
      cancelledAt: Value(json['cancelledAt'] != null ? DateTime.tryParse(json['cancelledAt'] as String) : null),
      createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
      updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
    );

    final itemsCompanions = <OrderItemsCompanion>[];
    final optionsCompanions = <OrderItemOptionsCompanion>[];

    if (json['items'] is List) {
      for (final item in json['items'] as List) {
        if (item is Map<String, dynamic>) {
          final itemId = item['id'] as String;
          itemsCompanions.add(
            OrderItemsCompanion(
              id: Value(itemId),
              storeId: Value(storeId),
              orderId: Value(orderId),
              productId: Value(item['productId'] as String?),
              productName: Value(item['productName'] as String? ?? ''),
              unit: Value(item['unit'] as String? ?? 'pcs'),
              qty: Value((item['qty'] as num?)?.toDouble() ?? 1.0),
              unitPrice: Value((item['unitPrice'] as num?)?.toInt() ?? 0),
              unitCostPrice: item.containsKey('unitCostPrice') && item['unitCostPrice'] != null
                  ? Value((item['unitCostPrice'] as num).toInt())
                  : const Value.absent(),
              discountType: Value(item['discountType'] as String?),
              discountValue: Value((item['discountValue'] as num?)?.toInt() ?? 0),
              discountAmount: Value((item['discountAmount'] as num?)?.toInt() ?? 0),
              lineTotal: Value((item['lineTotal'] as num?)?.toInt() ?? 0),
              lineCostTotal: item.containsKey('lineCostTotal') && item['lineCostTotal'] != null
                  ? Value((item['lineCostTotal'] as num).toInt())
                  : const Value.absent(),
              notes: Value(item['notes'] as String?),
              isVoided: Value(item['isVoided'] as bool? ?? false),
              voidReason: Value(item['voidReason'] as String?),
              voidedById: Value(item['voidedById'] as String?),
              voidedAt: Value(item['voidedAt'] != null ? DateTime.tryParse(item['voidedAt'] as String) : null),
              updatedAt: Value(DateTime.tryParse(item['updatedAt'] as String? ?? '') ?? clock()),
            ),
          );

          if (item['options'] is List) {
            for (final opt in item['options'] as List) {
              if (opt is Map<String, dynamic>) {
                optionsCompanions.add(
                  OrderItemOptionsCompanion(
                    id: Value(opt['id'] as String),
                    storeId: Value(storeId),
                    orderItemId: Value(itemId),
                    variantGroupName: Value(opt['variantGroupName'] as String? ?? ''),
                    variantOptionName: Value(opt['variantOptionName'] as String? ?? ''),
                    extraPrice: Value((opt['extraPrice'] as num?)?.toInt() ?? 0),
                    extraCostPrice: opt.containsKey('extraCostPrice') && opt['extraCostPrice'] != null
                        ? Value((opt['extraCostPrice'] as num).toInt())
                        : const Value.absent(),
                  ),
                );
              }
            }
          }
        }
      }
    }

    final paymentsCompanions = <OrderPaymentsCompanion>[];
    if (json['payments'] is List) {
      for (final pay in json['payments'] as List) {
        if (pay is Map<String, dynamic>) {
          paymentsCompanions.add(
            OrderPaymentsCompanion(
              id: Value(pay['id'] as String),
              storeId: Value(storeId),
              orderId: Value(orderId),
              shiftId: Value(pay['shiftId'] as String?),
              cashierId: Value(pay['cashierId'] as String? ?? ''),
              partIndex: Value((pay['partIndex'] as num?)?.toInt() ?? 1),
              splitLabel: Value(pay['splitLabel'] as String?),
              method: Value(pay['method'] as String? ?? 'cash'),
              amount: Value((pay['amount'] as num?)?.toInt() ?? 0),
              receivedAmount: Value((pay['receivedAmount'] as num?)?.toInt()),
              changeAmount: Value((pay['changeAmount'] as num?)?.toInt() ?? 0),
              referenceNumber: Value(pay['referenceNumber'] as String?),
              paidAt: Value(DateTime.tryParse(pay['paidAt'] as String? ?? '') ?? clock()),
            ),
          );
        }
      }
    }

    await db.upsertOrderGraph(
      order: orderCompanion,
      items: itemsCompanions,
      options: optionsCompanions,
      payments: paymentsCompanions,
    );
  }

  Future<void> upsertReservationFromJson(Map<String, dynamic> json) async {
    await db.into(db.reservations).insertOnConflictUpdate(
      ReservationsCompanion(
        id: Value(json['id'] as String),
        storeId: Value(json['storeId'] as String? ?? ''),
        customerName: Value(json['customerName'] as String? ?? ''),
        phone: Value(json['phone'] as String? ?? ''),
        reservedAt: Value(DateTime.tryParse(json['reservedAt'] as String? ?? '') ?? clock()),
        partySize: Value((json['partySize'] as num?)?.toInt() ?? 1),
        tableNumber: Value(json['tableNumber'] as String?),
        notes: Value(json['notes'] as String?),
        dpAmount: Value((json['dpAmount'] as num?)?.toInt() ?? 0),
        dpPaymentMethod: Value(json['dpPaymentMethod'] as String?),
        dpShiftId: Value(json['dpShiftId'] as String?),
        status: Value(json['status'] as String? ?? 'pending'),
        orderId: Value(json['orderId'] as String?),
        createdAt: Value(DateTime.tryParse(json['createdAt'] as String? ?? '') ?? clock()),
        updatedAt: Value(DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? clock()),
      ),
    );
  }

  // --- Network Error Classification ---

  static bool isTransientError(dynamic error) {
    if (error is AppApiException) {
      if (error.isNetworkError) return true;
      if (error.statusCode >= 500) return true;
      return false;
    }
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return true;
      }
      final sc = error.response?.statusCode;
      if (sc != null && sc >= 500) return true;
    }
    if (error is SocketException || error is TimeoutException) {
      return true;
    }
    return false;
  }

  static int? _extractStatusCode(dynamic error) {
    if (error is AppApiException) return error.statusCode;
    if (error is DioException) return error.response?.statusCode;
    return null;
  }

  static String? _extractErrorCode(dynamic error) {
    if (error is AppApiException) return error.code;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final err = data['error'];
        if (err is Map && err['code'] != null) return err['code'].toString();
        if (data['code'] != null) return data['code'].toString();
      }
    }
    return null;
  }

  static String _extractErrorMessage(dynamic error) {
    if (error is AppApiException) return error.message;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final err = data['error'];
        if (err is Map && err['message'] != null) return err['message'].toString();
        if (data['message'] != null) return data['message'].toString();
      }
      return error.message ?? error.toString();
    }
    return error.toString();
  }
}
