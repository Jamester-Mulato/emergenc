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
    this.mediaType = 'video',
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
  final String mediaType;

  bool get isPlayableVideo =>
      mediaType == 'video' &&
      fileUrl.trim().isNotEmpty &&
      sourceUrl.trim().isNotEmpty &&
      organization.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'organization': organization,
    'sourceUrl': sourceUrl,
    'fileUrl': fileUrl,
    'description': description,
    'language': language,
    'duration': duration,
    'licensingPermission': licensingPermission,
    'sha256': sha256,
    'offlineAllowed': offlineAllowed,
    'reviewedAt': reviewedAt?.toIso8601String(),
    'mediaType': mediaType,
  };

  factory EmergencyMedia.fromJson(Map<String, dynamic> json) => EmergencyMedia(
    id: '${json['id'] ?? ''}',
    title: '${json['title'] ?? ''}',
    category: '${json['category'] ?? ''}',
    organization: '${json['organization'] ?? ''}',
    sourceUrl: '${json['sourceUrl'] ?? ''}',
    fileUrl: '${json['fileUrl'] ?? ''}',
    description: '${json['description'] ?? ''}',
    language: '${json['language'] ?? 'en'}',
    duration: '${json['duration'] ?? ''}',
    licensingPermission: '${json['licensingPermission'] ?? ''}',
    sha256: '${json['sha256'] ?? ''}',
    offlineAllowed: json['offlineAllowed'] == true,
    reviewedAt: DateTime.tryParse('${json['reviewedAt'] ?? ''}'),
    mediaType: '${json['mediaType'] ?? 'video'}',
  );
}

class EmergencyMediaRepository {
  EmergencyMediaRepository._();

  static const _baseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static bool lastFailed = false;

  static Future<List<EmergencyMedia>> load() async {
    lastFailed = false;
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
      if (response.statusCode != 200) {
        lastFailed = true;
        return const [];
      }
      final rows = jsonDecode(response.body);
      if (rows is! List) {
        lastFailed = true;
        return const [];
      }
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
              mediaType: '${row['media_type'] ?? 'video'}',
            ),
      ].where((media) => media.isPlayableVideo).toList(growable: false);
    } catch (_) {
      lastFailed = true;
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
  static final _shaPattern = RegExp(r'^[0-9a-f]{64}$');

  static bool get supportsOfflineDownload =>
      EmergencyMediaStorage.instance.supportsOfflineDownload;

  static Future<MediaDownloadStatus> status(EmergencyMedia media) async {
    if (!media.offlineAllowed || !supportsOfflineDownload) {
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
    if (!supportsOfflineDownload) {
      throw StateError('Offline download is not available on this platform.');
    }
    if (!_shaPattern.hasMatch(media.sha256)) {
      throw StateError('This media has no valid integrity checksum.');
    }
    final path = await EmergencyMediaStorage.instance.download(
      id: media.id,
      fileUrl: media.fileUrl,
      sha256: media.sha256,
    );
    if (path == null) {
      throw StateError(
        'The download failed or did not match its integrity checksum.',
      );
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
      return EmergencyMediaStorage.instance.controller(path, media.sha256);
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

  static const _cacheKey = 'emergenc.emergency.media.catalog.v1';
  static List<EmergencyMedia> _items = const [];
  static bool _loaded = false;
  static bool catalogueUnavailable = false;

  static List<EmergencyMedia> get items => _items;
  static bool get loaded => _loaded;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null && cached.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(cached);
        if (decoded is List) {
          _items = [
            for (final item in decoded)
              if (item is Map)
                EmergencyMedia.fromJson(item.cast<String, dynamic>()),
          ];
        }
      } catch (_) {
        // Ignore a malformed cache and replace it from the network.
      }
    }
    final fresh = await EmergencyMediaRepository.load();
    if (fresh.isNotEmpty) {
      _items = fresh;
      catalogueUnavailable = false;
      await prefs.setString(
        _cacheKey,
        jsonEncode(_items.map((item) => item.toJson()).toList()),
      );
    } else if (_items.isEmpty) {
      catalogueUnavailable = EmergencyMediaRepository.lastFailed;
    }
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
