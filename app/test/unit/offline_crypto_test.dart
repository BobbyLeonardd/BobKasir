import 'package:flutter_test/flutter_test.dart';
import 'package:bobkasir/core/utils/crypto_offline.dart';

void main() {
  group('verifyOfflinePinVerifier (Node scrypt parity)', () {
    const validPin = '123456';
    const wrongPin = '654321';
    const nodeVerifier =
        'scrypt\$a1b2c3d4e5f60718293a4b5c6d7e8f90\$bf6bdd1693dc31289e14d0eca9d8dd21d9e5d6945a99a798b2bbd904873d4578';

    test('returns true for correct PIN matching Node scrypt vector', () {
      final result = verifyOfflinePinVerifier(validPin, nodeVerifier);
      expect(result, isTrue);
    });

    test('returns false for incorrect PIN', () {
      final result = verifyOfflinePinVerifier(wrongPin, nodeVerifier);
      expect(result, isFalse);
    });

    test('returns false for null or empty verifier', () {
      expect(verifyOfflinePinVerifier(validPin, null), isFalse);
      expect(verifyOfflinePinVerifier(validPin, ''), isFalse);
      expect(verifyOfflinePinVerifier(validPin, '   '), isFalse);
    });

    test('returns false for invalid format or non-scrypt algorithm', () {
      expect(verifyOfflinePinVerifier(validPin, '123456'), isFalse);
      expect(verifyOfflinePinVerifier(validPin, 'bcrypt\$abc\$def'), isFalse);
      expect(verifyOfflinePinVerifier(validPin, 'scrypt\$onlyTwoParts'), isFalse);
      expect(verifyOfflinePinVerifier(validPin, 'scrypt\$too\$many\$parts\$here'), isFalse);
      expect(verifyOfflinePinVerifier(validPin, 'scrypt\$nothex\$1234'), isFalse);
    });
  });

  group('verifyEd25519SubscriptionToken', () {
    const rawPubB64 = 'FqXHiuRBjiXWZsjmj8uXEoMOEKQ3EutWg5W+tZb3W88=';
    const spkiB64 = 'MCowBQYDK2VwAyEAFqXHiuRBjiXWZsjmj8uXEoMOEKQ3EutWg5W+tZb3W88=';
    const pemPublicKey =
        '-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAFqXHiuRBjiXWZsjmj8uXEoMOEKQ3EutWg5W+tZb3W88=\n-----END PUBLIC KEY-----\n';

    const validToken =
        'eyJzdG9yZUlkIjoic3RvcmUtMTIzNDUiLCJwbGFuIjoidHJpYWwiLCJzdGF0dXMiOiJ0cmlhbCIsInRyaWFsU3RhcnRlZEF0IjoiMjAyNi0xMS0xNVQwMDowMDowMC4wMDBaIiwiZXhwaXJlc0F0IjoiMjAyNi0xMS0yMlQwMDowMDowMC4wMDBaIiwiZ3JhY2VFbmRzQXQiOiIyMDI2LTExLTI0VDAwOjAwOjAwLjAwMFoiLCJtYXhPZmZsaW5lRGF5cyI6MywiaXNzdWVkQXQiOiIyMDI2LTExLTE1VDA3OjAwOjAwLjAwMFoifQ.TbiphUfUvOTk2jLoaFkfHaRsSkcqxV-zBNPk68OYx_XmoNDB-XPovIAy7oscT0OSDI0vehgsutHio4s3H01aBw';

    test('verifies valid Node Ed25519 token with raw 32-byte base64 key in release mode', () async {
      final payload = await verifyEd25519SubscriptionToken(
        validToken,
        publicKeyB64: rawPubB64,
        isReleaseMode: true,
      );

      expect(payload, isNotNull);
      expect(payload!.storeId, equals('store-12345'));
      expect(payload.plan, equals('trial'));
      expect(payload.status, equals('trial'));
      expect(payload.expiresAt, equals(DateTime.parse('2026-11-22T00:00:00.000Z')));
      expect(payload.graceEndsAt, equals(DateTime.parse('2026-11-24T00:00:00.000Z')));
      expect(payload.maxOfflineDays, equals(3));
    });

    test('verifies valid Node Ed25519 token with SPKI base64 key in release mode', () async {
      final payload = await verifyEd25519SubscriptionToken(
        validToken,
        publicKeyB64: spkiB64,
        isReleaseMode: true,
      );

      expect(payload, isNotNull);
      expect(payload!.storeId, equals('store-12345'));
    });

    test('verifies valid Node Ed25519 token with PEM formatted key in release mode', () async {
      final payload = await verifyEd25519SubscriptionToken(
        validToken,
        publicKeyB64: pemPublicKey,
        isReleaseMode: true,
      );

      expect(payload, isNotNull);
      expect(payload!.storeId, equals('store-12345'));
    });

    test('rejects tampered signature', () async {
      final parts = validToken.split('.');
      final tamperedSig = '${parts[1].substring(0, parts[1].length - 4)}AAAA';
      final tamperedToken = '${parts[0]}.$tamperedSig';

      final payload = await verifyEd25519SubscriptionToken(
        tamperedToken,
        publicKeyB64: rawPubB64,
        isReleaseMode: true,
      );

      expect(payload, isNull);
    });

    test('rejects tampered payload', () async {
      const alteredToken =
          'eyJzdG9yZUlkIjoic3RvcmUtOTk5OTkiLCJwbGFuIjoiYW5udWFsIn0.TbiphUfUvOTk2jLoaFkfHaRsSkcqxV-zBNPk68OYx_XmoNDB-XPovIAy7oscT0OSDI0vehgsutHio4s3H01aBw';

      final payload = await verifyEd25519SubscriptionToken(
        alteredToken,
        publicKeyB64: rawPubB64,
        isReleaseMode: true,
      );

      expect(payload, isNull);
    });

    test('rejects malformed token format', () async {
      expect(
        await verifyEd25519SubscriptionToken('notAToken', publicKeyB64: rawPubB64, isReleaseMode: true),
        isNull,
      );
      expect(
        await verifyEd25519SubscriptionToken('a.b.c', publicKeyB64: rawPubB64, isReleaseMode: true),
        isNull,
      );
    });

    test('fails closed in release mode when publicKeyB64 is empty', () async {
      final payload = await verifyEd25519SubscriptionToken(
        validToken,
        publicKeyB64: '',
        isReleaseMode: true,
      );

      expect(payload, isNull);
    });

    test('falls back to payload decode in debug mode when publicKeyB64 is empty', () async {
      final payload = await verifyEd25519SubscriptionToken(
        validToken,
        publicKeyB64: '',
        isReleaseMode: false,
      );

      expect(payload, isNotNull);
      expect(payload!.storeId, equals('store-12345'));
      expect(payload.plan, equals('trial'));
    });
  });

  group('evaluateOfflineSubscription', () {
    final basePayload = SubscriptionTokenPayload(
      storeId: 'store-12345',
      plan: 'monthly',
      status: 'active',
      expiresAt: DateTime.parse('2026-11-20T00:00:00.000Z'),
      graceEndsAt: DateTime.parse('2026-11-22T00:00:00.000Z'),
      maxOfflineDays: 3,
    );

    final lastOnline = DateTime.parse('2026-11-15T10:00:00.000Z');
    final lastObservedWall = DateTime.parse('2026-11-16T12:00:00.000Z');

    test('locks when payload is null', () {
      final decision = evaluateOfflineSubscription(
        payload: null,
        signatureValid: true,
        lastOnlineAtUtc: lastOnline,
        lastObservedWallUtc: lastObservedWall,
        deviceNowUtc: DateTime.parse('2026-11-16T12:30:00.000Z'),
        lastServerTimeUtc: lastOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, isNotNull);
    });

    test('locks when signature is invalid', () {
      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: false,
        lastOnlineAtUtc: lastOnline,
        lastObservedWallUtc: lastObservedWall,
        deviceNowUtc: DateTime.parse('2026-11-16T12:30:00.000Z'),
        lastServerTimeUtc: lastOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, isNotNull);
    });

    test('locks when clock rollback exceeds 5 minutes', () {
      final rolledBackTime = lastObservedWall.subtract(const Duration(minutes: 6));
      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: lastOnline,
        lastObservedWallUtc: lastObservedWall,
        deviceNowUtc: rolledBackTime,
        lastServerTimeUtc: lastOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, contains('jam'));
    });

    test('allows minor backward clock jitter within 5 minutes', () {
      final minorJitter = lastObservedWall.subtract(const Duration(minutes: 2));
      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: lastOnline,
        lastObservedWallUtc: lastObservedWall,
        deviceNowUtc: minorJitter,
        lastServerTimeUtc: lastOnline,
      );

      expect(decision.isLocked, isFalse);
    });

    test('locks when offline duration exceeds 72 hours', () {
      final past72h = lastOnline.add(const Duration(hours: 72, minutes: 1));
      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: lastOnline,
        lastObservedWallUtc: past72h,
        deviceNowUtc: past72h,
        lastServerTimeUtc: lastOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, contains('72 jam'));
    });

    test('locks when current time exceeds graceEndsAt', () {
      final pastGrace = DateTime.parse('2026-11-22T00:00:01.000Z');
      final recentOnline = pastGrace.subtract(const Duration(hours: 10));

      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: recentOnline,
        lastObservedWallUtc: pastGrace,
        deviceNowUtc: pastGrace,
        lastServerTimeUtc: recentOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, isNotNull);
    });

    test('enters grace mode when time exceeds expiresAt but within graceEndsAt', () {
      final inGrace = DateTime.parse('2026-11-20T12:00:00.000Z');
      final recentOnline = inGrace.subtract(const Duration(hours: 10));

      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: recentOnline,
        lastObservedWallUtc: inGrace,
        deviceNowUtc: inGrace,
        lastServerTimeUtc: recentOnline,
      );

      expect(decision.isLocked, isFalse);
      expect(decision.isGrace, isTrue);
      expect(decision.lockReason, isNull);
    });

    test('active when within normal subscription window and offline <= 72h', () {
      final normalTime = DateTime.parse('2026-11-18T10:00:00.000Z');
      final recentOnline = normalTime.subtract(const Duration(hours: 24));

      final decision = evaluateOfflineSubscription(
        payload: basePayload,
        signatureValid: true,
        lastOnlineAtUtc: recentOnline,
        lastObservedWallUtc: normalTime,
        deviceNowUtc: normalTime,
        lastServerTimeUtc: recentOnline,
      );

      expect(decision.isLocked, isFalse);
      expect(decision.isGrace, isFalse);
      expect(decision.lockReason, isNull);
    });

    test('locks when payload status is explicitly locked', () {
      final lockedPayload = SubscriptionTokenPayload(
        storeId: 'store-12345',
        plan: 'none',
        status: 'locked',
        expiresAt: DateTime.parse('2026-11-20T00:00:00.000Z'),
        graceEndsAt: DateTime.parse('2026-11-22T00:00:00.000Z'),
        maxOfflineDays: 3,
      );

      final normalTime = DateTime.parse('2026-11-18T10:00:00.000Z');
      final recentOnline = normalTime.subtract(const Duration(hours: 2));

      final decision = evaluateOfflineSubscription(
        payload: lockedPayload,
        signatureValid: true,
        lastOnlineAtUtc: recentOnline,
        lastObservedWallUtc: normalTime,
        deviceNowUtc: normalTime,
        lastServerTimeUtc: recentOnline,
      );

      expect(decision.isLocked, isTrue);
      expect(decision.isGrace, isFalse);
    });
  });
}
