import 'dart:convert';

import 'package:http/http.dart' as http;

import 'citizen_store.dart';
import 'healthcare_data.dart';

/// Live read path for the published citizen catalogue.
///
/// Configure with:
/// `flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co`
/// and `--dart-define=SUPABASE_ANON_KEY=ANON_KEY`.
///
/// A successful sync writes a device cache. If the network fails, the last
/// cached published records are returned and `usingCache` is true. Without both
/// defines the app uses the in-memory sample repository and says so.
class SupabaseHealthcareRepository implements HealthcareRepository {
  SupabaseHealthcareRepository({
    required this.baseUrl,
    required this.anonKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String anonKey;
  final http.Client _client;

  @override
  bool usingCache = false;

  @override
  DateTime? lastSyncedAt;

  bool facilitiesUsingCache = false;
  DateTime? facilitiesSyncedAt;
  bool programmesUsingCache = false;
  DateTime? programmesSyncedAt;

  Map<String, String> get _headers => {
    'apikey': anonKey,
    'Authorization': 'Bearer $anonKey',
    'Accept': 'application/json',
  };

  Uri _rest(String table, String query) =>
      Uri.parse('$baseUrl/rest/v1/$table?$query');

  @override
  bool get isSampleData => false;

  @override
  Future<List<FacilityRecord>> facilities({bool preferCache = false}) async {
    if (preferCache) {
      final cached = await CitizenStore.loadFacilities();
      if (cached == null) return const [];
      facilitiesUsingCache = true;
      facilitiesSyncedAt = await CitizenStore.lastFacilitySync();
      usingCache = true;
      lastSyncedAt = facilitiesSyncedAt;
      return [
        for (final row in cached.whereType<Map<String, dynamic>>())
          facilityFromRow(row),
      ];
    }
    try {
      final response = await _client
          .get(
            _rest(
              'public_facilities',
              'select=*&order=official_name.asc',
            ),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw HealthcareDataException(
          'Facility catalogue unavailable (${response.statusCode}).',
        );
      }
      final rows = jsonDecode(response.body) as List<dynamic>;
      final now = DateTime.now();
      await CitizenStore.saveFacilities(rows, now);
      usingCache = false;
      lastSyncedAt = now;
      facilitiesUsingCache = false;
      facilitiesSyncedAt = now;
      return [
        for (final row in rows.whereType<Map<String, dynamic>>())
          facilityFromRow(row),
      ];
    } catch (error) {
      final cached = await CitizenStore.loadFacilities();
      if (cached != null) {
        usingCache = true;
        lastSyncedAt = await CitizenStore.lastFacilitySync();
        facilitiesUsingCache = true;
        facilitiesSyncedAt = lastSyncedAt;
        return [
          for (final row in cached.whereType<Map<String, dynamic>>())
            facilityFromRow(row),
        ];
      }
      throw error is HealthcareDataException
          ? error
          : HealthcareDataException('Facility catalogue unavailable.');
    }
  }

  @override
  Future<List<AssistanceProgramme>> programmes({
    bool preferCache = false,
  }) async {
    if (preferCache) {
      final cached = await CitizenStore.loadProgrammes();
      if (cached == null) return const [];
      programmesUsingCache = true;
      programmesSyncedAt = await CitizenStore.lastProgrammeSync();
      usingCache = true;
      lastSyncedAt = programmesSyncedAt;
      return [
        for (final row in cached.whereType<Map<String, dynamic>>())
          programmeFromRow(row),
      ];
    }
    try {
      final response = await _client
          .get(
            _rest(
              'public_assistance',
              'select=*&order=program_name.asc',
            ),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw HealthcareDataException(
          'Assistance catalogue unavailable (${response.statusCode}).',
        );
      }
      final rows = jsonDecode(response.body) as List<dynamic>;
      final now = DateTime.now();
      await CitizenStore.saveProgrammes(rows, now);
      usingCache = false;
      lastSyncedAt = now;
      programmesUsingCache = false;
      programmesSyncedAt = now;
      return [
        for (final row in rows.whereType<Map<String, dynamic>>())
          programmeFromRow(row),
      ];
    } catch (error) {
      final cached = await CitizenStore.loadProgrammes();
      if (cached != null) {
        usingCache = true;
        lastSyncedAt = await CitizenStore.lastProgrammeSync();
        programmesUsingCache = true;
        programmesSyncedAt = lastSyncedAt;
        return [
          for (final row in cached.whereType<Map<String, dynamic>>())
            programmeFromRow(row),
        ];
      }
      throw error is HealthcareDataException
          ? error
          : HealthcareDataException('Assistance catalogue unavailable.');
    }
  }

  @override
  Future<List<AssistanceSource>> assistanceSources() async => const [];

  @override
  Future<void> saveFacility(FacilityRecord record) async {
    throw const HealthcareDataException(
      'Sign in as a City Health Office officer to save facility changes.',
    );
  }

  @override
  Future<void> saveProgramme(AssistanceProgramme programme) async {
    throw const HealthcareDataException(
      'Sign in as a City Health Office officer to review programmes.',
    );
  }

  static FacilityRecord facilityFromRow(Map<String, dynamic> json) {
    final services = _list(json['available_services']);
    final sources = _list(json['sources']);
    final contact = '${json['main_contact_number'] ?? ''}'.trim();
    final verifiedAt = _date(json['verified_at']);
    final latitude = _double(json['latitude']) ?? 0;
    final longitude = _double(json['longitude']) ?? 0;
    return FacilityRecord(
      id: '${json['facility_id']}',
      name: '${json['official_name'] ?? 'Unnamed facility'}',
      commonName: '${json['common_name'] ?? ''}',
      type: '${json['facility_type'] ?? 'other'}',
      ownership: '${json['ownership'] ?? 'unknown'}',
      description: '${json['facility_description'] ?? ''}',
      address: '${json['address'] ?? ''}',
      barangay: '',
      latitude: latitude,
      longitude: longitude,
      entranceLatitude: _double(json['entrance_latitude']),
      entranceLongitude: _double(json['entrance_longitude']),
      entranceNote: '${json['entrance_access_note'] ?? ''}',
      landmark: '',
      contacts: [
        if (contact.isNotEmpty)
          FacilityContact(
            purpose: 'Main line',
            number: contact,
            hours: '${json['hours_summary'] ?? ''}',
            verifiedAt: verifiedAt,
          ),
      ],
      hoursSummary: '${json['hours_summary'] ?? ''}',
      services: [
        for (final service in services)
          FacilityService(
            name: '${service['name'] ?? ''}',
            availability: _availability(service['availability'] as String?),
            note: '${service['note'] ?? ''}',
            lastVerifiedAt: verifiedAt,
          ),
      ],
      accreditations: const [],
      publication: PublicationState.published,
      verifiedBy: null,
      verifiedAt: verifiedAt,
      nextReviewAt: _date(json['next_review_at']),
      operatorName: null,
      operatorPhone: null,
      operatorActive: false,
      erStatus: ErStatus.unknown,
      erUpdatedAt: _date(json['last_updated_at']),
      admission: AdmissionStatus.unknown,
      ambulance: AmbulanceStatus.unknown,
      operationalNote: '${json['emergency_availability'] ?? ''}',
      operationalUpdatedAt: null,
      operationalSource: 'City Health Office',
      provenance: _provenance(sources),
    );
  }

  static AssistanceProgramme programmeFromRow(Map<String, dynamic> json) {
    final documents = _strings(json['required_documents']);
    final sources = _list(json['sources']);
    final amount = '${json['benefit_amount'] ?? ''}'.trim();
    final coverage = '${json['benefit_coverage'] ?? ''}'.trim();
    final eligibility = [
      '${json['eligible_beneficiaries'] ?? ''}'.trim(),
      '${json['eligibility_conditions'] ?? ''}'.trim(),
    ].where((value) => value.isNotEmpty).join(' · ');
    return AssistanceProgramme(
      id: '${json['assistance_id']}',
      name: '${json['program_name'] ?? 'Untitled programme'}',
      agency: '${json['issuing_agency'] ?? ''}',
      category: _categoryLabel('${json['assistance_category'] ?? ''}'),
      description: '${json['description'] ?? ''}',
      benefit: amount.isEmpty ? coverage : '$coverage · Amount: $amount',
      eligibility: eligibility,
      requirements: documents,
      coverage: '${json['geographic_coverage'] ?? ''}',
      applicationAt: '${json['application_procedure'] ?? ''}',
      contact: '${json['official_contact'] ?? ''}',
      sourceUrl: sources.isEmpty ? '' : '${sources.first['url'] ?? ''}',
      trust: TrustState.lguVerified,
      lastCheckedAt: _date(json['verified_at']) ??
          _date(json['last_updated_at']),
      publication: PublicationState.published,
      sources: [
        for (final source in sources)
          AssistanceSourceRef(
            title: '${source['title'] ?? 'Official source'}',
            url: '${source['url'] ?? ''}',
            organization: '${source['organization'] ?? ''}',
          ),
      ],
      lastVerifiedAt: _date(json['verified_at']),
      applicationDeadline: _date(json['application_deadline']),
    );
  }

  static List<Map<String, dynamic>> _list(Object? value) {
    if (value is List) {
      return value.whereType<Map>().map((item) => item.cast<String, dynamic>()).toList();
    }
    return const [];
  }

  static List<String> _strings(Object? value) {
    if (value is List) {
      return [
        for (final item in value)
          if (item is Map)
            '${item['document'] ?? item['name'] ?? ''}'
          else if (item != null && '$item'.trim().isNotEmpty)
            '$item',
      ].where((item) => item.trim().isNotEmpty).toList();
    }
    return const [];
  }

  static String _provenance(List<Map<String, dynamic>> sources) => sources
      .map(
        (source) => [
          if ('${source['organization'] ?? ''}'.trim().isNotEmpty)
            '${source['organization']}',
          if ('${source['title'] ?? ''}'.trim().isNotEmpty) '${source['title']}',
          if ('${source['url'] ?? ''}'.trim().isNotEmpty) '${source['url']}',
        ].join(' · '),
      )
      .where((value) => value.trim().isNotEmpty)
      .join('\n');

  static DateTime? _date(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static double? _double(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static ServiceAvailability _availability(String? state) =>
      switch (state) {
        'available' => ServiceAvailability.available,
        'limited' => ServiceAvailability.limited,
        'unavailable' => ServiceAvailability.unavailable,
        _ => ServiceAvailability.unknown,
      };

  static String _categoryLabel(String value) => switch (value) {
    'medical_assistance' => 'Medical assistance',
    'financial_assistance' => 'Financial assistance',
    'hospitalization' => 'Hospitalization',
    'medicines' => 'Medicines',
    'laboratory' => 'Laboratory',
    'diagnostic' => 'Diagnostic',
    'philhealth' => 'PhilHealth',
    'dswd' => 'DSWD',
    'doh' => 'DOH',
    'provincial_government' => 'Provincial government',
    'local_government' => 'Local government',
    _ => 'Other',
  };
}

class HealthcareDataException implements Exception {
  const HealthcareDataException(this.message);
  final String message;

  @override
  String toString() => message;
}
