import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import 'care_models.dart';

/// How a service is behaving right now, as far as the LGU record knows.
enum CareServiceState { available, limited, unavailable, closed }

extension CareServiceStateX on CareServiceState {
  String get label => switch (this) {
    CareServiceState.available => 'Available',
    CareServiceState.limited => 'Limited',
    CareServiceState.unavailable => 'Unavailable',
    CareServiceState.closed => 'Closed',
  };

  Color get color => switch (this) {
    CareServiceState.available => EcColors.emerald700,
    CareServiceState.limited => EcColors.amber800,
    CareServiceState.unavailable => EcColors.red,
    CareServiceState.closed => EcColors.muted,
  };

  Color get soft => switch (this) {
    CareServiceState.available => EcColors.mint,
    CareServiceState.limited => EcColors.amberSoft,
    CareServiceState.unavailable => EcColors.redSoft,
    CareServiceState.closed => EcColors.surface2,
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

/// The citizen-facing information layer for one facility. The map screen owns
/// live GPS and routes; this profile owns the LGU-side service and public
/// information that the facility screen presents.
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

  factory CareFacilityProfile.forFacility(
    CareFacility facility, {
    DateTime? recordAt,
  }) {
    final visitAt =
        recordAt ??
        DateTime.now().subtract(const Duration(hours: 2, minutes: 10));
    final visitDay = _relativeDay(visitAt);
    final visitTime = _time(visitAt);
    final isHospital = facility.kind == FacilityKind.hospital;
    final isOpen = facility.isOpenNow;
    final phone = facility.hasPhone ? facility.phone : 'No verified phone yet';

    final liveTitle = switch (true) {
      _ when !isOpen => 'Closed now · call ahead',
      _ when isHospital && facility.open24 => 'Open · emergency care available',
      _ when facility.open24 => 'Open 24/7',
      _ => 'Open now · walk-ins welcome',
    };

    final liveStats = <CareLiveStat>[
      if (isHospital) ...[
        CareLiveStat(
          value: facility.id == 'cabadbaran-district'
              ? '2'
              : facility.id == 'duay-hospital'
              ? '4'
              : '—',
          label: 'ER beds',
        ),
        const CareLiveStat(value: '0', label: 'Diversions'),
        CareLiveStat(
          value: facility.open24 ? '24/7' : 'Limited',
          label: 'ER coverage',
        ),
      ] else ...[
        CareLiveStat(value: isOpen ? 'Yes' : 'No', label: 'Walk-ins'),
        CareLiveStat(
          value: facility.open24 ? '24/7' : 'Today',
          label: facility.open24 ? 'Coverage' : 'Last confirmed',
        ),
        CareLiveStat(
          value: facility.verified ? 'LGU' : 'Public',
          label: 'Record source',
        ),
      ],
    ];

    return CareFacilityProfile(
      office: 'Cabadbaran City Health Office',
      fieldVisitLabel: 'Field visit $visitDay at $visitTime',
      liveUpdatedLabel: '$visitDay at $visitTime',
      publishedLabel: 'Published',
      recordVersion: 'v7',
      liveTitle: liveTitle,
      liveNote: isHospital
          ? '${isOpen ? 'No diversion reported.' : 'ER status not confirmed right now.'} On-duty desk: $phone'
          : '${isOpen ? 'Walk-ins reported open.' : 'Phone ahead before travelling.'} Desk: $phone',
      liveStats: liveStats,
      services: [
        for (final service in facility.services)
          _serviceInfo(facility, service, confirmed: '$visitDay at $visitTime'),
      ],
      publicInfo: _publicInfo(facility),
      sources: [
        CareSourceInfo(
          title: 'LGU field survey',
          detail: 'Cabadbaran City Health Office · $visitDay at $visitTime',
          icon: Icons.groups_rounded,
          primary: true,
        ),
        CareSourceInfo(
          title: 'Phone confirmation',
          detail:
              '${facility.hasPhone ? facility.phone : 'Facility desk'} · $visitDay at 09:10',
          icon: Icons.call_rounded,
        ),
        CareSourceInfo(
          title: 'Official facility document',
          detail: 'Service list and PhilHealth accreditation · 12 Nov 2026',
          icon: Icons.description_rounded,
        ),
      ],
      entranceLabel: isHospital
          ? 'Emergency Room, ${facility.address}'
          : 'Main entrance, ${facility.address}',
    );
  }

  static CareServiceInfo _serviceInfo(
    CareFacility facility,
    String service, {
    required String confirmed,
  }) {
    final key = service.toLowerCase();
    final open = facility.isOpenNow;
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
      _ when key.contains('emergency') => EcColors.emerald700,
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
    final detail = switch (true) {
      _ when key.contains('emergency') =>
        'Adult and pediatric triage · ${facility.open24 ? '24/7' : 'during hours'} · ER entrance',
      _ when key.contains('hospital') || key.contains('inpatient') =>
        'Ward and private rooms · referral may be required',
      _ when key.contains('laborator') =>
        'CBC, urinalysis and blood chemistry · same-day results',
      _ when key.contains('x-ray') || key.contains('xray') =>
        'Walk-in imaging during facility hours · bring previous films',
      _ when key.contains('ultrasound') =>
        'Walk-in imaging during facility hours · doctor request preferred',
      _ when key.contains('matern') || key.contains('maternal') =>
        'Prenatal, delivery and postpartum · call ahead for transfer',
      _ when key.contains('pharmac') =>
        'Medicine dispensing · ER stock may be separate',
      _ when key.contains('medicine') =>
        'Over-the-counter and prescribed medicine',
      _ when key.contains('immun') || key.contains('vaccin') =>
        'Routine immunization · bring the child health record',
      _ when key.contains('dental') =>
        'Dental consultation and oral care · by appointment',
      _ when key.contains('mental') || key.contains('psych') =>
        'Counseling and mental health support · confidential',
      _ when key.contains('referral') =>
        'Referral desk coordinates transfers to higher-level care',
      _ when key.contains('consultation') || key.contains('primary care') =>
        'Walk-in consultation with a primary-care clinician',
      _ when key.contains('general medicine') =>
        'General medicine consultation for adults and children',
      _ => 'Confirmed service · ask the desk for today’s availability',
    };
    final state = !open
        ? CareServiceState.closed
        : key.contains('x-ray') ||
              key.contains('xray') ||
              key.contains('ultrasound')
        ? CareServiceState.limited
        : key.contains('pharmac') && facility.id == 'cabadbaran-district'
        ? CareServiceState.unavailable
        : CareServiceState.available;
    return CareServiceInfo(
      name: service,
      detail: detail,
      state: state,
      confirmed: state == CareServiceState.closed
          ? 'Last confirmed $confirmed'
          : 'Confirmed $confirmed',
      icon: icon,
      color: color,
      soft: soft,
    );
  }

  static List<CareInfoTile> _publicInfo(CareFacility facility) {
    final isHospital = facility.kind == FacilityKind.hospital;
    final isClinic = facility.kind == FacilityKind.clinic;
    final isPharmacy = facility.kind == FacilityKind.pharmacy;
    return [
      CareInfoTile(
        label: 'PhilHealth',
        value: isPharmacy
            ? 'Not applicable to pharmacy purchases'
            : isHospital
            ? 'Accepted for inpatient and ER stabilization'
            : 'Accepted for consultations where accredited',
        icon: Icons.account_balance_wallet_rounded,
      ),
      CareInfoTile(
        label: 'Requirements',
        value: isPharmacy
            ? 'Prescription for regulated medicines · valid ID for discounts'
            : isHospital
            ? 'Valid ID · referral if transferring · PhilHealth number'
            : 'Valid ID · consultation fee · PhilHealth number',
        icon: Icons.description_rounded,
      ),
      CareInfoTile(
        label: 'Accessibility',
        value: isPharmacy || facility.kind == FacilityKind.laboratory
            ? 'Street-level entrance · assisted entry available'
            : 'Wheelchair ramp at entrance · assisted entry available',
        icon: Icons.accessibility_new_rounded,
      ),
      CareInfoTile(
        label: 'Parking & drop-off',
        value: isHospital
            ? 'On-site slots · ER drop-off beside the red sign'
            : 'Roadside parking only · keep the entrance clear',
        icon: Icons.local_parking_rounded,
      ),
      CareInfoTile(
        label: 'Visiting hours',
        value: isHospital
            ? '9:00–11:00 AM · 3:00–5:00 PM daily'
            : isClinic
            ? 'No visiting hours · consultations during open hours'
            : 'Not applicable',
        icon: Icons.schedule_rounded,
      ),
      CareInfoTile(
        label: 'Referral',
        value: isHospital
            ? 'Call the ER desk before transfer · no online referral yet'
            : isClinic
            ? 'Walk-ins accepted · referral desk can assist'
            : 'No referral needed for routine purchases',
        icon: Icons.alt_route_rounded,
      ),
    ];
  }

  static String _relativeDay(DateTime value) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(value.year, value.month, value.day);
    final difference = today.difference(day).inDays;
    return switch (difference) {
      0 => 'today',
      1 => 'yesterday',
      _ => '$difference days ago',
    };
  }

  static String _time(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}
