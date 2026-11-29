import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repository.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';

/// A typed, versioned composition document authored by the LGU.
///
/// The backend never sends executable UI code. The app parses this document,
/// drops unknown component types, and renders only registered native widgets.
class AppManifest {
  const AppManifest({
    required this.version,
    required this.schemaVersion,
    required this.screens,
    this.publishedAt,
  });

  final String version;
  final int schemaVersion;
  final Map<String, List<ManifestSection>> screens;
  final DateTime? publishedAt;

  static const supportedTypes = <String>{
    'notice',
    'assistance_entry',
    'contact_directory_entry',
    'call_911',
  };

  factory AppManifest.fromJson(Map<String, dynamic> json) {
    final screens = <String, List<ManifestSection>>{};
    final rawScreens = json['screens'];
    if (rawScreens is List) {
      for (final rawScreen in rawScreens) {
        if (rawScreen is! Map) continue;
        final key = rawScreen['key'];
        if (key is! String || key.isEmpty) continue;
        final sections = <ManifestSection>[];
        final rawSections = rawScreen['sections'];
        if (rawSections is List) {
          for (final rawSection in rawSections) {
            final section = ManifestSection.tryParse(rawSection);
            // Unknown component types are skipped safely, not guessed.
            if (section != null) sections.add(section);
          }
        }
        screens[key] = sections;
      }
    }
    return AppManifest(
      version: json['version'] as String? ?? '0',
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      screens: screens,
      publishedAt: DateTime.tryParse('${json['publishedAt'] ?? ''}'),
    );
  }
}

class ManifestSection {
  const ManifestSection({required this.type, required this.props});

  final String type;
  final Map<String, dynamic> props;

  static ManifestSection? tryParse(Object? value) {
    if (value is! Map) return null;
    final type = value['type'];
    if (type is! String || !AppManifest.supportedTypes.contains(type)) {
      return null;
    }
    final props = value['props'];
    return ManifestSection(
      type: type,
      props: props is Map
          ? props.map((key, value) => MapEntry('$key', value))
          : const {},
    );
  }
}

/// Loads the published manifest, falling back to the last known-good cached
/// copy and marking it as cached instead of live.
class ManifestStore {
  ManifestStore._();
  static final ManifestStore instance = ManifestStore._();

  static const _cacheKey = 'ec.manifest.cache';
  static const _cacheAtKey = 'ec.manifest.cacheAt';
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  AppManifest? manifest;
  DateTime? fetchedAt;
  bool fromCache = false;

  Future<void> load() async {
    SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Previews and tests may run without the preferences plugin.
      return;
    }
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached);
        if (decoded is Map<String, dynamic>) {
          manifest = AppManifest.fromJson(decoded);
          fetchedAt = DateTime.tryParse(prefs.getString(_cacheAtKey) ?? '');
          fromCache = true;
        }
      } catch (_) {
        // A corrupt cache is ignored; the native structure still works.
      }
    }
    if (healthcareRepository.isSampleData ||
        _supabaseUrl.isEmpty ||
        _supabaseAnonKey.isEmpty) {
      return;
    }
    try {
      final response = await http
          .get(
            Uri.parse(
              '$_supabaseUrl/rest/v1/public_app_manifest?select=*&limit=1',
            ),
            headers: {
              'apikey': _supabaseAnonKey,
              'Authorization': 'Bearer $_supabaseAnonKey',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        fromCache = true;
        return;
      }
      final rows = jsonDecode(response.body) as List<dynamic>;
      if (rows.isEmpty || rows.first is! Map) {
        fromCache = true;
        return;
      }
      final row = rows.first as Map<String, dynamic>;
      final document = row['document'];
      if (document is! Map) {
        fromCache = true;
        return;
      }
      final parsed = AppManifest.fromJson({
        ...document.map((key, value) => MapEntry('$key', value)),
        'version': row['version'],
        'schemaVersion': row['schema_version'],
        'publishedAt': row['published_at'],
      });
      manifest = parsed;
      fetchedAt = DateTime.now();
      fromCache = false;
      await prefs.setString(_cacheKey, jsonEncode(document));
      await prefs.setString(_cacheAtKey, fetchedAt!.toIso8601String());
    } catch (_) {
      fromCache = true;
    }
  }
}

/// Renders the manifest sections for one screen key.
///
/// A missing manifest, or a section type this build does not know, renders
/// nothing. The native screen keeps working.
class ManifestExtras extends StatelessWidget {
  const ManifestExtras({super.key, required this.screenKey});

  final String screenKey;

  @override
  Widget build(BuildContext context) {
    final sections = ManifestStore.instance.manifest?.screens[screenKey];
    if (sections == null || sections.isEmpty) {
      return const SizedBox.shrink();
    }
    final rendered = <Widget>[];
    for (final section in sections) {
      final widget = _render(context, section);
      if (widget != null) rendered.add(widget);
    }
    if (rendered.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rendered.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          rendered[i],
        ],
      ],
    );
  }

  Widget? _render(BuildContext context, ManifestSection section) {
    switch (section.type) {
      case 'notice':
        final body = section.props['body'];
        if (body is! String || body.trim().isEmpty) return null;
        final tone = section.props['tone'];
        final danger = tone == 'danger';
        final warning = tone == 'warning';
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: danger
                ? EcColors.redSoft
                : warning
                ? EcColors.amberSoft
                : EcColors.mint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                danger
                    ? Icons.error_outline_rounded
                    : warning
                    ? Icons.warning_amber_rounded
                    : Icons.info_outline_rounded,
                size: 16,
                color: danger
                    ? EcColors.red700
                    : warning
                    ? EcColors.amber800
                    : EcColors.emerald700,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  body,
                  style: EcTheme.tiny.copyWith(fontSize: 10, height: 1.45),
                ),
              ),
            ],
          ),
        );
      case 'call_911':
        return EcPressable(
          onTap: () => showCall911(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: EcColors.sosSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.emergency_rounded, size: 16, color: EcColors.sos),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Call 911 for an emergency',
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 11,
                      color: EcColors.sos,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      default:
        // assistance_entry and contact_directory_entry are native entry points
        // already present on this screen; rendering them here would duplicate.
        return null;
    }
  }

  void showCall911(BuildContext context) {
    // The manifest may add a call shortcut, never a request form.
    EcHaptics.tap();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call 911?'),
        content: const Text(
          'This opens your phone dialer. EmergenC does not receive the call, '
          'dispatch a responder, or track a response.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Open dialer'),
          ),
        ],
      ),
    );
  }
}
