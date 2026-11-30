import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lgu_models.dart';
import 'lgu_backend.dart';

class DiscoveryRequest {
  const DiscoveryRequest({
    required this.type,
    required this.query,
    required this.location,
  });

  final String type;
  final String query;
  final String location;
}

abstract class DiscoveryProvider {
  String get label;
  bool get isLive;
  Future<List<DiscoveryArtifact>> search(DiscoveryRequest request);
}

/// Deterministic local fixtures. The UI labels this provider as a fixture, and
/// nothing it returns is approved or published automatically.
class FixtureDiscoveryProvider implements DiscoveryProvider {
  const FixtureDiscoveryProvider();

  @override
  String get label => 'Local fixture provider';

  @override
  bool get isLive => false;

  @override
  Future<List<DiscoveryArtifact>> search(DiscoveryRequest request) async {
    final source = request.type == 'assistance'
        ? _assistanceFixtures
        : _facilityFixtures;
    final needle = request.query.trim().toLowerCase();
    final terms = needle
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toList();
    return source.where((artifact) {
      if (terms.isEmpty) return true;
      final haystack = [
        artifact.displayName,
        '${artifact.fields['description'] ?? ''}',
        '${artifact.fields['issuingAgency'] ?? ''}',
        '${artifact.fields['assistanceCategory'] ?? ''}',
        '${artifact.fields['facilityType'] ?? ''}',
      ].join(' ').toLowerCase();
      return terms.any(haystack.contains);
    }).toList(growable: false);
  }
}

/// Hosted discovery through the Supabase Edge Function. No key means no live
/// search; the UI must say so rather than invent results.
class EdgeDiscoveryProvider implements DiscoveryProvider {
  const EdgeDiscoveryProvider({
    required this.baseUrl,
    required this.anonKey,
    required this.accessToken,
  });

  final String baseUrl;
  final String anonKey;
  final String accessToken;

  @override
  String get label => 'Hosted DeepSearch';

  @override
  bool get isLive => true;

  @override
  Future<List<DiscoveryArtifact>> search(DiscoveryRequest request) async {
    if (baseUrl.trim().isEmpty || accessToken.trim().isEmpty) {
      throw const LguException(
        'No discovery provider configured. Set SUPABASE_URL and sign in.',
      );
    }
    final response = await http
        .post(
          Uri.parse('$baseUrl/functions/v1/deepsearch'),
          headers: {
            'apikey': anonKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'type': request.type,
            'query': request.query,
            'location': request.location,
          }),
        )
        .timeout(const Duration(seconds: 45));
    if (response.statusCode == 503) {
      throw const LguException(
        'DeepSearch is not configured on the server. Ask the administrator to '
        'set the search and extraction keys.',
      );
    }
    if (response.statusCode != 200) {
      throw LguException(
        'DeepSearch failed (${response.statusCode}). No records were saved.',
      );
    }
    final body = jsonDecode(response.body);
    final raw = body is Map ? body['artifacts'] : body;
    if (raw is! List) {
      throw const LguException('DeepSearch returned an unexpected response.');
    }
    return [
      for (final item in raw)
        if (item is Map)
          DiscoveryArtifact.fromJson(item.cast<String, dynamic>()),
    ];
  }
}

