import 'package:hive_flutter/hive_flutter.dart';

import 'offline_models.dart';

/// Stockage local Hive : cache API, file de sync, profil session.
class OfflineStore {
  OfflineStore._();

  static final OfflineStore instance = OfflineStore._();

  static const _cacheBoxName = 'djorsit_api_cache';
  static const _queueBoxName = 'djorsit_sync_queue';
  static const _sessionBoxName = 'djorsit_session';

  Box<String>? _cache;
  Box<String>? _queue;
  Box<String>? _session;

  Future<void> init() async {
    if (_cache != null) return;
    _cache = await Hive.openBox<String>(_cacheBoxName);
    _queue = await Hive.openBox<String>(_queueBoxName);
    _session = await Hive.openBox<String>(_sessionBoxName);
  }

  Future<void> clearAll() async {
    await _cache?.clear();
    await _queue?.clear();
    await _session?.clear();
  }

  // --- Cache GET ---

  Future<CacheEntry?> readCache(String key) async {
    final raw = _cache?.get(key);
    if (raw == null) return null;
    return CacheEntry.fromJson(
      Map<String, dynamic>.from(decodeJson(raw) as Map),
    );
  }

  Future<void> writeCache(String key, dynamic data) async {
    final entry = CacheEntry(data: data, updatedAt: DateTime.now());
    await _cache?.put(key, encodeJson(entry.toJson()));
  }

  Future<void> deleteCache(String key) async {
    await _cache?.delete(key);
  }

  /// Invalide les entrées GET dont la clé contient [pathFragment].
  Future<void> invalidateCacheContaining(String pathFragment) async {
    final box = _cache;
    if (box == null) return;
    final keys = box.keys
        .where((k) => k.toString().contains(pathFragment))
        .toList();
    await box.deleteAll(keys);
  }

  // --- Profil utilisateur (session offline) ---

  Future<Map<String, dynamic>?> readUserProfile() async {
    final raw = _session?.get(CacheKeys.userProfile);
    if (raw == null) return null;
    return Map<String, dynamic>.from(decodeJson(raw) as Map);
  }

  Future<void> writeUserProfile(Map<String, dynamic> user) async {
    await _session?.put(CacheKeys.userProfile, encodeJson(user));
  }

  Future<void> clearUserProfile() async {
    await _session?.delete(CacheKeys.userProfile);
  }

  // --- File de synchronisation ---

  Future<List<SyncTask>> readQueue() async {
    final box = _queue;
    if (box == null) return [];
    return box.values
        .map((raw) => SyncTask.fromJson(
              Map<String, dynamic>.from(decodeJson(raw) as Map),
            ))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> enqueue(SyncTask task) async {
    await _queue?.put(task.id, encodeJson(task.toJson()));
  }

  Future<void> removeTask(String id) async {
    await _queue?.delete(id);
  }

  Future<void> updateTask(SyncTask task) async {
    await _queue?.put(task.id, encodeJson(task.toJson()));
  }

  Future<int> pendingCount() async {
    return _queue?.length ?? 0;
  }
}
