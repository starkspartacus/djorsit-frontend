import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour le profil utilisateur.
class UsersApi {
  UsersApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  /// Profil de l'utilisateur connecté.
  Future<Map<String, dynamic>> me() async {
    final data = await _client.get(Endpoints.me);
    return Map<String, dynamic>.from(data as Map);
  }

  /// Mise à jour du profil (nom, avatar, préférences, ...).
  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> body) async {
    final data = await _client.patch(Endpoints.me, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// Mise à jour du profil professionnel (zones, disponibilités, ...).
  Future<Map<String, dynamic>> updateProProfile(
    Map<String, dynamic> body,
  ) async {
    final data = await _client.patch(Endpoints.proProfile, data: body);
    return Map<String, dynamic>.from(data as Map);
  }
}
