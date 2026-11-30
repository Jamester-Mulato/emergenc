import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

/// What the person is trying to do, in plain care language. These are service
/// needs, not diagnoses: the app narrows the list, it never names a condition.
enum CareNeed {
  bestMatch,
  emergency,
  consultation,
  pharmacy,
  laboratory,
  maternity,
  dental,
  mentalHealth,
  vaccination,
}

extension CareNeedX on CareNeed {
  String get label => switch (this) {
    CareNeed.bestMatch => 'Best match',
    CareNeed.emergency => 'Emergency',
    CareNeed.consultation => 'Consultation',
    CareNeed.pharmacy => 'Pharmacy',
    CareNeed.laboratory => 'Laboratory',
    CareNeed.maternity => 'Maternity',
    CareNeed.dental => 'Dental',
    CareNeed.mentalHealth => 'Mental health',
    CareNeed.vaccination => 'Vaccination',
  };

  String get hint => switch (this) {
    CareNeed.bestMatch =>
      'Picked from distance, hours and what the facility can actually do.',
    CareNeed.emergency => 'Places with an emergency department or ER.',
    CareNeed.consultation => 'Walk-in clinics and primary-care doctors.',
    CareNeed.pharmacy =>
      'Medicine dispensaries, including hospital pharmacies.',
    CareNeed.laboratory => 'Labs, X-ray and diagnostic services.',
    CareNeed.maternity => 'Maternal care, OB and lying-in services.',
    CareNeed.dental => 'Dental clinics and oral care.',
    CareNeed.mentalHealth => 'Mental health, counseling and psychiatry.',
    CareNeed.vaccination => 'Immunization and vaccination sites.',
  };

  IconData get icon => switch (this) {
    CareNeed.bestMatch => Icons.auto_awesome_rounded,
    CareNeed.emergency => Icons.emergency_rounded,
    CareNeed.consultation => Icons.medical_services_rounded,
    CareNeed.pharmacy => Icons.local_pharmacy_rounded,
    CareNeed.laboratory => Icons.biotech_rounded,
    CareNeed.maternity => Icons.pregnant_woman_rounded,
    CareNeed.dental => Icons.medical_information_rounded,
    CareNeed.mentalHealth => Icons.psychology_rounded,
    CareNeed.vaccination => Icons.vaccines_rounded,
  };
}

enum FacilityKind { hospital, clinic, pharmacy, laboratory }

extension FacilityKindX on FacilityKind {
  String get label => switch (this) {
    FacilityKind.hospital => 'Hospital',
    FacilityKind.clinic => 'Clinic',
    FacilityKind.pharmacy => 'Pharmacy',
    FacilityKind.laboratory => 'Laboratory',
  };

  String get plural => switch (this) {
    FacilityKind.hospital => 'Hospitals',
    FacilityKind.clinic => 'Clinics',
    FacilityKind.pharmacy => 'Pharmacies',
    FacilityKind.laboratory => 'Laboratories',
  };

  IconData get icon => switch (this) {
    FacilityKind.hospital => Icons.local_hospital_rounded,
    FacilityKind.clinic => Icons.medical_services_rounded,
    FacilityKind.pharmacy => Icons.local_pharmacy_rounded,
    FacilityKind.laboratory => Icons.biotech_rounded,
  };

  Color get color => switch (this) {
    FacilityKind.hospital => EcColors.emerald700,
    FacilityKind.clinic => EcColors.blue800,
    FacilityKind.pharmacy => EcColors.violet,
    FacilityKind.laboratory => EcColors.amber800,
  };

  Color get soft => switch (this) {
    FacilityKind.hospital => EcColors.mint,
    FacilityKind.clinic => EcColors.blueSoft,
    FacilityKind.pharmacy => EcColors.violetSoft,
    FacilityKind.laboratory => EcColors.amberSoft,
  };
}

enum Ownership { public, private, unknown }

extension OwnershipX on Ownership {
  String get label => switch (this) {
    Ownership.public => 'Public',
    Ownership.private => 'Private',
    Ownership.unknown => 'Unverified',
  };
}

class CareFacility {
  const CareFacility({
    required this.id,
    required this.name,
    required this.kind,
    required this.ownership,
    required this.distanceKm,
    required this.open24,
    required this.services,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    this.entranceLat,
    this.entranceLng,
    this.entranceNote = '',
    this.schedule = 'Call ahead',
    this.openHour = 8,
    this.closeHour = 17,
    this.openDays = const {1, 2, 3, 4, 5},
    this.verified = false,
    this.saved = false,
    this.erStatus,
    this.erUpdatedAt,
    this.erFresh = false,
    this.erSource = '',
    this.lastVerifiedAt,
    this.provenance = '',
  });

  final String id;
  final String name;
  final FacilityKind kind;
  final Ownership ownership;
  final double distanceKm;
  final bool open24;
  final List<String> services;
  final String address;
  final String phone;
  final double lat;
  final double lng;

