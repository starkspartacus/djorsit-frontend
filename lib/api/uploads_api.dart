import 'axios_instance.dart';
import 'endpoints.dart';

/// Appels REST complémentaires aux uploads UploadThing.
class UploadsApi {
  UploadsApi([ApiClient? client]) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  /// Limites et slugs disponibles pour le client mobile.
  Future<Map<String, dynamic>> config() async {
    final data = await _client.get(Endpoints.uploadsConfig);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteFile(String fileKey) =>
      _client.delete(Endpoints.uploadFile(fileKey));
}
