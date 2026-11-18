import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/platform/export_service.dart';
import '../../../core/utils/crypto_offline.dart';
import '../data/subscription_repository.dart';

final subscriptionClockProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);

@immutable
class SubscriptionGuardState {
  final String plan;
  final String status;
  final bool isTrial;
  final bool isGrace;
  final bool isLocked;
  final int daysRemaining;
  final DateTime? expiresAtUtc;
  final DateTime? graceEndsAtUtc;
  final String? lockReason;

  const SubscriptionGuardState({
    this.plan = 'trial',
    this.status = 'trial',
    this.isTrial = true,
    this.isGrace = false,
    this.isLocked = false,
    this.daysRemaining = 7,
    this.expiresAtUtc,
    this.graceEndsAtUtc,
    this.lockReason,
  });

  bool get isActive => status == 'active';
}

/// Evaluates local session subscription status synchronously using Task 5 offline rules.
final subscriptionGuardProvider = Provider<SubscriptionGuardState>((ref) {
  final session = ref.watch(activeSessionStreamProvider).asData?.value;
  final clock = ref.watch(subscriptionClockProvider);
  final config = ref.watch(appConfigProvider);
  final signatureOverrides = ref.watch(subscriptionSignatureCacheProvider);

  if (session == null) {
    return const SubscriptionGuardState(
      plan: 'none',
      status: 'none',
      isTrial: false,
    );
  }

  final nowUtc = clock().toUtc();
  final rawToken = session.subscriptionToken;
  final hasRawToken = rawToken != null && rawToken.trim().isNotEmpty;
  final statusFromSession = (session.subscriptionStatus ?? 'trial').toLowerCase();
  final planFromSession = (session.subscriptionPlan ?? 'trial').toLowerCase();
  final sessionExpiresAt = _parseDate(session.currentPeriodEndsAtIso) ??
      _parseDate(session.trialEndsAtIso);
  final sessionGraceEndsAt = _parseDate(session.graceEndsAtIso);
  final hasPublicKey = config.subscriptionPublicKeyB64.trim().isNotEmpty;

  if (!hasRawToken &&
      !config.isReleaseMode &&
      !hasPublicKey &&
      sessionExpiresAt == null &&
      sessionGraceEndsAt == null &&
      session.lastOnlineAtIso == null) {
    final isLocked = statusFromSession == 'locked';
    final isGrace = !isLocked && statusFromSession == 'grace';
    return SubscriptionGuardState(
      plan: planFromSession,
      status: statusFromSession,
      isTrial: planFromSession == 'trial' && !isLocked,
      isGrace: isGrace,
      isLocked: isLocked,
      daysRemaining: 0,
      expiresAtUtc: null,
      graceEndsAtUtc: null,
      lockReason: isLocked
          ? 'Masa aktif langganan telah berakhir. Silakan perpanjang paket.'
          : null,
    );
  }

  final SubscriptionTokenPayload? payload;
  final bool sigValid;
  if (!hasRawToken) {
    if (config.isReleaseMode) {
      payload = null;
      sigValid = false;
    } else {
      final syntheticExpires =
          sessionExpiresAt ?? sessionGraceEndsAt ?? nowUtc.add(const Duration(days: 7));
      final syntheticGrace =
          sessionGraceEndsAt ?? syntheticExpires.add(const Duration(days: 2));
      payload = SubscriptionTokenPayload(
        storeId: session.activeStoreId ?? '',
        plan: planFromSession,
        status: statusFromSession,
        expiresAt: syntheticExpires,
        graceEndsAt: syntheticGrace,
      );
      sigValid = !hasPublicKey;
    }
  } else {
    payload = _decodePayloadUnsafe(rawToken);
    final mustVerifySig = config.isReleaseMode || hasPublicKey;
    sigValid =
        signatureOverrides[rawToken] ?? (mustVerifySig ? false : payload != null);
  }

  final decision = evaluateOfflineSubscription(
    payload: payload,
    signatureValid: sigValid,
    lastOnlineAtUtc: _parseDate(session.lastOnlineAtIso) ?? nowUtc,
    lastObservedWallUtc: _parseDate(session.lastObservedWallIso) ?? nowUtc,
    deviceNowUtc: nowUtc,
    lastServerTimeUtc: _parseDate(session.lastServerTimeIso) ?? nowUtc,
  );

  final effectiveStatus = decision.isLocked
      ? 'locked'
      : (decision.isGrace ? 'grace' : (payload?.status ?? statusFromSession));

  final effectivePlan = (payload?.plan ?? planFromSession).toLowerCase();
  final expiresAt =
      (hasRawToken ? payload?.expiresAt : null) ?? sessionExpiresAt;
  final graceEndsAt =
      (hasRawToken ? payload?.graceEndsAt : null) ?? sessionGraceEndsAt;

  return SubscriptionGuardState(
    plan: effectivePlan,
    status: effectiveStatus,
    isTrial: effectivePlan == 'trial' && !decision.isLocked,
    isGrace: decision.isGrace,
    isLocked: decision.isLocked,
    daysRemaining: _calcDaysRemaining(nowUtc, expiresAt),
    expiresAtUtc: expiresAt,
    graceEndsAtUtc: graceEndsAt,
    lockReason: decision.lockReason,
  );
});

