import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les paiements et moyens de paiement.
class PaymentsApi {
  PaymentsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.payments, query: query);

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.payment(id));
    return Map<String, dynamic>.from(data as Map);
  }

  /// Initie un paiement (Mobile Money, carte, ...).
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.payments, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> confirm(String id, {Map<String, dynamic>? body}) async {
    final data = await _client.patch(Endpoints.paymentConfirm(id), data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> fail(String id, {String? reason}) async {
    final data = await _client.patch(
      Endpoints.paymentFail(id),
      data: {if (reason != null) 'reason': reason},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  // --- Moyens de paiement enregistrés ---

  Future<List<dynamic>> methods() async {
    final data = await _client.get(Endpoints.paymentMethods);
    return List<dynamic>.from(data as List);
  }

  Future<Map<String, dynamic>> addMethod(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.paymentMethods, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteMethod(String id) =>
      _client.delete(Endpoints.paymentMethod(id));
}
