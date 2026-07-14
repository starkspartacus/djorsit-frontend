import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les devis (avec négociation).
class QuotesApi {
  QuotesApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.quotes, query: query);

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.quote(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.quotes, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// Proposer une contre-offre / message de négociation.
  Future<Map<String, dynamic>> negotiate(
    String id,
    Map<String, dynamic> body,
  ) async {
    final data = await _client.post(Endpoints.quoteNegotiate(id), data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> accept(String id) async {
    final data = await _client.patch(Endpoints.quoteAccept(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> reject(String id, {String? reason}) async {
    final data = await _client.patch(
      Endpoints.quoteReject(id),
      data: {if (reason != null) 'reason': reason},
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