final List<DiscoveryArtifact> _facilityFixtures = [
  DiscoveryArtifact(
    kind: 'facility',
    fixtureKey: 'fixture-cdh',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'officialName': 'Cabadbaran District Hospital',
      'commonName': 'CDH',
      'facilityType': 'district_hospital',
      'ownership': 'provincial_government',
      'address': 'Barangay 9, Cabadbaran City',
      'latitude': 9.1228,
      'longitude': 125.5345,
      'hoursSummary': 'Emergency room 24/7 · OPD Mon–Fri 8:00–17:00',
      'facilityDescription':
          'Public secondary hospital serving Cabadbaran and nearby '
          'municipalities. Listing is a demo fixture, not a live LGU record.',
      'availableServices': [
        {'name': 'Emergency room', 'availability': 'available', 'note': ''},
        {'name': 'Laboratory', 'availability': 'available', 'note': ''},
        {'name': 'Pharmacy', 'availability': 'unknown', 'note': ''},
      ],
      'emergencyAvailability': '24/7 emergency room',
    },
    sources: [
      _source(
        title: 'DOH facility registry',
        url: 'https://doh.gov.ph/',
        organization: 'Department of Health',
        type: 'government_agency_website',
      ),
      _source(
        title: 'Cabadbaran City health services',
        url: 'https://cabadbaran.gov.ph/',
        organization: 'Cabadbaran City LGU',
        type: 'official_government_publication',
      ),
    ],
    missingFields: const [
      'Entrance latitude',
      'Entrance longitude',
      'Entrance access note',
      'Main contact number',
      'Facility image',
    ],
    conflicts: const [
      DiscoveryConflict(
        field: 'ownership',
        values: ['Provincial government', 'City government'],
        sourceUrls: ['https://doh.gov.ph/', 'https://cabadbaran.gov.ph/'],
      ),
    ],
    duplicateCandidateIds: const ['demo-facility-cdh'],
  ),
  DiscoveryArtifact(
    kind: 'facility',
    fixtureKey: 'fixture-cho',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'officialName': 'Cabadbaran City Health Office',
      'commonName': 'CHO',
      'facilityType': 'city_health_office',
      'ownership': 'city_government',
      'address': 'City Hall compound, Cabadbaran City',
      'latitude': 9.1246,
      'longitude': 125.5358,
      'entranceLatitude': 9.1248,
      'entranceLongitude': 125.5360,
      'entranceAccessNote': 'Ground-floor entrance beside the city hall annex.',
      'hoursSummary': 'Mon–Fri 8:00–17:00 · closed weekends',
      'facilityDescription':
          'Primary care, immunisation and maternal health office. Demo fixture.',
      'availableServices': [
        {'name': 'Primary care', 'availability': 'available', 'note': ''},
        {'name': 'Immunisation', 'availability': 'available', 'note': ''},
      ],
      'emergencyAvailability': 'No emergency room',
    },
    sources: [
      _source(
        title: 'Cabadbaran City Health Office',
        url: 'https://cabadbaran.gov.ph/',
        organization: 'Cabadbaran City LGU',
        type: 'official_government_publication',
      ),
    ],
    missingFields: const [
      'Main contact number',
      'Facility image',
    ],
    duplicateCandidateIds: const ['demo-facility-cho'],
  ),
];

