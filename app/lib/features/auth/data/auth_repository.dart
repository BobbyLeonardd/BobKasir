import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/config/app_config.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/session_secure_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/socket_service.dart';
import '../../../core/platform/auth_google_port.dart';
import '../../../core/platform/device_info_port.dart';
import '../../../core/sync/sync_engine.dart';

class AuthFriendlyException implements Exception {
  final String code;
  final String message;

  const AuthFriendlyException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}

class SwitchCashierGuardException extends AuthFriendlyException {
  const SwitchCashierGuardException({
    required super.code,
    required super.message,
  });
}

class RegisterInitResult {
  final String email;
  final bool verificationRequired;

  const RegisterInitResult({
    required this.email,
    required this.verificationRequired,
  });
}

class StaffPinMember {
  final String userId;
  final String name;
  final String role;
  final String? verifier;

  const StaffPinMember({
    required this.userId,
    required this.name,
    required this.role,
    this.verifier,
  });

  factory StaffPinMember.fromJson(Map<String, dynamic> json) {
    return StaffPinMember(
      userId: (json['userId'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? 'kasir').toString(),
      verifier: json['verifier']?.toString(),
    );
  }
}

class AuthSessionBundle {
  final String userId;
  final String storeId;
  final String deviceId;
  final String name;
  final String? email;
  final String role;
  final String storeName;
  final String storeStatus;
  final String? scheduledDeleteAtIso;
  final String accessToken;
  final String refreshToken;
  final String subscriptionToken;
  final String subscriptionPlan;
  final String subscriptionStatus;
  final String? trialEndsAtIso;
  final String? currentPeriodEndsAtIso;
  final String? graceEndsAtIso;
  final bool isNewStore;

  const AuthSessionBundle({
    required this.userId,
    required this.storeId,
    required this.deviceId,
    required this.name,
    this.email,
    required this.role,
    required this.storeName,
    required this.storeStatus,
    this.scheduledDeleteAtIso,
    required this.accessToken,
    required this.refreshToken,
    required this.subscriptionToken,
    required this.subscriptionPlan,
    required this.subscriptionStatus,
    this.trialEndsAtIso,
    this.currentPeriodEndsAtIso,
    this.graceEndsAtIso,
    this.isNewStore = false,
  });

  factory AuthSessionBundle.fromJson(Map<String, dynamic> json) {
    final user = _asMap(json['user']);
    final store = _asMap(json['store']);
    final device = _asMap(json['device']);
    final sub = _asMap(json['subscription']);

    final plan = (sub['plan'] ?? 'trial').toString();
    final expiresAt = sub['expiresAt']?.toString();
    final trialEndsAt = plan == 'trial' ? expiresAt : null;
    final periodEndsAt = plan == 'trial' ? null : expiresAt;

    return AuthSessionBundle(
      userId: (user['id'] ?? '').toString(),
      storeId: (store['id'] ?? user['storeId'] ?? '').toString(),
      deviceId: (device['id'] ?? '').toString(),
      name: (user['name'] ?? '').toString(),
      email: user['email']?.toString(),
      role: (user['role'] ?? 'kasir').toString(),
      storeName: (store['name'] ?? 'Toko BobKasir').toString(),
      storeStatus: (store['status'] ?? 'active').toString(),
      scheduledDeleteAtIso: store['deletionScheduledAt']?.toString(),
      accessToken: (json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      subscriptionToken: (json['subscriptionToken'] ?? '').toString(),
      subscriptionPlan: plan,
      subscriptionStatus: (sub['status'] ?? 'trial').toString(),
      trialEndsAtIso: trialEndsAt,
      currentPeriodEndsAtIso: periodEndsAt,
      graceEndsAtIso: sub['graceEndsAt']?.toString(),
      isNewStore: json['isNewStore'] == true,
    );
  }
}

Map<String, dynamic> _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return <String, dynamic>{};
}

String extractAuthErrorMessage(Object error) {
  if (error is AuthFriendlyException) return error.message;
  if (error is AppApiException) {
    if (error.code == 'OTP_COOLDOWN') {
      return 'Tunggu sebentar sebelum meminta kode OTP baru.';
    }
    if (error.code == 'INVALID_CREDENTIALS') {
      return 'Email atau kata sandi tidak sesuai.';
    }
    if (error.code == 'EMAIL_NOT_VERIFIED') {
      return 'Email belum diverifikasi. Silakan masukkan kode OTP.';
    }
    if (error.isNetworkError) {
      return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
    }
    return error.message;
  }
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final err = data['error'];
      if (err is Map && err['message'] != null) {
        return err['message'].toString();
      }
      if (data['message'] != null) return data['message'].toString();
    }
    return 'Gagal menghubungi server. Periksa koneksi internet Anda.';
  }
  return error.toString();
}

