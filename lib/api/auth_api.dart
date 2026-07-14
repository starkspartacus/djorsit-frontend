import 'axios_instance.dart';
import 'endpoints.dart';
import 'token_storage.dart';

/// Résultat d'une authentification réussie (inscription / connexion).
class AuthResult {
  AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final Map<String, dynamic> user;
  final String accessToken;
  final String refreshToken;

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
        user: Map<String, dynamic>.from(json['user'] as Map),
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
}

/// Logique d'appel API pour l'authentification.
class AuthApi {
  AuthApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  /// Inscription. Rôle : 'client' (défaut) ou 'pro'.
  /// Persiste automatiquement les jetons en cas de succès.
  Future<AuthResult> register({
    required String fullName,
    required String phone,
    required String password,
    String role = 'client',
    String? referralCode,
  }) async {
    final data = await _client.post(
      Endpoints.register,
      data: {
        'fullName': fullName,
        'phone': phone,
        'password': password,
        'role': role,
        if (referralCode != null && referralCode.isNotEmpty)
          'referralCode': referralCode,
      },
    );
    final result = AuthResult.fromJson(Map<String, dynamic>.from(data as Map));
    await TokenStorage.instance.saveTokens(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    );
    return result;
  }

  /// Connexion. Persiste automatiquement les jetons en cas de succès.
  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    final data = await _client.post(
      Endpoints.login,
      data: {'phone': phone, 'password': password},
    );
    final result = AuthResult.fromJson(Map<String, dynamic>.from(data as Map));
    await TokenStorage.instance.saveTokens(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    );
    return result;
  }

  /// Déconnexion : invalide le refresh token côté serveur et efface le local.
  Future<void> logout() async {
    try {
      await _client.post(Endpoints.logout);
    } finally {
      await TokenStorage.instance.clear();
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.post(
      Endpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }
}
