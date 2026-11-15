import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInResult {
  final bool isAvailable;
  final bool isSuccess;
  final bool isCanceled;
  final String? idToken;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String? reason;

  const GoogleSignInResult({
    required this.isAvailable,
    required this.isSuccess,
    this.isCanceled = false,
    this.idToken,
    this.email,
    this.displayName,
    this.photoUrl,
    this.reason,
  });

  const GoogleSignInResult.success({
    required String this.idToken,
    required String this.email,
    this.displayName,
    this.photoUrl,
  })  : isAvailable = true,
        isSuccess = true,
        isCanceled = false,
        reason = null;

  const GoogleSignInResult.canceled({String? reason})
      : isAvailable = true,
        isSuccess = false,
        isCanceled = true,
        idToken = null,
        email = null,
        displayName = null,
        photoUrl = null,
        reason = reason ?? 'Masuk dengan Google dibatalkan.';

  const GoogleSignInResult.unavailable({required String this.reason})
      : isAvailable = false,
        isSuccess = false,
        isCanceled = false,
        idToken = null,
        email = null,
        displayName = null,
        photoUrl = null;

  const GoogleSignInResult.failure({required String this.reason})
      : isAvailable = true,
        isSuccess = false,
        isCanceled = false,
        idToken = null,
        email = null,
        displayName = null,
        photoUrl = null;
}

/// Abstract port for Google Sign-In returning ID tokens for backend verification.
abstract class AuthGooglePort {
  Future<bool> isAvailable();
  Future<GoogleSignInResult> signIn();
  Future<void> signOut();
}

/// Safe wrapper around `google_sign_in` v7 that never crashes when
/// `google-services.json`, OAuth Client ID, or platform plugins are missing.
class GoogleAuthPortImpl implements AuthGooglePort {
  static const String _envServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );
  static const String _envClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  final String? serverClientId;
  final String? clientId;

  bool _initialized = false;
  String? _unavailableReason;

  GoogleAuthPortImpl({
    String? serverClientId,
    String? clientId,
  })  : serverClientId = serverClientId ?? _envServerClientId,
        clientId = clientId ?? _envClientId;

  String? get _effectiveServerClientId {
    final trimmed = serverClientId?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  String? get _effectiveClientId {
    final trimmed = clientId?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<bool> _ensureInitialized() async {
    if (_unavailableReason != null) return false;
    if (_initialized) return true;

    try {
      await GoogleSignIn.instance.initialize(
        clientId: _effectiveClientId,
        serverClientId: _effectiveServerClientId,
      );
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        _unavailableReason =
            'Perangkat ini belum mendukung login Google secara langsung.';
        return false;
      }
      _initialized = true;
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        _unavailableReason =
            'Konfigurasi Google Sign-In belum tersedia pada aplikasi ini.';
      } else {
        _unavailableReason = e.description ?? 'Layanan Google Sign-In tidak tersedia.';
      }
      return false;
    } on MissingPluginException {
      _unavailableReason = 'Plugin Google Sign-In tidak tersedia di platform ini.';
      return false;
    } on PlatformException catch (e) {
      _unavailableReason = e.message ?? 'Layanan Google Play / OAuth belum siap.';
      return false;
    } on FlutterError catch (e) {
      _unavailableReason = 'Binding Flutter belum siap untuk Google Sign-In: ${e.message}';
      return false;
    } on UnimplementedError {
      _unavailableReason = 'Google Sign-In belum diimplementasikan di platform ini.';
      return false;
    } on UnsupportedError {
      _unavailableReason = 'Google Sign-In tidak didukung di platform ini.';
      return false;
    }
  }

  @override
  Future<bool> isAvailable() async {
    return _ensureInitialized();
  }

  @override
  Future<GoogleSignInResult> signIn() async {
    final ready = await _ensureInitialized();
    if (!ready) {
      return GoogleSignInResult.unavailable(
        reason: _unavailableReason ??
            'Konfigurasi Google Sign-In belum tersedia.',
      );
    }

    try {
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile', 'openid'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        const msg =
            'Token ID Google belum tersedia (Client ID OAuth belum dikonfigurasi).';
        _unavailableReason = msg;
        return const GoogleSignInResult.unavailable(reason: msg);
      }

      return GoogleSignInResult.success(
        idToken: idToken,
        email: account.email,
        displayName: account.displayName,
        photoUrl: account.photoUrl,
      );
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          return const GoogleSignInResult.canceled();
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          final msg = e.description ??
              'Konfigurasi Google Sign-In (Client ID / SHA-1) belum lengkap.';
          _unavailableReason = msg;
          return GoogleSignInResult.unavailable(reason: msg);
        case GoogleSignInExceptionCode.uiUnavailable:
          return const GoogleSignInResult.unavailable(
            reason: 'Layar login Google tidak dapat ditampilkan saat ini.',
          );
        case GoogleSignInExceptionCode.interrupted:
        case GoogleSignInExceptionCode.userMismatch:
        case GoogleSignInExceptionCode.unknownError:
          return GoogleSignInResult.failure(
            reason: e.description ?? 'Gagal masuk dengan Google. Silakan coba lagi.',
          );
      }
    } on MissingPluginException {
      const msg = 'Plugin Google Sign-In tidak tersedia.';
      _unavailableReason = msg;
      return const GoogleSignInResult.unavailable(reason: msg);
    } on PlatformException catch (e) {
      final msg = e.message ?? 'Layanan Google tidak tersedia saat ini.';
      return GoogleSignInResult.unavailable(reason: msg);
    } on FlutterError catch (e) {
      return GoogleSignInResult.unavailable(reason: e.message);
    } on UnimplementedError {
      const msg = 'Google Sign-In belum didukung di platform ini.';
      _unavailableReason = msg;
      return const GoogleSignInResult.unavailable(reason: msg);
    } on UnsupportedError {
      const msg = 'Google Sign-In tidak didukung di platform ini.';
      _unavailableReason = msg;
      return const GoogleSignInResult.unavailable(reason: msg);
    }
  }

  @override
  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      // Safe no-op on sign-out failures.
    } on MissingPluginException {
      // Safe no-op when plugin is unavailable.
    } on PlatformException {
      // Safe no-op.
    } on FlutterError {
      // Safe no-op.
    } on UnimplementedError {
      // Safe no-op.
    } on UnsupportedError {
      // Safe no-op.
    }
  }
}

final authGooglePortProvider = Provider<AuthGooglePort>((ref) {
  return GoogleAuthPortImpl();
});
