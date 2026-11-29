import '../../data/healthcare_data.dart';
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

  static final List<CareFacility> facilities = sampleFacilities
      .where((record) => record.publication != PublicationState.archived)
      .map(_toCare)
      .toList(growable: false);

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
      schedule: record.hoursSummary.isEmpty
          ? 'Hours not published'
          : record.hoursSummary,
      openHour: _openHour(hours),
      closeHour: _closeHour(hours),
      openDays: _openDays(hours),
      verified: record.publication == PublicationState.published,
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