final List<DiscoveryArtifact> _assistanceFixtures = [
  DiscoveryArtifact(
    kind: 'assistance',
    fixtureKey: 'fixture-malasakit',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'programName': 'Malasakit Center — hospital bill assistance',
      'issuingAgency': 'Department of Health / Malasakit Center',
      'assistanceCategory': 'medical_assistance',
      'description':
          'One-stop desk inside participating hospitals that coordinates '
          'medical financial assistance. Demo fixture; verify current terms.',
      'eligibleBeneficiaries':
          'Financially disadvantaged patients admitted in a participating hospital.',
      'eligibilityConditions':
          'Subject to the participating hospital and agency assessment.',
      'requiredDocuments': [
        'Hospital bill or statement of account',
        'Valid government ID',
        'PhilHealth ID or member record, if available',
      ],
      'applicationProcedure':
          'Visit the Malasakit Center desk at a participating hospital.',
      'benefitCoverage':
          'Partial or full coverage of hospital charges, subject to assessment.',
      'geographicCoverage': 'Participating hospitals nationwide',
      'officialContact': 'Not published in the fixture',
    },
    sources: [
      _source(
        title: 'Malasakit Center',
        url: 'https://doh.gov.ph/malasakit-center',
        organization: 'Department of Health',
        type: 'government_agency_website',
      ),
    ],
    missingFields: const [
      'Benefit amount',
      'Application deadline',
      'Official contact',
    ],
  ),
  DiscoveryArtifact(
    kind: 'assistance',
    fixtureKey: 'fixture-aics',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'programName': 'AICS — Assistance to Individuals in Crisis Situation',
      'issuingAgency': 'Department of Social Welfare and Development',
      'assistanceCategory': 'financial_assistance',
      'description':
          'Crisis assistance for medical, burial, transportation and other '
          'urgent needs. Demo fixture; verify current terms.',
      'eligibleBeneficiaries':
          'Individuals or families in crisis, assessed by a social worker.',
      'eligibilityConditions':
          'Assessment by the nearest DSWD office.',
      'requiredDocuments': [
        'Barangay certification or certificate of indigency',
        'Valid ID',
        'Supporting medical document, bill, or certificate',
      ],
      'applicationProcedure':
          'Visit the nearest DSWD field office for assessment.',
      'benefitCoverage':
          'Cash or guarantee letter depending on assessment.',
      'geographicCoverage': 'Region XIII — nearest DSWD office',
      'officialContact': 'Not published in the fixture',
    },
    sources: [
      _source(
        title: 'Assistance to Individuals in Crisis Situation',
        url: 'https://www.dswd.gov.ph/aics/',
        organization: 'Department of Social Welfare and Development',
        type: 'government_agency_website',
      ),
    ],
    missingFields: const [
      'Benefit amount',
      'Application deadline',
      'Official contact',
    ],
  ),
  DiscoveryArtifact(
    kind: 'assistance',
    fixtureKey: 'fixture-philhealth',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'programName': 'PhilHealth dialysis benefit',
      'issuingAgency': 'Philippine Health Insurance Corporation',
      'assistanceCategory': 'medical_assistance',
      'description':
          'Case-rate coverage for outpatient haemodialysis for eligible '
          'members. Demo fixture; verify current case rates.',
      'eligibleBeneficiaries':
          'Active PhilHealth member or dependent with a dialysis prescription.',
      'requiredDocuments': [
        'PhilHealth ID or member record',
        'Dialysis prescription and clinical summary',
      ],
      'applicationProcedure':
          'Coordinate with an accredited dialysis facility.',
      'benefitCoverage': 'Coverage per session, subject to PhilHealth case rates.',
      'geographicCoverage': 'Nationwide, accredited facilities',
      'officialContact': 'Not published in the fixture',
    },
    sources: [
      _source(
        title: 'PhilHealth benefits',
        url: 'https://www.philhealth.gov.ph/',
        organization: 'PhilHealth',
        type: 'government_agency_website',
      ),
    ],
    missingFields: const [
      'Benefit amount',
      'Application deadline',
      'Official contact',
    ],
  ),
  DiscoveryArtifact(
    kind: 'assistance',
    fixtureKey: 'fixture-pcso',
    retrievalDate: DateTime(2026, 11, 30),
    fields: {
      'programName': 'PCSO Medical Assistance',
      'issuingAgency': 'Philippine Charity Sweepstakes Office',
      'assistanceCategory': 'medical_assistance',
      'description':
          'Individual medical assistance for hospitalisation and treatment '
          'costs. Demo fixture; verify current terms.',
      'eligibleBeneficiaries':
          'Filipino citizen with a medical need and supporting documents.',
      'requiredDocuments': [
        'PCSO request form',
        'Medical abstract or clinical summary',
        'Hospital bill or estimate',
        'Valid ID',
      ],
      'applicationProcedure':
          'File at a PCSO branch or partner hospital.',
      'benefitCoverage':
          'Guarantee letter or reimbursement, subject to PCSO evaluation.',
      'geographicCoverage': 'Nationwide',
      'officialContact': 'Not published in the fixture',
    },
    sources: [
      _source(
        title: 'PCSO medical assistance',
        url: 'https://www.pcso.gov.ph/',
        organization: 'Philippine Charity Sweepstakes Office',
        type: 'government_agency_website',
      ),
      _source(
        title: 'PCSO branch advisory',
        url: 'https://www.pcso.gov.ph/',
        organization: 'Philippine Charity Sweepstakes Office',
        type: 'government_agency_website',
      ),
    ],
    missingFields: const [
      'Benefit amount',
      'Application deadline',
      'Official contact',
    ],
    conflicts: const [
      DiscoveryConflict(
        field: 'officialContact',
        values: ['Hotline A', 'Hotline B'],
        sourceUrls: [
          'https://www.pcso.gov.ph/',
          'https://www.pcso.gov.ph/',
        ],
      ),
    ],
  ),
];

LguSource _source({
  required String title,
  required String url,
  required String organization,
  required String type,
}) {
  return LguSource(
    id: 'fixture-${title.hashCode}',
    relatedRecordId: '',
    recordType: '',
    title: title,
    url: url,
    organization: organization,
    sourceType: type,
    retrievalDate: DateTime(2026, 11, 30),
  );
}
