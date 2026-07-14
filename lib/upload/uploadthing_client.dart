import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../api/api_config.dart';
import '../api/endpoints.dart';
import '../api/token_storage.dart';
import 'upload_models.dart';

/// Client Flutter pour le protocole [UploadThing](https://docs.uploadthing.com/).
///
/// 1. POST `/uploadthing?actionType=upload&slug=...` → URLs présignées
/// 2. PUT multipart vers le stockage UploadThing
class UploadThingClient {
  UploadThingClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(minutes: 5),
                sendTimeout: const Duration(minutes: 5),
              ),
            );

  static const _sdkVersion = '7.7.4';

  final Dio _dio;

  /// Transforme un [XFile] en [LocalMediaFile].
  Future<LocalMediaFile> fromXFile(XFile file) async {
    final ioFile = File(file.path);
    final stat = await ioFile.stat();
    final mime = file.mimeType ?? _guessMimeType(file.name);
    return LocalMediaFile(
      path: file.path,
      name: file.name.isNotEmpty ? file.name : p.basename(file.path),
      mimeType: mime,
      size: stat.size,
      lastModified: stat.modified,
      isVideo: mime.startsWith('video/'),
    );
  }

  /// Upload un ou plusieurs fichiers vers une route UploadThing.
  Future<List<UploadedMediaResult>> uploadFiles({
    required UploadRoute route,
    required List<LocalMediaFile> files,
    void Function(int index, double progress)? onFileProgress,
  }) async {
    if (files.isEmpty) {
      throw UploadException('Aucun fichier sélectionné.');
    }

    final token = await TokenStorage.instance.accessToken;
    if (token == null || token.isEmpty) {
      throw UploadException('Connectez-vous pour envoyer des médias.');
    }

    final trace = _traceHeaders();
    final presigned = await _requestPresignedUrls(
      route: route,
      files: files,
      token: token,
      trace: trace,
    );

    if (presigned.length != files.length) {
      throw UploadException('Réponse upload incomplète du serveur.');
    }

    final results = <UploadedMediaResult>[];
    for (var i = 0; i < files.length; i++) {
      onFileProgress?.call(i, 0);
      final uploaded = await _uploadToStorage(
        file: files[i],
        target: presigned[i],
        trace: trace,
        onProgress: (p) => onFileProgress?.call(i, p),
      );
      results.add(uploaded);
    }
    return results;
  }

  Future<List<PresignedUploadTarget>> _requestPresignedUrls({
    required UploadRoute route,
    required List<LocalMediaFile> files,
    required String token,
    required Map<String, String> trace,
  }) async {
    final url =
        '${ApiConfig.baseUrl}${Endpoints.uploadthing}?actionType=upload&slug=${route.slug}';

    try {
      final response = await _dio.post<dynamic>(
        url,
        data: {
          'input': null,
          'files': files
              .map(
                (f) => {
                  'name': f.name,
                  'size': f.size,
                  'type': f.mimeType,
                  'lastModified': f.lastModified.millisecondsSinceEpoch,
                },
              )
              .toList(),
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'x-uploadthing-package': 'djorsit/flutter',
            'x-uploadthing-version': _sdkVersion,
            ...trace,
          },
        ),
      );

      final data = response.data;
      if (data is Map && data['error'] != null) {
        throw UploadException(data['error'].toString());
      }

      final list = _asList(data);
      return list
          .map((e) => PresignedUploadTarget.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    } on DioException catch (e) {
      throw _mapDioError(e, 'Impossible de préparer l’upload.');
    }
  }

  Future<UploadedMediaResult> _uploadToStorage({
    required LocalMediaFile file,
    required PresignedUploadTarget target,
    required Map<String, String> trace,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.name,
          contentType: DioMediaType.parse(file.mimeType),
        ),
      });

      final response = await _dio.put<dynamic>(
        target.url,
        data: formData,
        options: Options(
          headers: {
            'Range': 'bytes=0-',
            'x-uploadthing-version': _sdkVersion,
            ...trace,
          },
          validateStatus: (code) => code != null && code >= 200 && code < 300,
        ),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );

      final data = response.data;
      if (data is Map) {
        if (data['error'] != null) {
          throw UploadException(data['error'].toString());
        }
        return UploadedMediaResult.fromJson(
          Map<String, dynamic>.from(data),
          source: file,
        );
      }

      // Fallback si la réponse est minimale.
      return UploadedMediaResult(
        url: target.url,
        key: target.key,
        name: file.name,
        size: file.size,
        type: file.mimeType,
      );
    } on DioException catch (e) {
      throw _mapDioError(e, 'Échec de l’envoi du fichier ${file.name}.');
    }
  }

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      if (data['data'] is List) return data['data'] as List;
      if (data['data'] is Map && (data['data'] as Map)['items'] is List) {
        return (data['data'] as Map)['items'] as List;
      }
    }
    throw UploadException('Format de réponse upload inattendu.');
  }

  UploadException _mapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final body = e.response?.data;
    if (body is Map) {
      final msg = body['message'] ?? body['error'];
      if (msg != null) {
        return UploadException(msg.toString(), statusCode: status, cause: e);
      }
    }
    return UploadException(fallback, statusCode: status, cause: e);
  }

  Map<String, String> _traceHeaders() {
    final traceId = _randomHex(32);
    final spanId = _randomHex(16);
    return {
      'b3': '$traceId-$spanId-01',
      'traceparent': '00-$traceId-$spanId-01',
    };
  }

  String _randomHex(int length) {
    const chars = 'abcdef0123456789';
    final rand = Random.secure();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)])
        .join();
  }

  String _guessMimeType(String name) {
    switch (p.extension(name).toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.heic':
        return 'image/heic';
      case '.mp4':
        return 'video/mp4';
      case '.mov':
        return 'video/quicktime';
      case '.webm':
        return 'video/webm';
      default:
        return 'application/octet-stream';
    }
  }
}
