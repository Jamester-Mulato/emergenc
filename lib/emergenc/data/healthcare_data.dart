import 'dart:async';

/// Facility and assistance records shared by the LGU verifier console and the
/// citizen navigator.
///
/// The shapes mirror the published Supabase views (`public_facility_card`,
/// `public_facility_detail`) so the in-memory repository used for design review
/// can be replaced by a live repository without changing the screens.

enum PublicationState { draft, verified, published, archived }

extension PublicationStateX on PublicationState {
  String get label => switch (this) {
    PublicationState.draft => 'Draft',
    PublicationState.verified => 'Verified',
    PublicationState.published => 'Published',
    PublicationState.archived => 'Archived',
  };
}

enum ServiceAvailability { available, limited, unavailable, unknown }

extension ServiceAvailabilityX on ServiceAvailability {
  String get label => switch (this) {
    ServiceAvailability.available => 'Available',
    ServiceAvailability.limited => 'Limited',
    ServiceAvailability.unavailable => 'Unavailable',
    ServiceAvailability.unknown => 'Unknown',
  };
}

enum ErStatus { open, limited, divert, closed, unknown }

extension ErStatusX on ErStatus {
  String get label => switch (this) {
    ErStatus.open => 'Open',
    ErStatus.limited => 'Limited',
    ErStatus.divert => 'Divert',
    ErStatus.closed => 'Closed',
    ErStatus.unknown => 'Unknown',
  };
}

enum AdmissionStatus { accepting, notAccepting, unknown }

extension AdmissionStatusX on AdmissionStatus {
  String get label => switch (this) {
    AdmissionStatus.accepting => 'Accepting admissions',
    AdmissionStatus.notAccepting => 'Not accepting',
    AdmissionStatus.unknown => 'Unknown',
  };
}

enum AmbulanceStatus { available, unavailable, unknown }

extension AmbulanceStatusX on AmbulanceStatus {
  String get label => switch (this) {
    AmbulanceStatus.available => 'Available',
    AmbulanceStatus.unavailable => 'Unavailable',
    AmbulanceStatus.unknown => 'Unknown',
  };
}

/// How much EmergenC can vouch for a piece of information.
enum TrustState { lguVerified, sourceVerified, discovered, stale, archived }

extension TrustStateX on TrustState {
  String get label => switch (this) {
    TrustState.lguVerified => 'LGU verified',
    TrustState.sourceVerified => 'Source verified',
    TrustState.discovered => 'Discovered',
    TrustState.stale => 'Stale',
    TrustState.archived => 'Archived',
  };
}

class FacilityService {
  const FacilityService({
    required this.name,
    this.availability = ServiceAvailability.unknown,
    this.note = '',
    this.lastVerifiedAt,
  });

  final String name;
  final ServiceAvailability availability;
  final String note;
  final DateTime? lastVerifiedAt;
}

class FacilityContact {
  const FacilityContact({
    required this.purpose,
    required this.number,
    this.hours = '',
    this.verifiedAt,
  });

  final String purpose;
  final String number;
  final String hours;
  final DateTime? verifiedAt;
}

class FacilityAccreditation {
  const FacilityAccreditation({
    required this.kind,
    required this.value,
    this.source = '',
  });

  final String kind;
  final String value;
  final String source;
}

