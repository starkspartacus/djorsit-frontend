/// Configuration centrale de l'API backend (Djorsit / NestJS).
///
/// Les valeurs peuvent être surchargées au build via `--dart-define` :
///   flutter run --dart-define=API_HOST=192.168.1.10 --dart-define=API_PORT=7777
///
/// Notes réseau :
///  - Émulateur Android : l'hôte de la machine de dev est `10.0.2.2`.
///  - Simulateur iOS / Web / Desktop : utiliser `localhost`.
///  - Appareil physique : utiliser l'IP LAN de la machine (ex: 192.168.x.x).
class ApiConfig {
  ApiConfig._();

  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '10.0.2.2',
  );

  static const int port = int.fromEnvironment(
    'API_PORT',
    defaultValue: 7777,
  );

  static const String apiPrefix = 'api';
  static const String apiVersion = 'v1';

  /// URL de base complète : http://host:port/api/v1
  static String get baseUrl => 'http://$host:$port/$apiPrefix/$apiVersion';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