  /// Separate entrance coordinate when the LGU has published one. Routing aims
  /// at the entrance; the building pin is only a fallback.
  final double? entranceLat;
  final double? entranceLng;
  final String entranceNote;

  bool get hasEntrance => entranceLat != null && entranceLng != null;

  double get routeLat => entranceLat ?? lat;
  double get routeLng => entranceLng ?? lng;
  final String schedule;
  final int openHour;
  final int closeHour;
  final Set<int> openDays;
  final bool verified;
  final bool saved;

  /// Operator-reported ER signal. Only shown as current when [erFresh].
  final String? erStatus;
  final DateTime? erUpdatedAt;
  final bool erFresh;
  final String erSource;
  final DateTime? lastVerifiedAt;
  final String provenance;

  bool get hasPhone => phone.trim().isNotEmpty;

  /// A facility is navigable only after the LGU has plotted a real pin.
  bool get hasPlot => lat.isFinite && lng.isFinite && !(lat == 0 && lng == 0);

  bool get isOpenNow {
    if (open24) return true;
    final now = DateTime.now();
    if (!openDays.contains(now.weekday)) return false;
    final minutes = now.hour * 60 + now.minute;
    return minutes >= openHour * 60 && minutes < closeHour * 60;
  }

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  /// Straight-line proximity only. Road distance and ETA come from the routing
  /// provider after a route is requested; they are never estimated here.
  String get travelLabel => '$distanceLabel straight line';

  String get hoursLabel => open24 ? 'Open 24/7' : 'Call ahead';

  String get typeLine => '${kind.label} · ${ownership.label}';

  CareFacility copyWith({bool? saved}) => CareFacility(
    id: id,
    name: name,
    kind: kind,
    ownership: ownership,
    distanceKm: distanceKm,
    open24: open24,
    services: services,
    address: address,
    phone: phone,
    lat: lat,
    lng: lng,
    entranceLat: entranceLat,
    entranceLng: entranceLng,
    entranceNote: entranceNote,
    schedule: schedule,
    openHour: openHour,
    closeHour: closeHour,
    openDays: openDays,
    verified: verified,
    saved: saved ?? this.saved,
    erStatus: erStatus,
    erUpdatedAt: erUpdatedAt,
    erFresh: erFresh,
    erSource: erSource,
    lastVerifiedAt: lastVerifiedAt,
    provenance: provenance,
  );
}

class CareFilters {
  const CareFilters({
    this.kind,
    this.openNow = false,
    this.services = const {},
    this.nearestFirst = false,
  });

  final FacilityKind? kind;
  final bool openNow;
  final Set<String> services;
  final bool nearestFirst;

  int get activeCount =>
      (kind == null ? 0 : 1) +
      (openNow ? 1 : 0) +
      services.length +
      (nearestFirst ? 1 : 0);

  CareFilters copyWith({
    FacilityKind? kind,
    bool clearKind = false,
    bool? openNow,
    Set<String>? services,
    bool? nearestFirst,
  }) => CareFilters(
    kind: clearKind ? null : (kind ?? this.kind),
    openNow: openNow ?? this.openNow,
    services: services ?? this.services,
    nearestFirst: nearestFirst ?? this.nearestFirst,
  );

  static const serviceChoices = <String>[
    'Emergency',
    'Laboratory',
    'X-Ray',
    'Pharmacy',
    'Maternity',
    'Dental',
    'Immunization',
    'Mental health',
  ];
}

class RankedCare {
  const RankedCare({
    required this.facility,
    required this.score,
    required this.reasons,
  });

  final CareFacility facility;
  final int score;
  final List<String> reasons;
}

class CareRanking {
  CareRanking._();

  static List<RankedCare> rank(List<CareFacility> facilities, CareNeed need) {
    final list = <RankedCare>[];
    for (final facility in facilities) {
      final matches = matchesNeed(facility, need);
      final related = isRelated(facility, need);
      list.add(
        RankedCare(
          facility: facility,
          score: _score(facility, need, matches, related),
          reasons: _reasons(facility, need, matches),
        ),
      );
    }
    list.sort((a, b) {
      final score = b.score.compareTo(a.score);
      if (score != 0) return score;
      return a.facility.distanceKm.compareTo(b.facility.distanceKm);
    });
    return list;
  }