/// Caches Ed25519 signature verification outcomes keyed by raw token string.
class _SignatureCacheNotifier extends Notifier<Map<String, bool>> {
  bool _disposed = false;
  int _buildEpoch = 0;

  @override
  Map<String, bool> build() {
    _disposed = false;
    final epoch = ++_buildEpoch;
    ref.onDispose(() => _disposed = true);
    ref.watch(appConfigProvider);

    ref.listen<AsyncValue<LocalSession?>>(activeSessionStreamProvider,
        (prev, next) {
      final token = next.asData?.value?.subscriptionToken;
      if (token != null && token.isNotEmpty && !state.containsKey(token)) {
        unawaited(_verifyAsync(token, epoch));
      }
    });
    final initialToken =
        ref.read(activeSessionStreamProvider).asData?.value?.subscriptionToken;
    if (initialToken != null && initialToken.isNotEmpty) {
      unawaited(_verifyAsync(initialToken, epoch));
    }
    return <String, bool>{};
  }

  Future<void> _verifyAsync(String token, int epoch) async {
    final config = ref.read(appConfigProvider);
    final payload = await verifyEd25519SubscriptionToken(
      token,
      publicKeyB64: config.subscriptionPublicKeyB64,
      isReleaseMode: config.isReleaseMode,
    );
    if (_disposed || epoch != _buildEpoch) return;
    state = {...state, token: payload != null};
  }
}

final subscriptionSignatureCacheProvider =
    NotifierProvider<_SignatureCacheNotifier, Map<String, bool>>(
  _SignatureCacheNotifier.new,
);

@immutable
class SubscriptionUiState {
  final bool isLoading;
  final bool isCheckingStatus;
  final bool isExportingBackup;
  final String? errorMessage;
  final String? infoMessage;
  final List<SubscriptionPaymentRecord> payments;

  const SubscriptionUiState({
    this.isLoading = false,
    this.isCheckingStatus = false,
    this.isExportingBackup = false,
    this.errorMessage,
    this.infoMessage,
    this.payments = const [],
  });

  SubscriptionUiState copyWith({
    bool? isLoading,
    bool? isCheckingStatus,
    bool? isExportingBackup,
    String? errorMessage,
    String? infoMessage,
    List<SubscriptionPaymentRecord>? payments,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return SubscriptionUiState(
      isLoading: isLoading ?? this.isLoading,
      isCheckingStatus: isCheckingStatus ?? this.isCheckingStatus,
      isExportingBackup: isExportingBackup ?? this.isExportingBackup,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      payments: payments ?? this.payments,
    );
  }
}

class SubscriptionController extends Notifier<SubscriptionUiState> {
  StreamSubscription<dynamic>? _socketSub;