class FacilityRecord {
  const FacilityRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.ownership,
    required this.address,
    required this.barangay,
    required this.latitude,
    required this.longitude,
    this.commonName = '',
    this.description = '',
    this.entranceLatitude,
    this.entranceLongitude,
    this.entranceNote = '',
    this.landmark = '',
    this.contacts = const [],
    this.hoursSummary = '',
    this.services = const [],
    this.accreditations = const [],
    this.publication = PublicationState.draft,
    this.verifiedBy,
    this.verifiedAt,
    this.nextReviewAt,
    this.operatorName,
    this.operatorPhone,
    this.operatorActive = false,
    this.erStatus = ErStatus.unknown,
    this.erUpdatedAt,
    this.admission = AdmissionStatus.unknown,
    this.ambulance = AmbulanceStatus.unknown,
    this.operationalNote = '',
    this.operationalUpdatedAt,
    this.operationalSource = '',
    this.provenance = '',
  });

  final String id;
  final String name;
  final String commonName;
  final String type;
  final String ownership;
  final String description;
  final String address;
  final String barangay;
  final double latitude;
  final double longitude;
  final double? entranceLatitude;
  final double? entranceLongitude;
  final String entranceNote;
  final String landmark;
  final List<FacilityContact> contacts;
  final String hoursSummary;
  final List<FacilityService> services;
  final List<FacilityAccreditation> accreditations;
  final PublicationState publication;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? nextReviewAt;
  final String? operatorName;
  final String? operatorPhone;
  final bool operatorActive;
  final ErStatus erStatus;
  final DateTime? erUpdatedAt;
  final AdmissionStatus admission;
  final AmbulanceStatus ambulance;
  final String operationalNote;
  final DateTime? operationalUpdatedAt;
  final String operationalSource;
  final String provenance;

  bool get hasEntrance => entranceLatitude != null && entranceLongitude != null;

  bool get needsReview {
    final due = nextReviewAt;
    return due == null || due.isBefore(DateTime.now());
  }

  /// Operational status is only "live" for the first hour; after that it is
  /// shown as stale and the citizen is told to call ahead.
  bool get operationalIsFresh {
    final at = operationalUpdatedAt;
    if (at == null) return false;
    return DateTime.now().difference(at) < const Duration(hours: 1);
  }

  FacilityRecord copyWith({
    String? name,
    String? commonName,
    String? type,
    String? ownership,
    String? description,
    String? address,
    String? barangay,
    double? latitude,
    double? longitude,
    double? entranceLatitude,
    double? entranceLongitude,
    String? entranceNote,
    String? landmark,
    List<FacilityContact>? contacts,
    String? hoursSummary,
    List<FacilityService>? services,
    List<FacilityAccreditation>? accreditations,
    PublicationState? publication,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? nextReviewAt,
    String? operatorName,
    String? operatorPhone,
    bool? operatorActive,
    ErStatus? erStatus,
    DateTime? erUpdatedAt,
    AdmissionStatus? admission,
    AmbulanceStatus? ambulance,
    String? operationalNote,
    DateTime? operationalUpdatedAt,
    String? operationalSource,
    String? provenance,
  }) {
    return FacilityRecord(
      id: id,
      name: name ?? this.name,
      commonName: commonName ?? this.commonName,
      type: type ?? this.type,
      ownership: ownership ?? this.ownership,
      description: description ?? this.description,
      address: address ?? this.address,
      barangay: barangay ?? this.barangay,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      entranceLatitude: entranceLatitude ?? this.entranceLatitude,
      entranceLongitude: entranceLongitude ?? this.entranceLongitude,
      entranceNote: entranceNote ?? this.entranceNote,
      landmark: landmark ?? this.landmark,
      contacts: contacts ?? this.contacts,
      hoursSummary: hoursSummary ?? this.hoursSummary,
      services: services ?? this.services,
      accreditations: accreditations ?? this.accreditations,
      publication: publication ?? this.publication,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      operatorName: operatorName ?? this.operatorName,
      operatorPhone: operatorPhone ?? this.operatorPhone,
      operatorActive: operatorActive ?? this.operatorActive,
      erStatus: erStatus ?? this.erStatus,
      erUpdatedAt: erUpdatedAt ?? this.erUpdatedAt,
      admission: admission ?? this.admission,
      ambulance: ambulance ?? this.ambulance,
      operationalNote: operationalNote ?? this.operationalNote,
      operationalUpdatedAt: operationalUpdatedAt ?? this.operationalUpdatedAt,
      operationalSource: operationalSource ?? this.operationalSource,
      provenance: provenance ?? this.provenance,
    );
  }
}

class AssistanceSourceRef {
  const AssistanceSourceRef({
    required this.title,
    required this.url,
    this.organization = '',
  });

  final String title;
  final String url;
  final String organization;
}

class AssistanceProgramme {
  const AssistanceProgramme({
    required this.id,
    required this.name,
    required this.agency,
    required this.category,
    required this.description,
    this.benefit = '',
    this.eligibility = '',
    this.requirements = const [],
    this.coverage = '',
    this.applicationAt = '',
    this.contact = '',
    this.sourceUrl = '',
    this.trust = TrustState.discovered,
    this.lastCheckedAt,
    this.publication = PublicationState.draft,
    this.conflict = '',
    this.sources = const [],
    this.lastVerifiedAt,
    this.applicationDeadline,
  });

