import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

/// Mobile/desktop implementation. Downloads are written to the application
/// documents directory so clearing the temporary cache does not remove them.
class EmergencyMediaStorage {
  EmergencyMediaStorage._();

  static final EmergencyMediaStorage instance = EmergencyMediaStorage._();

  bool get supportsOfflineDownload => true;

  Future<String?> download({
    required String id,
    required String fileUrl,
    required String sha256,
  }) async {
    final uri = Uri.tryParse(fileUrl);
    if (uri == null || !uri.hasScheme) return null;
    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) return null;
    if (sha256.trim().isNotEmpty) {
      final digest = crypto.sha256.convert(response.bodyBytes).toString();
      if (digest.toLowerCase() != sha256.trim().toLowerCase()) {
        return null;
      }
    }
    final directory = Directory(
      '${(await getApplicationDocumentsDirectory()).path}/emergency_media',
    );
    if (!await directory.exists()) await directory.create(recursive: true);
    final extension = uri.path.toLowerCase().endsWith('.webm') ? 'webm' : 'mp4';
    final file = File('${directory.path}/$id.$extension');
    await file.writeAsBytes(response.bodyBytes, flush: true);
    return file.path;
  }

  Future<bool> exists(String path) => File(path).exists();

  Future<VideoPlayerController?> controller(String path, String sha256) async {
    final file = File(path);
    if (!await file.exists()) return null;
    if (sha256.trim().isNotEmpty) {
      final digest = crypto.sha256.convert(await file.readAsBytes()).toString();
      if (digest.toLowerCase() != sha256.trim().toLowerCase()) {
        return null;
      }
    }
    final controller = VideoPlayerController.file(file);
    await controller.initialize();
    return controller;
  }
}
