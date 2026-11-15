import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/scrypt.dart';

/// Payload embedded inside an Ed25519-signed subscription token.
class SubscriptionTokenPayload {
  final String storeId;
  final String plan;
  final String status;
  final DateTime? trialStartedAt;
  final DateTime expiresAt;
  final DateTime graceEndsAt;
  final int maxOfflineDays;
  final DateTime? issuedAt;
  final DateTime? serverTime;

  const SubscriptionTokenPayload({
    required this.storeId,
    required this.plan,
    required this.status,
    this.trialStartedAt,
    required this.expiresAt,
    required this.graceEndsAt,
    this.maxOfflineDays = 3,
    this.issuedAt,
    this.serverTime,
  });

  factory SubscriptionTokenPayload.fromJson(Map<String, dynamic> json) {
    return SubscriptionTokenPayload(
      storeId: json['storeId'] as String? ?? '',
      plan: json['plan'] as String? ?? '',
      status: json['status'] as String? ?? '',
      trialStartedAt: json['trialStartedAt'] != null
          ? DateTime.tryParse(json['trialStartedAt'] as String)
          : null,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      graceEndsAt: DateTime.parse(json['graceEndsAt'] as String),
      maxOfflineDays: (json['maxOfflineDays'] as num?)?.toInt() ?? 3,
      issuedAt: json['issuedAt'] != null
          ? DateTime.tryParse(json['issuedAt'] as String)
          : null,
      serverTime: json['serverTime'] != null
          ? DateTime.tryParse(json['serverTime'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'storeId': storeId,
        'plan': plan,
        'status': status,
        if (trialStartedAt != null)
          'trialStartedAt': trialStartedAt!.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'graceEndsAt': graceEndsAt.toIso8601String(),
        'maxOfflineDays': maxOfflineDays,
        if (issuedAt != null) 'issuedAt': issuedAt!.toIso8601String(),
        if (serverTime != null) 'serverTime': serverTime!.toIso8601String(),
      };
}

/// Evaluated status for local offline operation.
class OfflineSubDecision {
  final bool isLocked;
  final bool isGrace;
  final String? lockReason;

  const OfflineSubDecision({
    required this.isLocked,
    required this.isGrace,
    this.lockReason,
  });

  @override
  String toString() =>
      'OfflineSubDecision(isLocked: $isLocked, isGrace: $isGrace, lockReason: $lockReason)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineSubDecision &&
          other.isLocked == isLocked &&
          other.isGrace == isGrace &&
          other.lockReason == lockReason;

  @override
  int get hashCode => Object.hash(isLocked, isGrace, lockReason);
}

/// Verifies a cashier or supervisor PIN against the stored verifier string.
/// Matches Node.js createOfflinePinVerifier format: `scrypt$<saltHex>$<derivedHex>`.
bool verifyOfflinePinVerifier(String pin, String? storedVerifier) {
  if (storedVerifier == null || storedVerifier.trim().isEmpty) return false;
  final parts = storedVerifier.split('\$');
  if (parts.length != 3 || parts[0] != 'scrypt') return false;

  final saltStr = parts[1];
  final expectedHex = parts[2];

  final expectedBytes = _tryDecodeHex(expectedHex);
  if (expectedBytes == null || expectedBytes.length != 32) return false;

  // Salt is passed as utf8 bytes of the salt hex string, matching Node.js
  // crypto.scryptSync(pin, salt, 32).
  final saltBytes = Uint8List.fromList(utf8.encode(saltStr));
  final passwordBytes = Uint8List.fromList(utf8.encode(pin));

  final scrypt = Scrypt();
  scrypt.init(ScryptParameters(16384, 8, 1, 32, saltBytes));
  final derived = Uint8List(32);
  scrypt.deriveKey(passwordBytes, 0, derived, 0);

  return _constantTimeEquals(derived, expectedBytes);
}

/// Verifies an Ed25519 subscription token and returns its payload.
///
/// In release mode (`isReleaseMode: true`), if [publicKeyB64] is empty or invalid,
/// verification fails closed and returns `null`.
/// In debug/development mode (`isReleaseMode: false`), if [publicKeyB64] is empty,
/// it parses and returns the unverified payload for offline development convenience.
Future<SubscriptionTokenPayload?> verifyEd25519SubscriptionToken(
  String token, {
  required String publicKeyB64,
  required bool isReleaseMode,
}) async {
  final cleanToken = token.trim();
  if (cleanToken.isEmpty) return null;

  final parts = cleanToken.split('.');
  if (parts.length != 2) return null;

  final encodedPayload = parts[0];
  final sigB64 = parts[1];

  final SubscriptionTokenPayload payload;
  try {
    final normalizedPayload = base64Url.normalize(encodedPayload);
    final payloadJsonStr = utf8.decode(base64Url.decode(normalizedPayload));
    final jsonMap = jsonDecode(payloadJsonStr) as Map<String, dynamic>;
    payload = SubscriptionTokenPayload.fromJson(jsonMap);
  } catch (_) {
    return null;
  }

  if (publicKeyB64.trim().isEmpty) {
    if (isReleaseMode) {
      return null;
    }
    return payload;
  }

  final rawPubKey = _extractRawEd25519PublicKey(publicKeyB64);
  if (rawPubKey == null || rawPubKey.length != 32) {
    return null;
  }

  final Uint8List sigBytes;
  try {
    final normalizedSig = base64Url.normalize(sigB64);
    sigBytes = Uint8List.fromList(base64Url.decode(normalizedSig));
  } catch (_) {
    return null;
  }

  if (sigBytes.length != 64) {
    return null;
  }

  try {
    final algorithm = Ed25519();
    final pubKey = SimplePublicKey(rawPubKey, type: KeyPairType.ed25519);
    final signature = Signature(sigBytes, publicKey: pubKey);

    final messageBytes = utf8.encode(encodedPayload);
    final isValid = await algorithm.verify(messageBytes, signature: signature);

    if (!isValid) return null;
    return payload;
  } catch (_) {
    return null;
  }
}

/// Evaluates subscription status and enforce offline security policies:
/// 1. Missing payload or invalid signature locks immediately.
/// 2. Device clock rollback by > 5 minutes locks immediately.
/// 3. Offline time exceeding max offline window (default 72 hours) locks immediately.
/// 4. Effective time past grace period locks immediately.
/// 5. Effective time past expiry date enters grace mode.
OfflineSubDecision evaluateOfflineSubscription({
  required SubscriptionTokenPayload? payload,
  required bool signatureValid,
  required DateTime lastOnlineAtUtc,
  required DateTime lastObservedWallUtc,
  required DateTime deviceNowUtc,
  required DateTime? lastServerTimeUtc,
}) {
  if (payload == null) {
    return const OfflineSubDecision(
      isLocked: true,
      isGrace: false,
      lockReason: 'Token langganan tidak ditemukan.',
    );
  }

  if (!signatureValid) {
    return const OfflineSubDecision(
      isLocked: true,
      isGrace: false,
      lockReason: 'Tanda tangan token langganan tidak valid.',
    );
  }

  // Anti-rollback check: clock moved backward by more than 5 minutes.
  final rollbackThreshold =
      lastObservedWallUtc.subtract(const Duration(minutes: 5));
  if (deviceNowUtc.isBefore(rollbackThreshold)) {
    return const OfflineSubDecision(
      isLocked: true,
      isGrace: false,
      lockReason:
          'Manipulasi jam perangkat terdeteksi. Silakan periksa jam perangkat.',
    );
  }

  // Max offline duration check: elapsed > 72 hours (maxOfflineDays = 3 days).
  final maxOfflineHours =
      (payload.maxOfflineDays > 0 ? payload.maxOfflineDays : 3) * 24;
  final offlineCutoff = lastOnlineAtUtc.add(Duration(hours: maxOfflineHours));
  if (deviceNowUtc.isAfter(offlineCutoff)) {
    return const OfflineSubDecision(
      isLocked: true,
      isGrace: false,
      lockReason:
          'Batas waktu offline 72 jam telah terlampaui. Sambungkan perangkat ke internet.',
    );
  }

  // Calculate effective time (server-estimated or local clock).
  final DateTime effectiveTime;
  if (lastServerTimeUtc != null) {
    final elapsedSinceOnline = deviceNowUtc.difference(lastOnlineAtUtc);
    effectiveTime = lastServerTimeUtc.add(elapsedSinceOnline);
  } else {
    effectiveTime = deviceNowUtc;
  }

  if (payload.status == 'locked' || effectiveTime.isAfter(payload.graceEndsAt)) {
    return const OfflineSubDecision(
      isLocked: true,
      isGrace: false,
      lockReason: 'Masa aktif langganan dan masa tenggang telah berakhir.',
    );
  }

  if (payload.status == 'grace' || effectiveTime.isAfter(payload.expiresAt)) {
    return const OfflineSubDecision(
      isLocked: false,
      isGrace: true,
      lockReason: null,
    );
  }

  return const OfflineSubDecision(
    isLocked: false,
    isGrace: false,
    lockReason: null,
  );
}

Uint8List? _extractRawEd25519PublicKey(String rawKey) {
  final key = rawKey.trim();
  if (key.isEmpty) return null;

  if (key.contains('-----BEGIN')) {
    final pemBody = key
        .replaceAll(RegExp(r'-----BEGIN[^-]+-----'), '')
        .replaceAll(RegExp(r'-----END[^-]+-----'), '')
        .replaceAll(RegExp(r'\s+'), '');
    return _parseBase64PublicKeyBytes(pemBody);
  }

  final decodedBytes = _tryDecodeBase64(key);
  if (decodedBytes == null) return null;

  if (decodedBytes.length > 30) {
    try {
      final asUtf8 = utf8.decode(decodedBytes, allowMalformed: true);
      if (asUtf8.contains('-----BEGIN')) {
        return _extractRawEd25519PublicKey(asUtf8);
      }
    } catch (_) {}
  }

  return _extractRawFromBytes(decodedBytes);
}

Uint8List? _parseBase64PublicKeyBytes(String base64Str) {
  final bytes = _tryDecodeBase64(base64Str);
  if (bytes == null) return null;
  return _extractRawFromBytes(bytes);
}

Uint8List? _extractRawFromBytes(List<int> bytes) {
  if (bytes.length == 32) {
    return Uint8List.fromList(bytes);
  }
  if (bytes.length == 44) {
    return Uint8List.fromList(bytes.sublist(12));
  }
  return null;
}

Uint8List? _tryDecodeBase64(String str) {
  final clean = str.replaceAll(RegExp(r'\s+'), '');
  try {
    final normalized = base64.normalize(clean);
    return Uint8List.fromList(base64.decode(normalized));
  } catch (_) {
    try {
      final normalizedUrl = base64Url.normalize(clean);
      return Uint8List.fromList(base64Url.decode(normalizedUrl));
    } catch (_) {
      return null;
    }
  }
}

Uint8List? _tryDecodeHex(String hex) {
  final clean = hex.trim();
  if (clean.length % 2 != 0) return null;
  final bytes = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    final byteVal = int.tryParse(clean.substring(i * 2, i * 2 + 2), radix: 16);
    if (byteVal == null) return null;
    bytes[i] = byteVal;
  }
  return bytes;
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
