import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bobkasir/core/config/app_config.dart';
import 'package:bobkasir/core/database/session_secure_store.dart';
import 'package:bobkasir/core/network/api_client.dart';
import 'package:bobkasir/core/network/api_error.dart';
import 'package:bobkasir/core/network/socket_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test HTTP adapter simulating mock backend responses.
class MockHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  MockHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(dynamic body, int statusCode) {
  final bytes = utf8.encode(jsonEncode(body));
  return ResponseBody(
    Stream.value(Uint8List.fromList(bytes)),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  const appConfig = AppConfig(
    apiBaseUrl: 'http://localhost:3000',
    subscriptionPublicKeyB64: '',
    isReleaseMode: false,
  );

  group('ApiClient Tests', () {
    test(
      'Two concurrent GET requests receiving 401 trigger only 1 POST /api/auth/refresh call and both retry and succeed with the new token',
      () async {
        final tokenStore = InMemorySecureTokenStorage();
        await tokenStore.saveTokens(
          accessToken: 'old_access_token',
          refreshToken: 'old_refresh_token',
        );

        int refreshCount = 0;
        int req1Count = 0;
        int req2Count = 0;
        bool revokedCalled = false;

        final adapter = MockHttpAdapter((options) async {
          final path = options.path;
          final authHeader = options.headers['Authorization'] as String?;

          if (path.endsWith('/api/auth/refresh')) {
            refreshCount++;
            // Simulate brief network latency so concurrent requests overlap
            await Future.delayed(const Duration(milliseconds: 30));
            return jsonResponse({
              'accessToken': 'new_access_token',
              'refreshToken': 'new_refresh_token',
            }, 200);
          }

          if (path.endsWith('/api/orders')) {
            req1Count++;
            if (authHeader == 'Bearer new_access_token') {
              return jsonResponse({'orders': [{'id': 'ord-1'}]}, 200);
            }
            return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
          }

          if (path.endsWith('/api/shifts')) {
            req2Count++;
            if (authHeader == 'Bearer new_access_token') {
              return jsonResponse({'shifts': [{'id': 'sh-1'}]}, 200);
            }
            return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
          }

          return jsonResponse({'error': 'Not Found'}, 404);
        });

        final client = ApiClient(
          appConfig: appConfig,
          tokenStorage: tokenStore,
          httpClientAdapter: adapter,
          onSessionRevoked: () {
            revokedCalled = true;
          },
        );

        // Fire 2 concurrent requests
        final future1 = client.get<Map<String, dynamic>>('/api/orders');
        final future2 = client.get<Map<String, dynamic>>('/api/shifts');

        final results = await Future.wait([future1, future2]);

        expect(results[0].statusCode, 200);
        expect(results[0].data!['orders'], isNotEmpty);
        expect(results[1].statusCode, 200);
        expect(results[1].data!['shifts'], isNotEmpty);

        // Refresh was called exactly once
        expect(refreshCount, 1);
        // Each endpoint called twice (initial 401 + retry 200)
        expect(req1Count, 2);
        expect(req2Count, 2);

        // New tokens persisted
        expect(await tokenStore.getAccessToken(), 'new_access_token');
        expect(await tokenStore.getRefreshToken(), 'new_refresh_token');
        expect(revokedCalled, isFalse);
      },
    );

    test('Backend JSON parses cleanly into AppApiException (403)', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(accessToken: 'token', refreshToken: 'refresh');

      final adapter = MockHttpAdapter((options) async {
        return jsonResponse({
          'code': 'SUPERVISOR_APPROVAL_REQUIRED',
          'message': 'Supervisor PIN required for discount over limit.',
          'details': {'limit': 50000, 'requested': 100000},
        }, 403);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      try {
        await client.post('/api/orders/apply-discount', data: {'discount': 100000});
        fail('Should throw AppApiException');
      } on AppApiException catch (e) {
        expect(e.statusCode, 403);
        expect(e.code, 'SUPERVISOR_APPROVAL_REQUIRED');
        expect(e.message, 'Supervisor PIN required for discount over limit.');
        expect(e.details?['limit'], 50000);
        expect(e.isNetworkError, isFalse);
      }
    });

    test('Nested error payload parses cleanly into AppApiException', () async {
      final tokenStore = InMemorySecureTokenStorage();
      final adapter = MockHttpAdapter((options) async {
        return jsonResponse({
          'error': {
            'code': 'FORBIDDEN',
            'message': 'Akses ditolak.',
            'details': {'role': 'cashier'},
          },
        }, 403);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      expect(
        () => client.get('/api/admin/reports'),
        throwsA(
          isA<AppApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.code, 'code', 'FORBIDDEN')
              .having((e) => e.message, 'message', 'Akses ditolak.')
              .having((e) => e.details?['role'], 'details.role', 'cashier'),
        ),
      );
    });

    test('Refresh token failure (401) triggers onSessionRevoked callback and clears tokens', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(
        accessToken: 'expired_access',
        refreshToken: 'revoked_refresh',
      );

      bool revokedCalled = false;

      final adapter = MockHttpAdapter((options) async {
        final path = options.path;
        if (path.endsWith('/api/auth/refresh')) {
          return jsonResponse({
            'code': 'INVALID_REFRESH_TOKEN',
            'message': 'Sesi perangkat telah berakhir.',
          }, 401);
        }
        return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
        onSessionRevoked: () {
          revokedCalled = true;
        },
      );

      try {
        await client.get('/api/orders');
        fail('Should throw AppApiException');
      } on AppApiException catch (e) {
        expect(e.statusCode, 401);
        expect(revokedCalled, isTrue);
        expect(await tokenStore.getAccessToken(), isNull);
        expect(await tokenStore.getRefreshToken(), isNull);
      }
    });

    test('Refresh token failure (403) triggers onSessionRevoked callback and clears tokens', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(
        accessToken: 'access',
        refreshToken: 'refresh',
      );

      bool revokedCalled = false;

      final adapter = MockHttpAdapter((options) async {
        final path = options.path;
        if (path.endsWith('/api/auth/refresh')) {
          return jsonResponse({
            'code': 'DEVICE_REVOKED',
            'message': 'Perangkat telah dicabut.',
          }, 403);
        }
        return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
        onSessionRevoked: () {
          revokedCalled = true;
        },
      );

      try {
        await client.get('/api/orders');
        fail('Should throw AppApiException');
      } on AppApiException catch (e) {
        expect(e.statusCode, 403);
        expect(revokedCalled, isTrue);
        expect(await tokenStore.getAccessToken(), isNull);
        expect(await tokenStore.getRefreshToken(), isNull);
      }
    });

    test(
      'Refresh network error does NOT trigger onSessionRevoked and does NOT clear tokens',
      () async {
        final tokenStore = InMemorySecureTokenStorage();
        await tokenStore.saveTokens(
          accessToken: 'old_access',
          refreshToken: 'old_refresh',
        );

        bool revokedCalled = false;

        final adapter = MockHttpAdapter((options) async {
          final path = options.path;
          if (path.endsWith('/api/auth/refresh')) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Connection timed out',
            );
          }
          return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
        });

        final client = ApiClient(
          appConfig: appConfig,
          tokenStorage: tokenStore,
          httpClientAdapter: adapter,
          onSessionRevoked: () {
            revokedCalled = true;
          },
        );

        try {
          await client.get('/api/orders');
          fail('Should throw AppApiException');
        } on AppApiException catch (e) {
          expect(e.statusCode, 0);
          expect(e.code, 'NETWORK_ERROR');
          expect(e.isNetworkError, isTrue);
          // Crucial check: session NOT revoked, tokens NOT wiped
          expect(revokedCalled, isFalse);
          expect(await tokenStore.getAccessToken(), 'old_access');
          expect(await tokenStore.getRefreshToken(), 'old_refresh');
        }
      },
    );

    test('Bypass routes (login, register, refresh) do NOT trigger refresh on 401', () async {
      final tokenStore = InMemorySecureTokenStorage();
      int refreshCalls = 0;

      final adapter = MockHttpAdapter((options) async {
        if (options.path.endsWith('/api/auth/refresh')) {
          refreshCalls++;
          return jsonResponse({'code': 'FAIL'}, 401);
        }
        return jsonResponse({'code': 'INVALID_CREDENTIALS', 'message': 'Wrong password'}, 401);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      try {
        await client.post('/api/auth/login', data: {'username': 'u', 'password': 'p'});
        fail('Should throw');
      } on AppApiException catch (e) {
        expect(e.statusCode, 401);
        expect(e.code, 'INVALID_CREDENTIALS');
        expect(refreshCalls, 0);
      }
    });

    test('Custom device fingerprint and extra headers are passed to requests', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(accessToken: 'tok', refreshToken: 'ref');

      String? capturedFingerprint;
      String? capturedStoreHeader;

      final adapter = MockHttpAdapter((options) async {
        capturedFingerprint = options.headers['X-Device-Fingerprint'] as String?;
        capturedStoreHeader = options.headers['X-Store-Id'] as String?;
        return jsonResponse({'ok': true}, 200);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
        deviceFingerprintProvider: () => 'device-fingerprint-xyz',
        extraHeadersProvider: () => {'X-Store-Id': 'store-123'},
      );

      final res = await client.get<Map<String, dynamic>>('/api/settings');
      expect(res.statusCode, 200);
      expect(capturedFingerprint, 'device-fingerprint-xyz');
      expect(capturedStoreHeader, 'store-123');
    });

    test('HTTP methods (get, post, patch, delete) propagate data and parameters', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(accessToken: 'access123', refreshToken: 'ref123');

      final capturedMethods = <String>[];
      final adapter = MockHttpAdapter((options) async {
        capturedMethods.add(options.method);
        return jsonResponse({'method': options.method}, 200);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      await client.get('/api/test');
      await client.post('/api/test', data: {'a': 1});
      await client.patch('/api/test', data: {'b': 2});
      await client.delete('/api/test');

      expect(capturedMethods, ['GET', 'POST', 'PATCH', 'DELETE']);
    });

    test('Upload with FormData (uploadFile) retries cleanly after 401 refresh with cloned FormData', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(
        accessToken: 'old_upload_token',
        refreshToken: 'valid_refresh_token',
      );

      final tempDir = Directory.systemTemp.createTempSync('bobkasir_upload_test_');
      final tempFile = File('${tempDir.path}/sample.jpg')..writeAsStringSync('dummy image data');

      int refreshCalls = 0;
      int uploadCalls = 0;

      final adapter = MockHttpAdapter((options) async {
        final path = options.path;
        final authHeader = options.headers['Authorization'] as String?;

        if (path.endsWith('/api/auth/refresh')) {
          refreshCalls++;
          return jsonResponse({
            'accessToken': 'new_upload_token',
            'refreshToken': 'new_refresh_token',
          }, 200);
        }

        if (path.endsWith('/api/uploads/image')) {
          uploadCalls++;
          if (authHeader == 'Bearer new_upload_token') {
            return jsonResponse({'url': 'https://s3.example.com/sample.jpg'}, 200);
          }
          return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
        }

        return jsonResponse({'error': 'Not found'}, 404);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      final response = await client.uploadFile<Map<String, dynamic>>(
        '/api/uploads/image',
        filePath: tempFile.path,
        fieldName: 'file',
        extraData: {'storeId': 'store-1'},
      );

      expect(response.statusCode, 200);
      expect(response.data!['url'], 'https://s3.example.com/sample.jpg');
      expect(refreshCalls, 1);
      expect(uploadCalls, 2);

      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Ignored on Windows if file handle release is deferred by GC
      }
    });

    test('Concurrent requests both report isNetworkError: true when refresh fails with timeout', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.saveTokens(
        accessToken: 'expired_access',
        refreshToken: 'valid_refresh',
      );

      bool revokedCalled = false;
      int refreshCalls = 0;

      final adapter = MockHttpAdapter((options) async {
        final path = options.path;
        if (path.endsWith('/api/auth/refresh')) {
          refreshCalls++;
          await Future.delayed(const Duration(milliseconds: 25));
          throw DioException.connectionTimeout(
            timeout: const Duration(seconds: 8),
            requestOptions: options,
          );
        }
        return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
        onSessionRevoked: () {
          revokedCalled = true;
        },
      );

      final future1 = client.get('/api/orders');
      final future2 = client.get('/api/shifts');

      AppApiException? err1;
      AppApiException? err2;

      try {
        await future1;
      } on AppApiException catch (e) {
        err1 = e;
      }

      try {
        await future2;
      } on AppApiException catch (e) {
        err2 = e;
      }

      expect(err1, isNotNull);
      expect(err1!.isNetworkError, isTrue);
      expect(err1.statusCode, 0);

      expect(err2, isNotNull);
      expect(err2!.isNetworkError, isTrue);
      expect(err2.statusCode, 0);

      expect(refreshCalls, 1);
      expect(revokedCalled, isFalse);
      expect(await tokenStore.getAccessToken(), 'expired_access');
    });

    test('onSessionRevoked is NOT called when refreshToken is absent/null on 401', () async {
      final tokenStore = InMemorySecureTokenStorage();
      await tokenStore.write(SessionSecureStore.keyAccessToken, 'some_token');
      // Notice: refreshToken is null

      bool revokedCalled = false;
      final adapter = MockHttpAdapter((options) async {
        return jsonResponse({'code': 'INVALID_TOKEN', 'message': 'Token expired'}, 401);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
        onSessionRevoked: () {
          revokedCalled = true;
        },
      );

      try {
        await client.get('/api/orders');
        fail('Should throw');
      } on AppApiException catch (e) {
        expect(e.statusCode, 401);
        expect(revokedCalled, isFalse);
        expect(await tokenStore.getAccessToken(), 'some_token');
      }
    });

    test('Late 401 request with older token retries with already-rotated token without extra refresh', () async {
      final tokenStore = InMemorySecureTokenStorage();
      // Token store already has the new rotated token!
      await tokenStore.saveTokens(
        accessToken: 'rotated_token_2',
        refreshToken: 'refresh_token_2',
      );

      int refreshCalls = 0;
      int requestCalls = 0;

      final adapter = MockHttpAdapter((options) async {
        final path = options.path;
        final authHeader = options.headers['Authorization'] as String?;

        if (path.endsWith('/api/auth/refresh')) {
          refreshCalls++;
          return jsonResponse({'accessToken': 'rotated_token_3', 'refreshToken': 'ref3'}, 200);
        }

        if (path.endsWith('/api/reports')) {
          requestCalls++;
          // First attempt carries the older token: return 401
          if (authHeader == 'Bearer older_token_1') {
            return jsonResponse({'code': 'INVALID_TOKEN'}, 401);
          }
          // Retry with rotated_token_2 succeeds
          if (authHeader == 'Bearer rotated_token_2') {
            return jsonResponse({'data': 'sales-report'}, 200);
          }
        }

        return jsonResponse({'error': 'Not found'}, 404);
      });

      final client = ApiClient(
        appConfig: appConfig,
        tokenStorage: tokenStore,
        httpClientAdapter: adapter,
      );

      // Explicitly send request with older_token_1 (simulating a late in-flight request)
      final res = await client.get<Map<String, dynamic>>(
        '/api/reports',
        options: Options(headers: {'Authorization': 'Bearer older_token_1'}),
      );

      expect(res.statusCode, 200);
      expect(res.data!['data'], 'sales-report');
      // No extra refresh was triggered because rotated_token_2 was already available in store
      expect(refreshCalls, 0);
      expect(requestCalls, 2);
    });
  });

  group('SocketService and SocketEvent Tests', () {
    test('SocketEvent contains event name and data', () {
      final event = SocketEvent(
        event: 'order:updated',
        data: {'orderId': 'ord-123'},
      );

      expect(event.event, 'order:updated');
      expect(event.data['orderId'], 'ord-123');
      expect(event.receivedAt, isNotNull);
    });

    test('All 14 server events are defined and handled', () {
      expect(SocketService.serverEvents.length, 14);
      expect(
        SocketService.serverEvents,
        containsAll([
          'catalog:updated',
          'order:updated',
          'order:cancelled',
          'cancel_request:created',
          'cancel_request:decided',
          'reservation:updated',
          'settings:updated',
          'receipt_settings:updated',
          'store:pending_deletion',
          'shift:updated',
          'shift:closed',
          'device:revoked',
          'subscription:updated',
          'sync:updated',
        ]),
      );
    });
  });
}
