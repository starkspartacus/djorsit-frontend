import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les avis clients.
class ReviewsApi {
  ReviewsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.reviews, query: query);

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.reviews, data: body);
    return Map<String, dynamic>.from(data as Map);
  }
}
