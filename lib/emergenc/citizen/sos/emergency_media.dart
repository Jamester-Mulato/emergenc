import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'emergency_media_storage_stub.dart'
    if (dart.library.io) 'emergency_media_storage_io.dart';

class EmergencyMedia {
  const EmergencyMedia({
    required this.id,
    required this.title,
    required this.category,
    required this.organization,
    required this.sourceUrl,
    required this.fileUrl,
    this.description = '',
    this.language = 'en',
    this.duration = '',
    this.licensingPermission = '',
    this.sha256 = '',
    this.offlineAllowed = false,
    this.reviewedAt,
  });

  final String id;
  final String title;
  final String category;
  final String organization;
  final String sourceUrl;
  final String fileUrl;
  final String description;
  final String language;
  final String duration;
  final String licensingPermission;
  final String sha256;
  final bool offlineAllowed;
  final DateTime? reviewedAt;
}

class EmergencyMediaRepository {
  EmergencyMediaRepository._();

  static const _baseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static Future<List<EmergencyMedia>> load() async {
    if (_baseUrl.isEmpty || _anonKey.isEmpty) return const [];
    try {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/rest/v1/public_media_resources?select=*&order=title.asc',
            ),
            headers: {
              'apikey': _anonKey,
              'Authorization': 'Bearer $_anonKey',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return const [];
      final rows = jsonDecode(response.body);
      if (rows is! List) return const [];
      return [
        for (final row in rows)
          if (row is Map)
            EmergencyMedia(
              id: '${row['media_id'] ?? ''}',
              title: '${row['title'] ?? 'Untitled media'}',
              category: '${row['emergency_category'] ?? ''}',
              organization: '${row['original_source'] ?? ''}',
              sourceUrl: '${row['source_url'] ?? ''}',
              fileUrl: '${row['file_location'] ?? ''}',
              description: '${row['description'] ?? ''}',
              language: '${row['language'] ?? 'en'}',
              duration: '${row['duration'] ?? ''}',
              licensingPermission: '${row['licensing_permission'] ?? ''}',
              sha256: '${row['sha256'] ?? ''}',
              offlineAllowed: row['offline_allowed'] == true,
              reviewedAt: DateTime.tryParse('${row['reviewed_at'] ?? ''}'),
            ),
      ];
    } catch (_) {
      return const [];
    }
  }
}

class MediaDownloadStatus {
  const MediaDownloadStatus({
    required this.downloaded,
    this.path,
    this.available = true,
  });

  final bool downloaded;
  final String? path;
  final bool available;
}

class EmergencyMediaStore {
  EmergencyMediaStore._();

  static const _prefix = 'emergenc.emergency.media.path.';

  static Future<MediaDownloadStatus> status(EmergencyMedia media) async {
    if (!media.offlineAllowed) {
      return const MediaDownloadStatus(downloaded: false, available: false);
    }
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('$_prefix${media.id}');
    if (path == null) {
      return const MediaDownloadStatus(downloaded: false);
    }
    final exists = await EmergencyMediaStorage.instance.exists(path);
    return MediaDownloadStatus(downloaded: exists, path: exists ? path : null);
  }

  static Future<String?> download(EmergencyMedia media) async {
    if (!media.offlineAllowed || media.fileUrl.trim().isEmpty) {
      throw StateError('This media is not cleared for offline download.');
    }
    final path = await EmergencyMediaStorage.instance.download(
      id: media.id,
      fileUrl: media.fileUrl,
      sha256: media.sha256,
    );
    if (path == null) {
      throw StateError('Offline storage is not available on this platform.');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix${media.id}', path);
    return path;
  }

  static Future<String?> localPath(EmergencyMedia media) async {
    final current = await status(media);
    return current.path;
  }

  static Future<VideoPlayerController?> controller(
    EmergencyMedia media,
  ) async {
    final path = await localPath(media);
    if (path != null) {
      return EmergencyMediaStorage.instance.controller(path);
    }
    if (media.fileUrl.trim().isEmpty) return null;
    final uri = Uri.tryParse(media.fileUrl);
    if (uri == null || !uri.hasScheme) return null;
    final controller = VideoPlayerController.networkUrl(uri);
    await controller.initialize();
    return controller;
  }
}

/// Keeps the public media catalogue loaded for the SOS section.
class EmergencyMediaLibrary {
  EmergencyMediaLibrary._();

  static List<EmergencyMedia> _items = const [];
  static bool _loaded = false;

  static List<EmergencyMedia> get items => _items;
  static bool get loaded => _loaded;

  static Future<void> load() async {
    _items = await EmergencyMediaRepository.load();
    _loaded = true;
  }
}

/// A simple visual placeholder used when no approved illustration/video exists.
class EmergencyVisual extends StatelessWidget {
  const EmergencyVisual({
    super.key,
    required this.icon,
    required this.color,
    required this.soft,
    required this.caption,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: .35)),
            ),
            child: Icon(icon, size: 34, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 11,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