  final String id;
  final String name;
  final String agency;
  final String category;
  final String description;
  final String benefit;
  final String eligibility;
  final List<String> requirements;
  final String coverage;
  final String applicationAt;
  final String contact;
  final String sourceUrl;
  final TrustState trust;
  final DateTime? lastCheckedAt;
  final PublicationState publication;
  final String conflict;
  final List<AssistanceSourceRef> sources;
  final DateTime? lastVerifiedAt;
  final DateTime? applicationDeadline;

  bool get isStale {
    final checked = lastCheckedAt;
    if (checked == null) return true;
    return DateTime.now().difference(checked) > const Duration(days: 180);
  }

  AssistanceProgramme copyWith({
    String? name,
    String? agency,
    String? category,
    String? description,
    String? benefit,
    String? eligibility,
    List<String>? requirements,
    String? coverage,
    String? applicationAt,
    String? contact,
    String? sourceUrl,
    TrustState? trust,
    DateTime? lastCheckedAt,
    PublicationState? publication,
    String? conflict,
    List<AssistanceSourceRef>? sources,
    DateTime? lastVerifiedAt,
    DateTime? applicationDeadline,
  }) {
    return AssistanceProgramme(
      id: id,
      name: name ?? this.name,
      agency: agency ?? this.agency,
      category: category ?? this.category,
      description: description ?? this.description,
      benefit: benefit ?? this.benefit,
      eligibility: eligibility ?? this.eligibility,
      requirements: requirements ?? this.requirements,
      coverage: coverage ?? this.coverage,
      applicationAt: applicationAt ?? this.applicationAt,
      contact: contact ?? this.contact,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      trust: trust ?? this.trust,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      publication: publication ?? this.publication,
      conflict: conflict ?? this.conflict,
      sources: sources ?? this.sources,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      applicationDeadline: applicationDeadline ?? this.applicationDeadline,
    );
  }
}

class AssistanceSource {
  const AssistanceSource({
    required this.name,
    required this.url,
    required this.type,
    required this.cadence,
    required this.reliability,
    this.lastRunAt,
    this.lastSuccessAt,
    this.health = SourceHealth.ok,
    this.note = '',
  });

  final String name;
  final String url;
  final String type;
  final String cadence;
  final String reliability;
  final DateTime? lastRunAt;
  final DateTime? lastSuccessAt;
  final SourceHealth health;
  final String note;
}

enum SourceHealth { ok, delayed, failing, disabled }

extension SourceHealthX on SourceHealth {
  String get label => switch (this) {
    SourceHealth.ok => 'Healthy',
    SourceHealth.delayed => 'Delayed',
    SourceHealth.failing => 'Failing',
    SourceHealth.disabled => 'Disabled',
  };
}

/// Read side of the backend. The sample implementation is honest about being
/// sample data; a Supabase-backed implementation can replace it at runtime.
abstract class HealthcareRepository {
  Future<List<FacilityRecord>> facilities({bool preferCache = false});
  Future<List<AssistanceProgramme>> programmes({bool preferCache = false});
  Future<List<AssistanceSource>> assistanceSources();
  Future<void> saveFacility(FacilityRecord record);
  Future<void> saveProgramme(AssistanceProgramme programme);
  bool get isSampleData;
  bool get usingCache;
  DateTime? get lastSyncedAt;
}

class SampleHealthcareRepository implements HealthcareRepository {
  SampleHealthcareRepository();

  final List<FacilityRecord> _facilities = List<FacilityRecord>.of(
    sampleFacilities,
  );
  final List<AssistanceProgramme> _programmes = List<AssistanceProgramme>.of(
    sampleProgrammes,
  );

  @override
  Future<List<FacilityRecord>> facilities({bool preferCache = false}) async =>
      List<FacilityRecord>.unmodifiable(_facilities);

  @override
  Future<List<AssistanceProgramme>> programmes({
    bool preferCache = false,
  }) async => List<AssistanceProgramme>.unmodifiable(_programmes);

  @override
  Future<List<AssistanceSource>> assistanceSources() async =>
      sampleAssistanceSources;

  @override
  bool get isSampleData => true;

  @override
  bool get usingCache => false;

  @override
  DateTime? get lastSyncedAt => null;

