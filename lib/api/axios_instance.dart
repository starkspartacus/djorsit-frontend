import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'endpoints.dart';
import 'token_storage.dart';
import '../offline/offline_coordinator.dart';

/// Client HTTP centralisé de l'application (équivalent d'un « axiosInstance »).
///
/// Point d'entrée unique pour tous les appels réseau. Il gère :
///  - la configuration de base (URL, timeouts, en-têtes) ;
///  - l'injection automatique du jeton d'accès (`Authorization: Bearer`) ;
///  - le rafraîchissement automatique du jeton sur réponse 401 (une seule fois,
///    avec mise en file des requêtes concurrentes) ;
///  - le déballage de l'enveloppe standard `{ success, data, ... }` ;
///  - la normalisation des erreurs en [ApiException].
///
/// Usage dans les modules API :
///   final data = await ApiClient.instance.get(Endpoints.me);
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {'Accept': 'application/json'},
        contentType: Headers.jsonContentType,
      ),
    );

    // Dio dédié au refresh (sans intercepteurs) pour éviter toute récursion.
    _tokenDio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {'Accept': 'application/json'},
        contentType: Headers.jsonContentType,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
          logPrint: (o) => debugPrint('[API] $o'),
        ),
      );
    }
  }

  /// Instance partagée dans toute l'application.
  static final ApiClient instance = ApiClient._internal();

  late final Dio _dio;
  late final Dio _tokenDio;

  final TokenStorage _tokens = TokenStorage.instance;

  /// Verrou pour ne rafraîchir le jeton qu'une seule fois à la fois.
  Completer<bool>? _refreshLock;

  /// Callback optionnel déclenché quand la session devient invalide
  /// (refresh échoué). Permet à l'UI de rediriger vers l'écran de connexion.
  void Function()? onSessionExpired;

  Dio get dio => _dio;

  // --------------------------------------------------------------------------
  // Intercepteurs
  // --------------------------------------------------------------------------

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final request = err.requestOptions;
    final isAuthCall = request.path.contains('/auth/');
    final alreadyRetried = request.extra['__retried'] == true;

    if (response?.statusCode == 401 && !isAuthCall && !alreadyRetried) {
      final refreshed = await _refreshTokens();
      if (refreshed) {
        final token = await _tokens.accessToken;
        request.headers['Authorization'] = 'Bearer $token';
        request.extra['__retried'] = true;
        try {
          final cloned = await _dio.fetch<dynamic>(request);
          return handler.resolve(cloned);
        } on DioException catch (e) {
          return handler.next(e);
        }
      } else {
        await _tokens.clear();
        onSessionExpired?.call();
      }
    }

    handler.next(err);
  }

  /// Rafraîchit la paire de jetons. Retourne `true` si succès.
  /// Les appels concurrents partagent le même résultat via [_refreshLock].
  Future<bool> _refreshTokens() async {
    if (_refreshLock != null) return _refreshLock!.future;

    final lock = Completer<bool>();
    _refreshLock = lock;

    try {
      final refreshToken = await _tokens.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        lock.complete(false);
      } else {
        final res = await _tokenDio.post<dynamic>(
          Endpoints.refresh,
          data: {'refreshToken': refreshToken},
        );
        final data = _extractData(res.data);
        if (data is Map &&
            data['accessToken'] is String &&
            data['refreshToken'] is String) {
          await _tokens.saveTokens(
            accessToken: data['accessToken'] as String,
            refreshToken: data['refreshToken'] as String,
          );
          lock.complete(true);
        } else {
          lock.complete(false);
        }
      }
    } catch (_) {
      lock.complete(false);
    } finally {
      _refreshLock = null;
    }

    return lock.future;
  }

  // --------------------------------------------------------------------------
  // Verbes HTTP (retournent le champ `data` déjà déballé)
  // --------------------------------------------------------------------------

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      OfflineCoordinator.instance.readGet(
        path: path,
        query: query,
        network: () => _send(() => _dio.get<dynamic>(path, queryParameters: query)),
      );

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, dynamic>? extra,
  }) =>
      OfflineCoordinator.instance.writeMutation(
        method: 'POST',
        path: path,
        body: data,
        query: query,
        syncReplay: extra?['__syncReplay'] == true,
        network: () => _send(
          () => _dio.post<dynamic>(
            path,
            data: data,
            queryParameters: query,
            options: Options(extra: extra),
          ),
        ),
      );

  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, dynamic>? extra,
  }) =>
      OfflineCoordinator.instance.writeMutation(
        method: 'PATCH',
        path: path,
        body: data,
        query: query,
        syncReplay: extra?['__syncReplay'] == true,
        network: () => _send(
          () => _dio.patch<dynamic>(
            path,
            data: data,
            queryParameters: query,
            options: Options(extra: extra),
          ),
        ),
      );

  Future<dynamic> put(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, dynamic>? extra,
  }) =>
      OfflineCoordinator.instance.writeMutation(
        method: 'PUT',
        path: path,
        body: data,
        query: query,
        syncReplay: extra?['__syncReplay'] == true,
        network: () => _send(
          () => _dio.put<dynamic>(
            path,
            data: data,
            queryParameters: query,
            options: Options(extra: extra),
          ),
        ),
      );

  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, dynamic>? extra,
  }) =>
      OfflineCoordinator.instance.writeMutation(
        method: 'DELETE',
        path: path,
        body: data,
        query: query,
        syncReplay: extra?['__syncReplay'] == true,
        network: () => _send(
          () => _dio.delete<dynamic>(
            path,
            data: data,
            queryParameters: query,
            options: Options(extra: extra),
          ),
        ),
      );

  // --------------------------------------------------------------------------
  // Helpers internes
  // --------------------------------------------------------------------------

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      return _extractData(res.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// Déballe l'enveloppe standard `{ success, data, ... }`.
  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }

  ApiException _toApiException(DioException e) {
    final res = e.response;
    final data = res?.data;

    if (data is Map) {
      final msg = data['message'];
      final message = msg is List
          ? msg.map((e) => e.toString()).join('\n')
          : (msg?.toString() ?? _defaultMessage(e));
      return ApiException(
        message: message,
        statusCode: res?.statusCode,
        error: data['error']?.toString(),
        raw: data,
      );
    }

    return ApiException(
      message: _defaultMessage(e),
      statusCode: res?.statusCode,
    );
  }

  String _defaultMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Délai d\'attente dépassé. Vérifiez votre connexion et réessayez.';
      case DioExceptionType.connectionError:
        return 'Impossible de joindre le serveur. Vérifiez votre connexion.';
      case DioExceptionType.badCertificate:
        return 'Certificat de sécurité invalide.';
      case DioExceptionType.cancel:
        return 'Requête annulée.';
      case DioExceptionType.badResponse:
        return 'Le serveur a renvoyé une réponse inattendue.';
      default:
        return 'Une erreur réseau est survenue. Réessayez.';
    }
  }
}
