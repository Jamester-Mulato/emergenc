import 'dart:convert';

import 'package:emergenc/emergenc/lgu/data/supabase_lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/lgu_ui.dart';
import 'package:emergenc/emergenc/lgu/models/lgu_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const baseUrl = 'https://example.supabase.co';
  const anonKey = 'anon-key';
  const adminId = '11111111-1111-4111-8111-111111111111';

  Map<String, dynamic> adminProfile() => {
    'user_id': adminId,
    'full_name': 'Test Admin',
    'email': 'admin@example.org',
    'account_role': 'lgu_admin',
    'assigned_facility_id': null,
    'account_status': 'active',
    'avatar_url': '',
  };

  Map<String, dynamic> operatorProfile() => {
    'user_id': '22222222-2222-4222-8222-222222222222',
    'full_name': 'Test Operator',
    'email': 'operator@example.org',
    'account_role': 'facility_operator',
    'assigned_facility_id': '33333333-3333-4333-8333-333333333333',
    'account_status': 'active',
    'avatar_url': '',
  };

  http.Response jsonResponse(Object? body, {int status = 200}) => http.Response(
    body == null ? '' : jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  test('hosted add facility sends a UUID and persists sources', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      if (path == '/auth/v1/token') {
        return jsonResponse({
          'access_token': 'token',
          'refresh_token': 'refresh',
          'user': {'id': adminId},
        });
      }
      if (path == '/rest/v1/profiles') {
        return jsonResponse([adminProfile()]);
      }
      if (path == '/rest/v1/lgu_facilities') return jsonResponse([]);
      if (path == '/rest/v1/sources' && request.method == 'GET') {
        return jsonResponse([]);
      }
      if (path == '/rest/v1/facilities' && request.method == 'POST') {
        return jsonResponse(null, status: 201);
      }
      if (path == '/rest/v1/sources' && request.method == 'POST') {
        return jsonResponse(null, status: 201);
      }
      return jsonResponse({'message': 'unexpected ${request.method} $path'}, status: 500);
    });

    final backend = SupabaseLguBackend(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    await backend.signIn('admin@example.org', 'password');

    final id = newLguId();
    final facility = LguFacility(
      id: id,
      officialName: 'Hosted Test Hospital',
      facilityType: 'hospital',
      ownership: 'city_government',
      address: 'Cabadbaran City',
      latitude: 9.1,
      longitude: 125.5,
      sources: const [
        LguSource(
          id: 'ignored',
          relatedRecordId: '',
          recordType: 'facility',
          title: 'DOH source',
          url: 'https://doh.gov.ph/',
          organization: 'DOH',
          sourceType: 'government_agency_website',
        ),
      ],
    );

    await backend.saveFacility(facility);

    final facilityPost = requests.firstWhere(
      (request) =>
          request.method == 'POST' && request.url.path == '/rest/v1/facilities',
    );
    final facilityBody = jsonDecode(facilityPost.body) as Map<String, dynamic>;
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch('${facilityBody['facility_id']}'),
      isTrue,
    );

    final sourcePost = requests.firstWhere(
      (request) =>
          request.method == 'POST' && request.url.path == '/rest/v1/sources',
    );
    final sourceBody = jsonDecode(sourcePost.body) as Map<String, dynamic>;
    expect(sourceBody['source_url'], 'https://doh.gov.ph/');
    expect(sourceBody.containsKey('source_id'), isFalse);
  });

  test('hosted operator reads the operator projection only', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      if (path == '/auth/v1/token') {
        return jsonResponse({
          'access_token': 'token',
          'refresh_token': 'refresh',
          'user': {'id': '22222222-2222-4222-8222-222222222222'},
        });
      }
      if (path == '/rest/v1/profiles') return jsonResponse([operatorProfile()]);
      if (path == '/rest/v1/operator_facility') {
        return jsonResponse([
          {
            'facility_id': '33333333-3333-4333-8333-333333333333',
            'official_name': 'Operator Hospital',
            'facility_type': 'hospital',
            'ownership': 'city_government',
            'address': 'Cabadbaran City',
            'verification_status': 'verified',
            'publication_status': 'published',
            'published_version': 1,
            'available_services': [],
          },
        ]);
      }
      return jsonResponse({'message': 'unexpected $path'}, status: 500);
    });

    final backend = SupabaseLguBackend(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    await backend.signIn('operator@example.org', 'password');
    final facilities = await backend.facilities();

    expect(facilities.single.officialName, 'Operator Hospital');
    expect(
      requests.any((request) => request.url.path == '/rest/v1/operator_facility'),
      isTrue,
    );
    expect(
      requests.any((request) => request.url.path == '/rest/v1/lgu_facilities'),
      isFalse,
    );
  });

  test('hosted profile update refreshes the session user', () async {
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/auth/v1/token') {
        return jsonResponse({
          'access_token': 'token',
          'refresh_token': 'refresh',
          'user': {'id': adminId},
        });
      }
      if (path == '/rest/v1/profiles' && request.method == 'GET') {
        return jsonResponse([adminProfile()]);
      }
      if (path == '/rest/v1/profiles' && request.method == 'PATCH') {
        return jsonResponse(null, status: 204);
      }
      return jsonResponse({'message': 'unexpected $path'}, status: 500);
    });

    final backend = SupabaseLguBackend(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    await backend.signIn('admin@example.org', 'password');
    await backend.updateProfile(
      fullName: 'Updated Officer',
      avatarUrl: 'https://example.org/avatar.png',
    );

    expect(backend.session?.user.fullName, 'Updated Officer');
    expect(
      backend.session?.user.avatarUrl,
      'https://example.org/avatar.png',
    );
  });

  test('hosted adapter refreshes an expired access token', () async {
    var searchCalls = 0;
    var refreshCalls = 0;
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path == '/auth/v1/token') {
        final grant = request.url.queryParameters['grant_type'];
        if (grant == 'refresh_token') {
          refreshCalls++;
          return jsonResponse({
            'access_token': 'token2',
            'refresh_token': 'refresh2',
          });
        }
        return jsonResponse({
          'access_token': 'token1',
          'refresh_token': 'refresh1',
          'user': {'id': adminId},
        });
      }
      if (path == '/rest/v1/profiles') return jsonResponse([adminProfile()]);
      if (path == '/rest/v1/deepsearch_searches') {
        searchCalls++;
        if (searchCalls == 1) {
          return jsonResponse({'message': 'expired'}, status: 401);
        }
        return jsonResponse([]);
      }
      return jsonResponse({'message': 'unexpected $path'}, status: 500);
    });

    final backend = SupabaseLguBackend(
      baseUrl: baseUrl,
      anonKey: anonKey,
      client: client,
    );
    await backend.signIn('admin@example.org', 'password');
    final searches = await backend.searches();

    expect(searches, isEmpty);
    expect(refreshCalls, 1);
    expect(searchCalls, 2);
    expect(backend.session?.accessToken, 'token2');
  });
}
