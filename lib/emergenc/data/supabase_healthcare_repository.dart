import 'dart:convert';

import 'package:http/http.dart' as http;

import 'healthcare_data.dart';

/// Live read path for the published facility and assistance catalogue.
///
/// Configure with:
/// `flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co`
/// and `--dart-define=SUPABASE_ANON_KEY=ANON_KEY`.
///
/// Without both values the app uses the in-memory sample repository and says so
/// in the interface. Nothing silently pretends to be live data.
class SupabaseHealthcareRepository implements HealthcareRepository {
  SupabaseHealthcareRepository({
    required this.baseUrl,
    required this.anonKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String anonKey;
  final http.Client _client;

  static const _facilitySelect = '*';
  static const _programmeSelect = '*';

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
  Future<List<FacilityRecord>> facilities() async {
    final response = await _client
        .get(
          _rest(
            'public_facility_detail',
            'select=$_facilitySelect&order=name.asc',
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
    return [
      for (final row in rows.whereType<Map<String, dynamic>>())
        _facilityFromJson(row),
    ];
  }

  @override
  Future<List<AssistanceProgramme>> programmes() async {
    final response = await _client
        .get(
          _rest(
            'public_assistance_programme',
            'select=$_programmeSelect&order=name.asc',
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
    return [
      for (final row in rows.whereType<Map<String, dynamic>>())
        _programmeFromJson(row),
    ];
  }

  @override
  Future<List<AssistanceSource>> assistanceSources() async {
    // Source health is LGU-only data. Without an authenticated officer session
    // the console falls back to the sample source list rather than inventing
    // freshness.
    return sampleAssistanceSources;
  }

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

  FacilityRecord _facilityFromJson(Map<String, dynamic> json) {
    final services = _list(json['services']);
    final contacts = _list(json['contacts']);
    final accreditations = _list(json['accreditations']);
    final publicInfo = _list(json['public_info']);
    final ageMinutes = (json['er_age_minutes'] as num?)?.toInt();
    final verifiedAt = _date(json['last_verified_at']);
    final description = publicInfo.isEmpty
        ? ''
        : (publicInfo.first['body'] as String? ?? '');
    return FacilityRecord(
      id: '${json['id']}',
      name: json['name'] as String? ?? 'Unnamed facility',
      commonName: '',
      type: json['kind'] as String? ?? 'Facility',
      ownership: json['ownership'] as String? ?? 'unknown',
      description: description,
      address: json['address_line'] as String? ?? '',
      barangay: '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      entranceLatitude: (json['entrance_latitude'] as num?)?.toDouble(),
      entranceLongitude: (json['entrance_longitude'] as num?)?.toDouble(),
      landmark: '',
      contacts: [
        for (final contact in contacts)
          FacilityContact(
            purpose: (contact['label'] as String?) ??
                (contact['kind'] as String?) ??
                'Contact',
            number: contact['phone'] as String? ?? '',
            hours: contact['hours'] as String? ?? '',
            verifiedAt: verifiedAt,
          ),
      ],
      hoursSummary: _hoursSummary(json['hours'], json['open_now']),
      services: [
        for (final service in services)
          FacilityService(
            name: service['label'] as String? ?? service['code'] as String? ?? '',
            availability: _availability(service['state'] as String?),
            note: service['note'] as String? ?? '',
            lastVerifiedAt: verifiedAt,
          ),
      ],
      accreditations: [
        for (final item in accreditations)
          FacilityAccreditation(
            kind: item['type'] as String? ?? 'Accreditation',
            value: item['number'] as String? ?? '',
            source: item['issuer'] as String? ?? '',
          ),
      ],
      publication: PublicationState.published,
      verifiedBy: null,
      verifiedAt: verifiedAt,
      nextReviewAt: null,
      operatorName: null,
      operatorPhone: null,
      operatorActive: false,
      erStatus: _erStatus(json['er_status'] as String?),
      erUpdatedAt: ageMinutes == null
          ? null
          : DateTime.now().subtract(Duration(minutes: ageMinutes)),
      admission: AdmissionStatus.unknown,
      ambulance: AmbulanceStatus.unknown,
      operationalNote: json['er_label'] as String? ?? '',
      operationalUpdatedAt: ageMinutes == null
          ? null
          : DateTime.now().subtract(Duration(minutes: ageMinutes)),
      operationalSource: json['er_source'] as String? ?? '',
      provenance: json['provenance'] as String? ?? '',
    );
  }

  AssistanceProgramme _programmeFromJson(Map<String, dynamic> json) {
    final trust = (json['effective_trust_state'] as String?) ??
        (json['trust_state'] as String?) ??
        'discovered';
    return AssistanceProgramme(
      id: '${json['id']}',
      name: json['name'] as String? ?? 'Untitled programme',
      agency: json['agency'] as String? ?? '',
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ??
          json['summary'] as String? ??
          '',
      benefit: json['benefit'] as String? ?? '',
      eligibility: json['eligibility'] as String? ?? '',
      requirements: const [],
      coverage: json['coverage'] as String? ?? '',
      applicationAt: json['application_location'] as String? ?? '',
      contact: json['contact'] as String? ?? '',
      sourceUrl: json['source_url'] as String? ?? '',
      trust: _trust(trust),
      lastCheckedAt: _date(json['last_checked_at']),
      publication: PublicationState.published,
    );
  }

  static List<Map<String, dynamic>> _list(Object? value) {
    if (value is List) {
      return value.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  static DateTime? _date(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static String _hoursSummary(Object? hours, Object? openNow) {
    if (hours is List && hours.isNotEmpty) {
      final first = hours.first;
      if (first is Map && first['is_24h'] == true) return 'Open 24 hours';
      return 'See published hours · ${openNow == true ? 'open now' : 'closed now'}';
    }
    if (openNow == true) return 'Open now';
    return 'Hours not published';
  }

  static ServiceAvailability _availability(String? state) =>
      switch (state) {
        'available' => ServiceAvailability.available,
        'limited' => ServiceAvailability.limited,
        'unavailable' => ServiceAvailability.unavailable,
        _ => ServiceAvailability.unknown,
      };

  static ErStatus _erStatus(String? value) => switch (value) {
    'open' => ErStatus.open,
    'limited' => ErStatus.limited,
    'divert' => ErStatus.divert,
    'closed' => ErStatus.closed,
    _ => ErStatus.unknown,
  };

  static TrustState _trust(String value) => switch (value) {
    'lgu_verified' => TrustState.lguVerified,
    'source_verified' => TrustState.sourceVerified,
    'stale' => TrustState.stale,
    'archived' => TrustState.archived,
    _ => TrustState.discovered,
  };
}

class HealthcareDataException implements Exception {
  const HealthcareDataException(this.message);
  final String message;

  @override
  String toString() => message;
}
