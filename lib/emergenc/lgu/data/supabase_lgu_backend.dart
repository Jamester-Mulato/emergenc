import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/lgu_models.dart';
import 'discovery.dart';
import 'lgu_backend.dart';

/// Hosted backend. It uses Supabase Auth for the officer session, PostgREST for
/// reads/writes, and the lifecycle RPCs for review and publication.
class SupabaseLguBackend implements LguBackend {
  SupabaseLguBackend({
    required this.baseUrl,
    required this.anonKey,
    http.Client? client,
    this.discovery,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String anonKey;
  final http.Client _client;
  final DiscoveryProvider? discovery;

  LguSession? _session;

  @override
  bool get isDemo => false;

  @override
  String get modeLabel => 'Supabase — hosted';

  @override
  LguSession? get session => _session;

  Map<String, String> get _headers => {
    'apikey': anonKey,
    'Authorization': 'Bearer ${_session?.accessToken ?? anonKey}',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  @override
  Future<void> load() async {}

  @override
  Future<LguSession> signIn(String email, String password) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/auth/v1/token?grant_type=password'),
          headers: {
            'apikey': anonKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw const LguException('Email or password is incorrect.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final userJson = body['user'] as Map<String, dynamic>?;
    final userId = userJson?['id'] as String?;
    if (userId == null) {
      throw const LguException('Sign-in response did not include a user.');
    }
    final accessToken = '${body['access_token'] ?? ''}';
    final refreshToken = '${body['refresh_token'] ?? ''}';
    final profiles = await _get(
      '/rest/v1/profiles?select=*&user_id=eq.$userId',
      token: accessToken,
    );
    if (profiles is! List || profiles.isEmpty) {
      throw const LguException(
        'This account has no LGU profile. Ask an administrator to provision it.',
      );
    }
    final profile = (profiles.first as Map).cast<String, dynamic>();
    final user = LguUser(
      id: userId,
      fullName: '${profile['full_name'] ?? 'LGU officer'}',
      email: '${profile['email'] ?? email}',
      role: LguRoleX.parse('${profile['account_role']}'),
      assignedFacilityId: profile['assigned_facility_id'] as String?,
      accountStatus: '${profile['account_status'] ?? 'active'}',
      avatarUrl: '${profile['avatar_url'] ?? ''}',
    );
    if (user.accountStatus != 'active') {
      throw const LguException('This account is not active.');
    }
    _session = LguSession(
      user: user,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    return _session!;
  }

  @override
  Future<void> signOut() async {
    final token = _session?.accessToken;
    _session = null;
    if (token == null) return;
    try {
      await _client.post(
        Uri.parse('$baseUrl/auth/v1/logout'),
        headers: {
          'apikey': anonKey,
          'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      // Local sign-out is complete even if the server call fails.
    }
  }

  LguUser get _user {
    final user = _session?.user;
    if (user == null) throw const LguException('Sign in to continue.');
    return user;
  }

  bool get _isAdmin => _user.role == LguRole.lguAdmin;

  void _requireAdmin() {
    if (!_isAdmin) {
      throw const LguException(
        'Only an active City Health Office officer may perform this action.',
      );
    }
  }

  @override
  Future<List<LguFacility>> facilities() async {
    final path = _isAdmin
        ? '/rest/v1/lgu_facilities?select=*&order=last_updated_at.desc'
        : '/rest/v1/operator_facility?select=*';
    final rows = await _get(path);
    if (rows is! List) return const [];
    final sources = _isAdmin
        ? await _allSources('facility')
        : <String, List<LguSource>>{};
    final history = _isAdmin
        ? await _allHistory('facility')
        : <String, List<LguHistoryEntry>>{};
    return [
      for (final row in rows)
        if (row is Map)
          _facilityFromRow(
            row.cast<String, dynamic>(),
            sources,
            history,
          ),
    ];
  }

  @override
  Future<List<LguProgramme>> programmes() async {
    if (!_isAdmin) return const [];
    final rows = await _get(
      '/rest/v1/lgu_assistance?select=*&order=last_updated_at.desc',
    );
    if (rows is! List) return const [];
    final sources = await _allSources('assistance');
    final history = await _allHistory('assistance');
    return [
      for (final row in rows)
        if (row is Map)
          _programmeFromRow(
            row.cast<String, dynamic>(),
            sources,
            history,
          ),
    ];
  }

  @override
  Future<List<LguSearchSession>> searches() async {
    if (!_isAdmin) return const [];
    final rows = await _get(
      '/rest/v1/deepsearch_searches?select=*&order=search_date.desc',
    );
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (row is Map)
          LguSearchSession.fromJson(row.cast<String, dynamic>()),
    ];
  }

  @override
  Future<void> saveFacility(LguFacility facility) async {
    _requireAdmin();
    final existing = await _get(
      '/rest/v1/lgu_facilities?select=*&facility_id=eq.${facility.id}',
    );
    final exists = existing is List && existing.isNotEmpty;
    final body = _facilityBody(facility);
    if (exists) {
      final current = (existing.first as Map).cast<String, dynamic>();
      if (_facilityMaterialChanged(current, facility)) {
        body['verification_status'] = 'pending_verification';
        body['requires_reverification'] = true;
      }
      await _patch(
        '/rest/v1/facilities?facility_id=eq.${facility.id}',
        body,
      );
    } else {
      body['facility_id'] = facility.id;
      body['created_by'] = _user.id;
      await _post('/rest/v1/facilities', body);
    }
    await _syncSources(facility.id, 'facility', facility.sources);
  }

  @override
  Future<List<DuplicateMatch>> findFacilityDuplicates(
    LguFacility facility,
  ) async {
    _requireAdmin();
    final rows = await _rpc('find_facility_duplicates', {
      'p_name': facility.officialName,
      'p_address': facility.address,
      'p_latitude': facility.latitude,
      'p_longitude': facility.longitude,
      'p_exclude': facility.id,
      'p_facility_type': facility.facilityType,
    });
    return _duplicates(rows, 'facility');
  }

  @override
  Future<List<DuplicateMatch>> findProgrammeDuplicates(
    LguProgramme programme,
  ) async {
    _requireAdmin();
    final rows = await _rpc('find_programme_duplicates', {
      'p_name': programme.programName,
      'p_agency': programme.issuingAgency,
      'p_exclude': programme.id,
    });
    return _duplicates(rows, 'assistance');
  }

  List<DuplicateMatch> _duplicates(Object? rows, String recordType) {
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (row is Map)
          DuplicateMatch.fromJson({
            ...row.cast<String, dynamic>(),
            'record_type': recordType,
          }),
    ];
  }

  @override
  Future<void> mergeFacility(String sourceId, String targetId) async {
    _requireAdmin();
    await _rpc('merge_facility', {
      'p_source_id': sourceId,
      'p_target_id': targetId,
    });
  }

  @override
  Future<void> mergeProgramme(String sourceId, String targetId) async {
    _requireAdmin();
    await _rpc('merge_programme', {
      'p_source_id': sourceId,
      'p_target_id': targetId,
    });
  }

  @override
  Future<int> expireDueAssistance() async {
    if (!_isAdmin) return 0;
    final result = await _rpc('expire_due_assistance', {});
    if (result is int) return result;
    return int.tryParse('$result') ?? 0;
  }

  @override
  Future<void> operatorSubmitFacilityUpdate({
    required String facilityId,
    String? hoursSummary,
    String? mainContactNumber,
    String? emergencyAvailability,
    List<LguService>? availableServices,
    String? entranceAccessNote,
    String? facilityDescription,
  }) async {
    await _rpc('operator_submit_facility_update', {
      'p_facility_id': facilityId,
      'p_hours_summary': hoursSummary,
      'p_main_contact_number': mainContactNumber,
      'p_emergency_availability': emergencyAvailability,
      'p_available_services': availableServices
          ?.map((service) => service.toJson())
          .toList(),
      'p_entrance_access_note': entranceAccessNote,
      'p_facility_description': facilityDescription,
    });
  }

  @override
  Future<void> saveProgramme(LguProgramme programme) async {
    _requireAdmin();
    final existing = await _get(
      '/rest/v1/lgu_assistance?select=*&assistance_id=eq.${programme.id}',
    );
    final exists = existing is List && existing.isNotEmpty;
    final body = _programmeBody(programme);
    if (exists) {
      final current = (existing.first as Map).cast<String, dynamic>();
      if (_programmeMaterialChanged(current, programme)) {
        body['verification_status'] = 'pending_verification';
        body['requires_reverification'] = true;
      }
      await _patch(
        '/rest/v1/assistance?assistance_id=eq.${programme.id}',
        body,
      );
    } else {
      body['assistance_id'] = programme.id;
      body['created_by'] = _user.id;
      await _post('/rest/v1/assistance', body);
    }
    await _syncSources(programme.id, 'assistance', programme.sources);
  }

  @override
  Future<void> reviewFacility(
    String id,
    ReviewAction action, {
    String? remarks,
  }) async {
    _requireAdmin();
    await _rpc('review_facility', {
      'p_facility_id': id,
      'p_action': action.code,
      'p_remarks': remarks,
    });
  }

  @override
  Future<void> publishFacility(String id) async {
    _requireAdmin();
    await _rpc('publish_facility', {'p_facility_id': id});
  }

  @override
  Future<void> withdrawFacility(String id, {String? reason}) async {
    _requireAdmin();
    await _rpc('withdraw_facility', {
      'p_facility_id': id,
      'p_reason': reason,
    });
  }

  @override
  Future<void> reviewProgramme(
    String id,
    ReviewAction action, {
    String? remarks,
  }) async {
    _requireAdmin();
    await _rpc('review_programme', {
      'p_assistance_id': id,
      'p_action': action.code,
      'p_remarks': remarks,
    });
  }

  @override
  Future<void> publishProgramme(String id) async {
    _requireAdmin();
    await _rpc('publish_programme', {'p_assistance_id': id});
  }

  @override
  Future<void> withdrawProgramme(String id, {String? reason}) async {
    _requireAdmin();
    await _rpc('withdraw_programme', {
      'p_assistance_id': id,
      'p_reason': reason,
    });
  }

  @override
  Future<DiscoveryResult> runFacilitySearch({
    required String query,
    required String location,
  }) => _runSearch('facility', query, location);

  @override
  Future<DiscoveryResult> runAssistanceSearch({
    required String query,
    required String location,
  }) => _runSearch('assistance', query, location);

  Future<DiscoveryResult> _runSearch(
    String type,
    String query,
    String location,
  ) async {
    _requireAdmin();
    final provider = discovery ??
        EdgeDiscoveryProvider(
          baseUrl: baseUrl,
          anonKey: anonKey,
          accessToken: _session?.accessToken ?? '',
        );
    if (provider is EdgeDiscoveryProvider &&
        (provider.accessToken.isEmpty || provider.baseUrl.isEmpty)) {
      throw const LguException(
        'No discovery provider configured. Set SUPABASE_URL and sign in.',
      );
    }
    final inserted = await _post(
      '/rest/v1/deepsearch_searches',
      {
        'search_type': type,
        'search_query': query,
        'search_location': location,
        'search_status': 'running',
        'number_of_results': 0,
        'provider': provider.label,
        'created_by': _user.id,
      },
      prefer: 'return=representation',
    );
    final sessionRow = inserted is List && inserted.isNotEmpty
        ? (inserted.first as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final searchId = '${sessionRow['search_id'] ?? ''}';
    try {
      final artifacts = await provider.search(
        DiscoveryRequest(type: type, query: query, location: location),
      );
      if (searchId.isNotEmpty) {
        await _patch(
          '/rest/v1/deepsearch_searches?search_id=eq.$searchId',
          {
            'search_status': artifacts.isEmpty ? 'partial' : 'completed',
            'number_of_results': artifacts.length,
          },
        );
      }
      return DiscoveryResult(
        session: LguSearchSession(
          id: searchId,
          type: type,
          query: query,
          location: location,
          date: DateTime.now(),
          status: artifacts.isEmpty ? 'partial' : 'completed',
          resultCount: artifacts.length,
          provider: provider.label,
        ),
        artifacts: artifacts,
        providerLabel: provider.label,
      );
    } catch (error) {
      if (searchId.isNotEmpty) {
        await _patch(
          '/rest/v1/deepsearch_searches?search_id=eq.$searchId',
          {
            'search_status': 'failed',
            'search_errors': ['$error'],
          },
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> saveDiscovery(
    DiscoveryArtifact artifact,
    String searchId,
  ) async {
    _requireAdmin();
    final recordId = _uuid();
    final now = DateTime.now();
    final recordType = artifact.kind == 'assistance' ? 'assistance' : 'facility';
    final fields = artifact.fields;
    if (recordType == 'facility') {
      await _post('/rest/v1/facilities', {
        'facility_id': recordId,
        'official_name': '${fields['officialName'] ?? 'Unnamed facility'}',
        'common_name': fields['commonName'],
        'facility_type': '${fields['facilityType'] ?? 'other'}',
        'ownership': '${fields['ownership'] ?? 'unknown'}',
        'address': '${fields['address'] ?? ''}',
        'latitude': fields['latitude'],
        'longitude': fields['longitude'],
        'entrance_latitude': fields['entranceLatitude'],
        'entrance_longitude': fields['entranceLongitude'],
        'entrance_access_note': fields['entranceAccessNote'],
        'hours_summary': fields['hoursSummary'],
        'main_contact_number': fields['mainContactNumber'],
        'facility_description': fields['facilityDescription'],
        'facility_image': fields['facilityImage'],
        'available_services':
            fields['availableServices'] ?? const <Map<String, dynamic>>[],
        'emergency_availability': fields['emergencyAvailability'],
        'verification_status': 'discovered',
        'publication_status': 'unpublished',
        'source_conflicts': artifact.conflicts.map((c) => c.toJson()).toList(),
        'discovery_missing_fields': artifact.missingFields,
        'created_by': _user.id,
        'last_source_retrieved_at': now.toIso8601String(),
      });
    } else {
      await _post('/rest/v1/assistance', {
        'assistance_id': recordId,
        'program_name': '${fields['programName'] ?? 'Untitled programme'}',
        'issuing_agency': fields['issuingAgency'],
        'assistance_category': '${fields['assistanceCategory'] ?? 'other'}',
        'description': fields['description'],
        'eligible_beneficiaries': fields['eligibleBeneficiaries'],
        'eligibility_conditions': fields['eligibilityConditions'],
        'required_documents': fields['requiredDocuments'] ?? const <String>[],
        'application_procedure': fields['applicationProcedure'],
        'benefit_coverage': fields['benefitCoverage'],
        'benefit_amount': fields['benefitAmount'],
        'geographic_coverage': fields['geographicCoverage'],
        'application_deadline': fields['applicationDeadline'],
        'official_contact': fields['officialContact'],
        'retrieval_date': now.toIso8601String().substring(0, 10),
        'verification_status': 'discovered',
        'publication_status': 'unpublished',
        'source_conflicts': artifact.conflicts.map((c) => c.toJson()).toList(),
        'discovery_missing_fields': artifact.missingFields,
        'created_by': _user.id,
        'last_source_retrieved_at': now.toIso8601String(),
      });
    }
    for (final source in artifact.sources) {
      await _post('/rest/v1/sources', {
        'related_record_id': recordId,
        'record_type': recordType,
        'source_title': source.title,
        'source_url': source.url,
        'issuing_organization': source.organization,
        'source_type': source.sourceType,
        'publication_date': source.publicationDate?.toIso8601String(),
        'retrieval_date':
            (source.retrievalDate ?? now).toIso8601String().substring(0, 10),
        'source_reliability_notes': source.reliabilityNotes,
        'created_by': _user.id,
      });
    }
    if (searchId.isNotEmpty) {
      await _post('/rest/v1/deepsearch_results', {
        'search_id': searchId,
        'record_id': recordId,
        'record_type': recordType,
        'retrieval_date': now.toIso8601String().substring(0, 10),
      });
    }
  }

  @override
  Future<void> provisionOperator({
    required String userId,
    required String fullName,
    required String email,
    required String facilityId,
  }) async {
    _requireAdmin();
    await _rpc('admin_provision_operator', {
      'p_user_id': userId,
      'p_full_name': fullName,
      'p_email': email,
      'p_facility_id': facilityId,
    });
  }

  @override
  Future<void> setAccountStatus(String userId, String status) async {
    _requireAdmin();
    await _rpc('admin_set_account_status', {
      'p_user_id': userId,
      'p_status': status,
    });
  }

  @override
  Future<void> updateProfile({required String fullName, String? avatarUrl}) async {
    final current = _session;
    if (current == null) throw const LguException('Sign in to continue.');
    await _patch(
      '/rest/v1/profiles?user_id=eq.${current.user.id}',
      {
        'full_name': fullName,
        'avatar_url': avatarUrl ?? current.user.avatarUrl,
      },
    );
    _session = LguSession(
      user: LguUser(
        id: current.user.id,
        fullName: fullName,
        email: current.user.email,
        role: current.user.role,
        assignedFacilityId: current.user.assignedFacilityId,
        accountStatus: current.user.accountStatus,
        avatarUrl: avatarUrl ?? current.user.avatarUrl,
      ),
      accessToken: current.accessToken,
      refreshToken: current.refreshToken,
    );
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await signIn(_user.email, currentPassword);
    final response = await _client.put(
      Uri.parse('$baseUrl/auth/v1/user'),
      headers: _headers,
      body: jsonEncode({'password': newPassword}),
    );
    if (response.statusCode != 200) {
      throw const LguException('Could not update the password.');
    }
  }

  Future<void> _syncSources(
    String recordId,
    String recordType,
    List<LguSource> sources,
  ) async {
    if (sources.isEmpty) return;
    final existing = await _get(
      '/rest/v1/sources?select=source_title,source_url'
      '&related_record_id=eq.$recordId&record_type=eq.$recordType',
    );
    final known = <String>{};
    if (existing is List) {
      for (final row in existing) {
        if (row is Map) {
          known.add('${row['source_title']}|${row['source_url']}');
        }
      }
    }
    for (final source in sources) {
      final uri = Uri.tryParse(source.url.trim());
      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
        continue;
      }
      final title = source.title.trim().isEmpty ? source.url : source.title;
      final key = '$title|${source.url}';
      if (known.contains(key)) continue;
      await _post('/rest/v1/sources', {
        'related_record_id': recordId,
        'record_type': recordType,
        'source_title': title,
        'source_url': source.url,
        'issuing_organization': source.organization,
        'source_type': source.sourceType,
        'publication_date': _dateOnly(source.publicationDate),
        'retrieval_date': _dateOnly(source.retrievalDate) ??
            _dateOnly(DateTime.now()),
        'source_reliability_notes': source.reliabilityNotes,
        'created_by': _user.id,
      });
      known.add(key);
    }
  }

  String? _dateOnly(DateTime? value) =>
      value?.toIso8601String().substring(0, 10);

  bool _facilityMaterialChanged(
    Map<String, dynamic> current,
    LguFacility facility,
  ) {
    String text(Object? value) => '${value ?? ''}';
    double? number(Object? value) =>
        value is num ? value.toDouble() : double.tryParse('${value ?? ''}');
    if (text(current['official_name']) != facility.officialName) return true;
    if (text(current['common_name']) != facility.commonName) return true;
    if (text(current['facility_type']) != facility.facilityType) return true;
    if (text(current['ownership']) != facility.ownership) return true;
    if (text(current['address']) != facility.address) return true;
    if (number(current['latitude']) != facility.latitude) return true;
    if (number(current['longitude']) != facility.longitude) return true;
    if (number(current['entrance_latitude']) != facility.entranceLatitude) {
      return true;
    }
    if (number(current['entrance_longitude']) != facility.entranceLongitude) {
      return true;
    }
    if (text(current['entrance_access_note']) != facility.entranceAccessNote) {
      return true;
    }
    if (text(current['hours_summary']) != facility.hoursSummary) return true;
    if (text(current['main_contact_number']) != facility.mainContactNumber) {
      return true;
    }
    if (text(current['facility_description']) != facility.facilityDescription) {
      return true;
    }
    if (text(current['facility_image']) != facility.facilityImage) return true;
    if (jsonEncode(current['available_services'] ?? const []) !=
        jsonEncode(
          facility.availableServices.map((service) => service.toJson()).toList(),
        )) {
      return true;
    }
    if (text(current['emergency_availability']) !=
        facility.emergencyAvailability) {
      return true;
    }
    return false;
  }

  bool _programmeMaterialChanged(
    Map<String, dynamic> current,
    LguProgramme programme,
  ) {
    String text(Object? value) => '${value ?? ''}';
    if (text(current['program_name']) != programme.programName) return true;
    if (text(current['issuing_agency']) != programme.issuingAgency) return true;
    if (text(current['assistance_category']) != programme.assistanceCategory) {
      return true;
    }
    if (text(current['description']) != programme.description) return true;
    if (text(current['eligible_beneficiaries']) !=
        programme.eligibleBeneficiaries) {
      return true;
    }
    if (text(current['eligibility_conditions']) !=
        programme.eligibilityConditions) {
      return true;
    }
    if (jsonEncode(current['required_documents'] ?? const []) !=
        jsonEncode(programme.requiredDocuments)) {
      return true;
    }
    if (text(current['application_procedure']) !=
        programme.applicationProcedure) {
      return true;
    }
    if (text(current['benefit_coverage']) != programme.benefitCoverage) {
      return true;
    }
    if (text(current['benefit_amount']) != (programme.benefitAmount ?? '')) {
      return true;
    }
    if (text(current['geographic_coverage']) != programme.geographicCoverage) {
      return true;
    }
    final currentDeadline = text(current['application_deadline']);
    final currentDate =
        currentDeadline.isEmpty ? null : currentDeadline.substring(0, 10);
    if (_dateOnly(programme.applicationDeadline) != currentDate) {
      return true;
    }
    if (text(current['official_contact']) != programme.officialContact) {
      return true;
    }
    return false;
  }

  Future<Map<String, List<LguSource>>> _allSources(String type) async {
    final rows = await _get(
      '/rest/v1/sources?select=*&record_type=eq.$type&order=retrieval_date.desc',
    );
    final grouped = <String, List<LguSource>>{};
    if (rows is List) {
      for (final row in rows) {
        if (row is! Map) continue;
        final source = LguSource.fromJson(row.cast<String, dynamic>());
        grouped.putIfAbsent(source.relatedRecordId, () => []).add(source);
      }
    }
    return grouped;
  }

  Future<Map<String, List<LguHistoryEntry>>> _allHistory(String type) async {
    final rows = await _get(
      '/rest/v1/verification_history?select=*&record_type=eq.$type&order=created_at.desc',
    );
    final grouped = <String, List<LguHistoryEntry>>{};
    if (rows is List) {
      for (final row in rows) {
        if (row is! Map) continue;
        final json = row.cast<String, dynamic>();
        final key = '${json['record_id']}';
        grouped.putIfAbsent(key, () => []).add(
          LguHistoryEntry(
            action: '${json['action'] ?? ''}',
            remarks: '${json['remarks'] ?? ''}',
            responsibleUser: json['responsible_user'] as String?,
            createdAt: DateTime.tryParse('${json['created_at']}'),
            previousValues: (json['previous_values'] as Map?)
                ?.cast<String, dynamic>(),
            updatedValues: (json['updated_values'] as Map?)
                ?.cast<String, dynamic>(),
          ),
        );
      }
    }
    return grouped;
  }

  LguFacility _facilityFromRow(
    Map<String, dynamic> row,
    Map<String, List<LguSource>> sources,
    Map<String, List<LguHistoryEntry>> history,
  ) {
    final id = '${row['facility_id']}';
    return LguFacility.fromJson({
      ...row,
      'sources': sources[id] ?? const [],
      'history': [
        for (final entry in history[id] ?? const <LguHistoryEntry>[])
          entry.toJson(),
      ],
    });
  }

  LguProgramme _programmeFromRow(
    Map<String, dynamic> row,
    Map<String, List<LguSource>> sources,
    Map<String, List<LguHistoryEntry>> history,
  ) {
    final id = '${row['assistance_id']}';
    return LguProgramme.fromJson({
      ...row,
      'sources': sources[id] ?? const [],
      'history': [
        for (final entry in history[id] ?? const <LguHistoryEntry>[])
          entry.toJson(),
      ],
    });
  }

  Map<String, dynamic> _facilityBody(LguFacility facility) => {
    'official_name': facility.officialName,
    'common_name': facility.commonName,
    'facility_type': facility.facilityType,
    'ownership': facility.ownership,
    'address': facility.address,
    'latitude': facility.latitude,
    'longitude': facility.longitude,
    'entrance_latitude': facility.entranceLatitude,
    'entrance_longitude': facility.entranceLongitude,
    'entrance_access_note': facility.entranceAccessNote,
    'hours_summary': facility.hoursSummary,
    'main_contact_number': facility.mainContactNumber,
    'facility_description': facility.facilityDescription,
    'facility_image': facility.facilityImage,
    'available_services':
        facility.availableServices.map((s) => s.toJson()).toList(),
    'emergency_availability': facility.emergencyAvailability,
    if (facility.sourceConflicts.isNotEmpty)
      'source_conflicts': facility.sourceConflicts.map((c) => c.toJson()).toList(),
    if (facility.discoveryMissingFields.isNotEmpty)
      'discovery_missing_fields': facility.discoveryMissingFields,
    'updated_by': _user.id,
  };

  Map<String, dynamic> _programmeBody(LguProgramme programme) => {
    'program_name': programme.programName,
    'issuing_agency': programme.issuingAgency,
    'assistance_category': programme.assistanceCategory,
    'description': programme.description,
    'eligible_beneficiaries': programme.eligibleBeneficiaries,
    'eligibility_conditions': programme.eligibilityConditions,
    'required_documents': programme.requiredDocuments,
    'application_procedure': programme.applicationProcedure,
    'benefit_coverage': programme.benefitCoverage,
    'benefit_amount': programme.benefitAmount,
    'geographic_coverage': programme.geographicCoverage,
    'application_deadline': programme.applicationDeadline
        ?.toIso8601String()
        .substring(0, 10),
    'official_contact': programme.officialContact,
    if (programme.sourceConflicts.isNotEmpty)
      'source_conflicts': programme.sourceConflicts.map((c) => c.toJson()).toList(),
    if (programme.discoveryMissingFields.isNotEmpty)
      'discovery_missing_fields': programme.discoveryMissingFields,
    'updated_by': _user.id,
  };

  Future<Object?> _get(String path, {String? token}) async {
    final response = await _send(() {
      final headers = Map<String, String>.of(_headers);
      if (token != null) headers['Authorization'] = 'Bearer $token';
      return _client
          .get(Uri.parse('$baseUrl$path'), headers: headers)
          .timeout(const Duration(seconds: 20));
    });
    return _decode(response);
  }

  Future<Object?> _post(
    String path,
    Object body, {
    String prefer = 'return=minimal',
  }) async {
    final response = await _send(
      () => _client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {..._headers, 'Prefer': prefer},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20)),
    );
    return _decode(response);
  }

  Future<Object?> _patch(String path, Object body) async {
    final response = await _send(
      () => _client
          .patch(
            Uri.parse('$baseUrl$path'),
            headers: {..._headers, 'Prefer': 'return=minimal'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20)),
    );
    return _decode(response);
  }

  Future<Object?> _rpc(String name, Map<String, dynamic> body) async {
    final response = await _send(
      () => _client
          .post(
            Uri.parse('$baseUrl/rest/v1/rpc/$name'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25)),
    );
    return _decode(response);
  }

  Future<http.Response> _send(
    Future<http.Response> Function() call,
  ) async {
    var response = await call();
    final refresh = _session?.refreshToken ?? '';
    if (response.statusCode == 401 && refresh.isNotEmpty) {
      await _refreshSession(refresh);
      response = await call();
    }
    return response;
  }

  Future<void> _refreshSession(String refreshToken) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/auth/v1/token?grant_type=refresh_token'),
          headers: {
            'apikey': anonKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'refresh_token': refreshToken}),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      _session = null;
      throw const LguException('The session expired. Sign in again.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final current = _session;
    if (current == null) return;
    _session = LguSession(
      user: current.user,
      accessToken: '${body['access_token'] ?? ''}',
      refreshToken: '${body['refresh_token'] ?? refreshToken}',
    );
  }

  Object? _decode(http.Response response) {
    final body = response.body.trim();
    final decoded = body.isEmpty ? null : jsonDecode(body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map
          ? '${decoded['message'] ?? decoded['details'] ?? body}'
          : body;
      if (message.toLowerCase().contains('duplicate key value') ||
          message.toLowerCase().contains('unique constraint')) {
        throw const LguException(
          'A published record with the same identity already exists. '
          'Open the existing record and update or merge it instead.',
        );
      }
      throw LguException(message);
    }
    return decoded;
  }

  String _uuid() {
    final random = Random.secure();
    String hex(int length) => List.generate(
      length,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
  }
}
