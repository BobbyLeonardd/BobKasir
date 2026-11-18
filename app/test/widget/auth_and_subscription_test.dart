import 'dart:async';
import 'dart:convert';

import 'package:bobkasir/app.dart';
import 'package:bobkasir/core/config/app_config.dart';
import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/database/session_secure_store.dart';
import 'package:bobkasir/core/network/api_client.dart';
import 'package:bobkasir/core/network/socket_service.dart';
import 'package:bobkasir/core/platform/auth_google_port.dart';
import 'package:bobkasir/core/platform/device_info_port.dart';
import 'package:bobkasir/core/platform/export_service.dart';
import 'package:bobkasir/core/sync/sync_engine.dart';
import 'package:bobkasir/core/theme/bobkasir_theme.dart';
import 'package:bobkasir/features/auth/data/auth_repository.dart';
import 'package:bobkasir/features/auth/presentation/login_screen.dart';
import 'package:bobkasir/features/auth/presentation/onboarding_dialog.dart';
import 'package:bobkasir/features/auth/presentation/register_screen.dart';
import 'package:bobkasir/features/auth/state/auth_controller.dart';
import 'package:bobkasir/features/subscription/data/subscription_repository.dart';
import 'package:bobkasir/features/subscription/presentation/qris_checkout_screen.dart';
import 'package:bobkasir/features/subscription/presentation/subscription_banners.dart';
import 'package:bobkasir/features/subscription/presentation/subscription_screen.dart';
import 'package:bobkasir/features/subscription/state/subscription_controller.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

class _ApiCall {
  final String method;
  final String path;
  final dynamic data;
  final Map<String, dynamic>? queryParameters;

  const _ApiCall({
    required this.method,
    required this.path,
    this.data,
    this.queryParameters,
  });
}

class _FakeApiClient implements ApiClient {
  final List<_ApiCall> calls = [];
  final Map<String, FutureOr<dynamic> Function(_ApiCall call)> getHandlers = {};
  final Map<String, FutureOr<dynamic> Function(_ApiCall call)> postHandlers =
      {};
  final Map<String, FutureOr<dynamic> Function(_ApiCall call)> patchHandlers =
      {};

