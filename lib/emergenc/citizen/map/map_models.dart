import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../care/care_models.dart';
import '../care/route_service.dart';
import '../location/puck_engine.dart';

/// Top-level categories on the care map. "ER now" is deliberately live: it
/// means emergency-capable *and* open at this minute, not just tagged ER.
enum CareMapCategory { all, erNow, hospitals, clinics, pharmacies, open24 }

extension CareMapCategoryX on CareMapCategory {
  String get label => switch (this) {
    CareMapCategory.all => 'All',
    CareMapCategory.erNow => 'ER now',
    CareMapCategory.hospitals => 'Hospitals',
    CareMapCategory.clinics => 'Clinics',
    CareMapCategory.pharmacies => 'Pharmacies',
    CareMapCategory.open24 => '24/7',
  };

  IconData get icon => switch (this) {
    CareMapCategory.all => Icons.apps_rounded,
    CareMapCategory.erNow => Icons.emergency_rounded,
    CareMapCategory.hospitals => Icons.local_hospital_rounded,
    CareMapCategory.clinics => Icons.medical_services_rounded,
    CareMapCategory.pharmacies => Icons.local_pharmacy_rounded,
    CareMapCategory.open24 => Icons.nightlight_round,
  };

  bool accepts(CareFacility facility) => switch (this) {
    CareMapCategory.all => true,
    CareMapCategory.erNow => facility.isOpenNow && facility.isEmergencyCapable,
    CareMapCategory.hospitals => facility.kind == FacilityKind.hospital,
    CareMapCategory.clinics => facility.kind == FacilityKind.clinic,
    CareMapCategory.pharmacies => facility.kind == FacilityKind.pharmacy,
    CareMapCategory.open24 => facility.open24,
  };
}

extension CareFacilityMapX on CareFacility {
  bool get hasEmergencyService => services.any((service) {
    final value = service.toLowerCase();
    return value.contains('emergency') || value.contains('trauma');
  });

  bool get isEmergencyCapable =>
      kind == FacilityKind.hospital || hasEmergencyService;

  String get mapOpenLabel => open24
      ? 'Open 24/7'
      : isOpenNow
      ? 'Open now'
      : 'Closed now';

  Color get mapOpenColor => isOpenNow ? EcColors.emerald700 : EcColors.amber800;

  Color get mapOpenSoft => isOpenNow ? EcColors.mint : EcColors.amberSoft;
}

enum CareMapRadius { fiveKm, tenKm, wholeCity }

extension CareMapRadiusX on CareMapRadius {
  String get label => switch (this) {
    CareMapRadius.fiveKm => '5 km',
    CareMapRadius.tenKm => '10 km',
    CareMapRadius.wholeCity => 'Whole city',
  };

  double? get km => switch (this) {
    CareMapRadius.fiveKm => 5,
    CareMapRadius.tenKm => 10,
    CareMapRadius.wholeCity => null,
  };
}

/// The complete map filter state, shared by the quick chips, the layer
/// toggles and the detailed filter sheet.
class CareMapFilters {
  const CareMapFilters({
    this.category = CareMapCategory.all,
    this.verifiedOnly = true,
    this.open24Only = false,
    this.openNow = false,
    this.radius = CareMapRadius.wholeCity,
    this.services = const <String>{},
    this.nearestFirst = false,
    this.need,
  });

  final CareMapCategory category;
  final bool verifiedOnly;
  final bool open24Only;
  final bool openNow;
  final CareMapRadius radius;
  final Set<String> services;
  final bool nearestFirst;
  final CareNeed? need;

  int get activeCount {
    var count = 0;
    if (category != CareMapCategory.all) count++;
    if (!verifiedOnly) count++;
    if (open24Only) count++;
    if (openNow) count++;
    if (radius != CareMapRadius.wholeCity) count++;
    count += services.length;
    if (nearestFirst) count++;
    if (need != null) count++;
    return count;
  }

  CareMapFilters copyWith({
    CareMapCategory? category,
    bool? verifiedOnly,
    bool? open24Only,
    bool? openNow,
    CareMapRadius? radius,
    Set<String>? services,
    bool? nearestFirst,
    CareNeed? need,
    bool clearNeed = false,
  }) => CareMapFilters(
    category: category ?? this.category,
    verifiedOnly: verifiedOnly ?? this.verifiedOnly,
    open24Only: open24Only ?? this.open24Only,
    openNow: openNow ?? this.openNow,
    radius: radius ?? this.radius,
    services: services ?? this.services,
    nearestFirst: nearestFirst ?? this.nearestFirst,
    need: clearNeed ? null : (need ?? this.need),
  );