  @override
  Future<void> saveFacility(FacilityRecord record) async {
    final index = _facilities.indexWhere((item) => item.id == record.id);
    if (index < 0) {
      _facilities.insert(0, record);
    } else {
      _facilities[index] = record;
    }
  }

  @override
  Future<void> saveProgramme(AssistanceProgramme programme) async {
    final index = _programmes.indexWhere((item) => item.id == programme.id);
    if (index < 0) {
      _programmes.insert(0, programme);
    } else {
      _programmes[index] = programme;
    }
  }
}


DateTime _daysAgo(int days) =>
    DateTime.now().subtract(Duration(days: days));

DateTime _hoursAgo(int hours) =>
    DateTime.now().subtract(Duration(hours: hours));

final List<FacilityRecord> sampleFacilities = [
  FacilityRecord(
    id: 'cabadbaran-district',
    name: 'Cabadbaran District Hospital',
    commonName: 'CDH',
    type: 'District hospital',
    ownership: 'Agusan del Norte provincial government',
    description:
        'Public secondary hospital serving Cabadbaran and nearby municipalities. '
        'Emergency room, inpatient wards, laboratory, imaging and pharmacy on site.',
    address: 'Barangay 9, Cabadbaran City',
    barangay: 'Barangay 9',
    latitude: 9.1228,
    longitude: 125.5345,
    entranceLatitude: 9.1231,
    entranceLongitude: 125.5340,
    entranceNote: 'ER entrance is on the north side, facing the ambulance bay.',
    landmark: 'Beside the city plaza',
    hoursSummary: 'ER 24/7 · OPD Mon–Fri 8:00–17:00',
    publication: PublicationState.published,
    verifiedBy: 'CHO — M. Lim',
    verifiedAt: _daysAgo(12),
    nextReviewAt: DateTime.now().add(const Duration(days: 170)),
    provenance: 'DOH facility registry · on-site verification 2026-11-17',
    contacts: [
      FacilityContact(
        purpose: 'Main line',
        number: '(085) 818-1234',
        verifiedAt: _daysAgo(12),
      ),
      FacilityContact(
        purpose: 'Emergency room',
        number: '(085) 818-1235',
        hours: '24/7',
        verifiedAt: _daysAgo(12),
      ),
      FacilityContact(
        purpose: 'Administration',
        number: '(085) 818-1236',
        hours: 'Mon–Fri 8:00–17:00',
        verifiedAt: _daysAgo(12),
      ),
    ],
    services: const [
      FacilityService(
        name: 'Emergency room',
        availability: ServiceAvailability.available,
      ),
      FacilityService(
        name: 'Laboratory',
        availability: ServiceAvailability.available,
        note: '24/7 stat tests; routine results within 24 hours.',
      ),
      FacilityService(
        name: 'Imaging',
        availability: ServiceAvailability.limited,
        note: 'X-ray 24/7. Ultrasound Mon–Sat mornings.',
      ),
      FacilityService(
        name: 'Pharmacy',
        availability: ServiceAvailability.available,
        note: 'Inpatient and discharge prescriptions.',
      ),
      FacilityService(
        name: 'Maternity',
        availability: ServiceAvailability.available,
      ),
    ],
    accreditations: const [
      FacilityAccreditation(
        kind: 'DOH licence',
        value: 'DOH–HOS–2026–0142',
        source: 'DOH licensing record',
      ),
      FacilityAccreditation(
        kind: 'PhilHealth',
        value: 'Accredited — Level 2',
        source: 'PhilHealth accreditation list',
      ),
    ],
    operatorName: 'R. Santos',
    operatorPhone: '+63 917 555 0101',
    operatorActive: true,
    erStatus: ErStatus.open,
    erUpdatedAt: _hoursAgo(1),
    admission: AdmissionStatus.accepting,
    ambulance: AmbulanceStatus.available,
    operationalNote: 'ER queue is moderate. Two ambulance units in service.',
    operationalUpdatedAt: _hoursAgo(1),
    operationalSource: 'Facility operator — R. Santos',
  ),
  FacilityRecord(
    id: 'duay-hospital',
    name: 'Duay General Hospital',
    type: 'Private hospital',
    ownership: 'Duay Medical Group',
    description:
        'Private general hospital with emergency room, surgery and dialysis.',
    address: 'Barangay 4, Cabadbaran City',
    barangay: 'Barangay 4',
    latitude: 9.1189,
    longitude: 125.5311,
    entranceLatitude: 9.1192,
    entranceLongitude: 125.5307,
    entranceNote: 'Patient drop-off at the main gate; lobby entrance.',
    hoursSummary: 'ER 24/7 · OPD Mon–Sat 8:00–18:00',
    publication: PublicationState.published,
    verifiedBy: 'CHO — J. Cruz',
    verifiedAt: _daysAgo(30),
    nextReviewAt: DateTime.now().add(const Duration(days: 60)),
    provenance: 'PhilHealth accreditation list · phone confirmation 2026-10-30',
    contacts: [
      FacilityContact(
        purpose: 'Emergency room',
        number: '(085) 818-2210',
        hours: '24/7',
        verifiedAt: _daysAgo(30),
      ),
      FacilityContact(
        purpose: 'Dialysis unit',
        number: '(085) 818-2214',
        hours: 'Mon–Sat 6:00–18:00',
        verifiedAt: _daysAgo(30),
      ),
    ],
    services: const [
      FacilityService(
        name: 'Emergency room',
        availability: ServiceAvailability.available,
      ),
      FacilityService(
        name: 'Dialysis',
        availability: ServiceAvailability.limited,
        note: 'Six chairs; booking required.',
      ),
      FacilityService(
        name: 'Surgery',
        availability: ServiceAvailability.available,
      ),
      FacilityService(name: 'Pharmacy', availability: ServiceAvailability.unknown),
    ],
    accreditations: const [
      FacilityAccreditation(
        kind: 'PhilHealth',
        value: 'Accredited — Level 1',
        source: 'PhilHealth accreditation list',
      ),
    ],
    operatorName: 'J. Cruz',
    operatorPhone: '+63 917 555 0102',
    operatorActive: true,
    erStatus: ErStatus.limited,
    erUpdatedAt: _hoursAgo(3),
    admission: AdmissionStatus.accepting,
    ambulance: AmbulanceStatus.unknown,
    operationalNote: 'Dialysis at capacity today. ER accepting medical cases.',
    operationalUpdatedAt: _hoursAgo(3),
    operationalSource: 'Facility operator — J. Cruz',
  ),
  FacilityRecord(
    id: 'city-health-office',
    name: 'Cabadbaran City Health Office',
    type: 'City health office',
    ownership: 'Cabadbaran City government',
    description:
        'Primary care, immunisation, maternal health and referral office for the city.',
    address: 'City Hall compound, Cabadbaran City',
    barangay: 'Barangay 8',
    latitude: 9.1246,
    longitude: 125.5358,
    entranceLatitude: 9.1248,
    entranceLongitude: 125.5360,
    entranceNote: 'Ground-floor entrance beside the city hall annex.',
    hoursSummary: 'Mon–Fri 8:00–17:00 · closed weekends',
    publication: PublicationState.published,
    verifiedBy: 'CHO — M. Lim',
    verifiedAt: _daysAgo(45),
    nextReviewAt: DateTime.now().add(const Duration(days: 120)),
    provenance: 'City Health Office records',
    contacts: [
      FacilityContact(
        purpose: 'Main line',
        number: '(085) 818-3000',
        hours: 'Mon–Fri 8:00–17:00',
        verifiedAt: _daysAgo(45),
      ),
    ],
    services: const [
      FacilityService(
        name: 'Primary care',
        availability: ServiceAvailability.available,
      ),
      FacilityService(
        name: 'Immunisation',
        availability: ServiceAvailability.available,
        note: 'Mon–Fri mornings.',
      ),
      FacilityService(
        name: 'Maternal health',
        availability: ServiceAvailability.available,
      ),
      FacilityService(
        name: 'Laboratory',
        availability: ServiceAvailability.limited,
        note: 'Basic tests only; referred to CDH for others.',
      ),
    ],
    accreditations: const [
      FacilityAccreditation(
        kind: 'PhilHealth',
        value: 'Accredited — primary care',
        source: 'PhilHealth accreditation list',
      ),
    ],
    erStatus: ErStatus.unknown,
    admission: AdmissionStatus.unknown,
    ambulance: AmbulanceStatus.unknown,
    operationalNote: 'No emergency room. Refer emergencies to CDH or call 911.',
    operationalUpdatedAt: _daysAgo(20),
    operationalSource: 'City Health Office',
  ),
  FacilityRecord(
    id: 'rhu-tubay',
    name: 'Rural Health Unit — Tubay',
    type: 'Rural health unit',
    ownership: 'Tubay municipal government',
    description:
        'Municipal primary care unit with birthing facility and referral pathway.',
    address: 'Poblacion, Tubay',
    barangay: 'Poblacion',
    latitude: 9.1667,
    longitude: 125.5247,
    hoursSummary: 'Mon–Fri 8:00–17:00 · birthing unit 24/7',
    publication: PublicationState.verified,
    verifiedBy: 'CHO — J. Cruz',
    verifiedAt: _daysAgo(8),
    nextReviewAt: DateTime.now().add(const Duration(days: 180)),
    provenance: 'Municipal health officer confirmation',
    contacts: [
      FacilityContact(
        purpose: 'Main line',
        number: '(085) 818-4400',
        hours: 'Mon–Fri 8:00–17:00',
        verifiedAt: _daysAgo(8),
      ),
    ],
    services: const [
      FacilityService(
        name: 'Primary care',
        availability: ServiceAvailability.available,
      ),
      FacilityService(
        name: 'Maternity',
        availability: ServiceAvailability.available,
        note: 'Birthing unit open 24/7.',
      ),
      FacilityService(
        name: 'Dialysis',
        availability: ServiceAvailability.unavailable,
      ),
    ],
    operatorName: 'N. Bautista',
    operatorPhone: '+63 917 555 0103',
    operatorActive: false,
    erStatus: ErStatus.unknown,
    admission: AdmissionStatus.unknown,
    ambulance: AmbulanceStatus.unknown,
    operationalNote: '',
    operationalSource: '',
  ),
  FacilityRecord(
    id: 'santiago-birthing',
    name: 'Santiago Birthing Home',
    type: 'Birthing home',
    ownership: 'Private',
    description: 'Licensed birthing home with midwife-led delivery care.',
    address: 'Barangay 2, Cabadbaran City',
    barangay: 'Barangay 2',
    latitude: 9.1201,
    longitude: 125.5372,
    entranceLatitude: 9.1203,
    entranceLongitude: 125.5375,
    hoursSummary: '24/7 on-call',
    publication: PublicationState.draft,
    nextReviewAt: _daysAgo(3),
    provenance: 'Operator submission — awaiting CHO review',
    contacts: const [],
    services: const [
      FacilityService(
        name: 'Maternity',
        availability: ServiceAvailability.available,
        note: 'Midwife-led deliveries; no surgical backup.',
      ),
      FacilityService(
        name: 'Emergency room',
        availability: ServiceAvailability.unavailable,
      ),
    ],
    erStatus: ErStatus.unknown,
    admission: AdmissionStatus.unknown,
    ambulance: AmbulanceStatus.unknown,
  ),
];

