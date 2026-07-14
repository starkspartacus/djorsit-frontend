import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les adresses de l'utilisateur.
class AddressesApi {
  AddressesApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<dynamic>> list() async {
    final data = await _client.get(Endpoints.addresses);
    return List<dynamic>.from(data as List);
  }

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.address(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.addresses, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> update(
    String id,
    Map<String, dynamic> body,
  ) async {
    final data = await _client.patch(Endpoints.address(id), data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> delete(String id) => _client.delete(Endpoints.address(id));
}