  bool accepts(CareFacility facility, {double? fromLat, double? fromLng}) {
    if (verifiedOnly && !facility.verified) return false;
    if (open24Only && !facility.open24) return false;
    if (openNow && !facility.isOpenNow) return false;
    if (!category.accepts(facility)) return false;
    final wanted = need;
    if (wanted != null &&
        !CareRanking.matchesNeed(facility, wanted) &&
        !CareRanking.isRelated(facility, wanted)) {
      return false;
    }
    if (services.isNotEmpty) {
      final hasService = facility.services.any(
        (service) => services.any(
          (filter) => service.toLowerCase().contains(filter.toLowerCase()),
        ),
      );
      if (!hasService) return false;
    }
    final radiusKm = radius.km;
    if (radiusKm != null && fromLat != null && fromLng != null) {
      if (haversineKm(fromLat, fromLng, facility.lat, facility.lng) >
          radiusKm) {
        return false;
      }
    }
    return true;
  }

  /// Semantic search fallback: facility names, kind, address and services.
  /// Care phrases ("gamot", "chest pain") are handled by [CareRanking] before
  /// this runs, so an empty query is always a match.
  bool matchesQuery(CareFacility facility, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = <String>[
      facility.name,
      facility.kind.label,
      facility.ownership.label,
      facility.schedule,
      facility.address,
      ...facility.services,
    ].join(' ').toLowerCase();
    if (haystack.contains(q)) return true;
    final tokens = q
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length >= 2)
        .toList();
    return tokens.isNotEmpty && tokens.every(haystack.contains);
  }
}

/// A facility plus its real Mapbox route, if one has resolved. Distance and
/// drive time deliberately show an em dash until a route exists: the sample
/// catalogue's static kilometres are never presented as live navigation data.
class CareMapItem {
  const CareMapItem({
    required this.facility,
    required this.route,
    required this.rankKm,
    required this.score,
    required this.nearest,
  });

  final CareFacility facility;
  final CareRoutePath? route;

  /// Distance used only to order results. It can fall back to a straight line
  /// before the road route arrives; it is never shown as the route distance.
  final double rankKm;
  final int score;
  final bool nearest;

  bool get hasRoute => route != null;

  double? get routeKm => route?.distanceKm;

  int? get driveMinutes => route?.minutes;

  String get distanceLabel {
    final km = route?.distanceKm;
    if (km == null) return '—';
    return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
  }

  String get driveLabel {
    final minutes = route?.minutes;
    return minutes == null ? '—' : '$minutes min';
  }

  String get servicesLine => facility.services.take(3).join(' · ');

  CareMapItem copyWith({bool? nearest}) => CareMapItem(
    facility: facility,
    route: route,
    rankKm: rankKm,
    score: score,
    nearest: nearest ?? this.nearest,
  );
}

/// Capability first, then open hours, then real distance. Ties fall back to
/// straight-line distance so the list is stable while routes load.
List<CareMapItem> rankCareMap({
  required Iterable<CareFacility> facilities,
  required Map<String, CareRoutePath?> routes,
  required CareNeed? need,
  required bool nearestFirst,
  double? fromLat,
  double? fromLng,
}) {
  final effectiveNeed = need ?? CareNeed.bestMatch;
  final items = <CareMapItem>[];
  for (final facility in facilities) {
    final route = routes[facility.id];
    final hasGps = fromLat != null && fromLng != null;
    final rankKm =
        route?.distanceKm ??
        (hasGps
            ? haversineKm(fromLat, fromLng, facility.lat, facility.lng)
            : facility.distanceKm);
    items.add(
      CareMapItem(
        facility: facility,
        route: route,
        rankKm: rankKm,
        score: _score(facility, effectiveNeed, rankKm),
        nearest: false,
      ),
    );
  }

  items.sort((a, b) {
    if (nearestFirst) {
      final distance = a.rankKm.compareTo(b.rankKm);
      if (distance != 0) return distance;
    }
    final score = b.score.compareTo(a.score);
    if (score != 0) return score;
    return a.rankKm.compareTo(b.rankKm);
  });

  var nearestIndex = -1;
  double? closest;
  for (var i = 0; i < items.length; i++) {
    final km = items[i].route?.distanceKm;
    if (km == null) continue;
    if (closest == null || km < closest) {
      closest = km;
      nearestIndex = i;
    }
  }
  if (nearestIndex < 0 && items.isNotEmpty) nearestIndex = 0;

  return [
    for (var i = 0; i < items.length; i++)
      items[i].copyWith(nearest: i == nearestIndex),
  ];
}

int _score(CareFacility facility, CareNeed need, double rankKm) {
  var score = 0;
  final matches = CareRanking.matchesNeed(facility, need);
  final related = CareRanking.isRelated(facility, need);
  if (matches) {
    score += need == CareNeed.bestMatch ? 85 : 100;
    if (need == CareNeed.bestMatch) {
      if (facility.kind == FacilityKind.hospital) score += 15;
      if (facility.hasEmergencyService) score += 5;
    }
  } else if (related) {
    score += 30;
  }
  if (facility.open24) {
    score += 30;
  } else if (facility.isOpenNow) {
    score += 16;
  }
  score += math.max(0, 26 - (rankKm * 3).round());
  if (facility.verified) score += 8;
  if (facility.hasPhone) score += 4;
  return score;
}