class AuthRepository {
  final ApiClient apiClient;
  final AppDatabase db;
  final SecureTokenStorage tokenStorage;
  final DeviceInfoPort deviceInfoPort;
  final AuthGooglePort authGooglePort;
  final SocketService? socketService;
  final SyncEngine? syncEngine;
  final AppConfig? appConfig;
  final DateTime Function() clock;

  AuthRepository({
    required this.apiClient,
    required this.db,
    required this.tokenStorage,
    required this.deviceInfoPort,
    required this.authGooglePort,
    this.socketService,
    this.syncEngine,
    this.appConfig,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  static String onboardingSeenPrefKey(String storeId) =>
      'onboarding_seen_$storeId';

  Future<bool> isOnboardingSeen(String storeId) async {
    if (storeId.trim().isEmpty) return true;
    final val = await db.getPref(onboardingSeenPrefKey(storeId));
    return val == 'true';
  }

  Future<void> markOnboardingSeen(String storeId) async {
    if (storeId.trim().isEmpty) return;
    await db.setPref(onboardingSeenPrefKey(storeId), 'true');
  }

  Future<bool> hasOpenShiftOnDevice([String? explicitDeviceId]) async {
    final session =
        await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    final targetDeviceId = explicitDeviceId ?? session?.activeDeviceId;

    final query = db.select(db.shifts)
      ..where((s) => s.status.equals('open'));
    if (targetDeviceId != null && targetDeviceId.isNotEmpty) {
      query.where((s) => s.deviceId.equals(targetDeviceId));
    }
    final openShift = await (query..limit(1)).getSingleOrNull();
    return openShift != null;
  }

  Future<AuthSessionBundle> login({
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    try {
      final device = await deviceInfoPort.getDeviceIdentity();
      final res = await apiClient.post<dynamic>(
        '/api/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
          'deviceName': device.deviceName,
          'deviceFingerprint': device.deviceFingerprint,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        },
      );
      final bundle = AuthSessionBundle.fromJson(_asMap(res.data));
      await _persistSession(bundle, resetSyncCursor: true);
      await _syncAfterAuth(fullHistory: true);
      return bundle;
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'LOGIN_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<AuthSessionBundle> signInWithGoogle({
    String? storeName,
    String? fcmToken,
  }) async {
    final available = await authGooglePort.isAvailable();
    if (!available) {
      final probe = await authGooglePort.signIn();
      throw AuthFriendlyException(
        code: 'GOOGLE_UNAVAILABLE',
        message: probe.reason ??
            'Google Sign-In belum tersedia di perangkat ini.',
      );
    }

    final result = await authGooglePort.signIn();
    if (!result.isSuccess || result.idToken == null || result.idToken!.isEmpty) {
      throw AuthFriendlyException(
        code: result.isCanceled ? 'GOOGLE_CANCELED' : 'GOOGLE_SIGNIN_FAILED',
        message: result.reason ?? 'Masuk dengan Google gagal dijalankan.',
      );
    }

    try {
      final device = await deviceInfoPort.getDeviceIdentity();
      final res = await apiClient.post<dynamic>(
        '/api/auth/google',
        data: {
          'idToken': result.idToken,
          if (storeName != null && storeName.trim().isNotEmpty)
            'storeName': storeName.trim(),
          'deviceName': device.deviceName,
          'deviceFingerprint': device.deviceFingerprint,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        },
      );
      final bundle = AuthSessionBundle.fromJson(_asMap(res.data));
      await _persistSession(bundle, resetSyncCursor: true);
      await _syncAfterAuth(fullHistory: true);
      return bundle;
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'GOOGLE_AUTH_ERROR',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<RegisterInitResult> registerOwner({
    required String name,
    required String email,
    required String password,
    required String storeName,
  }) async {
    try {
      final device = await deviceInfoPort.getDeviceIdentity();
      final res = await apiClient.post<dynamic>(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'storeName': storeName.trim(),
          'deviceName': device.deviceName,
          'deviceFingerprint': device.deviceFingerprint,
        },
      );
      final map = _asMap(res.data);
      return RegisterInitResult(
        email: (map['email'] ?? email.trim()).toString(),
        verificationRequired: map['verificationRequired'] != false,
      );
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'REGISTER_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<AuthSessionBundle> verifyRegisterOtp({
    required String email,
    required String otp,
    String? fcmToken,
  }) async {
    try {
      final device = await deviceInfoPort.getDeviceIdentity();
      final res = await apiClient.post<dynamic>(
        '/api/auth/verify-register-otp',
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
          'deviceName': device.deviceName,
          'deviceFingerprint': device.deviceFingerprint,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        },
      );
      final bundle = AuthSessionBundle.fromJson(_asMap(res.data));
      await _persistSession(bundle, resetSyncCursor: true);
      await _syncAfterAuth(fullHistory: true);
      return bundle;
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'VERIFY_OTP_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<void> resendOtp({
    required String email,
    required String purpose,
  }) async {
    try {
      await apiClient.post<dynamic>(
        '/api/auth/resend-otp',
        data: {
          'email': email.trim(),
          'purpose': purpose,
        },
      );
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'RESEND_OTP_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<AuthSessionBundle> acceptInvite({
    required String email,
    required String otp,
    String? password,
    required String pin,
    String? fcmToken,
  }) async {
    try {
      final device = await deviceInfoPort.getDeviceIdentity();
      final res = await apiClient.post<dynamic>(
        '/api/auth/accept-invite',
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
          if (password != null && password.isNotEmpty) 'password': password,
          'pin': pin.trim(),
          'deviceName': device.deviceName,
          'deviceFingerprint': device.deviceFingerprint,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        },
      );
      final bundle = AuthSessionBundle.fromJson(_asMap(res.data));
      await _persistSession(bundle, resetSyncCursor: true);
      await _syncAfterAuth(fullHistory: true);
      return bundle;
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'ACCEPT_INVITE_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<void> forgotPassword({required String email}) async {
    try {
      await apiClient.post<dynamic>(
        '/api/auth/forgot-password',
        data: {'email': email.trim()},
      );
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'FORGOT_PASSWORD_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await apiClient.post<dynamic>(
        '/api/auth/reset-password',
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'RESET_PASSWORD_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<List<StaffPinMember>> fetchOfflinePinDirectory() async {
    final session =
        await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    final res = await apiClient.get<dynamic>('/api/auth/offline-pin-directory');
    final map = _asMap(res.data);
    final rawUsers = map['users'];
    if (rawUsers is! List) {
      return const [];
    }

    final members = <StaffPinMember>[];
    for (final item in rawUsers) {
      final member = StaffPinMember.fromJson(_asMap(item));
      if (member.userId.isNotEmpty) {
        members.add(member);
      }
    }

    final storeId = session?.activeStoreId;
    if (storeId != null && storeId.isNotEmpty) {
      final now = clock().toUtc();
      final activeIds = members.map((m) => m.userId).toList();
      await db.transaction(() async {
        if (activeIds.isEmpty) {
          await (db.delete(db.staffDirectory)
                ..where((s) => s.storeId.equals(storeId)))
              .go();
        } else {
          await (db.delete(db.staffDirectory)
                ..where(
                  (s) => s.storeId.equals(storeId) & s.id.isNotIn(activeIds),
                ))
              .go();
        }
        for (final m in members) {
          await db.into(db.staffDirectory).insertOnConflictUpdate(
                StaffDirectoryCompanion.insert(
                  id: m.userId,
                  storeId: storeId,
                  name: m.name,
                  role: m.role,
                  status: const Value('active'),
                  pinOfflineVerifier: Value(m.verifier),
                  updatedAt: Value(now),
                ),
              );
        }
      });
    }

    return members;
  }

  Future<void> refreshAccountMe() async {
    final res = await apiClient.get<dynamic>('/api/account/me');
    final map = _asMap(res.data);
    final user = _asMap(map['user']);
    final store = _asMap(map['store']);
    final device = _asMap(map['device']);
    final sub = _asMap(map['subscription']);
    final nowIso = clock().toUtc().toIso8601String();
    final plan = (sub['plan'] ?? 'trial').toString();
    final expiresAt = sub['expiresAt']?.toString();

    await db.upsertSession(
      LocalSessionsCompanion(
        id: const Value('active'),
        activeStoreId: Value(store['id']?.toString()),
        activeUserId: Value(user['id']?.toString()),
        activeDeviceId: Value(device['id']?.toString()),
        activeUserRole: Value(user['role']?.toString()),
        activeUserName: Value(user['name']?.toString()),
        activeStoreName: Value(store['name']?.toString()),
        activeUserEmail: Value(user['email']?.toString()),
        storeStatus: Value(store['status']?.toString()),
        scheduledDeleteAtIso: Value(store['deletionScheduledAt']?.toString()),
        subscriptionPlan: Value(plan),
        subscriptionStatus: Value(sub['status']?.toString()),
        trialEndsAtIso: Value(plan == 'trial' ? expiresAt : null),
        currentPeriodEndsAtIso: Value(plan == 'trial' ? null : expiresAt),
        graceEndsAtIso: Value(sub['graceEndsAt']?.toString()),
        lastServerTimeIso: Value(nowIso),
        lastOnlineAtIso: Value(nowIso),
        lastObservedWallIso: Value(nowIso),
        updatedAt: Value(clock().toUtc()),
      ),
    );
  }

  /// Switches active cashier/manager/owner on a shared tablet via server PIN check.
  /// Guard order: 1) open shift blocks immediately, 2) offline blocks immediately,
  /// 3) POST /api/auth/switch-pin, rotate tokens, reset sinceSeq=0 on privilege rise.
  Future<AuthSessionBundle> switchCashierPin({
    required String targetUserId,
    required String pin,
    required bool isOnline,
  }) async {
    final prevSession =
        await (db.select(db.localSessions)..limit(1)).getSingleOrNull();

    if (await hasOpenShiftOnDevice(prevSession?.activeDeviceId)) {
      throw const SwitchCashierGuardException(
        code: 'SHIFT_OPEN',
        message: 'Tutup Shift terlebih dahulu sebelum mengganti akun kasir.',
      );
    }

    if (!isOnline) {
      throw const SwitchCashierGuardException(
        code: 'OFFLINE',
        message:
            'Hubungkan internet untuk ganti akun kasir. Ganti akun tidak tersedia saat offline.',
      );
    }

    try {
      final res = await apiClient.post<dynamic>(
        '/api/auth/switch-pin',
        data: {
          'targetUserId': targetUserId,
          'pin': pin.trim(),
        },
      );
      final bundle = AuthSessionBundle.fromJson(_asMap(res.data));

      final prevRole = (prevSession?.activeUserRole ?? 'kasir').toLowerCase();
      final nextRole = bundle.role.toLowerCase();
      final roleEscalated = prevRole != nextRole &&
          (nextRole == 'owner' || nextRole == 'manager');
      final needsHppHydration =
          nextRole == 'owner' && !(prevSession?.hppHydrated ?? false);
      final shouldResetCursor = roleEscalated || needsHppHydration;

      await _persistSession(bundle, resetSyncCursor: shouldResetCursor);

      if (shouldResetCursor) {
        await _syncAfterAuth(fullHistory: true);
      } else {
        await _syncAfterAuth(deltaOnly: true);
      }
      return bundle;
    } catch (e) {
      if (e is SwitchCashierGuardException) rethrow;
      throw AuthFriendlyException(
        code: e is AppApiException ? e.code : 'SWITCH_PIN_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<void> logout() async {
    try {
      await apiClient.post<dynamic>('/api/auth/logout');
    } catch (_) {
      // Clear local session even when offline or server rejects expired refresh.
    }
    socketService?.disconnect();
    await tokenStorage.clearTokens();
    await db.clearAllStoreTables();
    await authGooglePort.signOut();
  }

  Future<void> _persistSession(
    AuthSessionBundle bundle, {
    required bool resetSyncCursor,
  }) async {
    if (bundle.accessToken.isNotEmpty && bundle.refreshToken.isNotEmpty) {
      await tokenStorage.saveTokens(
        accessToken: bundle.accessToken,
        refreshToken: bundle.refreshToken,
      );
    }

    final existing =
        await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    final storeChanged = existing != null &&
        existing.activeStoreId != null &&
        existing.activeStoreId!.isNotEmpty &&
        existing.activeStoreId != bundle.storeId;
    if (storeChanged) {
      await db.clearAllStoreTables();
    }
    final effectiveResetCursor = resetSyncCursor || storeChanged;
    final nowUtc = clock().toUtc();
    final nowIso = nowUtc.toIso8601String();

    await db.upsertSession(
      LocalSessionsCompanion(
        id: const Value('active'),
        activeStoreId: Value(bundle.storeId),
        activeUserId: Value(bundle.userId),
        activeDeviceId: Value(bundle.deviceId),
        activeUserRole: Value(bundle.role),
        activeUserName: Value(bundle.name),
        activeStoreName: Value(bundle.storeName),
        activeUserEmail: Value(bundle.email),
        subscriptionToken: Value(bundle.subscriptionToken),
        subscriptionPlan: Value(bundle.subscriptionPlan),
        subscriptionStatus: Value(bundle.subscriptionStatus),
        trialEndsAtIso: Value(bundle.trialEndsAtIso),
        currentPeriodEndsAtIso: Value(bundle.currentPeriodEndsAtIso),
        graceEndsAtIso: Value(bundle.graceEndsAtIso),
        storeStatus: Value(bundle.storeStatus),
        scheduledDeleteAtIso: Value(bundle.scheduledDeleteAtIso),
        lastServerTimeIso: Value(nowIso),
        lastOnlineAtIso: Value(nowIso),
        lastObservedWallIso: Value(nowIso),
        lastSyncSeq: effectiveResetCursor
            ? const Value(0)
            : Value(existing?.lastSyncSeq ?? 0),
        hppHydrated: effectiveResetCursor
            ? const Value(false)
            : Value(existing?.hppHydrated ?? false),
        updatedAt: Value(nowUtc),
      ),
    );

    if (bundle.accessToken.isNotEmpty) {
      socketService?.connect(
        baseUrl: appConfig?.apiBaseUrl,
        accessToken: bundle.accessToken,
      );
    }
  }

  Future<void> _syncAfterAuth({
    bool fullHistory = false,
    bool deltaOnly = false,
  }) async {
    final engine = syncEngine;
    if (engine == null) return;
    try {
      if (fullHistory) {
        await engine.hydrateInitialHistory();
      } else if (deltaOnly) {
        await engine.syncNow();
      }
    } catch (_) {
      // Background sync errors stay surfaced through syncStatusProvider.
    }
  }
}

final authClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    db: ref.watch(appDatabaseProvider),
    tokenStorage: ref.watch(sessionSecureStoreProvider),
    deviceInfoPort: ref.watch(deviceInfoPortProvider),
    authGooglePort: ref.watch(authGooglePortProvider),
    socketService: ref.watch(socketServiceProvider),
    syncEngine: ref.watch(syncEngineProvider),
    appConfig: ref.watch(appConfigProvider),
    clock: ref.watch(authClockProvider),
  );
});
