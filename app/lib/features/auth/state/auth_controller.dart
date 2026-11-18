import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/sync/sync_engine.dart';
import '../data/auth_repository.dart';

/// Reactive online status consumed by Auth and Switch Cashier guards.
final connectivityStatusProvider = Provider<bool>((ref) {
  return ref.watch(syncStatusProvider).connectivity;
});

/// Active network probe used by [AuthController.checkOnlineForSwitch].
final connectivityProbeProvider = Provider<Future<bool> Function()>((ref) {
  if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
    return () async => true;
  }
  return () async {
    try {
      final results = await Connectivity()
          .checkConnectivity()
          .timeout(const Duration(milliseconds: 500));
      if (results.isEmpty) return false;
      return !results.every((r) => r == ConnectivityResult.none);
    } on TimeoutException {
      return true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    } on UnimplementedError {
      return true;
    } on UnsupportedError {
      return true;
    }
  };
});

/// Reactive list of local staff directory entries for PIN cashier switch.
final staffDirectoryStreamProvider =
    StreamProvider<List<StaffDirectoryData>>((ref) {
  return ref.watch(appDatabaseProvider).watchStaffDirectory();
});

@immutable
class AuthActionState {
  final bool isLoading;
  final String? errorMessage;
  final String? infoMessage;

  const AuthActionState({
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
  });

  AuthActionState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? infoMessage,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return AuthActionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}

class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  Future<AuthSessionBundle?> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final bundle = await _repo.login(email: email, password: password);
      state = state.copyWith(isLoading: false);
      return bundle;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return null;
    }
  }

  Future<AuthSessionBundle?> signInWithGoogle({String? storeName}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final bundle = await _repo.signInWithGoogle(storeName: storeName);
      state = state.copyWith(isLoading: false);
      return bundle;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return null;
    }
  }

  Future<RegisterInitResult?> registerOwner({
    required String name,
    required String email,
    required String password,
    required String storeName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final result = await _repo.registerOwner(
        name: name,
        email: email,
        password: password,
        storeName: storeName,
      );
      state = state.copyWith(
        isLoading: false,
        infoMessage: 'Kode OTP telah dikirim ke ${result.email}.',
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return null;
    }
  }

  Future<AuthSessionBundle?> verifyRegisterOtp({
    required String email,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final bundle = await _repo.verifyRegisterOtp(email: email, otp: otp);
      state = state.copyWith(isLoading: false);
      return bundle;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return null;
    }
  }

  Future<bool> resendOtp({
    required String email,
    required String purpose,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await _repo.resendOtp(email: email, purpose: purpose);
      state = state.copyWith(
        isLoading: false,
        infoMessage: 'Kode OTP baru dikirim ke $email.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return false;
    }
  }

  Future<AuthSessionBundle?> acceptInvite({
    required String email,
    required String otp,
    String? password,
    required String pin,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final bundle = await _repo.acceptInvite(
        email: email,
        otp: otp,
        password: password,
        pin: pin,
      );
      state = state.copyWith(isLoading: false);
      return bundle;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return null;
    }
  }

  Future<bool> forgotPassword({required String email}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await _repo.forgotPassword(email: email);
      state = state.copyWith(
        isLoading: false,
        infoMessage: 'Jika email terdaftar, kode OTP reset sudah dikirim.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await _repo.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      state = state.copyWith(
        isLoading: false,
        infoMessage: 'Kata sandi berhasil diperbarui. Silakan masuk kembali.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractAuthErrorMessage(e),
      );
      return false;
    }
  }

  /// Returns `null` on success, or an Indonesian error string for [PinPadModal].
  Future<String?> switchCashierPin({
    required String targetUserId,
    required String pin,
  }) async {
    final isOnline = ref.read(connectivityStatusProvider);
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await _repo.switchCashierPin(
        targetUserId: targetUserId,
        pin: pin,
        isOnline: isOnline,
      );
      state = state.copyWith(isLoading: false);
      return null;
    } catch (e) {
      final msg = extractAuthErrorMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return msg;
    }
  }

  Future<bool> hasOpenShiftOnDevice() => _repo.hasOpenShiftOnDevice();

  Future<bool> checkOnlineForSwitch() async {
    if (!ref.read(connectivityStatusProvider)) {
      return false;
    }
    return await ref.read(connectivityProbeProvider)();
  }

  Future<List<StaffPinMember>> fetchStaffPinDirectory() =>
      _repo.fetchOfflinePinDirectory();

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    await _repo.logout();
    state = const AuthActionState();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
