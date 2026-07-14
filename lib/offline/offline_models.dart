import 'dart:convert';

/// Clés de cache normalisées pour les requêtes GET.
class CacheKeys {
  CacheKeys._();

  static String get(String path, [Map<String, dynamic>? query]) {
    if (query == null || query.isEmpty) return 'GET:$path';
    final entries = query.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final qs = entries.map((e) => '${e.key}=${e.value}').join('&');
    return 'GET:$path?$qs';
  }

  static const userProfile = 'session:user_profile';
  static const pendingSyncCount = 'meta:pending_sync_count';
}

/// Entrée de cache API sérialisable.
class CacheEntry {
  CacheEntry({required this.data, required this.updatedAt});

  final dynamic data;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'data': data,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) => CacheEntry(
        data: json['data'],
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

/// Tâche de synchronisation en attente (mutation hors ligne).
class SyncTask {
  SyncTask({
    required this.id,
    required this.method,
    required this.path,
    this.body,
    this.query,
    required this.createdAt,
    this.retryCount = 0,
    this.label,
  });

  final String id;
  final String method;
  final String path;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? query;
  final DateTime createdAt;
  final int retryCount;
  final String? label;

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'path': path,
        if (body != null) 'body': body,
        if (query != null) 'query': query,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
        if (label != null) 'label': label,
      };

  factory SyncTask.fromJson(Map<String, dynamic> json) => SyncTask(
        id: json['id'] as String,
        method: json['method'] as String,
        path: json['path'] as String,
        body: json['body'] != null
            ? Map<String, dynamic>.from(json['body'] as Map)
            : null,
        query: json['query'] != null
            ? Map<String, dynamic>.from(json['query'] as Map)
            : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
        retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
        label: json['label'] as String?,
      );

  SyncTask copyWith({int? retryCount}) => SyncTask(
        id: id,
        method: method,
        path: path,
        body: body,
        query: query,
        createdAt: createdAt,
        retryCount: retryCount ?? this.retryCount,
        label: label,
      );
}

/// Réponse renvoyée quand une mutation est mise en file hors ligne.
class OfflineQueuedResponse {
  OfflineQueuedResponse({
    required this.taskId,
    required this.path,
    this.payload,
  });

  final String taskId;
  final String path;
  final Map<String, dynamic>? payload;

  Map<String, dynamic> toMap() => {
        '__offlineQueued': true,
        '__taskId': taskId,
        '__path': path,
        if (payload != null) ...payload!,
      };
}

bool isOfflineQueuedResponse(dynamic data) =>
    data is Map && data['__offlineQueued'] == true;

String offlineQueuedMessage(String path) {
  if (path.contains('/bookings')) {
    return 'Réservation enregistrée localement. Synchronisation dès la reconnexion.';
  }
  if (path.contains('/diagnostics')) {
    return 'Diagnostic enregistré localement. Synchronisation dès la reconnexion.';
  }
  if (path.contains('/payments')) {
    return 'Paiement en attente de synchronisation.';
  }
  return 'Action enregistrée. Synchronisation dès la reconnexion.';
}

String encodeJson(dynamic value) => jsonEncode(value);

dynamic decodeJson(String raw) => jsonDecode(raw);
