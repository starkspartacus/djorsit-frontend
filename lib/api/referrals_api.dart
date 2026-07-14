import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour le programme de parrainage.
class ReferralsApi {
  ReferralsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  /// Tableau de bord de parrainage de l'utilisateur (code, filleuls, crédits).
  Future<Map<String, dynamic>> me() async {
    final data = await _client.get(Endpoints.referralsMe);
    return Map<String, dynamic>.from(data as Map);
  }
}