  @override
  SubscriptionUiState build() {
    final socket = ref.watch(socketServiceProvider);
    _socketSub?.cancel();
    _socketSub = socket.events.listen((event) {
      if (event.event == 'subscription:updated') {
        unawaited(refreshStatus());
      }
    });
    ref.onDispose(() {
      _socketSub?.cancel();
      _socketSub = null;
    });
    return const SubscriptionUiState();
  }

  SubscriptionRepository get _repo => ref.read(subscriptionRepositoryProvider);

  Future<void> loadAll({required bool isOwner}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.fetchCurrentSubscription();
      List<SubscriptionPaymentRecord> payments = const [];
      if (isOwner) {
        payments = await _repo.fetchPayments();
      }
      state = state.copyWith(isLoading: false, payments: payments);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<SubscriptionInfo?> refreshStatus() async {
    state = state.copyWith(isCheckingStatus: true, clearError: true);
    try {
      final info = await _repo.fetchCurrentSubscription();
      state = state.copyWith(isCheckingStatus: false);
      return info;
    } catch (e) {
      state = state.copyWith(
        isCheckingStatus: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<SubscriptionPaymentRecord?> verifyInvoiceStatus({
    required String paymentId,
    required String invoiceNumber,
  }) async {
    state = state.copyWith(
      isCheckingStatus: true,
      clearError: true,
      clearInfo: true,
    );
    try {
      await _repo.fetchCurrentSubscription();
      final payments = await _repo.fetchPayments();
      state = state.copyWith(isCheckingStatus: false, payments: payments);
      for (final p in payments) {
        if ((paymentId.isNotEmpty && p.id == paymentId) ||
            (invoiceNumber.isNotEmpty && p.invoiceNumber == invoiceNumber)) {
          return p;
        }
      }
      return null;
    } catch (e) {
      state = state.copyWith(
        isCheckingStatus: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<SubscriptionPaymentRecord?> startCheckout(String plan) async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final payment = await _repo.createQrisCheckout(plan);
      state = state.copyWith(
        isLoading: false,
        payments: [payment, ...state.payments],
      );
      return payment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<ExportShareResult?> exportBackupJson() async {
    state = state.copyWith(
      isExportingBackup: true,
      clearError: true,
      clearInfo: true,
    );
    try {
      final res = await _repo.exportOfflineBackupJson();
      state = state.copyWith(
        isExportingBackup: false,
        infoMessage: res.message ?? 'Cadangan offline (.json) siap disimpan.',
      );
      return res;
    } catch (e) {
      state = state.copyWith(
        isExportingBackup: false,
        errorMessage: 'Gagal membuat cadangan offline: $e',
      );
      return null;
    }
  }
}

final subscriptionControllerProvider =
    NotifierProvider<SubscriptionController, SubscriptionUiState>(
  SubscriptionController.new,
);

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  return DateTime.tryParse(raw)?.toUtc();
}

int _calcDaysRemaining(DateTime nowUtc, DateTime? expiresAtUtc) {
  if (expiresAtUtc == null) return 0;
  final diffHours = expiresAtUtc.difference(nowUtc).inHours;
  if (diffHours <= 0) return 0;
  return (diffHours / 24).ceil();
}

SubscriptionTokenPayload? _decodePayloadUnsafe(String rawToken) {
  final parts = rawToken.split('.');
  if (parts.length != 2) return null;
  try {
    final normalized = base64Url.normalize(parts[0]);
    final jsonMap =
        jsonDecode(utf8.decode(base64Url.decode(normalized))) as Map<String, dynamic>;
    return SubscriptionTokenPayload.fromJson(jsonMap);
  } catch (_) {
    return null;
  }
}
