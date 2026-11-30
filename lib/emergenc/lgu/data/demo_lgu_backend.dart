import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lgu_models.dart';
import 'discovery.dart';
import 'lgu_backend.dart';

/// A persistent local engine for the LGU dashboard. It mirrors the SQL lifecycle
/// rules and is always labelled as a demo; it is never presented as a live LGU
/// database.
class DemoLguBackend implements LguBackend {
  DemoLguBackend({DiscoveryProvider? discovery})
    : _discovery = discovery ?? const FixtureDiscoveryProvider();

  static const _facilitiesKey = 'emergenc.lgu.demo.facilities.v1';
  static const _programmesKey = 'emergenc.lgu.demo.programmes.v1';
  static const _searchesKey = 'emergenc.lgu.demo.searches.v1';
  static const _usersKey = 'emergenc.lgu.demo.users.v1';
  static const _passwordsKey = 'emergenc.lgu.demo.passwords.v1';

  final DiscoveryProvider _discovery;
  final Random _random = Random();

  SharedPreferences? _prefs;
  LguSession? _session;
  List<LguFacility> _facilities = [];
  List<LguProgramme> _programmes = [];
  List<LguSearchSession> _searches = [];
  List<LguUser> _users = [];
  Map<String, String> _passwords = {};
  bool _loaded = false;

  @override
  bool get isDemo => true;

  @override
  String get modeLabel => 'Local demo — not connected to the live LGU database';

  @override
  LguSession? get session => _session;

  @override
  Future<void> load() async {
    if (_loaded) return;
    _prefs = await SharedPreferences.getInstance();
    _users = _decodeList(_prefs!.getString(_usersKey), LguUser.fromJson);
    _facilities = _decodeList(
      _prefs!.getString(_facilitiesKey),
      LguFacility.fromJson,
    );
    _programmes = _decodeList(
      _prefs!.getString(_programmesKey),
      LguProgramme.fromJson,
    );
    _searches = _decodeList(
      _prefs!.getString(_searchesKey),
      LguSearchSession.fromJson,
    );
    final storedPasswords = _prefs!.getString(_passwordsKey);
    if (storedPasswords != null) {
      final decoded = jsonDecode(storedPasswords);
      if (decoded is Map) {
        _passwords = decoded.map((key, value) => MapEntry('$key', '$value'));
      }
    }
    if (_users.isEmpty) _seedUsers();
    if (_facilities.isEmpty) _seedFacilities();
    if (_programmes.isEmpty) _seedProgrammes();
    _loaded = true;
  }

  @override
  Future<LguSession> signIn(String email, String password) async {
    await load();
    final clean = email.trim().toLowerCase();
    final user = _users.cast<LguUser?>().firstWhere(
      (candidate) => candidate?.email.toLowerCase() == clean,
      orElse: () => null,
    );
    if (user == null || _passwords[user.id] != password) {
      throw const LguException('Email or password is incorrect.');
    }
    if (user.accountStatus != 'active') {
      throw const LguException('This account is not active.');
    }
    if (user.role == LguRole.facilityOperator &&
        (user.assignedFacilityId == null ||
            !_facilities.any((f) => f.id == user.assignedFacilityId))) {
      throw const LguException(
        'This operator is not assigned to an available facility.',
      );
    }
    _session = LguSession(
      user: user,
      accessToken: 'demo-session',
      isDemo: true,
    );
    return _session!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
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
    await load();
    final user = _session?.user;
    if (user == null) return const [];
    if (user.role == LguRole.facilityOperator) {
      return _facilities
          .where((facility) => facility.id == user.assignedFacilityId)
          .toList(growable: false);
    }
    return List.unmodifiable(_facilities);
  }

  @override
  Future<List<LguProgramme>> programmes() async {
    await load();
    if (_session?.user.role != LguRole.lguAdmin) return const [];
    return List.unmodifiable(_programmes);
  }

  @override
  Future<List<LguSearchSession>> searches() async {
    await load();
    if (_session?.user.role != LguRole.lguAdmin) return const [];
    return List.unmodifiable(_searches);
  }

