import '../api/api_exception.dart';
import 'connectivity_service.dart';
import 'offline_models.dart';
import 'offline_store.dart';

/// Coordonne cache local + file de sync pour le client HTTP.
class OfflineCoordinator {
  OfflineCoordinator._();

  static final OfflineCoordinator instance = OfflineCoordinator._();

  static String _newTaskId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${DateTime.now().millisecond}';

  /// Chemins qui exigent impérativement le réseau (auth, refresh).
  static bool requiresOnline(String path) => path.contains('/auth/');

  /// Mutations éligibles à la file hors ligne.
  static bool canQueue(String path) => !requiresOnline(path);

  Future<dynamic> readGet({
    required String path,
    Map<String, dynamic>? query,
    required Future<dynamic> Function() network,
  }) async {
    final key = CacheKeys.get(path, query);
    final cached = await OfflineStore.instance.readCache(key);
    final online = await ConnectivityService.instance.checkIsOnline();

    if (!online) {
      if (cached != null) return cached.data;
      throw ApiException(
        message: 'Mode hors ligne — aucune donnée en cache pour cette section.',
        statusCode: null,
        error: 'OfflineCacheMiss',
      );
    }

    try {
      final data = await network();
      await OfflineStore.instance.writeCache(key, data);

      // Profil utilisateur : miroir session offline.
      if (path.contains('/users/me')) {
        if (data is Map) {
          await OfflineStore.instance.writeUserProfile(
            Map<String, dynamic>.from(data),
          );
        }
      }

      return data;
    } on ApiException catch (e) {
      if (cached != null && (e.isNetworkError || e.statusCode == null)) {
        return cached.data;
      }
      rethrow;
    }
  }

  Future<dynamic> writeMutation({
    required String method,
    required String path,
    Object? body,
    Map<String, dynamic>? query,
    required Future<dynamic> Function() network,
    bool syncReplay = false,
  }) async {
    if (requiresOnline(path)) {
      return network();
    }

    if (syncReplay) {
      final data = await network();
      await _invalidateAfterWrite(path);
      return data;
    }

    final online = await ConnectivityService.instance.checkIsOnline();
    if (online) {
      try {
        final data = await network();
        await _invalidateAfterWrite(path);
        return data;
      } on ApiException catch (e) {
        if (!canQueue(path) || !e.isNetworkError) rethrow;
        return _enqueue(method, path, body, query);
      }
    }

    if (!canQueue(path)) {
      throw ApiException(
        message: 'Connexion requise pour cette action.',
        statusCode: null,
        error: 'OfflineRequired',
      );
    }

    return _enqueue(method, path, body, query);
  }

  Future<dynamic> _enqueue(
    String method,
    String path,
    Object? body,
    Map<String, dynamic>? query,
  ) async {
    final id = _newTaskId();
    final mapBody = body is Map
        ? Map<String, dynamic>.from(body)
        : body != null
            ? {'value': body}
            : null;

    final task = SyncTask(
      id: id,
      method: method,
      path: path,
      body: mapBody,
      query: query,
      createdAt: DateTime.now(),
      label: path,
    );

    await OfflineStore.instance.enqueue(task);
    await _applyOptimisticCache(method, path, mapBody);

    return OfflineQueuedResponse(
      taskId: id,
      path: path,
      payload: _optimisticPayload(path, mapBody, id),
    ).toMap();
  }

  Future<void> _invalidateAfterWrite(String path) async {
    if (path.contains('/bookings')) {
      await OfflineStore.instance.invalidateCacheContaining('/bookings');
    } else if (path.contains('/notifications')) {
      await OfflineStore.instance.invalidateCacheContaining('/notifications');
    } else if (path.contains('/quotes')) {
      await OfflineStore.instance.invalidateCacheContaining('/quotes');
    } else if (path.contains('/invoices')) {
      await OfflineStore.instance.invalidateCacheContaining('/invoices');
    } else if (path.contains('/interventions')) {
      await OfflineStore.instance.invalidateCacheContaining('/interventions');
    } else if (path.contains('/diagnostics')) {
      await OfflineStore.instance.invalidateCacheContaining('/diagnostics');
    } else if (path.contains('/payments')) {
      await OfflineStore.instance.invalidateCacheContaining('/payments');
    }
  }

  Future<void> _applyOptimisticCache(
    String method,
    String path,
    Map<String, dynamic>? body,
  ) async {
    if (method != 'POST') return;

    // Ajoute une réservation locale optimiste à la liste cache bookings.
    if (path == '/bookings' && body != null) {
      final key = CacheKeys.get('/bookings', {'limit': 20});
      final cached = await OfflineStore.instance.readCache(key);
      final optimistic = {
        ...body,
        'id': 'local_${DateTime.now().millisecondsSinceEpoch}',
        'reference': 'LOCAL-${DateTime.now().millisecondsSinceEpoch}',
        'status': 'pending',
        '__offlineQueued': true,
      };

      if (cached?.data is Map && (cached!.data as Map).containsKey('items')) {
        final map = Map<String, dynamic>.from(cached.data as Map);
        final items = List<dynamic>.from(map['items'] as List? ?? []);
        items.insert(0, optimistic);
        map['items'] = items;
        await OfflineStore.instance.writeCache(key, map);
      } else if (cached?.data is List) {
        final items = List<dynamic>.from(cached!.data as List);
        items.insert(0, optimistic);
        await OfflineStore.instance.writeCache(key, items);
      } else {
        await OfflineStore.instance.writeCache(key, {
          'items': [optimistic],
          'meta': {'total': 1, 'page': 1, 'limit': 20},
        });
      }
    }
  }

  Map<String, dynamic>? _optimisticPayload(
    String path,
    Map<String, dynamic>? body,
    String taskId,
  ) {
    if (path.contains('/bookings')) {
      return {
        'id': 'local_$taskId',
        'reference': 'LOCAL-$taskId',
        'status': 'pending',
        'serviceName': body?['serviceName'] ?? 'Réservation',
        'scheduledAt': body?['scheduledAt'],
        'totalAmount': body?['basePrice'] ?? 0,
      };
    }
    if (path.contains('/diagnostics')) {
      return {
        'id': 'local_$taskId',
        'objectType': body?['objectType'],
        'material': body?['material'],
        'description': body?['description'],
      };
    }
    if (path.contains('/payments')) {
      return {
        'id': 'local_$taskId',
        'reference': 'PAY-LOCAL-$taskId',
        'status': 'pending',
        'amount': body?['amount'],
      };
    }
    return null;
  }
}
