import 'package:flutter/foundation.dart';

import '../api/api_exception.dart';
import '../api/axios_instance.dart';
import 'connectivity_service.dart';
import 'offline_models.dart';
import 'offline_store.dart';

/// Rejoue la file de synchronisation quand le réseau revient.
class SyncEngine {
  SyncEngine._();

  static final SyncEngine instance = SyncEngine._();

  bool _flushing = false;

  /// Appelé après une sync réussie pour rafraîchir l'UI (invalidation providers).
  VoidCallback? onSyncCompleted;

  Future<int> flush() async {
    if (_flushing) return 0;
    if (!await ConnectivityService.instance.checkIsOnline()) return 0;

    _flushing = true;
    var synced = 0;

    try {
      final tasks = await OfflineStore.instance.readQueue();
      final client = ApiClient.instance;

      for (final task in tasks) {
        try {
          await _replay(client, task);
          await OfflineStore.instance.removeTask(task.id);
          await OfflineStore.instance.invalidateCacheContaining(
            _cacheFragment(task.path),
          );
          synced++;
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[Sync] Échec ${task.path}: $e');
          }
          await OfflineStore.instance.updateTask(
            task.copyWith(retryCount: task.retryCount + 1),
          );
          if (task.retryCount >= 5) {
            // Abandon après 5 tentatives pour éviter une file bloquée.
            await OfflineStore.instance.removeTask(task.id);
          }
        }
      }

      if (synced > 0) {
        onSyncCompleted?.call();
      }
    } finally {
      _flushing = false;
    }

    return synced;
  }

  String _cacheFragment(String path) {
    final parts = path.split('/');
    return parts.length > 1 ? '/${parts[1]}' : path;
  }

  Future<dynamic> _replay(ApiClient client, SyncTask task) {
    const extra = {'__syncReplay': true};
    switch (task.method) {
      case 'POST':
        return client.post(
          task.path,
          data: task.body,
          query: task.query,
          extra: extra,
        );
      case 'PATCH':
        return client.patch(
          task.path,
          data: task.body,
          query: task.query,
          extra: extra,
        );
      case 'PUT':
        return client.put(
          task.path,
          data: task.body,
          query: task.query,
          extra: extra,
        );
      case 'DELETE':
        return client.delete(
          task.path,
          data: task.body,
          query: task.query,
          extra: extra,
        );
      default:
        throw ApiException(message: 'Méthode sync non supportée: ${task.method}');
    }
  }
}
