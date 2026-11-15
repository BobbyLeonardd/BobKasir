import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/session_secure_store.dart';

class DeviceIdentity {
  final String deviceFingerprint;
  final String deviceName;
  final String platform;

  const DeviceIdentity({
    required this.deviceFingerprint,
    required this.deviceName,
    required this.platform,
  });
}

/// Abstract port providing a persistent device fingerprint and human-readable name.
abstract class DeviceInfoPort {
  String? get cachedFingerprint;
  Future<String> getDeviceFingerprint();
  Future<String> getDeviceName();
  Future<DeviceIdentity> getDeviceIdentity();
}

/// Persists a stable UUIDv4 device fingerprint across AppDatabase and SecureTokenStorage
/// without relying on external device_info_plus platform channels.
class PersistentDeviceInfoPort implements DeviceInfoPort {
  static const String _storageKey = 'bobkasir_device_fingerprint';
  static const String _prefNameKey = 'bobkasir_device_name';

  final AppDatabase? _db;
  final SecureTokenStorage? _secureStorage;
  final Uuid _uuid;
  final String? _overrideDeviceName;

  String? _cachedFingerprint;
  String? _cachedDeviceName;

  PersistentDeviceInfoPort({
    this._db,
    this._secureStorage,
    Uuid? uuid,
    this._overrideDeviceName,
  }) : _uuid = uuid ?? const Uuid();

  @override
  String? get cachedFingerprint => _cachedFingerprint;

  @override
  Future<String> getDeviceFingerprint() async {
    if (_cachedFingerprint != null && _cachedFingerprint!.isNotEmpty) {
      return _cachedFingerprint!;
    }

    final fromSecure = await _safeSecureRead(_storageKey);
    if (fromSecure != null && fromSecure.trim().isNotEmpty) {
      _cachedFingerprint = fromSecure.trim();
      await _safePrefWrite(_storageKey, _cachedFingerprint!);
      return _cachedFingerprint!;
    }

    final fromDb = await _safePrefRead(_storageKey);
    if (fromDb != null && fromDb.trim().isNotEmpty) {
      _cachedFingerprint = fromDb.trim();
      await _safeSecureWrite(_storageKey, _cachedFingerprint!);
      return _cachedFingerprint!;
    }

    final generated = _uuid.v4();
    _cachedFingerprint = generated;
    await _safeSecureWrite(_storageKey, generated);
    await _safePrefWrite(_storageKey, generated);
    return generated;
  }

  @override
  Future<String> getDeviceName() async {
    if (_overrideDeviceName != null && _overrideDeviceName.trim().isNotEmpty) {
      return _overrideDeviceName.trim();
    }
    if (_cachedDeviceName != null && _cachedDeviceName!.isNotEmpty) {
      return _cachedDeviceName!;
    }

    final savedName = await _safePrefRead(_prefNameKey);
    if (savedName != null && savedName.trim().isNotEmpty) {
      _cachedDeviceName = savedName.trim();
      return _cachedDeviceName!;
    }

    final computed = _resolvePlatformDeviceName();
    _cachedDeviceName = computed;
    await _safePrefWrite(_prefNameKey, computed);
    return computed;
  }

  @override
  Future<DeviceIdentity> getDeviceIdentity() async {
    final fp = await getDeviceFingerprint();
    final name = await getDeviceName();
    return DeviceIdentity(
      deviceFingerprint: fp,
      deviceName: name,
      platform: Platform.operatingSystem,
    );
  }

  static String _resolvePlatformDeviceName() {
    var host = '';
    try {
      host = Platform.localHostname.trim();
    } on OSError {
      host = '';
    }
    final isGenericHost = host.isEmpty || host.toLowerCase() == 'localhost';
    switch (Platform.operatingSystem) {
      case 'android':
        return isGenericHost ? 'BobKasir Android' : 'Android ($host)';
      case 'windows':
        return isGenericHost ? 'BobKasir Windows' : 'Windows ($host)';
      case 'linux':
        return isGenericHost ? 'BobKasir Linux' : 'Linux ($host)';
      case 'macos':
        return isGenericHost ? 'BobKasir macOS' : 'macOS ($host)';
      default:
        return isGenericHost
            ? 'BobKasir (${Platform.operatingSystem})'
            : '${Platform.operatingSystem} ($host)';
    }
  }

  Future<String?> _safeSecureRead(String key) async {
    if (_secureStorage == null) return null;
    try {
      return await _secureStorage.read(key);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> _safeSecureWrite(String key, String value) async {
    if (_secureStorage == null) return;
    try {
      await _secureStorage.write(key, value);
    } on MissingPluginException {
      // Headless unit test without flutter_secure_storage channel.
    } on PlatformException {
      // Ignore secure storage plugin failures and rely on AppDatabase/memory fallback.
    }
  }

  Future<String?> _safePrefRead(String key) async {
    if (_db == null) return null;
    try {
      return await _db.getPref(key);
    } on Exception {
      return null;
    }
  }

  Future<void> _safePrefWrite(String key, String value) async {
    if (_db == null) return;
    try {
      await _db.setPref(key, value);
    } on Exception {
      // Ignore closed/in-memory DB write failures.
    }
  }
}

final deviceInfoPortProvider = Provider<DeviceInfoPort>((ref) {
  return PersistentDeviceInfoPort(
    secureStorage: SessionSecureStore(),
  );
});
