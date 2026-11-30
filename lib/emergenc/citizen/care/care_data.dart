import '../../data/healthcare_data.dart';
import '../../data/repository.dart';
import '../../data/supabase_healthcare_repository.dart';
import '../location/puck_engine.dart' show haversineKm;
import 'care_models.dart';

/// The citizen-facing care catalogue.
///
/// It is built from the same facility records the LGU verifier console owns, so
/// a record that is a draft or unverified in the console is not presented as
/// verified here. Coordinates, entrance pins, hours and contacts all come from
/// the record; nothing is hardcoded per screen.
class CareData {
  CareData._();

  static const centerLat = 9.1224;
  static const centerLng = 125.5347;

  static List<CareFacility> _facilities = healthcareRepository.isSampleData
      ? sampleFacilities
            .where((record) => record.publication != PublicationState.archived)
            .map(_toCare)
            .toList(growable: false)
      : const [];

  /// True once the live published catalogue replaced the sample list.
  static bool live = false;

  /// True when the last successful read came from the device cache.
  static bool cached = false;

  /// Time of the last successful synchronization, if any.
  static DateTime? lastSyncedAt;

  static List<CareFacility> get facilities => _facilities;

  /// Published facilities with an emergency service, nearest first. There is no
  /// arbitrary fallback: if none qualify, the caller must show a no-result state.
  static List<CareFacility> get emergencyFacilities {
    final list = _facilities
        .where(
          (facility) => facility.services.any(
            (service) => service.toLowerCase().contains('emergency'),
          ),
        )
        .toList();
    list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  static String get dataLabel {
    if (healthcareRepository.isSampleData) return 'Sample catalogue';
    if (!live) return 'No published records loaded';
    if (cached) {
      final at = lastSyncedAt;
      return at == null
          ? 'Offline — showing saved records'
          : 'Offline — last synced ${_dateLabel(at)}';
    }
    final at = lastSyncedAt;
    return at == null ? 'Published records' : 'Updated ${_dateLabel(at)}';
  }

  /// Load the last device cache immediately, before the network attempt.
  static Future<bool> loadCache() async {
    final repository = healthcareRepository;
    if (repository is! SupabaseHealthcareRepository) return false;
    final records = await repository.facilities(preferCache: true);
    if (records.isEmpty) return false;
    _facilities = records
        .where((record) => record.publication != PublicationState.archived)
        .map(_toCare)
        .toList(growable: false);
    live = true;
    cached = true;
    lastSyncedAt = repository.facilitiesSyncedAt;
    return true;
  }

  /// Replace the sample catalogue with the live published records when the app
  /// is configured for Supabase. A failure keeps the last loaded/cached records
  /// and marks the catalogue offline.
  static Future<bool> loadLive() async {
    if (healthcareRepository.isSampleData) return false;
    try {
      final records = await healthcareRepository.facilities();
      _facilities = records
          .where((record) => record.publication != PublicationState.archived)
          .map(_toCare)
          .toList(growable: false);
      live = true;
      final repository = healthcareRepository;
      cached = repository is SupabaseHealthcareRepository
          ? repository.facilitiesUsingCache
          : repository.usingCache;
      lastSyncedAt = repository is SupabaseHealthcareRepository
          ? repository.facilitiesSyncedAt
          : repository.lastSyncedAt;
      return !cached;
    } catch (_) {
      cached = _facilities.isNotEmpty;
      return false;
    }
  }

  static String _dateLabel(DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      final hour = local.hour.toString().padLeft(2, '0');
      final minute = local.minute.toString().padLeft(2, '0');
      return 'today $hour:$minute';
    }
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  static int countOf(FacilityKind kind) =>
      facilities.where((f) => f.kind == kind).length;

  static CareFacility _toCare(FacilityRecord record) {
    final hours = record.hoursSummary.toLowerCase();
    final open24 = hours.contains('24/7') || hours.contains('24 hours');
    final kind = _kindFor(record.type);
    final phone = record.contacts.isEmpty ? '' : record.contacts.first.number;
    final distance = haversineKm(
      centerLat,
      centerLng,
      record.latitude,
      record.longitude,
    );
    return CareFacility(
      id: record.id,
      name: record.name,
      kind: kind,
      ownership: _ownershipFor(record.ownership),
      distanceKm: distance,
      open24: open24,
      services: [
        for (final service in record.services)
          if (service.availability != ServiceAvailability.unavailable)
            service.name,
      ],
      address: record.address,
      phone: phone,
      lat: record.latitude,
      lng: record.longitude,
      entranceLat: record.entranceLatitude,
      entranceLng: record.entranceLongitude,
      entranceNote: record.entranceNote,
      schedule: record.hoursSummary.isEmpty
          ? 'Hours not published'
          : record.hoursSummary,
      openHour: _openHour(hours),
      closeHour: _closeHour(hours),
      openDays: _openDays(hours),
      verified:
          !healthcareRepository.isSampleData &&
          record.publication == PublicationState.published,
      lastVerifiedAt:
          healthcareRepository.isSampleData ? null : record.verifiedAt,
      provenance: record.provenance,
      erStatus: record.erStatus.label,
      erUpdatedAt: record.erUpdatedAt,
      erFresh: record.operationalIsFresh,
      erSource: record.operationalSource,
    );
  }

  static FacilityKind _kindFor(String type) {
    final value = type.toLowerCase();
    if (value.contains('pharmacy')) return FacilityKind.pharmacy;
    if (value.contains('laborator')) return FacilityKind.laboratory;
    if (value.contains('hospital') || value.contains('medical center')) {
      return FacilityKind.hospital;
    }
    return FacilityKind.clinic;
  }

  static Ownership _ownershipFor(String value) {
    final text = value.toLowerCase();
    if (text.contains('government') ||
        text.contains('city') ||
        text.contains('municipal') ||
        text.contains('provincial')) {
      return Ownership.public;
    }
    if (text.contains('private')) return Ownership.private;
    return Ownership.unknown;
  }

  static int _openHour(String hours) {
    final match = RegExp(r'(\d{1,2}):00').firstMatch(hours);
    return match == null ? 8 : int.tryParse(match.group(1)!) ?? 8;
  }

  static int _closeHour(String hours) {
    final matches = RegExp(r'(\d{1,2}):00').allMatches(hours).toList();
    if (matches.length < 2) return 17;
    return int.tryParse(matches.last.group(1)!) ?? 17;
  }

  static Set<int> _openDays(String hours) {
    if (hours.contains('24/7')) return {1, 2, 3, 4, 5, 6, 7};
    if (hours.contains('mon–fri') || hours.contains('mon-fri')) {
      return {1, 2, 3, 4, 5};
    }
    if (hours.contains('mon–sat') || hours.contains('mon-sat')) {
      return {1, 2, 3, 4, 5, 6};
    }
    return {1, 2, 3, 4, 5};
  }
}
