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
import 'package:drift/drift.dart' hide isNull, isNotNull;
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
  });
}
