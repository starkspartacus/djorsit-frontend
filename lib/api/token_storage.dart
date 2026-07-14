import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage sécurisé des jetons JWT (access + refresh).
///
/// Utilise le keystore Android / keychain iOS via `flutter_secure_storage`.
class TokenStorage {
  TokenStorage._();

  /// Instance partagée dans toute l'application.
  static final TokenStorage instance = TokenStorage._();

  static const _accessKey = 'djorsit_access_token';
  static const _refreshKey = 'djorsit_refresh_token';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> get accessToken => _storage.read(key: _accessKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshKey);

  Future<bool> get hasSession async =>
      (await _storage.read(key: _accessKey)) != null;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
