import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SecureTokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({required String accessToken, required String refreshToken});
  Future<void> clearTokens();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SessionSecureStore implements SecureTokenStorage {
  final FlutterSecureStorage _storage;

  static const String keyAccessToken = 'bobkasir_access_token';
  static const String keyRefreshToken = 'bobkasir_refresh_token';

  SessionSecureStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<String?> getAccessToken() => _storage.read(key: keyAccessToken);

  @override
  Future<String?> getRefreshToken() => _storage.read(key: keyRefreshToken);

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: keyAccessToken, value: accessToken);
    await _storage.write(key: keyRefreshToken, value: refreshToken);
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: keyAccessToken);
    await _storage.delete(key: keyRefreshToken);
  }

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class InMemorySecureTokenStorage implements SecureTokenStorage {
  final Map<String, String> _map = {};

  @override
  Future<String?> getAccessToken() async => _map[SessionSecureStore.keyAccessToken];

  @override
  Future<String?> getRefreshToken() async => _map[SessionSecureStore.keyRefreshToken];

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _map[SessionSecureStore.keyAccessToken] = accessToken;
    _map[SessionSecureStore.keyRefreshToken] = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    _map.remove(SessionSecureStore.keyAccessToken);
    _map.remove(SessionSecureStore.keyRefreshToken);
  }

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async {
    _map[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _map.remove(key);
  }
}
