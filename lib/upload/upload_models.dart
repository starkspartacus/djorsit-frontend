/// Routes UploadThing disponibles côté backend DjorsiT.
enum UploadRoute {
  diagnosticMedia('diagnosticMedia'),
  userAvatar('userAvatar'),
  interventionMedia('interventionMedia');

  const UploadRoute(this.slug);
  final String slug;
}

/// Fichier local prêt à être envoyé via UploadThing.
class LocalMediaFile {
  const LocalMediaFile({
    required this.path,
    required this.name,
    required this.mimeType,
    required this.size,
    required this.lastModified,
    required this.isVideo,
  });

  final String path;
  final String name;
  final String mimeType;
  final int size;
  final DateTime lastModified;
  final bool isVideo;
}

/// URL présignée renvoyée par le backend UploadThing.
class PresignedUploadTarget {
  const PresignedUploadTarget({
    required this.url,
    required this.key,
    this.customId,
  });

  factory PresignedUploadTarget.fromJson(Map<String, dynamic> json) =>
      PresignedUploadTarget(
        url: json['url'] as String,
        key: json['key'] as String,
        customId: json['customId'] as String?,
      );

  final String url;
  final String key;
  final String? customId;
}

/// Résultat d'un upload terminé.
class UploadedMediaResult {
  const UploadedMediaResult({
    required this.url,
    required this.key,
    required this.name,
    required this.size,
    required this.type,
    this.serverData,
  });

  factory UploadedMediaResult.fromJson(
    Map<String, dynamic> json, {
    required LocalMediaFile source,
  }) {
    final serverData = json['serverData'];
    return UploadedMediaResult(
      url: (json['ufsUrl'] ?? json['url']) as String,
      key: (json['key'] ?? source.name) as String,
      name: (json['name'] ?? source.name) as String,
      size: (json['size'] as num?)?.toInt() ?? source.size,
      type: (json['type'] ?? source.mimeType) as String,
      serverData: serverData is Map
          ? Map<String, dynamic>.from(serverData)
          : null,
    );
  }

  final String url;
  final String key;
  final String name;
  final int size;
  final String type;
  final Map<String, dynamic>? serverData;
}

/// Erreur métier upload (UploadThing ou validation locale).
class UploadException implements Exception {
  UploadException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => message;
}
