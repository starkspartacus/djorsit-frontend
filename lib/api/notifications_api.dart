import 'axios_instance.dart';
import 'endpoints.dart';

/// Logique d'appel API pour les notifications.
class NotificationsApi {
  NotificationsApi([ApiClient? client])
      : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<dynamic> list({Map<String, dynamic>? query}) =>
      _client.get(Endpoints.notifications, query: query);

  Future<int> unreadCount() async {
    final data = await _client.get(Endpoints.notificationsUnreadCount);
    if (data is Map && data['count'] != null) {
      return (data['count'] as num).toInt();
    }
    if (data is num) return data.toInt();
    return 0;
  }

  Future<void> markAllAsRead() =>
      _client.patch(Endpoints.notificationsReadAll);

  Future<void> markAsRead(String id) =>
      _client.patch(Endpoints.notificationRead(id));

  Future<void> delete(String id) =>
      _client.delete(Endpoints.notification(id));
}