  @override
  Future<void> saveFacility(LguFacility facility) async {
    await load();
    _requireAdmin();
    final index = _facilities.indexWhere((item) => item.id == facility.id);
    if (index < 0) {
      final created = facility.copyWith(
        verificationStatus: VerificationStatus.discovered,
        publicationStatus: PublicationStatus.unpublished,
        lastUpdatedAt: DateTime.now(),
        lastSourceRetrievedAt:
            _latestSourceDate(facility.sources) ?? facility.lastSourceRetrievedAt,
        history: [
          LguHistoryEntry(
            action: 'created',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
          ),
        ],
      );
      _facilities.insert(0, created);
    } else {
      final existing = _facilities[index];
      final materialChanged = _facilityMaterialSignature(existing) !=
          _facilityMaterialSignature(facility);
      var updated = facility.copyWith(
        verificationStatus: materialChanged
            ? VerificationStatus.pendingVerification
            : existing.verificationStatus,
        requiresReverification:
            materialChanged ? true : existing.requiresReverification,
        verifiedBy: existing.verifiedBy,
        verifiedAt: existing.verifiedAt,
        publicationStatus: existing.publicationStatus,
        publishedBy: existing.publishedBy,
        publishedAt: existing.publishedAt,
        publishedVersion: existing.publishedVersion,
        publishedSnapshot: existing.publishedSnapshot,
        sources: facility.sources.isEmpty ? existing.sources : facility.sources,
        sourceConflicts: facility.sourceConflicts.isEmpty
            ? existing.sourceConflicts
            : facility.sourceConflicts,
        discoveryMissingFields: facility.discoveryMissingFields.isEmpty
            ? existing.discoveryMissingFields
            : facility.discoveryMissingFields,
        history: [
          ...existing.history,
          LguHistoryEntry(
            action: 'modified',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
            remarks: materialChanged
                ? 'Public-facing fields changed; re-verification required.'
                : 'Saved.',
          ),
        ],
        lastUpdatedAt: DateTime.now(),
        lastSourceRetrievedAt:
            _latestSourceDate(facility.sources) ?? existing.lastSourceRetrievedAt,
      );
      _facilities[index] = updated;
    }
    await _persist();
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
    await load();
    final current = _session?.user;
    if (current == null || current.role != LguRole.facilityOperator) {
      throw const LguException('Only a facility operator may submit this update.');
    }
    if (current.assignedFacilityId != facilityId) {
      throw const LguException(
        'This facility is not assigned to the signed-in operator.',
      );
    }
    final index = _facilities.indexWhere((item) => item.id == facilityId);
    if (index < 0) throw const LguException('Facility not found.');
    final before = _facilities[index];
    _facilities[index] = before.copyWith(
      hoursSummary: hoursSummary ?? before.hoursSummary,
      mainContactNumber: mainContactNumber ?? before.mainContactNumber,
      emergencyAvailability:
          emergencyAvailability ?? before.emergencyAvailability,
      availableServices: availableServices ?? before.availableServices,
      entranceAccessNote: entranceAccessNote ?? before.entranceAccessNote,
      facilityDescription: facilityDescription ?? before.facilityDescription,
      verificationStatus: VerificationStatus.pendingVerification,
      requiresReverification: true,
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: 'modified',
          remarks: 'Facility operator submitted an operational update.',
          responsibleUser: current.id,
          createdAt: DateTime.now(),
        ),
      ],
    );
    await _persist();
  }

  @override
  Future<void> saveProgramme(LguProgramme programme) async {
    await load();
    _requireAdmin();
    final index = _programmes.indexWhere((item) => item.id == programme.id);
    if (index < 0) {
      final created = programme.copyWith(
        verificationStatus: VerificationStatus.discovered,
        publicationStatus: PublicationStatus.unpublished,
        lastUpdatedAt: DateTime.now(),
        lastSourceRetrievedAt:
            _latestSourceDate(programme.sources) ?? programme.lastSourceRetrievedAt,
        history: [
          LguHistoryEntry(
            action: 'created',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
          ),
        ],
      );
      _programmes.insert(0, created);
    } else {
      final existing = _programmes[index];
      final materialChanged = _programmeMaterialSignature(existing) !=
          _programmeMaterialSignature(programme);
      final updated = programme.copyWith(
        verificationStatus: materialChanged
            ? VerificationStatus.pendingVerification
            : existing.verificationStatus,
        requiresReverification:
            materialChanged ? true : existing.requiresReverification,
        verifiedBy: existing.verifiedBy,
        verifiedAt: existing.verifiedAt,
        publicationStatus: existing.publicationStatus,
        publishedBy: existing.publishedBy,
        publishedAt: existing.publishedAt,
        publishedVersion: existing.publishedVersion,
        publishedSnapshot: existing.publishedSnapshot,
        sources: programme.sources.isEmpty ? existing.sources : programme.sources,
        sourceConflicts: programme.sourceConflicts.isEmpty
            ? existing.sourceConflicts
            : programme.sourceConflicts,
        discoveryMissingFields: programme.discoveryMissingFields.isEmpty
            ? existing.discoveryMissingFields
            : programme.discoveryMissingFields,
        history: [
          ...existing.history,
          LguHistoryEntry(
            action: 'modified',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
            remarks: materialChanged
                ? 'Public-facing fields changed; re-verification required.'
                : 'Saved.',
          ),
        ],
        lastUpdatedAt: DateTime.now(),
        lastSourceRetrievedAt: _latestSourceDate(programme.sources) ??
            existing.lastSourceRetrievedAt,
      );
      _programmes[index] = updated;
    }
    await _persist();
  }

  @override
  Future<List<DuplicateMatch>> findFacilityDuplicates(
    LguFacility facility,
  ) async {
    await load();
    _requireAdmin();
    final name = _normalize(facility.officialName);
    final address = _normalizeAddress(facility.address);
    final matches = <DuplicateMatch>[];
    for (final candidate in _facilities) {
      if (candidate.id == facility.id || candidate.duplicateOf != null) {
        continue;
      }
      final candidateName = _effectiveFacilityName(candidate);
      final candidateAddress = _effectiveFacilityAddress(candidate);
      final candidateType = _effectiveFacilityType(candidate);
      final candidateLat = _effectiveFacilityLatitude(candidate);
      final candidateLng = _effectiveFacilityLongitude(candidate);
      var score = _similarity(name, _normalize(candidateName));
      final addressMatch =
          address.isNotEmpty && address == _normalizeAddress(candidateAddress);
      final typeMatch = candidateType == facility.facilityType;
      if (addressMatch && typeMatch) {
        score = max(score, 0.85);
      }
      if (facility.latitude != null &&
          facility.longitude != null &&
          candidateLat != null &&
          candidateLng != null &&
          _distanceKm(
                facility.latitude!,
                facility.longitude!,
                candidateLat,
                candidateLng,
              ) <=
              0.15) {
        score = max(score, 0.90);
      }
      if (score >= 0.55 || (addressMatch && typeMatch)) {
        matches.add(
          DuplicateMatch(
            id: candidate.id,
            name: candidateName,
            subtitle: candidateAddress,
            score: score,
            recordType: 'facility',
            verificationStatus: candidate.verificationStatus,
            publicationStatus: candidate.publicationStatus,
          ),
        );
      }
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  @override
  Future<List<DuplicateMatch>> findProgrammeDuplicates(
    LguProgramme programme,
  ) async {
    await load();
    _requireAdmin();
    final name = _normalize(programme.programName);
    final agency = _normalize(programme.issuingAgency);
    final matches = <DuplicateMatch>[];
    for (final candidate in _programmes) {
      if (candidate.id == programme.id || candidate.duplicateOf != null) {
        continue;
      }
      final candidateName = _effectiveProgrammeName(candidate);
      final candidateAgency = _effectiveProgrammeAgency(candidate);
      final nameScore = _similarity(name, _normalize(candidateName));
      final agencyMatch =
          agency.isNotEmpty && agency == _normalize(candidateAgency);
      if (nameScore >= 0.60 || (agencyMatch && nameScore >= 0.40)) {
        matches.add(
          DuplicateMatch(
            id: candidate.id,
            name: candidateName,
            subtitle: candidateAgency,
            score: nameScore,
            recordType: 'assistance',
            verificationStatus: candidate.verificationStatus,
            publicationStatus: candidate.publicationStatus,
          ),
        );
      }
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  @override
  Future<void> mergeFacility(String sourceId, String targetId) async {
    await load();
    _requireAdmin();
    if (sourceId == targetId) {
      throw const LguException('A record cannot be merged into itself.');
    }
    final sourceIndex = _facilities.indexWhere((item) => item.id == sourceId);
    final targetIndex = _facilities.indexWhere((item) => item.id == targetId);
    if (sourceIndex < 0 || targetIndex < 0) {
      throw const LguException('Facility not found.');
    }
    final source = _facilities[sourceIndex];
    final target = _facilities[targetIndex];
    final sources = [...target.sources];
    for (final item in source.sources) {
      if (!sources.any(
        (existing) =>
            existing.url == item.url && existing.title == item.title,
      )) {
        sources.add(
          LguSource(
            id: _id(),
            relatedRecordId: targetId,
            recordType: 'facility',
            title: item.title,
            url: item.url,
            organization: item.organization,
            sourceType: item.sourceType,
            publicationDate: item.publicationDate,
            retrievalDate: item.retrievalDate,
            reliabilityNotes: item.reliabilityNotes,
          ),
        );
      }
    }
    final mergedTarget = target.copyWith(
      commonName:
          target.commonName.isEmpty ? source.commonName : target.commonName,
      facilityType:
          target.facilityType == 'other' ? source.facilityType : target.facilityType,
      ownership:
          target.ownership == 'unknown' ? source.ownership : target.ownership,
      address: target.address.isEmpty ? source.address : target.address,
      latitude: target.latitude ?? source.latitude,
      longitude: target.longitude ?? source.longitude,
      entranceLatitude: target.entranceLatitude ?? source.entranceLatitude,
      entranceLongitude: target.entranceLongitude ?? source.entranceLongitude,
      entranceAccessNote: target.entranceAccessNote.isEmpty
          ? source.entranceAccessNote
          : target.entranceAccessNote,
      hoursSummary:
          target.hoursSummary.isEmpty ? source.hoursSummary : target.hoursSummary,
      mainContactNumber: target.mainContactNumber.isEmpty
          ? source.mainContactNumber
          : target.mainContactNumber,
      facilityDescription: target.facilityDescription.isEmpty
          ? source.facilityDescription
          : target.facilityDescription,
      facilityImage:
          target.facilityImage.isEmpty ? source.facilityImage : target.facilityImage,
      availableServices: target.availableServices.isEmpty
          ? source.availableServices
          : target.availableServices,
      emergencyAvailability: target.emergencyAvailability.isEmpty
          ? source.emergencyAvailability
          : target.emergencyAvailability,
      sources: sources,
      sourceConflicts: [...target.sourceConflicts, ...source.sourceConflicts],
      discoveryMissingFields: [
        ...target.discoveryMissingFields,
        ...source.discoveryMissingFields,
      ],
      history: [
        ...target.history,
        LguHistoryEntry(
          action: 'modified',
          remarks: 'Merged duplicate facility.',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
      lastUpdatedAt: DateTime.now(),
      lastSourceRetrievedAt:
          _latestSourceDate(sources) ?? target.lastSourceRetrievedAt,
    );
    final targetChanged = _facilityMaterialSignature(target) !=
        _facilityMaterialSignature(mergedTarget);
    _facilities[targetIndex] = targetChanged
        ? mergedTarget.copyWith(
            verificationStatus:
                mergedTarget.verificationStatus == VerificationStatus.discovered
                    ? VerificationStatus.discovered
                    : VerificationStatus.pendingVerification,
            requiresReverification: true,
          )
        : mergedTarget;
    _facilities[sourceIndex] = source.copyWith(
      duplicateOf: targetId,
      publicationStatus: PublicationStatus.withdrawn,
      verificationStatus: VerificationStatus.rejected,
      rejectionReason: 'Merged into another facility.',
      requiresReverification: true,
      history: [
        ...source.history,
        LguHistoryEntry(
          action: 'rejected',
          remarks: 'Merged into another facility.',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
      lastUpdatedAt: DateTime.now(),
    );
    await _persist();
  }

  @override
  Future<void> mergeProgramme(String sourceId, String targetId) async {
    await load();
    _requireAdmin();
    if (sourceId == targetId) {
      throw const LguException('A record cannot be merged into itself.');
    }
    final sourceIndex = _programmes.indexWhere((item) => item.id == sourceId);
    final targetIndex = _programmes.indexWhere((item) => item.id == targetId);
    if (sourceIndex < 0 || targetIndex < 0) {
      throw const LguException('Programme not found.');
    }
    final source = _programmes[sourceIndex];
    final target = _programmes[targetIndex];
    final sources = [...target.sources];
    for (final item in source.sources) {
      if (!sources.any(
        (existing) =>
            existing.url == item.url && existing.title == item.title,
      )) {
        sources.add(
          LguSource(
            id: _id(),
            relatedRecordId: targetId,
            recordType: 'assistance',
            title: item.title,
            url: item.url,
            organization: item.organization,
            sourceType: item.sourceType,
            publicationDate: item.publicationDate,
            retrievalDate: item.retrievalDate,
            reliabilityNotes: item.reliabilityNotes,
          ),
        );
      }
    }
    final mergedTarget = target.copyWith(
      issuingAgency:
          target.issuingAgency.isEmpty ? source.issuingAgency : target.issuingAgency,
      description: target.description.isEmpty ? source.description : target.description,
      eligibleBeneficiaries: target.eligibleBeneficiaries.isEmpty
          ? source.eligibleBeneficiaries
          : target.eligibleBeneficiaries,
      eligibilityConditions: target.eligibilityConditions.isEmpty
          ? source.eligibilityConditions
          : target.eligibilityConditions,
      requiredDocuments: target.requiredDocuments.isEmpty
          ? source.requiredDocuments
          : target.requiredDocuments,
      applicationProcedure: target.applicationProcedure.isEmpty
          ? source.applicationProcedure
          : target.applicationProcedure,
      benefitCoverage:
          target.benefitCoverage.isEmpty ? source.benefitCoverage : target.benefitCoverage,
      benefitAmount: target.benefitAmount ?? source.benefitAmount,
      geographicCoverage: target.geographicCoverage.isEmpty
          ? source.geographicCoverage
          : target.geographicCoverage,
      applicationDeadline:
          target.applicationDeadline ?? source.applicationDeadline,
      officialContact:
          target.officialContact.isEmpty ? source.officialContact : target.officialContact,
      sources: sources,
      sourceConflicts: [...target.sourceConflicts, ...source.sourceConflicts],
      discoveryMissingFields: [
        ...target.discoveryMissingFields,
        ...source.discoveryMissingFields,
      ],
      history: [
        ...target.history,
        LguHistoryEntry(
          action: 'modified',
          remarks: 'Merged duplicate programme.',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
      lastUpdatedAt: DateTime.now(),
      lastSourceRetrievedAt:
          _latestSourceDate(sources) ?? target.lastSourceRetrievedAt,
    );
    final targetChanged = _programmeMaterialSignature(target) !=
        _programmeMaterialSignature(mergedTarget);
    _programmes[targetIndex] = targetChanged
        ? mergedTarget.copyWith(
            verificationStatus:
                mergedTarget.verificationStatus == VerificationStatus.discovered
                    ? VerificationStatus.discovered
                    : VerificationStatus.pendingVerification,
            requiresReverification: true,
          )
        : mergedTarget;
    _programmes[sourceIndex] = source.copyWith(
      duplicateOf: targetId,
      publicationStatus: PublicationStatus.withdrawn,
      verificationStatus: VerificationStatus.rejected,
      rejectionReason: 'Merged into another programme.',
      requiresReverification: true,
      history: [
        ...source.history,
        LguHistoryEntry(
          action: 'rejected',
          remarks: 'Merged into another programme.',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
      lastUpdatedAt: DateTime.now(),
    );
    await _persist();
  }

  @override
  Future<int> expireDueAssistance() async {
    await load();
    if (_session?.user.role != LguRole.lguAdmin) return 0;
    var count = 0;
    for (var index = 0; index < _programmes.length; index++) {
      final item = _programmes[index];
      if (item.publicationStatus == PublicationStatus.published &&
          item.publishedIsExpired) {
        _programmes[index] = item.copyWith(
          publicationStatus: PublicationStatus.expired,
          requiresReverification: true,
          lastUpdatedAt: DateTime.now(),
          history: [
            ...item.history,
            LguHistoryEntry(
              action: 'expired',
              remarks: 'Application deadline passed.',
              createdAt: DateTime.now(),
            ),
          ],
        );
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  @override
  Future<void> reviewFacility(
    String id,
    ReviewAction action, {
    String? remarks,
  }) async {
    await load();
    _requireAdmin();
    final index = _facilities.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Facility not found.');
    final before = _facilities[index];
    final wasPublished = before.publicationStatus == PublicationStatus.published;
    late LguFacility after;
    late String historyAction;

    switch (action) {
      case ReviewAction.submit:
        if (before.verificationStatus != VerificationStatus.discovered &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a discovered or needs-review facility can be submitted.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.pendingVerification,
          rejectionReason: '',
        );
        historyAction = 'submitted';
      case ReviewAction.approve:
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a pending or needs-review facility can be approved.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.verified,
          verifiedBy: _user.id,
          verifiedAt: DateTime.now(),
          nextReviewAt: DateTime.now().add(const Duration(days: 180)),
          rejectionReason: '',
          requiresReverification: false,
        );
        historyAction = 'approved';
      case ReviewAction.needsReview:
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.verified) {
          throw const LguException(
            'Only a pending or verified facility can be marked for review.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.needsReview,
          requiresReverification: true,
          publicationStatus: wasPublished
              ? PublicationStatus.withdrawn
              : before.publicationStatus,
        );
        historyAction = 'needs_review';
      case ReviewAction.reject:
        if (remarks == null || remarks.trim().isEmpty) {
          throw const LguException('A rejection reason is required.');
        }
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a pending or needs-review facility can be rejected.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.rejected,
          rejectionReason: remarks,
          requiresReverification: true,
          publicationStatus: wasPublished
              ? PublicationStatus.withdrawn
              : before.publicationStatus,
        );
        historyAction = 'rejected';
      case ReviewAction.reverify:
        if (before.verificationStatus == VerificationStatus.discovered) {
          throw const LguException('This facility cannot be re-verified yet.');
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.verified,
          verifiedBy: _user.id,
          verifiedAt: DateTime.now(),
          nextReviewAt: DateTime.now().add(const Duration(days: 180)),
          rejectionReason: '',
          requiresReverification: false,
        );
        historyAction = 'reverified';
    }

    _facilities[index] = after.copyWith(
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: historyAction,
          remarks: remarks ?? '',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
        if (wasPublished &&
            (action == ReviewAction.needsReview ||
                action == ReviewAction.reject))
          LguHistoryEntry(
            action: 'withdrawn',
            remarks: remarks ?? '',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
          ),
      ],
    );
    await _persist();
  }

  @override
  Future<void> publishFacility(String id) async {
    await load();
    _requireAdmin();
    final index = _facilities.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Facility not found.');
    final before = _facilities[index];
    if (before.verificationStatus != VerificationStatus.verified ||
        before.verifiedBy == null ||
        before.verifiedAt == null) {
      throw const LguException(
        'A facility must be verified before publication.',
      );
    }
    if (before.requiresReverification) {
      throw const LguException(
        'Re-verify this facility before publishing it again.',
      );
    }
    if (before.officialName.trim().isEmpty ||
        before.address.trim().isEmpty ||
        before.latitude == null ||
        before.longitude == null) {
      throw const LguException(
        'Name, address, and building coordinates are required before publication.',
      );
    }
    if (before.sources.isEmpty) {
      throw const LguException(
        'Add at least one supporting source before publication.',
      );
    }
    if (_facilities.any(
      (other) =>
          other.id != before.id &&
          other.publicationStatus == PublicationStatus.published &&
          other.duplicateOf == null &&
          _normalize(_effectiveFacilityName(other)) ==
              _normalize(before.officialName) &&
          _normalizeAddress(_effectiveFacilityAddress(other)) ==
              _normalizeAddress(before.address),
    )) {
      throw const LguException(
        'A published facility with the same name and address already exists. '
        'Update or merge that record instead.',
      );
    }
    final after = before.copyWith(
      publicationStatus: PublicationStatus.published,
      publishedBy: _user.id,
      publishedAt: DateTime.now(),
      publishedVersion: before.publishedVersion + 1,
      publishedSnapshot: _facilitySnapshot(before),
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: 'published',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
    );
    _facilities[index] = after;
    await _persist();
  }

  @override
  Future<void> withdrawFacility(String id, {String? reason}) async {
    await load();
    _requireAdmin();
    final index = _facilities.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Facility not found.');
    final before = _facilities[index];
    if (before.publicationStatus != PublicationStatus.published) {
      throw const LguException('Only a published facility can be withdrawn.');
    }
    _facilities[index] = before.copyWith(
      publicationStatus: PublicationStatus.withdrawn,
      requiresReverification: true,
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: 'withdrawn',
          remarks: reason ?? '',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
    );
    await _persist();
  }

  @override
  Future<void> reviewProgramme(
    String id,
    ReviewAction action, {
    String? remarks,
  }) async {
    await load();
    _requireAdmin();
    final index = _programmes.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Programme not found.');
    final before = _programmes[index];
    final wasPublished = before.publicationStatus == PublicationStatus.published;
    late LguProgramme after;
    late String historyAction;

    switch (action) {
      case ReviewAction.submit:
        if (before.verificationStatus != VerificationStatus.discovered &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a discovered or needs-review programme can be submitted.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.pendingVerification,
          rejectionReason: '',
        );
        historyAction = 'submitted';
      case ReviewAction.approve:
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a pending or needs-review programme can be approved.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.verified,
          verifiedBy: _user.id,
          verifiedAt: DateTime.now(),
          nextReviewAt: DateTime.now().add(const Duration(days: 90)),
          rejectionReason: '',
          requiresReverification: false,
        );
        historyAction = 'approved';
      case ReviewAction.needsReview:
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.verified) {
          throw const LguException(
            'Only a pending or verified programme can be marked for review.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.needsReview,
          requiresReverification: true,
          publicationStatus: wasPublished
              ? PublicationStatus.withdrawn
              : before.publicationStatus,
        );
        historyAction = 'needs_review';
      case ReviewAction.reject:
        if (remarks == null || remarks.trim().isEmpty) {
          throw const LguException('A rejection reason is required.');
        }
        if (before.verificationStatus !=
                VerificationStatus.pendingVerification &&
            before.verificationStatus != VerificationStatus.needsReview) {
          throw const LguException(
            'Only a pending or needs-review programme can be rejected.',
          );
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.rejected,
          rejectionReason: remarks,
          requiresReverification: true,
          publicationStatus: wasPublished
              ? PublicationStatus.withdrawn
              : before.publicationStatus,
        );
        historyAction = 'rejected';
      case ReviewAction.reverify:
        if (before.verificationStatus == VerificationStatus.discovered) {
          throw const LguException('This programme cannot be re-verified yet.');
        }
        after = before.copyWith(
          verificationStatus: VerificationStatus.verified,
          verifiedBy: _user.id,
          verifiedAt: DateTime.now(),
          nextReviewAt: DateTime.now().add(const Duration(days: 90)),
          rejectionReason: '',
          requiresReverification: false,
        );
        historyAction = 'reverified';
    }

    _programmes[index] = after.copyWith(
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: historyAction,
          remarks: remarks ?? '',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
        if (wasPublished &&
            (action == ReviewAction.needsReview ||
                action == ReviewAction.reject))
          LguHistoryEntry(
            action: 'withdrawn',
            remarks: remarks ?? '',
            responsibleUser: _user.id,
            createdAt: DateTime.now(),
          ),
      ],
    );
    await _persist();
  }

  @override
  Future<void> publishProgramme(String id) async {
    await load();
    _requireAdmin();
    final index = _programmes.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Programme not found.');
    final before = _programmes[index];
    if (before.verificationStatus != VerificationStatus.verified ||
        before.verifiedBy == null ||
        before.verifiedAt == null) {
      throw const LguException(
        'A programme must be verified before publication.',
      );
    }
    if (before.requiresReverification) {
      throw const LguException(
        'Re-verify this programme before publishing it again.',
      );
    }
    if (before.isExpired) {
      throw const LguException(
        'A programme with a past deadline cannot be published.',
      );
    }
    if (before.programName.trim().isEmpty ||
        before.issuingAgency.trim().isEmpty ||
        before.description.trim().isEmpty ||
        before.eligibleBeneficiaries.trim().isEmpty ||
        before.applicationProcedure.trim().isEmpty ||
        before.benefitCoverage.trim().isEmpty ||
        before.geographicCoverage.trim().isEmpty ||
        before.officialContact.trim().isEmpty) {
      throw const LguException(
        'Complete the public programme fields before publication.',
      );
    }
    if (before.sources.isEmpty) {
      throw const LguException(
        'Add at least one supporting source before publication.',
      );
    }
    if (_programmes.any(
      (other) =>
          other.id != before.id &&
          other.publicationStatus == PublicationStatus.published &&
          other.duplicateOf == null &&
          _normalize(_effectiveProgrammeName(other)) ==
              _normalize(before.programName) &&
          _normalize(_effectiveProgrammeAgency(other)) ==
              _normalize(before.issuingAgency),
    )) {
      throw const LguException(
        'A published programme with the same name and agency already exists. '
        'Update or merge that record instead.',
      );
    }
    final after = before.copyWith(
      publicationStatus: PublicationStatus.published,
      publishedBy: _user.id,
      publishedAt: DateTime.now(),
      publishedVersion: before.publishedVersion + 1,
      publishedSnapshot: _programmeSnapshot(before),
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: 'published',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
    );
    _programmes[index] = after;
    await _persist();
  }

  @override
  Future<void> withdrawProgramme(String id, {String? reason}) async {
    await load();
    _requireAdmin();
    final index = _programmes.indexWhere((item) => item.id == id);
    if (index < 0) throw const LguException('Programme not found.');
    final before = _programmes[index];
    if (before.publicationStatus != PublicationStatus.published) {
      throw const LguException('Only a published programme can be withdrawn.');
    }
    _programmes[index] = before.copyWith(
      publicationStatus: PublicationStatus.withdrawn,
      requiresReverification: true,
      lastUpdatedAt: DateTime.now(),
      history: [
        ...before.history,
        LguHistoryEntry(
          action: 'withdrawn',
          remarks: reason ?? '',
          responsibleUser: _user.id,
          createdAt: DateTime.now(),
        ),
      ],
    );
    await _persist();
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
    await load();
    _requireAdmin();
    final artifacts = await _discovery.search(
      DiscoveryRequest(type: type, query: query, location: location),
    );
    final session = LguSearchSession(
      id: _id(),
      type: type,
      query: query,
      location: location,
      date: DateTime.now(),
      status: artifacts.isEmpty ? 'partial' : 'completed',
      resultCount: artifacts.length,
      provider: _discovery.label,
    );
    _searches.insert(0, session);
    await _persist();
    return DiscoveryResult(
      session: session,
      artifacts: artifacts,
      providerLabel: _discovery.label,
    );
  }

  @override
  Future<void> saveDiscovery(DiscoveryArtifact artifact, String searchId) async {
    await load();
    _requireAdmin();
    final now = DateTime.now();
    final newId = _id();
    final sources = [
      for (final source in artifact.sources)
        LguSource(
          id: _id(),
          relatedRecordId: newId,
          recordType: artifact.kind,
          title: source.title,
          url: source.url,
          organization: source.organization,
          sourceType: source.sourceType,
          publicationDate: source.publicationDate,
          retrievalDate: source.retrievalDate ?? artifact.retrievalDate ?? now,
          reliabilityNotes: source.reliabilityNotes,
        ),
    ];
    if (artifact.kind == 'assistance') {
      _programmes.insert(
        0,
        LguProgramme(
          id: newId,
          programName: '${artifact.fields['programName'] ?? 'Untitled programme'}',
          issuingAgency: '${artifact.fields['issuingAgency'] ?? ''}',
          assistanceCategory:
              '${artifact.fields['assistanceCategory'] ?? 'other'}',
          description: '${artifact.fields['description'] ?? ''}',
          eligibleBeneficiaries:
              '${artifact.fields['eligibleBeneficiaries'] ?? ''}',
          eligibilityConditions:
              '${artifact.fields['eligibilityConditions'] ?? ''}',
          requiredDocuments: _stringList(artifact.fields['requiredDocuments']),
          applicationProcedure:
              '${artifact.fields['applicationProcedure'] ?? ''}',
          benefitCoverage: '${artifact.fields['benefitCoverage'] ?? ''}',
          benefitAmount: artifact.fields['benefitAmount'] as String?,
          geographicCoverage:
              '${artifact.fields['geographicCoverage'] ?? ''}',
          applicationDeadline:
              _dateValue(artifact.fields['applicationDeadline']),
          officialContact: '${artifact.fields['officialContact'] ?? ''}',
          retrievalDate: artifact.retrievalDate ?? now,
          verificationStatus: VerificationStatus.discovered,
          publicationStatus: PublicationStatus.unpublished,
          lastUpdatedAt: now,
          lastSourceRetrievedAt: artifact.retrievalDate ?? now,
          sources: sources,
          sourceConflicts: artifact.conflicts,
          discoveryMissingFields: artifact.missingFields,
          history: [
            LguHistoryEntry(
              action: 'created',
              remarks: 'Discovered in DeepSearch session $searchId.',
              responsibleUser: _user.id,
              createdAt: now,
            ),
          ],
        ),
      );
    } else {
      _facilities.insert(
        0,
        LguFacility(
          id: newId,
          officialName:
              '${artifact.fields['officialName'] ?? 'Unnamed facility'}',
          commonName: '${artifact.fields['commonName'] ?? ''}',
          facilityType: '${artifact.fields['facilityType'] ?? 'other'}',
          ownership: '${artifact.fields['ownership'] ?? 'unknown'}',
          address: '${artifact.fields['address'] ?? ''}',
          latitude: _doubleValue(artifact.fields['latitude']),
          longitude: _doubleValue(artifact.fields['longitude']),
          entranceLatitude: _doubleValue(artifact.fields['entranceLatitude']),
          entranceLongitude: _doubleValue(artifact.fields['entranceLongitude']),
          entranceAccessNote:
              '${artifact.fields['entranceAccessNote'] ?? ''}',
          hoursSummary: '${artifact.fields['hoursSummary'] ?? ''}',
          mainContactNumber:
              '${artifact.fields['mainContactNumber'] ?? ''}',
          facilityDescription:
              '${artifact.fields['facilityDescription'] ?? ''}',
          facilityImage: '${artifact.fields['facilityImage'] ?? ''}',
          availableServices: _servicesValue(artifact.fields['availableServices']),
          emergencyAvailability:
              '${artifact.fields['emergencyAvailability'] ?? ''}',
          verificationStatus: VerificationStatus.discovered,
          publicationStatus: PublicationStatus.unpublished,
          lastUpdatedAt: now,
          lastSourceRetrievedAt: artifact.retrievalDate ?? now,
          sources: sources,
          sourceConflicts: artifact.conflicts,
          discoveryMissingFields: artifact.missingFields,
          history: [
            LguHistoryEntry(
              action: 'created',
              remarks: 'Discovered in DeepSearch session $searchId.',
              responsibleUser: _user.id,
              createdAt: now,
            ),
          ],
        ),
      );
    }
    await _persist();
  }

  @override
  Future<void> provisionOperator({
    required String userId,
    required String fullName,
    required String email,
    required String facilityId,
  }) async {
    await load();
    _requireAdmin();
    if (!_facilities.any((facility) => facility.id == facilityId)) {
      throw const LguException('Facility not found.');
    }
    if (_users.any(
      (user) =>
          user.email.toLowerCase() == email.toLowerCase() && user.id != userId,
    )) {
      throw const LguException('That email is already in use.');
    }
    final user = LguUser(
      id: userId,
      fullName: fullName,
      email: email,
      role: LguRole.facilityOperator,
      assignedFacilityId: facilityId,
    );
    final index = _users.indexWhere((item) => item.id == userId);
    if (index < 0) {
      _users.add(user);
      _passwords[userId] = 'demo1234';
    } else {
      _users[index] = user;
    }
    await _persist();
  }

  @override
  Future<void> setAccountStatus(String userId, String status) async {
    await load();
    _requireAdmin();
    if (userId == _user.id && status != 'active') {
      throw const LguException('You cannot suspend your own account.');
    }
    final index = _users.indexWhere((item) => item.id == userId);
    if (index < 0) throw const LguException('Account not found.');
    _users[index] = LguUser(
      id: _users[index].id,
      fullName: _users[index].fullName,
      email: _users[index].email,
      role: _users[index].role,
      assignedFacilityId: _users[index].assignedFacilityId,
      accountStatus: status,
    );
    await _persist();
  }

  @override
  Future<void> updateProfile({required String fullName, String? avatarUrl}) async {
    await load();
    final current = _session?.user;
    if (current == null) throw const LguException('Sign in to continue.');
    final index = _users.indexWhere((item) => item.id == current.id);
    if (index < 0) throw const LguException('Account not found.');
    final updated = LguUser(
      id: current.id,
      fullName: fullName,
      email: current.email,
      role: current.role,
      assignedFacilityId: current.assignedFacilityId,
      accountStatus: current.accountStatus,
      avatarUrl: avatarUrl ?? current.avatarUrl,
    );
    _users[index] = updated;
    _session = LguSession(
      user: updated,
      accessToken: _session!.accessToken,
      refreshToken: _session!.refreshToken,
      isDemo: true,
    );
    await _persist();
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await load();
    final current = _session?.user;
    if (current == null) throw const LguException('Sign in to continue.');
    if (_passwords[current.id] != currentPassword) {
      throw const LguException('Current password is incorrect.');
    }
    if (newPassword.trim().length < 8) {
      throw const LguException('Use at least 8 characters.');
    }
    _passwords[current.id] = newPassword;
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _facilitiesKey,
      jsonEncode(_facilities.map((item) => item.toJson()).toList()),
    );
    await prefs.setString(
      _programmesKey,
      jsonEncode(_programmes.map((item) => item.toJson()).toList()),
    );
    await prefs.setString(
      _searchesKey,
      jsonEncode(_searches.map((item) => item.toJson()).toList()),
    );
    await prefs.setString(
      _usersKey,
      jsonEncode(_users.map((item) => item.toJson()).toList()),
    );
    await prefs.setString(_passwordsKey, jsonEncode(_passwords));
  }

  void _seedUsers() {
    _users = [
      const LguUser(
        id: 'demo-admin',
        fullName: 'Dr. Maria Lim',
        email: 'cho@emergenc.local',
        role: LguRole.lguAdmin,
      ),
      const LguUser(
        id: 'demo-operator',
        fullName: 'R. Santos',
        email: 'operator@emergenc.local',
        role: LguRole.facilityOperator,
        assignedFacilityId: 'demo-facility-cdh',
      ),
    ];
    _passwords = {
      'demo-admin': 'demo1234',
      'demo-operator': 'demo1234',
    };
  }

  void _seedFacilities() {
    final now = DateTime(2026, 11, 30, 8);
    final cdh = LguFacility(
      id: 'demo-facility-cdh',
      officialName: 'Cabadbaran District Hospital',
      commonName: 'CDH',
      facilityType: 'district_hospital',
      ownership: 'provincial_government',
      address: 'Barangay 9, Cabadbaran City',
      latitude: 9.1228,
      longitude: 125.5345,
      entranceLatitude: 9.1231,
      entranceLongitude: 125.5340,
      entranceAccessNote: 'ER entrance faces the ambulance bay.',
      hoursSummary: 'Emergency room 24/7 · OPD Mon–Fri 8:00–17:00',
      facilityDescription:
          'Public secondary hospital. Demo fixture for the local dashboard.',
      availableServices: const [
        LguService(name: 'Emergency room', availability: 'available'),
        LguService(name: 'Laboratory', availability: 'available'),
        LguService(name: 'Pharmacy', availability: 'unknown'),
      ],
      emergencyAvailability: '24/7 emergency room',
      verificationStatus: VerificationStatus.verified,
      verifiedBy: 'demo-admin',
      verifiedAt: now,
      nextReviewAt: now.add(const Duration(days: 180)),
      publicationStatus: PublicationStatus.published,
      publishedBy: 'demo-admin',
      publishedAt: now,
      publishedVersion: 1,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-cdh-doh',
          relatedRecordId: 'demo-facility-cdh',
          recordType: 'facility',
          title: 'DOH facility registry',
          url: 'https://doh.gov.ph/',
          organization: 'Department of Health',
          sourceType: 'government_agency_website',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'approved',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'published',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );
    final cdhPublished = cdh.copyWith(
      publishedSnapshot: _facilitySnapshot(cdh),
    );

    final cho = LguFacility(
      id: 'demo-facility-cho',
      officialName: 'Cabadbaran City Health Office',
      commonName: 'CHO',
      facilityType: 'city_health_office',
      ownership: 'city_government',
      address: 'City Hall compound, Cabadbaran City',
      latitude: 9.1246,
      longitude: 125.5358,
      entranceLatitude: 9.1248,
      entranceLongitude: 125.5360,
      entranceAccessNote: 'Ground-floor entrance beside the city hall annex.',
      hoursSummary: 'Mon–Fri 8:00–17:00 · closed weekends',
      facilityDescription:
          'Primary care, immunisation and maternal health office. Demo fixture.',
      availableServices: const [
        LguService(name: 'Primary care', availability: 'available'),
        LguService(name: 'Immunisation', availability: 'available'),
      ],
      emergencyAvailability: 'No emergency room',
      verificationStatus: VerificationStatus.pendingVerification,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-cho',
          relatedRecordId: 'demo-facility-cho',
          recordType: 'facility',
          title: 'City Health Office',
          url: 'https://cabadbaran.gov.ph/',
          organization: 'Cabadbaran City LGU',
          sourceType: 'official_government_publication',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'submitted',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );

    final duay = LguFacility(
      id: 'demo-facility-duay',
      officialName: 'Duay General Hospital',
      commonName: 'Duay',
      facilityType: 'hospital',
      ownership: 'private',
      address: 'Barangay 4, Cabadbaran City',
      latitude: 9.1189,
      longitude: 125.5311,
      facilityDescription:
          'Private general hospital. Demo fixture awaiting verification.',
      verificationStatus: VerificationStatus.discovered,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-duay',
          relatedRecordId: 'demo-facility-duay',
          recordType: 'facility',
          title: 'PhilHealth accreditation list',
          url: 'https://www.philhealth.gov.ph/',
          organization: 'PhilHealth',
          sourceType: 'government_agency_website',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );

    _facilities = [cdhPublished, cho, duay];
  }

  void _seedProgrammes() {
    final now = DateTime(2026, 11, 30, 8);
    final aics = LguProgramme(
      id: 'demo-programme-aics',
      programName: 'AICS — Assistance to Individuals in Crisis Situation',
      issuingAgency: 'Department of Social Welfare and Development',
      assistanceCategory: 'financial_assistance',
      description:
          'Crisis assistance for medical, burial, transportation and other '
          'urgent needs. Demo fixture.',
      eligibleBeneficiaries:
          'Individuals or families in crisis, assessed by a social worker.',
      eligibilityConditions: 'Assessment by the nearest DSWD office.',
      requiredDocuments: const [
        'Barangay certification or certificate of indigency',
        'Valid ID',
        'Supporting medical document or bill',
      ],
      applicationProcedure:
          'Visit the nearest DSWD field office for assessment.',
      benefitCoverage: 'Cash or guarantee letter depending on assessment.',
      geographicCoverage: 'Region XIII — nearest DSWD office',
      officialContact: '',
      retrievalDate: now,
      verificationStatus: VerificationStatus.verified,
      verifiedBy: 'demo-admin',
      verifiedAt: now,
      nextReviewAt: now.add(const Duration(days: 90)),
      publicationStatus: PublicationStatus.published,
      publishedBy: 'demo-admin',
      publishedAt: now,
      publishedVersion: 1,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-aics',
          relatedRecordId: 'demo-programme-aics',
          recordType: 'assistance',
          title: 'DSWD AICS',
          url: 'https://www.dswd.gov.ph/aics/',
          organization: 'Department of Social Welfare and Development',
          sourceType: 'government_agency_website',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'approved',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'published',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );

    final malasakit = LguProgramme(
      id: 'demo-programme-malasakit',
      programName: 'Malasakit Center — hospital bill assistance',
      issuingAgency: 'Department of Health / Malasakit Center',
      assistanceCategory: 'medical_assistance',
      description:
          'One-stop desk inside participating hospitals. Demo fixture awaiting '
          'verification.',
      eligibleBeneficiaries: 'Financially disadvantaged admitted patients.',
      eligibilityConditions:
          'Subject to the hospital and agency assessment.',
      requiredDocuments: const [
        'Hospital bill or statement of account',
        'Valid government ID',
      ],
      applicationProcedure:
          'Visit the Malasakit Center desk at a participating hospital.',
      benefitCoverage:
          'Partial or full coverage, subject to assessment.',
      geographicCoverage: 'Participating hospitals nationwide',
      officialContact: '',
      retrievalDate: now,
      verificationStatus: VerificationStatus.pendingVerification,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-malasakit',
          relatedRecordId: 'demo-programme-malasakit',
          recordType: 'assistance',
          title: 'Malasakit Center',
          url: 'https://doh.gov.ph/malasakit-center',
          organization: 'Department of Health',
          sourceType: 'government_agency_website',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
        LguHistoryEntry(
          action: 'submitted',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );

    final pcso = LguProgramme(
      id: 'demo-programme-pcso',
      programName: 'PCSO Medical Assistance',
      issuingAgency: 'Philippine Charity Sweepstakes Office',
      assistanceCategory: 'medical_assistance',
      description:
          'Individual medical assistance. Demo fixture with a source conflict.',
      eligibleBeneficiaries: 'Filipino citizen with a medical need.',
      requiredDocuments: const ['PCSO request form', 'Medical abstract'],
      applicationProcedure: 'File at a PCSO branch or partner hospital.',
      benefitCoverage:
          'Guarantee letter or reimbursement, subject to evaluation.',
      geographicCoverage: 'Nationwide',
      officialContact: '',
      retrievalDate: now,
      verificationStatus: VerificationStatus.discovered,
      lastUpdatedAt: now,
      lastSourceRetrievedAt: now,
      sources: const [
        LguSource(
          id: 'demo-source-pcso',
          relatedRecordId: 'demo-programme-pcso',
          recordType: 'assistance',
          title: 'PCSO medical assistance',
          url: 'https://www.pcso.gov.ph/',
          organization: 'Philippine Charity Sweepstakes Office',
          sourceType: 'government_agency_website',
        ),
      ],
      history: [
        LguHistoryEntry(
          action: 'created',
          responsibleUser: 'demo-admin',
          createdAt: now,
        ),
      ],
    );

    _programmes = [
      aics.copyWith(publishedSnapshot: _programmeSnapshot(aics)),
      malasakit,
      pcso,
    ];
  }

  Map<String, dynamic> _facilitySnapshot(LguFacility facility) => {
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
    'available_services': facility.availableServices
        .map((service) => service.toJson())
        .toList(),
    'emergency_availability': facility.emergencyAvailability,
  };

  Map<String, dynamic> _programmeSnapshot(LguProgramme programme) => {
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
    'application_deadline': programme.applicationDeadline?.toIso8601String(),
    'official_contact': programme.officialContact,
    'retrieval_date': programme.retrievalDate?.toIso8601String(),
    'publication_date': programme.publicationDate?.toIso8601String(),
  };

  String _facilityMaterialSignature(LguFacility facility) => [
    facility.officialName,
    facility.commonName,
    facility.facilityType,
    facility.ownership,
    facility.address,
    facility.latitude,
    facility.longitude,
    facility.entranceLatitude,
    facility.entranceLongitude,
    facility.entranceAccessNote,
    facility.hoursSummary,
    facility.mainContactNumber,
    facility.facilityDescription,
    facility.facilityImage,
    facility.emergencyAvailability,
    facility.availableServices.map((s) => '${s.name}:${s.availability}').join(','),
  ].join('|');

  String _programmeMaterialSignature(LguProgramme programme) => [
    programme.programName,
    programme.issuingAgency,
    programme.assistanceCategory,
    programme.description,
    programme.eligibleBeneficiaries,
    programme.eligibilityConditions,
    programme.requiredDocuments.join(','),
    programme.applicationProcedure,
    programme.benefitCoverage,
    programme.benefitAmount,
    programme.geographicCoverage,
    programme.applicationDeadline?.toIso8601String(),
    programme.officialContact,
  ].join('|');

  String _normalizeAddress(String value) {
    var text = value.toLowerCase();
    text = text.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  String _effectiveFacilityName(LguFacility facility) =>
      facility.publicationStatus == PublicationStatus.published
          ? '${facility.publishedSnapshot?['official_name'] ?? facility.officialName}'
          : facility.officialName;

  String _effectiveFacilityAddress(LguFacility facility) =>
      facility.publicationStatus == PublicationStatus.published
          ? '${facility.publishedSnapshot?['address'] ?? facility.address}'
          : facility.address;

  String _effectiveFacilityType(LguFacility facility) =>
      facility.publicationStatus == PublicationStatus.published
          ? '${facility.publishedSnapshot?['facility_type'] ?? facility.facilityType}'
          : facility.facilityType;

  double? _effectiveFacilityLatitude(LguFacility facility) {
    if (facility.publicationStatus != PublicationStatus.published) {
      return facility.latitude;
    }
    final value = facility.publishedSnapshot?['latitude'];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return facility.latitude;
  }

  double? _effectiveFacilityLongitude(LguFacility facility) {
    if (facility.publicationStatus != PublicationStatus.published) {
      return facility.longitude;
    }
    final value = facility.publishedSnapshot?['longitude'];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return facility.longitude;
  }

  String _effectiveProgrammeName(LguProgramme programme) =>
      programme.publicationStatus == PublicationStatus.published
          ? '${programme.publishedSnapshot?['program_name'] ?? programme.programName}'
          : programme.programName;

  String _effectiveProgrammeAgency(LguProgramme programme) =>
      programme.publicationStatus == PublicationStatus.published
          ? '${programme.publishedSnapshot?['issuing_agency'] ?? programme.issuingAgency}'
          : programme.issuingAgency;

  DateTime? _latestSourceDate(List<LguSource> sources) {
    DateTime? latest;
    for (final source in sources) {
      final value = source.retrievalDate;
      if (value != null && (latest == null || value.isAfter(latest))) {
        latest = value;
      }
    }
    return latest;
  }

  String _normalize(String value) {
    var text = value.toLowerCase();
    text = text.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    text = text.replaceAll(
      RegExp(r'\b(hospital|center|centre|incorporated|inc|corp|corporation)\b'),
      ' ',
    );
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    text = text.replaceFirst(RegExp(r'^city of '), '');
    return text;
  }

  double _similarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    if (a == b) return 1;
    final left = _trigrams(a);
    final right = _trigrams(b);
    final intersection = left.intersection(right).length;
    final union = left.union(right).length;
    return union == 0 ? 0 : intersection / union;
  }

  Set<String> _trigrams(String value) {
    if (value.length < 3) return {value};
    return {
      for (var index = 0; index <= value.length - 3; index++)
        value.substring(index, index + 3),
    };
  }

  double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const radius = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final a = pow(sin(dLat / 2), 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * pow(sin(dLng / 2), 2);
    return radius * 2 * asin(min(1, sqrt(a)));
  }

  String _id() {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final suffix = _random.nextInt(99999).toString().padLeft(5, '0');
    return 'demo-$stamp-$suffix';
  }

  List<String> _stringList(Object? value) {
    if (value is List) return [for (final item in value) '$item'];
    return const [];
  }

  DateTime? _dateValue(Object? value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  double? _doubleValue(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  List<LguService> _servicesValue(Object? value) {
    if (value is List) {
      return [
        for (final item in value)
          if (item is Map)
            LguService(
              name: '${item['name'] ?? ''}',
              availability: '${item['availability'] ?? 'unknown'}',
              note: '${item['note'] ?? ''}',
            ),
      ];
    }
    return const [];
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) decode,
  ) {
    if (raw == null || raw.trim().isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return [
      for (final item in decoded)
        if (item is Map) decode(item.cast<String, dynamic>()),
    ];
  }
}
