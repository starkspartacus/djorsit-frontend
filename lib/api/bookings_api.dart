import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les réservations.
class BookingsApi {
  BookingsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  /// Liste paginée. Filtres possibles via [query] (ex: {'status': 'confirmed'}).
  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.bookings, query: query);

  Future<Map<String, dynamic>> stats() async {
    final data = await _client.get(Endpoints.bookingsStats);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> byId(String id) async {
    final data = await _client.get(Endpoints.booking(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post(Endpoints.bookings, data: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateStatus(String id, String status) async {
    final data =
        await _client.patch(Endpoints.bookingStatus(id), data: {'status': status});
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> cancel(String id, {String? reason}) async {
    final data = await _client.patch(
      Endpoints.bookingCancel(id),
      data: {if (reason != null) 'reason': reason},
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