final List<AssistanceProgramme> sampleProgrammes = [
  AssistanceProgramme(
    id: 'malasakit',
    name: 'Malasakit Center — hospital bill assistance',
    agency: 'DOH / Malasakit Center',
    category: 'Hospital bills',
    description:
        'One-stop desk inside participating hospitals that coordinates medical '
        'financial assistance from PhilHealth, PCSO, DSWD and the LGU.',
    benefit: 'Partial or full coverage of hospital charges, subject to assessment.',
    eligibility:
        'Indigent or financially disadvantaged patient admitted in a participating hospital.',
    requirements: const [
      'Hospital bill or statement of account',
      'Valid government ID',
      'PhilHealth ID or member record, if available',
      'Certificate of indigency, if requested',
    ],
    coverage: 'Participating hospitals in Agusan del Norte',
    applicationAt: 'Malasakit Center desk, Cabadbaran District Hospital',
    contact: '(085) 818-1234 local 210',
    sourceUrl: 'https://doh.gov.ph/malasakit-center',
    trust: TrustState.sourceVerified,
    lastCheckedAt: _daysAgo(21),
    publication: PublicationState.published,
  ),
  AssistanceProgramme(
    id: 'aics',
    name: 'AICS — Assistance to Individuals in Crisis Situation',
    agency: 'DSWD',
    category: 'Financial aid',
    description:
        'Crisis assistance for medical, burial, transportation and other urgent needs.',
    benefit: 'Cash or guarantee letter depending on assessment.',
    eligibility:
        'Individuals or families in crisis, assessed by a DSWD social worker.',
    requirements: const [
      'Barangay certification or certificate of indigency',
      'Valid ID',
      'Supporting documents: medical abstract, bill, or death certificate',
    ],
    coverage: 'Region XIII — through the nearest DSWD office',
    applicationAt: 'DSWD Field Office XIII, Butuan City',
    contact: '(085) 342-5616',
    sourceUrl: 'https://www.dswd.gov.ph/aics/',
    trust: TrustState.lguVerified,
    lastCheckedAt: _daysAgo(9),
    publication: PublicationState.published,
  ),
  AssistanceProgramme(
    id: 'pcso-medical',
    name: 'PCSO Medical Assistance',
    agency: 'Philippine Charity Sweepstakes Office',
    category: 'Medical assistance',
    description:
        'Individual medical assistance for hospitalisation, dialysis, chemotherapy '
        'and other treatment costs.',
    benefit: 'Guarantee letter or reimbursement, subject to PCSO evaluation.',
    eligibility: 'Filipino citizen with a medical need and supporting documents.',
    requirements: const [
      'PCSO request form',
      'Medical abstract or clinical summary',
      'Hospital bill or estimate',
      'Valid ID and proof of residency',
    ],
    coverage: 'Nationwide',
    applicationAt: 'PCSO branch or partner hospital',
    contact: '(02) 8846-3456',
    sourceUrl: 'https://www.pcso.gov.ph/',
    trust: TrustState.discovered,
    lastCheckedAt: _daysAgo(140),
    publication: PublicationState.draft,
    conflict: 'Two source pages list different hotline numbers.',
  ),
  AssistanceProgramme(
    id: 'philhealth-dialysis',
    name: 'PhilHealth dialysis benefit',
    agency: 'PhilHealth',
    category: 'Dialysis',
    description:
        'Case-rate coverage for outpatient haemodialysis sessions for eligible members.',
    benefit: 'Coverage per session, subject to PhilHealth case rates.',
    eligibility: 'Active PhilHealth member or dependent with dialysis prescription.',
    requirements: const [
      'PhilHealth ID or member record',
      'Dialysis prescription and clinical summary',
      'Accredited dialysis facility',
    ],
    coverage: 'Nationwide, accredited facilities',
    applicationAt: 'Accredited dialysis unit',
    contact: 'PhilHealth hotline 8441-7442',
    sourceUrl: 'https://www.philhealth.gov.ph/',
    trust: TrustState.sourceVerified,
    lastCheckedAt: _daysAgo(60),
    publication: PublicationState.published,
  ),
];

