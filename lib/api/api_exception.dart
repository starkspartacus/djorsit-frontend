/// Exception normalisée pour toutes les erreurs de l'API.
///
/// Le backend renvoie les erreurs sous la forme :
/// `{ success: false, statusCode, error, message, path, timestamp }`
/// où `message` peut être une chaîne ou une liste de chaînes (validation).
class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.error,
    this.raw,
  });

  /// Message lisible destiné à l'utilisateur.
  final String message;

  /// Code HTTP (null si erreur réseau / timeout).
  final int? statusCode;

  /// Code d'erreur technique renvoyé par le backend (ex: "ValidationError").
  final String? error;

  /// Corps brut de la réponse d'erreur, si disponible.
  final dynamic raw;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidation => statusCode == 400;

  /// true si l'erreur est réseau (pas de réponse serveur).
  bool get isNetworkError => statusCode == null;

  @override
  String toString() => 'ApiException($statusCode, $error): $message';
}