  @override
  Dio get dio => throw UnimplementedError('Dio is mocked in widget tests');

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final call = _ApiCall(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
    );
    calls.add(call);
    if (getHandlers.containsKey(path)) {
      final result = await getHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: result as T,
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
    final call = _ApiCall(
      method: 'POST',
      path: path,
      data: data,
      queryParameters: queryParameters,
    );
    calls.add(call);
    if (postHandlers.containsKey(path)) {
      final result = await postHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: result as T,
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
    final call = _ApiCall(
      method: 'PATCH',
      path: path,
      data: data,
      queryParameters: queryParameters,
    );
    calls.add(call);
    if (patchHandlers.containsKey(path)) {
      final result = await patchHandlers[path]!(call);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: result as T,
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

class _FakeAuthGooglePort implements AuthGooglePort {
  final bool available;
  final GoogleSignInResult signInResult;
  bool signedOut = false;

  _FakeAuthGooglePort({
    required this.available,
    required this.signInResult,
  });

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<GoogleSignInResult> signIn() async => signInResult;

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakeDeviceInfoPort implements DeviceInfoPort {
  @override
  String? get cachedFingerprint => 'fp-tablet-1';

  @override
  Future<String> getDeviceFingerprint() async => 'fp-tablet-1';

  @override
  Future<String> getDeviceName() async => 'Tablet Kasir Utama';

  @override
  Future<DeviceIdentity> getDeviceIdentity() async => const DeviceIdentity(
        deviceFingerprint: 'fp-tablet-1',
        deviceName: 'Tablet Kasir Utama',
        platform: 'android',
      );
}

class _FakeSocketService implements SocketService {
  final StreamController<SocketEvent> _controller =
      StreamController<SocketEvent>.broadcast();
  bool _connected = false;
  final List<String> connectedTokens = [];

  @override
  void connect({String? baseUrl, required String accessToken}) {
    _connected = true;
    connectedTokens.add(accessToken);
  }

  @override
  void disconnect() {
    _connected = false;
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }

  @override
  Stream<SocketEvent> get events => _controller.stream;

  @override
  bool get isConnected => _connected;

  void emitEvent(String event, dynamic data) {
    _controller.add(SocketEvent(event: event, data: data));
  }
}

class _FakeExportService extends ShareExportService {
  bool backupGenerated = false;
  final List<String> sharedFileNames = [];
  Uint8List? lastSharedBytes;

  @override
  Future<String> generateOfflineBackupJson({
    required AppDatabase db,
    String? exportedByUserId,
    String? exportedByRole,
    String? storeId,
    String? storeName,
    String? deviceId,
    String timezone = 'Asia/Jakarta',
  }) async {
    backupGenerated = true;
    return super.generateOfflineBackupJson(
      db: db,
      exportedByUserId: exportedByUserId,
      exportedByRole: exportedByRole,
      storeId: storeId,
      storeName: storeName,
      deviceId: deviceId,
      timezone: timezone,
    );
  }

  @override
  Future<ExportShareResult> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    sharedFileNames.add(fileName);
    lastSharedBytes = bytes;
    return ExportShareResult(
      filePath: 'memory/$fileName',
      shared: true,
      message: 'File cadangan siap dibagikan',
    );
  }
}

String _encodeDebugSubscriptionToken({
  required String storeId,
  required String plan,
  required String status,
  required DateTime expiresAtUtc,
  required DateTime graceEndsAtUtc,
  int maxOfflineDays = 3,
}) {
  final payload = <String, dynamic>{
    'storeId': storeId,
    'plan': plan,
    'status': status,
    'expiresAt': expiresAtUtc.toUtc().toIso8601String(),
    'graceEndsAt': graceEndsAtUtc.toUtc().toIso8601String(),
    'maxOfflineDays': maxOfflineDays,
  };
  final encodedPayload = base64Url.encode(utf8.encode(jsonEncode(payload)));
  return '$encodedPayload.debugSig';
}

AppDatabase _createTestDb() {
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

void main() {
  group('Task 11 Auth, PIN Cashier Switch & DOKU QRIS Subscription', () {
    testWidgets(
      '1. Shared tablet Ganti Kasir (PIN) blocks open shift, blocks offline switch, and swaps to owner with sinceSeq=0 refresh when closed & online',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final tokenStorage = InMemorySecureTokenStorage();
        await tokenStorage.saveTokens(
          accessToken: 'kasir-access-1',
          refreshToken: 'kasir-refresh-1',
        );

        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        final nowUtc = DateTime.parse('2026-11-15T10:00:00Z');
        final validToken = _encodeDebugSubscriptionToken(
          storeId: 'store-1',
          plan: 'monthly',
          status: 'active',
          expiresAtUtc: DateTime.parse('2026-11-30T00:00:00Z'),
          graceEndsAtUtc: DateTime.parse('2026-12-02T00:00:00Z'),
        );

        await db.upsertSession(
          LocalSessionsCompanion.insert(
            id: const Value('active'),
            activeStoreId: const Value('store-1'),
            activeUserId: const Value('user-kasir-1'),
            activeDeviceId: const Value('dev-1'),
            activeUserRole: const Value('kasir'),
            activeUserName: const Value('Rina Kasir'),
            activeStoreName: const Value('Kedai Terakota'),
            activeUserEmail: const Value('rina@kedai.id'),
            subscriptionToken: Value(validToken),
            subscriptionPlan: const Value('monthly'),
            subscriptionStatus: const Value('active'),
            lastServerTimeIso: Value(nowUtc.toIso8601String()),
            lastOnlineAtIso: Value(nowUtc.toIso8601String()),
            lastObservedWallIso: Value(nowUtc.toIso8601String()),
            lastSyncSeq: const Value(42),
            hppHydrated: const Value(false),
          ),
        );

        await db.into(db.staffDirectory).insert(
          StaffDirectoryCompanion.insert(
            id: 'user-kasir-1',
            storeId: 'store-1',
            name: 'Rina Kasir',
            role: 'kasir',
            status: const Value('active'),
          ),
        );
        await db.into(db.staffDirectory).insert(
          StaffDirectoryCompanion.insert(
            id: 'user-owner-1',
            storeId: 'store-1',
            name: 'Budi Owner',
            email: const Value('budi@kedai.id'),
            role: 'owner',
            status: const Value('active'),
          ),
        );

        // Open shift on active device -> MUST refuse switch before network call.
        await db.into(db.shifts).insert(
          ShiftsCompanion.insert(
            id: 'shift-open-1',
            storeId: 'store-1',
            userId: 'user-kasir-1',
            deviceId: 'dev-1',
            openingCash: 100000,
            status: const Value('open'),
            openedAt: nowUtc,
          ),
        );

        bool simulatedOnline = true;

        fakeApi.postHandlers['/api/auth/switch-pin'] = (call) {
          final body = call.data as Map<String, dynamic>;
          expect(body['targetUserId'], equals('user-owner-1'));
          expect(body['pin'], equals('123456'));
          return {
            'user': {
              'id': 'user-owner-1',
              'storeId': 'store-1',
              'name': 'Budi Owner',
              'email': 'budi@kedai.id',
              'role': 'owner',
              'status': 'active',
            },
            'store': {
              'id': 'store-1',
              'name': 'Kedai Terakota',
              'status': 'active',
            },
            'device': {
              'id': 'dev-1',
              'storeId': 'store-1',
              'userId': 'user-owner-1',
              'deviceName': 'Tablet Kasir Utama',
              'deviceCode': 'A',
            },
            'accessToken': 'owner-access-2',
            'refreshToken': 'owner-refresh-2',
            'subscription': {
              'plan': 'monthly',
              'status': 'active',
              'expiresAt': '2026-11-30T00:00:00.000Z',
              'graceEndsAt': '2026-12-02T00:00:00.000Z',
            },
            'subscriptionToken': validToken,
          };
        };

        fakeApi.getHandlers['/api/sync/pull'] = (call) {
          return {
            'fullSync': true,
            'currentSeq': 100,
            'nextSeq': 100,
            'hasMore': false,
            'subscriptionToken': validToken,
            'staffPinDirectory': [
              {
                'userId': 'user-owner-1',
                'name': 'Budi Owner',
                'role': 'owner',
              },
            ],
            'changes': [],
          };
        };

        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => nowUtc,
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
              sessionSecureStoreProvider.overrideWithValue(tokenStorage),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(syncEngine),
              connectivityStatusProvider.overrideWith((ref) => simulatedOnline),
              authClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: const BobKasirApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Part A: Shift open -> refuse without any HTTP calls.
        expect(find.byKey(const Key('shell_switch_cashier_btn')), findsOneWidget);
        await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
        await tester.pumpAndSettle();

        expect(find.textContaining('Tutup Shift terlebih dahulu'), findsOneWidget);
        expect(fakeApi.calls, isEmpty);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        // Part B: Close shift, go offline -> refuse switch-pin without network call.
        await (db.update(db.shifts)..where((s) => s.id.equals('shift-open-1')))
            .write(
          ShiftsCompanion(
            status: const Value('closed'),
            closedAt: Value(nowUtc.add(const Duration(minutes: 5))),
          ),
        );
        simulatedOnline = false;
        final container = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('shell_switch_cashier_btn'))),
        );
        container.invalidate(connectivityStatusProvider);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Hubungkan internet untuk ganti akun kasir'),
          findsOneWidget,
        );
        expect(
          fakeApi.calls.where((c) => c.path.contains('switch-pin')),
          isEmpty,
        );

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        // Part C: Closed + Online -> pick Budi Owner, enter PIN 123456, verify switch + sinceSeq=0 pull.
        simulatedOnline = true;
        container.invalidate(connectivityStatusProvider);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('switch_staff_item_user-owner-1')), findsOneWidget);
        await tester.tap(find.byKey(const Key('switch_staff_item_user-owner-1')));
        await tester.pumpAndSettle();

        for (final digit in ['1', '2', '3', '4', '5', '6']) {
          await tester.tap(find.text(digit));
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('pin_pad_confirm_btn')));
        await tester.pumpAndSettle();

        expect(
          fakeApi.calls.any((c) => c.path == '/api/auth/switch-pin'),
          isTrue,
        );
        expect(await tokenStorage.getAccessToken(), equals('owner-access-2'));
        expect(await tokenStorage.getRefreshToken(), equals('owner-refresh-2'));

        final updatedSession =
            await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
        expect(updatedSession, isNotNull);
        expect(updatedSession!.activeUserId, equals('user-owner-1'));
        expect(updatedSession.activeUserRole, equals('owner'));

        final pullCalls =
            fakeApi.calls.where((c) => c.path == '/api/sync/pull').toList();
        expect(pullCalls, isNotEmpty);
        expect(pullCalls.first.queryParameters?['sinceSeq'].toString(), equals('0'));
      },
    );

    testWidgets(
      '2. Locked subscription mode evaluates via evaluateOfflineSubscription, allows Subscription/Settings/Orders/Backup JSON, and POS lock CTA Perpanjang Paket navigates to /subscription',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final tokenStorage = InMemorySecureTokenStorage();
        await tokenStorage.saveTokens(
          accessToken: 'owner-access-locked',
          refreshToken: 'owner-refresh-locked',
        );

        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        final fakeExport = _FakeExportService();
        final nowUtc = DateTime.parse('2026-11-15T12:00:00Z');
        final expiredToken = _encodeDebugSubscriptionToken(
          storeId: 'store-locked',
          plan: 'trial',
          status: 'locked',
          expiresAtUtc: DateTime.parse('2026-11-10T00:00:00Z'),
          graceEndsAtUtc: DateTime.parse('2026-11-12T00:00:00Z'),
        );

        await db.upsertSession(
          LocalSessionsCompanion.insert(
            id: const Value('active'),
            activeStoreId: const Value('store-locked'),
            activeUserId: const Value('user-owner-locked'),
            activeDeviceId: const Value('dev-1'),
            activeUserRole: const Value('owner'),
            activeUserName: const Value('Pemilik Toko'),
            activeStoreName: const Value('Warung Sabar'),
            subscriptionToken: Value(expiredToken),
            subscriptionPlan: const Value('trial'),
            subscriptionStatus: const Value('locked'),
            trialEndsAtIso: const Value('2026-11-10T00:00:00.000Z'),
            graceEndsAtIso: const Value('2026-11-12T00:00:00.000Z'),
            lastServerTimeIso: Value(nowUtc.toIso8601String()),
            lastOnlineAtIso: Value(nowUtc.toIso8601String()),
            lastObservedWallIso: Value(nowUtc.toIso8601String()),
          ),
        );

        fakeApi.getHandlers['/api/subscriptions/current'] = (_) => {
              'subscription': {
                'plan': 'trial',
                'status': 'locked',
                'expiresAt': '2026-11-10T00:00:00.000Z',
                'graceEndsAt': '2026-11-12T00:00:00.000Z',
                'daysRemaining': 0,
                'isGrace': false,
                'isLocked': true,
              },
              'subscriptionToken': expiredToken,
            };
        fakeApi.getHandlers['/api/subscriptions/payments'] = (_) => {
              'payments': <dynamic>[],
            };

        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => nowUtc,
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
              sessionSecureStoreProvider.overrideWithValue(tokenStorage),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(syncEngine),
              exportServiceProvider.overrideWithValue(fakeExport),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: const BobKasirApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Locked session lands directly on /subscription.
        expect(find.byKey(const Key('page_subscription')), findsOneWidget);
        expect(find.textContaining('Rp45.000'), findsOneWidget);
        expect(find.textContaining('Rp150.000'), findsOneWidget);

        final container = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('page_subscription'))),
        );
        final subGuard = container.read(subscriptionGuardProvider);
        expect(subGuard.isLocked, isTrue);

        // Export offline .json backup from Subscription screen while locked.
        await tester.ensureVisible(
          find.byKey(const Key('subscription_backup_export_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('subscription_backup_export_btn')));
        await tester.pumpAndSettle();
        expect(fakeExport.backupGenerated, isTrue);
        expect(
          fakeExport.sharedFileNames.any((n) => n.endsWith('.json')),
          isTrue,
        );

        // Navigate to /settings and /orders while locked without forced redirect.
        final router = container.read(routerProvider);
        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('page_settings')), findsOneWidget);

        router.go(AppRoutes.orders);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('page_orders')), findsOneWidget);

        // Verify POS locked guard CTA "Perpanjang Paket" navigates to /subscription.
        final posLockRouter = GoRouter(
          initialLocation: '/pos-locked-check',
          routes: [
            GoRoute(
              path: '/pos-locked-check',
              builder: (context, _) => const Scaffold(
                body: SubscriptionLockedView(),
              ),
            ),
            GoRoute(
              path: AppRoutes.subscription,
              builder: (context, _) => const SubscriptionScreen(),
            ),
          ],
        );
        addTearDown(posLockRouter.dispose);

        await tester.pumpWidget(
          ProviderScope(
            key: const Key('pos_lock_scope'),
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider.overrideWithValue(tokenStorage),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              exportServiceProvider.overrideWithValue(fakeExport),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: MaterialApp.router(
              theme: BobKasirTheme.light(),
              routerConfig: posLockRouter,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final renewCta = find.widgetWithText(ElevatedButton, 'Perpanjang Paket');
        expect(renewCta, findsOneWidget);
        expect(tester.getSize(renewCta).height, greaterThanOrEqualTo(48));

        await tester.tap(renewCta);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('page_subscription')), findsOneWidget);
      },
    );

    testWidgets(
      '3. QrisCheckoutScreen renders QrImageView, BOB-... invoice, Merchant: BobKasir, Rp150.000, ticks countdown, and verifies paid status',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        DateTime fakeNow = DateTime.parse('2026-11-15T10:00:00Z');

        final payment = SubscriptionPaymentRecord(
          id: 'pay-qris-1',
          storeId: 'store-1',
          invoiceNumber: 'BOB-20261115-001',
          plan: 'monthly',
          amount: 150000,
          status: 'pending',
          qrisString:
              '00020101021226680016ID.CO.DOKU.WWW01189360089900000000010303UMI52045812530336054061500005802ID5908BobKasir6007Jakarta6304ABCD',
          expiresAt: fakeNow.add(const Duration(minutes: 2)),
          createdAt: fakeNow,
        );

        final activeToken = _encodeDebugSubscriptionToken(
          storeId: 'store-1',
          plan: 'monthly',
          status: 'active',
          expiresAtUtc: fakeNow.add(const Duration(days: 30)),
          graceEndsAtUtc: fakeNow.add(const Duration(days: 32)),
        );

        fakeApi.getHandlers['/api/subscriptions/current'] = (_) => {
              'subscription': {
                'plan': 'monthly',
                'status': 'active',
                'expiresAt': fakeNow.add(const Duration(days: 30)).toIso8601String(),
                'graceEndsAt': fakeNow.add(const Duration(days: 32)).toIso8601String(),
                'daysRemaining': 30,
                'isGrace': false,
                'isLocked': false,
              },
              'subscriptionToken': activeToken,
            };
        fakeApi.getHandlers['/api/subscriptions/payments'] = (_) => {
              'payments': [
                {
                  'id': 'pay-qris-1',
                  'storeId': 'store-1',
                  'invoiceNumber': 'BOB-20261115-001',
                  'plan': 'monthly',
                  'amount': 150000,
                  'status': 'paid',
                  'qrisString': payment.qrisString,
                  'expiresAt': payment.expiresAt.toIso8601String(),
                  'paidAt': fakeNow.toIso8601String(),
                  'createdAt': fakeNow.toIso8601String(),
                },
              ],
            };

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
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              subscriptionClockProvider.overrideWithValue(() => fakeNow),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: QrisCheckoutScreen(payment: payment),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.textContaining('BOB-20261115-001'), findsOneWidget);
        expect(find.text('Merchant: BobKasir'), findsOneWidget);
        expect(find.textContaining('Rp150.000'), findsOneWidget);
        expect(find.textContaining('02:00'), findsOneWidget);

        // Advance both injected clock and periodic 1s timer cleanly.
        fakeNow = fakeNow.add(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 3));
        expect(find.textContaining('01:57'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('qris_check_status_btn')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('qris_check_status_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.textContaining('Pembayaran Berhasil'), findsOneWidget);
      },
    );

    testWidgets(
      '4. RegisterScreen enforces 60s OTP resend countdown, LoginScreen handles unavailable Google Sign-In gracefully, and OnboardingDialog marks 7-day trial seen in AppPrefs',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(768, 1024));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final fakeApi = _FakeApiClient();
        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
        );
        addTearDown(syncEngine.dispose);
        fakeApi.postHandlers['/api/auth/register'] = (_) => {
              'email': 'owner@tokobaru.id',
              'verificationRequired': true,
            };

        final unavailableGoogle = _FakeAuthGooglePort(
          available: false,
          signInResult: const GoogleSignInResult.unavailable(
            reason: 'Google Sign-In belum tersedia di perangkat ini.',
          ),
        );

        // 4A. LoginScreen unavailable Google Sign-In shows friendly banner.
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
              syncEngineProvider.overrideWithValue(syncEngine),
              authGooglePortProvider.overrideWithValue(unavailableGoogle),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const LoginScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('BobKasir v0.4'), findsOneWidget);
        expect(find.text('Dibuat dengan BobKasir'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('login_google_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('login_google_btn')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_error_banner')), findsOneWidget);
        expect(
          find.textContaining('Google Sign-In belum tersedia di perangkat ini.'),
          findsOneWidget,
        );

        // 4B. RegisterScreen enforces exact 60s OTP resend cooldown.
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('register_scope'),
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
              syncEngineProvider.overrideWithValue(syncEngine),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: const RegisterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('register_store_field')),
          'Warung Baru',
        );
        await tester.enterText(
          find.byKey(const Key('register_name_field')),
          'Sari Pemilik',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'owner@tokobaru.id',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'Password123',
        );
        await tester.ensureVisible(
          find.byKey(const Key('register_submit_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('register_submit_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final resendFinder = find.byKey(const Key('register_resend_otp_btn'));
        expect(resendFinder, findsOneWidget);
        expect(find.textContaining('60d'), findsOneWidget);
        final initialButton = tester.widget<TextButton>(resendFinder);
        expect(initialButton.onPressed, isNull);

        await tester.pump(const Duration(seconds: 1));
        expect(find.textContaining('59d'), findsOneWidget);

        await tester.pump(const Duration(seconds: 59));
        final enabledButton = tester.widget<TextButton>(resendFinder);
        expect(enabledButton.onPressed, isNotNull);

        // 4C. OnboardingDialog displays 7-day trial popup and marks seen in AppPrefs.
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('onboarding_scope'),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(_FakeSocketService()),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(syncEngine),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.dark(),
              home: Builder(
                builder: (context) => Scaffold(
                  body: OnboardingDialog(
                    storeId: 'store-1',
                    storeName: 'Warung Baru',
                    onFinished: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Masa Uji Coba 7 Hari'), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboarding_continue_btn')));
        await tester.pumpAndSettle();

        expect(await db.getPref('onboarding_seen_store-1'), equals('true'));
      },
    );

    testWidgets(
      '5. subscriptionGuardProvider fails closed in release mode when unverified/missing key/missing token, and enforces 72h offline limit via synthetic payload',
      (tester) async {
        const rawPubB64 = 'FqXHiuRBjiXWZsjmj8uXEoMOEKQ3EutWg5W+tZb3W88=';
        const validSignedToken =
            'eyJzdG9yZUlkIjoic3RvcmUtMTIzNDUiLCJwbGFuIjoidHJpYWwiLCJzdGF0dXMiOiJ0cmlhbCIsInRyaWFsU3RhcnRlZEF0IjoiMjAyNi0xMS0xNVQwMDowMDowMC4wMDBaIiwiZXhwaXJlc0F0IjoiMjAyNi0xMS0yMlQwMDowMDowMC4wMDBaIiwiZ3JhY2VFbmRzQXQiOiIyMDI2LTExLTI0VDAwOjAwOjAwLjAwMFoiLCJtYXhPZmZsaW5lRGF5cyI6MywiaXNzdWVkQXQiOiIyMDI2LTExLTE1VDA3OjAwOjAwLjAwMFoifQ.TbiphUfUvOTk2jLoaFkfHaRsSkcqxV-zBNPk68OYx_XmoNDB-XPovIAy7oscT0OSDI0vehgsutHio4s3H01aBw';
        final nowUtc = DateTime.parse('2026-11-16T12:00:00.000Z');

        LocalSession makeSession({
          String? token,
          String? lastOnlineIso,
          String? expiresIso,
          String? graceIso,
        }) {
          return LocalSession(
            id: 'active',
            activeStoreId: 'store-12345',
            activeUserId: 'user-1',
            activeDeviceId: 'dev-1',
            activeUserRole: 'owner',
            activeUserName: 'Budi',
            activeStoreName: 'Kedai Test',
            subscriptionToken: token,
            subscriptionPlan: 'trial',
            subscriptionStatus: 'trial',
            trialEndsAtIso: expiresIso,
            graceEndsAtIso: graceIso,
            lastServerTimeIso: lastOnlineIso,
            lastOnlineAtIso: lastOnlineIso,
            lastObservedWallIso: lastOnlineIso,
            lastSyncSeq: 1,
            hppHydrated: true,
            updatedAt: nowUtc,
          );
        }

        // 5A. Release mode + valid signed token: fail-closed while async verification is pending,
        // then unlocks once Ed25519 signature verification completes.
        final cValid = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                apiBaseUrl: 'http://localhost:3000',
                subscriptionPublicKeyB64: rawPubB64,
                isReleaseMode: true,
              ),
            ),
            activeSessionStreamProvider.overrideWithValue(
              AsyncData(
                makeSession(
                  token: validSignedToken,
                  lastOnlineIso: nowUtc.toIso8601String(),
                  expiresIso: '2026-11-22T00:00:00.000Z',
                  graceIso: '2026-11-24T00:00:00.000Z',
                ),
              ),
            ),
            subscriptionClockProvider.overrideWithValue(() => nowUtc),
          ],
        );
        addTearDown(cValid.dispose);

        final pendingGuard = cValid.read(subscriptionGuardProvider);
        expect(
          pendingGuard.isLocked,
          isTrue,
          reason: 'Must fail closed while Ed25519 verification is pending',
        );

        await tester.pump(const Duration(milliseconds: 50));
        final verifiedGuard = cValid.read(subscriptionGuardProvider);
        expect(verifiedGuard.isLocked, isFalse);
        expect(verifiedGuard.status, equals('trial'));

        // 5B. Release mode + empty public key -> ALWAYS fails closed even with a token.
        final cNoKey = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                apiBaseUrl: 'http://localhost:3000',
                subscriptionPublicKeyB64: '',
                isReleaseMode: true,
              ),
            ),
            activeSessionStreamProvider.overrideWithValue(
              AsyncData(
                makeSession(
                  token: validSignedToken,
                  lastOnlineIso: nowUtc.toIso8601String(),
                  expiresIso: '2026-11-22T00:00:00.000Z',
                  graceIso: '2026-11-24T00:00:00.000Z',
                ),
              ),
            ),
            subscriptionClockProvider.overrideWithValue(() => nowUtc),
          ],
        );
        addTearDown(cNoKey.dispose);

        expect(cNoKey.read(subscriptionGuardProvider).isLocked, isTrue);
        await tester.pump(const Duration(milliseconds: 50));
        expect(cNoKey.read(subscriptionGuardProvider).isLocked, isTrue);

        // 5C. Release mode + missing token -> ALWAYS fails closed.
        final cMissingToken = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                apiBaseUrl: 'http://localhost:3000',
                subscriptionPublicKeyB64: rawPubB64,
                isReleaseMode: true,
              ),
            ),
            activeSessionStreamProvider.overrideWithValue(
              AsyncData(
                makeSession(
                  token: null,
                  lastOnlineIso: nowUtc.toIso8601String(),
                  expiresIso: '2026-11-22T00:00:00.000Z',
                  graceIso: '2026-11-24T00:00:00.000Z',
                ),
              ),
            ),
            subscriptionClockProvider.overrideWithValue(() => nowUtc),
          ],
        );
        addTearDown(cMissingToken.dispose);

        expect(cMissingToken.read(subscriptionGuardProvider).isLocked, isTrue);

        // 5D. Debug mode + missing token + lastOnlineAt > 72h ago -> enforces 72h offline lock.
        final staleOnline = nowUtc.subtract(const Duration(hours: 73));
        final cStaleOffline = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                apiBaseUrl: 'http://localhost:3000',
                subscriptionPublicKeyB64: '',
                isReleaseMode: false,
              ),
            ),
            activeSessionStreamProvider.overrideWithValue(
              AsyncData(
                makeSession(
                  token: null,
                  lastOnlineIso: staleOnline.toIso8601String(),
                  expiresIso: '2026-11-22T00:00:00.000Z',
                  graceIso: '2026-11-24T00:00:00.000Z',
                ),
              ),
            ),
            subscriptionClockProvider.overrideWithValue(() => nowUtc),
          ],
        );
        addTearDown(cStaleOffline.dispose);

        expect(cStaleOffline.read(subscriptionGuardProvider).isLocked, isTrue);
      },
    );

    testWidgets(
      '6. QrisCheckoutScreen renewal check does not mark pending invoice paid even when current subscription is already active',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        final nowUtc = DateTime.parse('2026-11-15T10:00:00Z');

        final renewalPayment = SubscriptionPaymentRecord(
          id: 'pay-renew-2',
          storeId: 'store-1',
          invoiceNumber: 'BOB-20261115-002',
          plan: 'monthly',
          amount: 150000,
          status: 'pending',
          qrisString:
              '00020101021226680016ID.CO.DOKU.WWW01189360089900000000010303UMI52045812530336054061500005802ID5908BobKasir6007Jakarta6304ABCD',
          expiresAt: nowUtc.add(const Duration(minutes: 10)),
          createdAt: nowUtc,
        );

        final activeToken = _encodeDebugSubscriptionToken(
          storeId: 'store-1',
          plan: 'monthly',
          status: 'active',
          expiresAtUtc: nowUtc.add(const Duration(days: 10)),
          graceEndsAtUtc: nowUtc.add(const Duration(days: 12)),
        );

        // Current subscription is ALREADY active before renewal payment is settled.
        fakeApi.getHandlers['/api/subscriptions/current'] = (_) => {
              'subscription': {
                'plan': 'monthly',
                'status': 'active',
                'expiresAt': nowUtc.add(const Duration(days: 10)).toIso8601String(),
                'graceEndsAt': nowUtc.add(const Duration(days: 12)).toIso8601String(),
                'daysRemaining': 10,
                'isGrace': false,
                'isLocked': false,
              },
              'subscriptionToken': activeToken,
            };

        var targetPaid = false;
        fakeApi.getHandlers['/api/subscriptions/payments'] = (_) => {
              'payments': [
                {
                  'id': 'pay-old-1',
                  'storeId': 'store-1',
                  'invoiceNumber': 'BOB-20261015-001',
                  'plan': 'monthly',
                  'amount': 150000,
                  'status': 'paid',
                  'qrisString': 'old-qr',
                  'expiresAt': nowUtc.subtract(const Duration(days: 30)).toIso8601String(),
                  'paidAt': nowUtc.subtract(const Duration(days: 30)).toIso8601String(),
                  'createdAt': nowUtc.subtract(const Duration(days: 30)).toIso8601String(),
                },
                {
                  'id': 'pay-renew-2',
                  'storeId': 'store-1',
                  'invoiceNumber': 'BOB-20261115-002',
                  'plan': 'monthly',
                  'amount': 150000,
                  'status': targetPaid ? 'paid' : 'pending',
                  'qrisString': renewalPayment.qrisString,
                  'expiresAt': renewalPayment.expiresAt.toIso8601String(),
                  if (targetPaid) 'paidAt': nowUtc.toIso8601String(),
                  'createdAt': nowUtc.toIso8601String(),
                },
              ],
            };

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
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: QrisCheckoutScreen(payment: renewalPayment),
            ),
          ),
        );
        await tester.pump();

        await tester.ensureVisible(
          find.byKey(const Key('qris_check_status_btn')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('qris_check_status_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.textContaining('Pembayaran Berhasil'), findsNothing);
        expect(
          find.textContaining('Pembayaran untuk invoice ini masih menunggu konfirmasi.'),
          findsOneWidget,
        );

        // Emit socket event for a different invoice while pay-renew-2 is still pending.
        fakeSocket.emitEvent('subscription:updated', {
          'invoiceNumber': 'BOB-OTHER-999',
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.textContaining('Pembayaran Berhasil'), findsNothing);

        // Once the server marks BOB-20261115-002 paid, checking status shows Pembayaran Berhasil.
        targetPaid = true;
        await tester.tap(find.byKey(const Key('qris_check_status_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.textContaining('Pembayaran Berhasil'), findsOneWidget);

        // Socket.IO event matching the exact invoiceNumber marks paid directly.
        final socketInvoice = SubscriptionPaymentRecord(
          id: 'pay-renew-3',
          storeId: 'store-1',
          invoiceNumber: 'BOB-20261115-003',
          plan: 'weekly',
          amount: 45000,
          status: 'pending',
          qrisString: renewalPayment.qrisString,
          expiresAt: renewalPayment.expiresAt,
          createdAt: nowUtc,
        );
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('qris_socket_exact_scope'),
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
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: QrisCheckoutScreen(payment: socketInvoice),
            ),
          ),
        );
        await tester.pump();
        expect(find.textContaining('Pembayaran Berhasil'), findsNothing);

        fakeSocket.emitEvent('subscription:updated', {
          'invoiceNumber': 'BOB-20261115-003',
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.textContaining('Pembayaran Berhasil'), findsOneWidget);
      },
    );

    testWidgets(
      '7. fetchOfflinePinDirectory prunes revoked staff, SwitchCashierModal refreshes cached list, switchCashierPin to owner hydrates orders & shifts, and login to new store clears stale tenant data',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final tokenStorage = InMemorySecureTokenStorage();
        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        final nowUtc = DateTime.parse('2026-11-15T10:00:00Z');
        final validToken = _encodeDebugSubscriptionToken(
          storeId: 'store-1',
          plan: 'monthly',
          status: 'active',
          expiresAtUtc: DateTime.parse('2026-11-30T00:00:00Z'),
          graceEndsAtUtc: DateTime.parse('2026-12-02T00:00:00Z'),
        );

        await db.upsertSession(
          LocalSessionsCompanion.insert(
            id: const Value('active'),
            activeStoreId: const Value('store-1'),
            activeUserId: const Value('user-kasir-1'),
            activeDeviceId: const Value('dev-1'),
            activeUserRole: const Value('kasir'),
            activeUserName: const Value('Rina Kasir'),
            activeStoreName: const Value('Kedai Terakota'),
            subscriptionToken: Value(validToken),
            subscriptionPlan: const Value('monthly'),
            subscriptionStatus: const Value('active'),
            lastServerTimeIso: Value(nowUtc.toIso8601String()),
            lastOnlineAtIso: Value(nowUtc.toIso8601String()),
            lastObservedWallIso: Value(nowUtc.toIso8601String()),
            lastSyncSeq: const Value(12),
            hppHydrated: const Value(false),
          ),
        );

        await db.into(db.staffDirectory).insert(
          StaffDirectoryCompanion.insert(
            id: 'user-kasir-1',
            storeId: 'store-1',
            name: 'Rina Kasir',
            role: 'kasir',
            status: const Value('active'),
          ),
        );
        await db.into(db.staffDirectory).insert(
          StaffDirectoryCompanion.insert(
            id: 'user-revoked-9',
            storeId: 'store-1',
            name: 'Staf Dicabut',
            role: 'kasir',
            status: const Value('active'),
          ),
        );

        fakeApi.getHandlers['/api/auth/offline-pin-directory'] = (_) => {
              'users': [
                {
                  'userId': 'user-kasir-1',
                  'name': 'Rina Kasir',
                  'role': 'kasir',
                },
                {
                  'userId': 'user-owner-1',
                  'name': 'Budi Owner',
                  'role': 'owner',
                },
              ],
            };

        fakeApi.postHandlers['/api/auth/switch-pin'] = (_) => {
              'user': {
                'id': 'user-owner-1',
                'storeId': 'store-1',
                'name': 'Budi Owner',
                'email': 'budi@kedai.id',
                'role': 'owner',
                'status': 'active',
              },
              'store': {
                'id': 'store-1',
                'name': 'Kedai Terakota',
                'status': 'active',
              },
              'device': {
                'id': 'dev-1',
                'storeId': 'store-1',
                'userId': 'user-owner-1',
              },
              'accessToken': 'owner-access-2',
              'refreshToken': 'owner-refresh-2',
              'subscription': {
                'plan': 'monthly',
                'status': 'active',
                'expiresAt': '2026-11-30T00:00:00.000Z',
                'graceEndsAt': '2026-12-02T00:00:00.000Z',
              },
              'subscriptionToken': validToken,
            };

        fakeApi.getHandlers['/api/sync/pull'] = (_) => {
              'fullSync': true,
              'currentSeq': 50,
              'nextSeq': 50,
              'hasMore': false,
              'subscriptionToken': validToken,
              'changes': [],
            };

        fakeApi.getHandlers['/api/orders'] = (_) => {
              'orders': [
                {
                  'id': 'ord-hist-1',
                  'storeId': 'store-1',
                  'cashierId': 'user-kasir-1',
                  'receiptNumber': 'INV-HIST-1',
                  'status': 'completed',
                  'subtotal': 30000,
                  'totalAmount': 30000,
                  'paidAmount': 30000,
                  'totalCostAmount': 15000,
                  'createdAt': nowUtc.toIso8601String(),
                  'updatedAt': nowUtc.toIso8601String(),
                  'items': [],
                  'payments': [],
                },
              ],
            };

        fakeApi.getHandlers['/api/shifts'] = (_) => {
              'shifts': [
                {
                  'id': 'shift-closed-1',
                  'storeId': 'store-1',
                  'userId': 'user-kasir-1',
                  'deviceId': 'dev-1',
                  'openingCash': 100000,
                  'countedCash': 130000,
                  'expectedCash': 130000,
                  'cashDifference': 0,
                  'status': 'closed',
                  'openedAt': nowUtc.subtract(const Duration(hours: 8)).toIso8601String(),
                  'closedAt': nowUtc.subtract(const Duration(hours: 1)).toIso8601String(),
                },
              ],
            };

        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => nowUtc,
        );
        addTearDown(syncEngine.dispose);

        final repo = AuthRepository(
          apiClient: fakeApi,
          db: db,
          tokenStorage: tokenStorage,
          deviceInfoPort: _FakeDeviceInfoPort(),
          authGooglePort: _FakeAuthGooglePort(
            available: false,
            signInResult: const GoogleSignInResult.unavailable(
              reason: 'Google Sign-In unavailable',
            ),
          ),
          socketService: fakeSocket,
          syncEngine: syncEngine,
          appConfig: const AppConfig(
            apiBaseUrl: 'http://localhost:3000',
            subscriptionPublicKeyB64: '',
            isReleaseMode: false,
          ),
          clock: () => nowUtc,
        );

        // 7A. fetchOfflinePinDirectory removes stale revoked staff from SQLite,
        // and SwitchCashierModal refreshes cached staff when mounted while online.
        await repo.fetchOfflinePinDirectory();
        final staffRows = await db.select(db.staffDirectory).get();
        expect(staffRows.any((s) => s.id == 'user-revoked-9'), isFalse);
        expect(staffRows.any((s) => s.id == 'user-owner-1'), isTrue);

        // Re-insert a stale entry and verify SwitchCashierModal auto-refreshes when mounted.
        await db.into(db.staffDirectory).insert(
          StaffDirectoryCompanion.insert(
            id: 'user-stale-cached',
            storeId: 'store-1',
            name: 'Staf Cache Lama',
            role: 'kasir',
            status: const Value('active'),
          ),
        );
        final modalSyncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => nowUtc,
        );
        addTearDown(modalSyncEngine.dispose);
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('switch_modal_refresh_scope'),
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider.overrideWithValue(tokenStorage),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(modalSyncEngine),
              connectivityStatusProvider.overrideWith((ref) => true),
              authClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: BobKasirApp(
              key: UniqueKey(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Check AuthController.checkOnlineForSwitch returns true when connectivityStatus is true
        // and plugin is unavailable in tests.
        final modalContainer = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('shell_switch_cashier_btn'))),
        );
        expect(
          await modalContainer
              .read(authControllerProvider.notifier)
              .checkOnlineForSwitch(),
          isTrue,
        );

        await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('switch_staff_item_user-owner-1')), findsOneWidget);
        expect(find.byKey(const Key('switch_staff_item_user-stale-cached')), findsNothing);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        // When connectivityStatusProvider is true but connectivityProbeProvider returns
        // false, SwitchCashierModal must show "Perlu Koneksi Internet".
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('switch_modal_probe_offline_scope'),
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              sessionSecureStoreProvider.overrideWithValue(tokenStorage),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(modalSyncEngine),
              connectivityStatusProvider.overrideWith((ref) => true),
              connectivityProbeProvider.overrideWithValue(() async => false),
              authClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: BobKasirApp(
              key: UniqueKey(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('shell_switch_cashier_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Perlu Koneksi Internet'), findsOneWidget);
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        // Empty server directory list clears all staffDirectory rows for the store.
        fakeApi.getHandlers['/api/auth/offline-pin-directory'] = (_) => {
              'users': <dynamic>[],
            };
        await repo.fetchOfflinePinDirectory();
        expect(await db.select(db.staffDirectory).get(), isEmpty);

        // 7B. switchCashierPin escalation to owner runs fullHistory hydration (orders + shifts).
        await repo.switchCashierPin(
          targetUserId: 'user-owner-1',
          pin: '123456',
          isOnline: true,
        );
        expect(fakeApi.calls.any((c) => c.path == '/api/orders'), isTrue);
        expect(fakeApi.calls.any((c) => c.path == '/api/shifts'), isTrue);

        final ordersInDb = await db.select(db.orders).get();
        expect(ordersInDb.any((o) => o.id == 'ord-hist-1' && o.totalCostAmount == 15000), isTrue);
        final shiftsInDb = await db.select(db.shifts).get();
        expect(shiftsInDb.any((s) => s.id == 'shift-closed-1'), isTrue);

        // 7C. Logging into a different store clears stale store-1 tables before persisting store-2.
        await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-store-1',
            storeId: 'store-1',
            name: 'Kopi Tubruk Store 1',
            sellPrice: 12000,
            createdAt: nowUtc,
            updatedAt: nowUtc,
          ),
        );
        fakeApi.postHandlers['/api/auth/login'] = (_) => {
              'user': {
                'id': 'user-store-2',
                'storeId': 'store-2',
                'name': 'Pemilik Dua',
                'email': 'dua@toko.id',
                'role': 'owner',
                'status': 'active',
              },
              'store': {
                'id': 'store-2',
                'name': 'Toko Cabang Dua',
                'status': 'active',
              },
              'device': {
                'id': 'dev-2',
                'storeId': 'store-2',
                'userId': 'user-store-2',
              },
              'accessToken': 'store2-access',
              'refreshToken': 'store2-refresh',
              'subscription': {
                'plan': 'trial',
                'status': 'trial',
                'expiresAt': '2026-11-22T00:00:00.000Z',
                'graceEndsAt': '2026-11-24T00:00:00.000Z',
              },
              'subscriptionToken': _encodeDebugSubscriptionToken(
                storeId: 'store-2',
                plan: 'trial',
                status: 'trial',
                expiresAtUtc: DateTime.parse('2026-11-22T00:00:00Z'),
                graceEndsAtUtc: DateTime.parse('2026-11-24T00:00:00Z'),
              ),
            };
        fakeApi.getHandlers['/api/orders'] = (_) => {'orders': []};
        fakeApi.getHandlers['/api/shifts'] = (_) => {'shifts': []};

        await repo.login(email: 'dua@toko.id', password: 'Password123');
        final productsAfterSwitch = await db.select(db.products).get();
        expect(productsAfterSwitch, isEmpty);
        final ordersAfterSwitch = await db.select(db.orders).get();
        expect(ordersAfterSwitch, isEmpty);
        final sessionAfterSwitch =
            await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
        expect(sessionAfterSwitch?.activeStoreId, equals('store-2'));
      },
    );

    testWidgets(
      '8. QrisCheckoutScreen Selesai navigates to /subscription via GoRouter when pushed as AppRoutes.subscriptionQris, and SubscriptionTrialBanner wraps cleanly at 320dp and 1.3x scale',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(412, 915));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = _createTestDb();
        addTearDown(() => db.close());

        final fakeApi = _FakeApiClient();
        final fakeSocket = _FakeSocketService();
        final nowUtc = DateTime.parse('2026-11-15T10:00:00Z');
        final trialToken = _encodeDebugSubscriptionToken(
          storeId: 'store-1',
          plan: 'trial',
          status: 'trial',
          expiresAtUtc: nowUtc.add(const Duration(days: 5)),
          graceEndsAtUtc: nowUtc.add(const Duration(days: 7)),
        );

        await db.upsertSession(
          LocalSessionsCompanion.insert(
            id: const Value('active'),
            activeStoreId: const Value('store-1'),
            activeUserId: const Value('user-owner-1'),
            activeDeviceId: const Value('dev-1'),
            activeUserRole: const Value('owner'),
            activeUserName: const Value('Budi'),
            activeStoreName: const Value('Kedai Kopi'),
            subscriptionToken: Value(trialToken),
            subscriptionPlan: const Value('trial'),
            subscriptionStatus: const Value('trial'),
            trialEndsAtIso: Value(nowUtc.add(const Duration(days: 5)).toIso8601String()),
            graceEndsAtIso: Value(nowUtc.add(const Duration(days: 7)).toIso8601String()),
            lastServerTimeIso: Value(nowUtc.toIso8601String()),
            lastOnlineAtIso: Value(nowUtc.toIso8601String()),
            lastObservedWallIso: Value(nowUtc.toIso8601String()),
          ),
        );
        final seededSession =
            await (db.select(db.localSessions)..limit(1)).getSingle();

        final paidPayment = SubscriptionPaymentRecord(
          id: 'pay-paid-router-1',
          storeId: 'store-1',
          invoiceNumber: 'BOB-20261115-900',
          plan: 'monthly',
          amount: 150000,
          status: 'paid',
          qrisString: '000201',
          expiresAt: nowUtc.add(const Duration(minutes: 10)),
          paidAt: nowUtc,
          createdAt: nowUtc,
        );

        final syncEngine = SyncEngine(
          db: db,
          apiClient: fakeApi,
          clock: () => nowUtc,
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
              activeSessionStreamProvider
                  .overrideWithValue(AsyncData(seededSession)),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              syncEngineProvider.overrideWithValue(syncEngine),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
              initialRouteLocationProvider.overrideWithValue(AppRoutes.subscription),
            ],
            child: const BobKasirApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('page_subscription'))),
        );
        container
            .read(routerProvider)
            .go(AppRoutes.subscriptionQris, extra: paidPayment);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('page_qris_checkout')), findsOneWidget);
        expect(find.text('Selesai'), findsOneWidget);

        await tester.tap(find.text('Selesai'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('page_subscription')), findsOneWidget);

        // 8B. SubscriptionTrialBanner must not overflow at 320dp + 1.3x text scale.
        await tester.binding.setSurfaceSize(const Size(320, 640));
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('trial_banner_320_scope'),
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:3000',
                  subscriptionPublicKeyB64: '',
                  isReleaseMode: false,
                ),
              ),
              appDatabaseProvider.overrideWithValue(db),
              activeSessionStreamProvider
                  .overrideWithValue(AsyncData(seededSession)),
              sessionSecureStoreProvider
                  .overrideWithValue(InMemorySecureTokenStorage()),
              apiClientProvider.overrideWithValue(fakeApi),
              socketServiceProvider.overrideWithValue(fakeSocket),
              deviceInfoPortProvider.overrideWithValue(_FakeDeviceInfoPort()),
              subscriptionClockProvider.overrideWithValue(() => nowUtc),
            ],
            child: MaterialApp(
              theme: BobKasirTheme.light(),
              home: MediaQuery.withClampedTextScaling(
                minScaleFactor: 1.3,
                maxScaleFactor: 1.3,
                child: const Scaffold(
                  body: Column(
                    children: [
                      SubscriptionTrialBanner(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('banner_subscription_trial')), findsOneWidget);
      },
    );
  });
}
