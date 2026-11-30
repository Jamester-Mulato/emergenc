import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import 'care_models.dart';

/// What the published record actually says about a service.
///
/// A sample catalogue knows a service name, not its live availability, so the
/// default is [unknown]. It is never upgraded to "available" by inference.
enum CareServiceState { available, limited, unavailable, closed, unknown }

extension CareServiceStateX on CareServiceState {
  String get label => switch (this) {
    CareServiceState.available => 'Available',
    CareServiceState.limited => 'Limited',
    CareServiceState.unavailable => 'Unavailable',
    CareServiceState.closed => 'Closed',
    CareServiceState.unknown => 'Not confirmed',
  };

  Color get color => switch (this) {
    CareServiceState.available => EcColors.emerald700,
    CareServiceState.limited => EcColors.amber800,
    CareServiceState.unavailable => EcColors.red,
    CareServiceState.closed => EcColors.muted,
    CareServiceState.unknown => EcColors.muted,
  };

  Color get soft => switch (this) {
    CareServiceState.available => EcColors.mint,
    CareServiceState.limited => EcColors.amberSoft,
    CareServiceState.unavailable => EcColors.redSoft,
    CareServiceState.closed => EcColors.surface2,
    CareServiceState.unknown => EcColors.surface2,
  };
}

class CareServiceInfo {
  const CareServiceInfo({
    required this.name,
    required this.detail,
    required this.state,
    required this.confirmed,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String name;
  final String detail;
  final CareServiceState state;
  final String confirmed;
  final IconData icon;
  final Color color;
  final Color soft;
}

class CareInfoTile {
  const CareInfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

class CareSourceInfo {
  const CareSourceInfo({
    required this.title,
    required this.detail,
    required this.icon,
    this.primary = false,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool primary;
}

class CareLiveStat {
  const CareLiveStat({required this.value, required this.label});

  final String value;
  final String label;
}

/// The citizen-facing information layer for one facility.
///
/// This deliberately contains no invented verification dates, bed counts,
/// diversion counts, visiting hours, parking notes or accreditation claims.
/// It only restates what the published facility record carries, and says
/// "not confirmed" where the record is silent.
class CareFacilityProfile {
  const CareFacilityProfile({
    required this.office,
    required this.fieldVisitLabel,
    required this.liveUpdatedLabel,
    required this.publishedLabel,
    required this.recordVersion,
    required this.liveTitle,
    required this.liveNote,
    required this.liveStats,
    required this.services,
    required this.publicInfo,
    required this.sources,
    required this.entranceLabel,
  });

  final String office;
  final String fieldVisitLabel;
  final String liveUpdatedLabel;
  final String publishedLabel;
  final String recordVersion;
  final String liveTitle;
  final String liveNote;
  final List<CareLiveStat> liveStats;
  final List<CareServiceInfo> services;
  final List<CareInfoTile> publicInfo;
  final List<CareSourceInfo> sources;
  final String entranceLabel;

  factory CareFacilityProfile.forFacility(CareFacility facility) {
    final isOpen = facility.isOpenNow;
    final phone = facility.hasPhone ? facility.phone : 'No verified number yet';

    return CareFacilityProfile(
      office: 'Cabadbaran City Health Office',
      fieldVisitLabel: facility.verified
          ? 'Verified by the City Health Office'
          : 'Not yet verified',
      liveUpdatedLabel: 'Published hours',
      publishedLabel: facility.verified ? 'Published' : 'Draft',
      recordVersion: facility.verified ? 'Verified record' : 'Sample record',
      liveTitle: isOpen
          ? 'Open according to published hours'
          : 'Closed according to published hours',
      liveNote: isOpen
          ? 'Open/closed is derived from the published schedule. Call ahead for '
                'holidays, closures or a service that may be fully booked.'
          : 'The published schedule says this facility is closed now. Call ahead '
                'before travelling; exceptions may not be reflected here.',
      liveStats: [
        CareLiveStat(
          value: facility.open24 ? '24/7' : _hoursShort(facility),
          label: 'Published hours',
        ),
        CareLiveStat(
          value: '${facility.services.length}',
          label: 'Services listed',
        ),
        CareLiveStat(value: facility.verified ? 'Yes' : 'No', label: 'Verified'),
      ],
      services: [
        for (final service in facility.services)
          _serviceInfo(service, open: isOpen),
      ],
      publicInfo: [
        CareInfoTile(
          label: 'Address',
          value: facility.address,
          icon: Icons.place_outlined,
        ),
        CareInfoTile(
          label: 'Phone',
          value: phone,
          icon: Icons.call_outlined,
        ),
        CareInfoTile(
          label: 'Hours',
          value: facility.schedule,
          icon: Icons.schedule_rounded,
        ),
        CareInfoTile(
          label: 'Ownership',
          value: facility.ownership.label,
          icon: Icons.account_balance_outlined,
        ),
        CareInfoTile(
          label: 'Last verified',
          value: facility.lastVerifiedAt == null
              ? 'Not published'
              : _dateLabel(facility.lastVerifiedAt!),
          icon: Icons.verified_outlined,
        ),
      ],
      sources: [
        CareSourceInfo(
          title: 'Published facility record',
          detail: facility.verified
              ? 'Verified and published by the City Health Office'
              : 'Not yet verified — shown from the sample catalogue',
          icon: Icons.verified_outlined,
          primary: true,
        ),
        if (facility.provenance.trim().isNotEmpty)
          CareSourceInfo(
            title: 'Sources used by the LGU',
            detail: facility.provenance,
            icon: Icons.link_rounded,
          ),
        if (facility.hasPhone)
          CareSourceInfo(
            title: 'Facility contact',
            detail: facility.phone,
            icon: Icons.call_rounded,
          ),
      ],
      entranceLabel: facility.entranceNote.trim().isNotEmpty
          ? facility.entranceNote
          : 'Building entrance, ${facility.address}',
    );
  }

  static String _dateLabel(DateTime value) {
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  static String _hoursShort(CareFacility facility) {
    return 'See schedule';
  }

  static CareServiceInfo _serviceInfo(String service, {required bool open}) {
    final key = service.toLowerCase();
    final icon = switch (true) {
      _ when key.contains('emergency') => Icons.emergency_rounded,
      _ when key.contains('hospital') || key.contains('inpatient') =>
        Icons.bed_rounded,
      _ when key.contains('laborator') => Icons.science_rounded,
      _
          when key.contains('x-ray') ||
              key.contains('xray') ||
              key.contains('ultrasound') =>
        Icons.document_scanner_rounded,
      _ when key.contains('matern') || key.contains('prenatal') =>
        Icons.favorite_rounded,
      _ when key.contains('pharmac') || key.contains('medicine') =>
        Icons.medication_rounded,
      _ when key.contains('immun') || key.contains('vaccin') =>
        Icons.vaccines_rounded,
      _ when key.contains('dental') => Icons.medical_information_rounded,
      _ when key.contains('mental') || key.contains('psych') =>
        Icons.psychology_rounded,
      _ when key.contains('referral') => Icons.alt_route_rounded,
      _ => Icons.medical_services_rounded,
    };
    final color = switch (true) {
      _ when key.contains('laborator') => EcColors.blue800,
      _ when key.contains('x-ray') || key.contains('xray') => EcColors.blue800,
      _ when key.contains('matern') => EcColors.violet,
      _ when key.contains('pharmac') || key.contains('medicine') =>
        EcColors.amber800,
      _ => EcColors.emerald700,
    };
    final soft = switch (true) {
      _
          when key.contains('laborator') ||
              key.contains('x-ray') ||
              key.contains('xray') =>
        EcColors.blueSoft,
      _ when key.contains('matern') => EcColors.violetSoft,
      _ when key.contains('pharmac') || key.contains('medicine') =>
        EcColors.amberSoft,
      _ => EcColors.mint,
    };
    return CareServiceInfo(
      name: service,
      detail: 'Listed in the published record. Availability today is not '
          'confirmed online — ask the facility desk.',
      state: open ? CareServiceState.unknown : CareServiceState.closed,
      confirmed: open
          ? 'Availability not confirmed'
          : 'Facility closed by published hours',
      icon: icon,
      color: color,
      soft: soft,
    );
  }
}
