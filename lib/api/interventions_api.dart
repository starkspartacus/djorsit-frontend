import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour le suivi des interventions.
class InterventionsApi {
  InterventionsApi([ApiClient? client])
      : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.interventions, query: query);

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.intervention(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.interventions, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateStatus(String id, String status) async {
    final data = await _client.patch(
      Endpoints.interventionStatus(id),
      data: {'status': status},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Met à jour la position GPS du professionnel (suivi temps réel).
  Future<Map<String, dynamic>> updateLocation(
    String id, {
    required double latitude,
    required double longitude,
  }) async {
    final data = await _client.patch(
      Endpoints.interventionLocation(id),
      data: {'latitude': latitude, 'longitude': longitude},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Ajoute des URLs média (UploadThing) à une intervention.
  Future<Map<String, dynamic>> addMedia(
    String id,
    List<String> mediaUrls,
  ) async {
    final data = await _client.patch(
      Endpoints.interventionMedia(id),
      data: {'mediaUrls': mediaUrls},
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
