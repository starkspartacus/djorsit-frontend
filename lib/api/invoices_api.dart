import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les factures.
class InvoicesApi {
  InvoicesApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.invoices, query: query);

  /// Statistiques de paiement (total payé, en attente, ...).
  Future<Map<String, dynamic>> summary() async {
    final data = await _client.get(Endpoints.invoicesSummary);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.invoice(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.invoices, data: body);
    return Map<String, dynamic>.from(data as Map);
  }
}
