import 'package:video_player/video_player.dart';

/// Web/unsupported platform implementation. Offline file storage is not
/// available, but online playback can still use a network URL.
class EmergencyMediaStorage {
  EmergencyMediaStorage._();

  static final EmergencyMediaStorage instance = EmergencyMediaStorage._();

  bool get supportsOfflineDownload => false;

  Future<String?> download({
    required String id,
    required String fileUrl,
    required String sha256,
  }) async => null;

  Future<bool> exists(String path) async => false;

  Future<VideoPlayerController?> controller(String path, String sha256) async =>
      null;
}
