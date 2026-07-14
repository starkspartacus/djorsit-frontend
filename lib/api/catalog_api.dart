import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour le catalogue (catégories & services).
class CatalogApi {
  CatalogApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<dynamic>> categories() async {
    final data = await _client.get(Endpoints.categories);
    return List<dynamic>.from(data as List);
  }

  Future<Map<String, dynamic>> createCategory(
    Map<String, dynamic> body,
  ) async {
    final data = await _client.post(Endpoints.categories, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateCategory(
    String id,
    Map<String, dynamic> body,
  ) async {
    final data = await _client.patch(Endpoints.category(id), data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteCategory(String id) =>
      _client.delete(Endpoints.category(id));

  Future<dynamic> services({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.services, query: query);

  Future<Map<String, dynamic>> service(String id) async {
    final data = await _client.get(Endpoints.service(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createService(
    Map<String, dynamic> body,
  ) async {
    final data = await _client.post(Endpoints.services, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateService(
    String id,
    Map<String, dynamic> body,
  ) async {
    final data = await _client.patch(Endpoints.service(id), data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteService(String id) =>
      _client.delete(Endpoints.service(id));
}
