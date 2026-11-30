import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local cache for the published citizen catalogue. A successful sync
/// replaces the cache; a failed sync keeps the previous records.
class CitizenStore {
  CitizenStore._();

  static const _facilitiesKey = 'emergenc.citizen.facilities.v1';
  static const _programmesKey = 'emergenc.citizen.programmes.v1';
  static const _facilitiesAtKey = 'emergenc.citizen.facilities.syncedAt.v1';
  static const _programmesAtKey = 'emergenc.citizen.programmes.syncedAt.v1';

  static Future<void> saveFacilities(
    List<dynamic> rows,
    DateTime syncedAt,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_facilitiesKey, jsonEncode(rows));
    await prefs.setString(_facilitiesAtKey, syncedAt.toIso8601String());
  }

  static Future<void> saveProgrammes(
    List<dynamic> rows,
    DateTime syncedAt,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_programmesKey, jsonEncode(rows));
    await prefs.setString(_programmesAtKey, syncedAt.toIso8601String());
  }

  static Future<List<dynamic>?> loadFacilities() async {
    final prefs = await SharedPreferences.getInstance();
    return _decode(prefs.getString(_facilitiesKey));
  }

  static Future<List<dynamic>?> loadProgrammes() async {
    final prefs = await SharedPreferences.getInstance();
    return _decode(prefs.getString(_programmesKey));
  }

  static Future<DateTime?> lastFacilitySync() async {
    final prefs = await SharedPreferences.getInstance();
    return _date(prefs.getString(_facilitiesAtKey));
  }

  static Future<DateTime?> lastProgrammeSync() async {
    final prefs = await SharedPreferences.getInstance();
    return _date(prefs.getString(_programmesAtKey));
  }

  static Future<DateTime?> lastSyncedAt() async {
    final facilities = await lastFacilitySync();
    final programmes = await lastProgrammeSync();
    if (facilities == null) return programmes;
    if (programmes == null) return facilities;
    return facilities.isAfter(programmes) ? facilities : programmes;
  }

  static Future<bool> hasAnyCache() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_facilitiesKey) ||
        prefs.containsKey(_programmesKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_facilitiesKey);
    await prefs.remove(_programmesKey);
    await prefs.remove(_facilitiesAtKey);
    await prefs.remove(_programmesAtKey);
  }

  static List<dynamic>? _decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static DateTime? _date(String? raw) =>
      raw == null ? null : DateTime.tryParse(raw);
}