  static List<CareFacility> applyFilters(
    List<CareFacility> facilities,
    CareFilters filters,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    var result = facilities.where((facility) {
      if (filters.kind != null && facility.kind != filters.kind) return false;
      if (filters.openNow && !facility.open24) return false;
      if (filters.services.isNotEmpty &&
          !facility.services.any(
            (service) => filters.services.any(
              (filter) => service.toLowerCase() == filter.toLowerCase(),
            ),
          )) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${facility.name} ${facility.kind.label} ${facility.services.join(' ')}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
    if (filters.nearestFirst) {
      result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return result;
  }

  static bool matchesNeed(CareFacility facility, CareNeed need) {
    bool has(List<String> values) => facility.services.any(
      (service) => values.any((value) => service.toLowerCase().contains(value)),
    );
    switch (need) {
      case CareNeed.bestMatch:
        return true;
      case CareNeed.emergency:
        return has(const ['emergency', 'trauma']) ||
            facility.kind == FacilityKind.hospital;
      case CareNeed.consultation:
        return has(const [
              'consultation',
              'primary care',
              'general medicine',
            ]) ||
            facility.kind == FacilityKind.clinic;
      case CareNeed.pharmacy:
        return has(const ['pharmacy', 'medicine']);
      case CareNeed.laboratory:
        return has(const ['laboratory', 'x-ray', 'ultrasound', 'diagnostic']);
      case CareNeed.maternity:
        return has(const ['maternity', 'maternal', 'ob']);
      case CareNeed.dental:
        return has(const ['dental']);
      case CareNeed.mentalHealth:
        return has(const ['mental', 'psych', 'counsel']);
      case CareNeed.vaccination:
        return has(const ['immunization', 'vaccination', 'vaccine']);
    }
  }

  static bool isRelated(CareFacility facility, CareNeed need) {
    if (need == CareNeed.bestMatch) return false;
    if (need == CareNeed.pharmacy && facility.kind == FacilityKind.hospital) {
      return true;
    }
    if (need == CareNeed.laboratory && facility.kind == FacilityKind.hospital) {
      return true;
    }
    return false;
  }

  static int _score(
    CareFacility facility,
    CareNeed need,
    bool matches,
    bool related,
  ) {
    var score = 0;
    if (matches) {
      score += need == CareNeed.bestMatch ? 85 : 100;
      if (need == CareNeed.bestMatch) {
        if (facility.kind == FacilityKind.hospital) score += 15;
        if (facility.services.contains('Emergency')) score += 5;
      }
    } else if (related) {
      score += 30;
    }
    if (facility.open24) score += 30;
    score += math.max(0, 26 - (facility.distanceKm * 3).round());
    if (facility.verified) score += 8;
    if (facility.hasPhone) score += 4;
    return score;
  }

  static List<String> _reasons(
    CareFacility facility,
    CareNeed need,
    bool matches,
  ) {
    final reasons = <String>[];
    if (matches) {
      if (need == CareNeed.emergency) {
        reasons.add('Emergency care');
      } else if (need == CareNeed.bestMatch) {
        reasons.add(
          facility.kind == FacilityKind.hospital
              ? 'Hospital care'
              : facility.kind.label,
        );
      } else {
        reasons.add(need.label);
      }
    }
    reasons.add(facility.open24 ? 'Open 24/7' : 'Call ahead');
    reasons.add('${facility.distanceLabel} drive');
    if (facility.verified) reasons.add('Verified listing');
    return reasons.take(4).toList();
  }

  /// Plain-language search intent. Emergency is checked first so
  /// "medicine for chest pain" still surfaces ER-capable places.
  static CareNeed? inferNeed(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return CareNeed.bestMatch;
    bool has(List<String> words) => words.any((word) {
      // Two-letter care words ("er", "ob") must stand alone: otherwise
      // "Diagnostic Center" would be misread as an emergency search.
      if (word.length <= 2) {
        return RegExp('(^|[^a-z])${RegExp.escape(word)}([^a-z]|\$)')
            .hasMatch(q);
      }
      return q.contains(word);
    });

    if (has(const [
      'emergency',
      'er',
      'trauma',
      'accident',
      'injury',
      'chest pain',
      'heart attack',
      'stroke',
      'bleeding',
      'seizure',
      'unconscious',
      'fainting',
      'difficulty breathing',
      'shortness of breath',
      'burn',
      'fracture',
      'poisoning',
      'sakit dughan',
      'atake',
      'pagdugo',
    ])) {
      return CareNeed.emergency;
    }
    if (has(const [
      'pharmacy',
      'botika',
      'gamot',
      'medicine',
      'drug',
      'prescription',
      'reseta',
    ])) {
      return CareNeed.pharmacy;
    }
    if (has(const [
      'laboratory',
      'lab',
      'x-ray',
      'xray',
      'blood test',
      'cbc',
      'ultrasound',
    ])) {
      return CareNeed.laboratory;
    }
    if (has(const ['dental', 'dentist', 'tooth', 'ngipin'])) {
      return CareNeed.dental;
    }
    if (has(const ['mental', 'psych', 'depress', 'anxiety', 'counsel'])) {
      return CareNeed.mentalHealth;
    }
    if (has(const ['vaccine', 'vaccination', 'immunization', 'booster'])) {
      return CareNeed.vaccination;
    }
    if (has(const [
      'maternity',
      'maternal',
      'pregnant',
      'prenatal',
      'mabdos',
    ])) {
      return CareNeed.maternity;
    }
    if (has(const ['fever', 'hilanat', 'cough', 'ubo', 'checkup', 'consult'])) {
      return CareNeed.consultation;
    }
    return null;
  }
}
