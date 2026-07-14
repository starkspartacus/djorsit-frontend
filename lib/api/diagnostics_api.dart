import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les diagnostics (demandes avec photos).
class DiagnosticsApi {
  DiagnosticsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.diagnostics, query: query);

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.diagnostic(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.diagnostics, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> delete(String id) => _client.delete(Endpoints.diagnostic(id));
}
