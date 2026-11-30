import 'dart:convert';

import 'package:emergenc/emergenc/data/healthcare_data.dart';
import 'package:emergenc/emergenc/data/supabase_healthcare_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const baseUrl = 'https://example.supabase.co';
  const anonKey = 'anon';

  Map<String, dynamic> facilityRow() => {
    'facility_id': '11111111-1111-4111-8111-111111111111',
    'official_name': 'Published Hospital',
    'common_name': 'PH',
    'facility_type': 'hospital',
    'ownership': 'city_government',
    'address': 'Published Address',
    'latitude': 9.12,
    'longitude': 125.53,
    'entrance_latitude': 9.121,
    'entrance_longitude': 125.531,
    'entrance_access_note': 'Use the north gate.',
    'hours_summary': 'ER 24/7',
    'main_contact_number': '085 000 0000',
    'facility_description': 'Published description.',
    'available_services': [
      {'name': 'Emergency room', 'availability': 'available', 'note': ''},
    ],
    'emergency_availability': '24/7 emergency room',
    'verified_at': '2026-11-01T08:00:00Z',
    'last_updated_at': '2026-11-02T08:00:00Z',
    'next_review_at': '2027-05-01T08:00:00Z',
    'sources': [
      {
        'title': 'DOH registry',
        'url': 'https://doh.gov.ph/',
        'organization': 'DOH',
      },
    ],
  };

  Map<String, dynamic> programmeRow() => {
    'assistance_id': '22222222-2222-4222-8222-222222222222',
    'program_name': 'Published Assistance',
    'issuing_agency': 'DSWD',
    'assistance_category': 'financial_assistance',
    'description': 'Published help.',
    'eligible_beneficiaries': 'Residents in crisis.',
    'eligibility_conditions': 'Assessment required.',
    'required_documents': ['Valid ID', 'Barangay certificate'],
    'application_procedure': 'Visit the DSWD office.',
    'benefit_coverage': 'Partial coverage.',
    'benefit_amount': null,
    'geographic_coverage': 'Cabadbaran City',
    'application_deadline': '2027-01-31',
    'official_contact': '085 000 1111',
    'verified_at': '2026-11-01T08:00:00Z',
    'last_updated_at': '2026-11-02T08:00:00Z',
    'sources': [
      {
        'title': 'DSWD AICS',
        'url': 'https://www.dswd.gov.ph/aics/',
        'organization': 'DSWD',
      },
    ],
  };

  http.Response jsonResponse(Object value, {int status = 200}) => http.Response(
    jsonEncode(value),
    status,
    headers: {'content-type': 'application/json'},
  );

  test('published facilities map into the citizen care model', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/rest/v1/public_facilities') {
        return jsonResponse([facilityRow()]);
      }
      return jsonResponse({'message': 'unexpected'}, status: 500);
    });
    final repository = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    final facilities = await repository.facilities();

    expect(repository.usingCache, isFalse);
    expect(repository.lastSyncedAt, isNotNull);
    expect(facilities.single.name, 'Published Hospital');
    expect(facilities.single.entranceNote, 'Use the north gate.');
    expect(facilities.single.services.single.name, 'Emergency room');
    expect(facilities.single.verifiedAt, isNotNull);
    expect(facilities.single.provenance, contains('https://doh.gov.ph/'));
  });

  test('published assistance maps sources, documents and deadline', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/rest/v1/public_assistance') {
        return jsonResponse([programmeRow()]);
      }
      return jsonResponse({'message': 'unexpected'}, status: 500);
    });
    final repository = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    final programmes = await repository.programmes();

    expect(programmes.single.name, 'Published Assistance');
    expect(programmes.single.requirements, contains('Valid ID'));
    expect(programmes.single.sources.single.url,
        'https://www.dswd.gov.ph/aics/');
    expect(programmes.single.applicationDeadline?.year, 2027);
    expect(programmes.single.trust, TrustState.lguVerified);
  });

  test('a failed sync falls back to the last cached records', () async {
    final online = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: MockClient((request) async {
        if (request.url.path == '/rest/v1/public_facilities') {
          return jsonResponse([facilityRow()]);
        }
        if (request.url.path == '/rest/v1/public_assistance') {
          return jsonResponse([programmeRow()]);
        }
        return jsonResponse({'message': 'unexpected'}, status: 500);
      }),
    );
    await online.facilities();
    final facilitySyncAt = online.facilitiesSyncedAt;
    await online.programmes();

    final offline = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: MockClient(
        (request) async => jsonResponse({'message': 'offline'}, status: 503),
      ),
    );
    final facilities = await offline.facilities();
    final programmes = await offline.programmes();

    expect(offline.usingCache, isTrue);
    expect(offline.facilitiesUsingCache, isTrue);
    expect(offline.programmesUsingCache, isTrue);
    expect(offline.facilitiesSyncedAt, facilitySyncAt);
    expect(facilities.single.name, 'Published Hospital');
    expect(programmes.single.name, 'Published Assistance');
  });

  test('cache can be read before the network attempt', () async {
    final online = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: MockClient((request) async {
        if (request.url.path == '/rest/v1/public_facilities') {
          return jsonResponse([facilityRow()]);
        }
        return jsonResponse({'message': 'unexpected'}, status: 500);
      }),
    );
    await online.facilities();

    final cacheOnly = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: MockClient(
        (request) async => jsonResponse({'message': 'offline'}, status: 503),
      ),
    );
    final cached = await cacheOnly.facilities(preferCache: true);

    expect(cached.single.name, 'Published Hospital');
    expect(cacheOnly.facilitiesUsingCache, isTrue);
    expect(cacheOnly.facilitiesSyncedAt, isNotNull);
  });

  test('an empty published catalogue is a successful sync, not a failure', () async {
    final repository = SupabaseHealthcareRepository(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: MockClient(
        (request) async => jsonResponse(const []),
      ),
    );
    final facilities = await repository.facilities();
    expect(facilities, isEmpty);
    expect(repository.facilitiesUsingCache, isFalse);
  });
}