final List<AssistanceSource> sampleAssistanceSources = [
  AssistanceSource(
    name: 'DSWD Field Office XIII',
    url: 'https://www.dswd.gov.ph/',
    type: 'Agency website',
    cadence: 'Weekly',
    reliability: 'High',
    lastRunAt: _hoursAgo(6),
    lastSuccessAt: _hoursAgo(6),
  ),
  AssistanceSource(
    name: 'PCSO programme pages',
    url: 'https://www.pcso.gov.ph/',
    type: 'Agency website',
    cadence: 'Weekly',
    reliability: 'Medium',
    lastRunAt: _hoursAgo(6),
    lastSuccessAt: _daysAgo(9),
    health: SourceHealth.delayed,
    note: 'Two programme pages timed out on the last run.',
  ),
  AssistanceSource(
    name: 'PhilHealth advisories',
    url: 'https://www.philhealth.gov.ph/',
    type: 'Agency website',
    cadence: 'Weekly',
    reliability: 'High',
    lastRunAt: _hoursAgo(6),
    lastSuccessAt: _hoursAgo(6),
  ),
  AssistanceSource(
    name: 'Cabadbaran City LGU',
    url: 'https://cabadbaran.gov.ph/',
    type: 'LGU website',
    cadence: 'Daily',
    reliability: 'High',
    lastRunAt: _hoursAgo(2),
    lastSuccessAt: _hoursAgo(2),
  ),
  AssistanceSource(
    name: 'DOH Malasakit',
    url: 'https://doh.gov.ph/malasakit-center',
    type: 'Agency website',
    cadence: 'Monthly',
    reliability: 'Medium',
    lastRunAt: _daysAgo(2),
    lastSuccessAt: _daysAgo(2),
    health: SourceHealth.failing,
    note: 'Page layout changed; extractor needs review.',
  ),
];
