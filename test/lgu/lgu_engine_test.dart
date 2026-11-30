import 'package:emergenc/emergenc/lgu/data/demo_lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/data/lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/lgu_ui.dart';
import 'package:emergenc/emergenc/lgu/models/lgu_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('demo admin can review and publish a facility', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final before = await backend.facilities();
    final target = before.firstWhere((f) => f.id == 'demo-facility-cho');

    await backend.reviewFacility(target.id, ReviewAction.approve);
    await backend.publishFacility(target.id);

    final after = await backend.facilities();
    final published = after.firstWhere((f) => f.id == target.id);
    expect(published.verificationStatus, VerificationStatus.verified);
    expect(published.publicationStatus, PublicationStatus.published);
    expect(published.isPublic, isTrue);
    expect(published.publishedVersion, 1);
    expect(
      published.history.map((h) => h.action),
      containsAll(['approved', 'published']),
    );
  });

  test('a past-deadline programme cannot be published', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final programme = LguProgramme(
      id: 'test-expired',
      programName: 'Expired test programme',
      issuingAgency: 'DSWD',
      assistanceCategory: 'financial_assistance',
      description: 'Test.',
      eligibleBeneficiaries: 'Residents.',
      applicationProcedure: 'Visit.',
      geographicCoverage: 'Cabadbaran City',
      officialContact: 'Not published',
      applicationDeadline: DateTime.now().subtract(const Duration(days: 1)),
      sources: const [
        LguSource(
          id: 's1',
          relatedRecordId: 'test-expired',
          recordType: 'assistance',
          title: 'Test source',
          url: 'https://example.org/',
        ),
      ],
    );
    await backend.saveProgramme(programme);
    await backend.reviewProgramme('test-expired', ReviewAction.submit);
    await backend.reviewProgramme('test-expired', ReviewAction.approve);

    expect(
      () => backend.publishProgramme('test-expired'),
      throwsA(isA<LguException>()),
    );
  });

  test('operator cannot review or publish', () async {
    final backend = DemoLguBackend();
    await backend.signIn('operator@emergenc.local', 'demo1234');

    expect(
      () => backend.reviewFacility(
        'demo-facility-cdh',
        ReviewAction.approve,
      ),
      throwsA(isA<LguException>()),
    );
    expect(
      () => backend.publishFacility('demo-facility-cdh'),
      throwsA(isA<LguException>()),
    );
    expect(await backend.programmes(), isEmpty);
    final visible = await backend.facilities();
    expect(visible.map((f) => f.id), ['demo-facility-cdh']);
  });

  test('fixture DeepSearch saves an unpublished discovered record', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final result = await backend.runFacilitySearch(
      query: 'hospital',
      location: 'Cabadbaran City',
    );

    expect(result.artifacts, isNotEmpty);
    expect(result.artifacts.first.sources, isNotEmpty);
    final artifact = result.artifacts.first;
    final countBefore = (await backend.facilities()).length;
    await backend.saveDiscovery(artifact, result.session.id);
    final after = await backend.facilities();

    expect(after.length, countBefore + 1);
    final saved = after.first;
    expect(saved.verificationStatus, VerificationStatus.discovered);
    expect(saved.publicationStatus, PublicationStatus.unpublished);
    expect(saved.sources, isNotEmpty);
    expect(saved.isPublic, isFalse);
  });

  test('assistance fixture returns sources and missing fields', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final result = await backend.runAssistanceSearch(
      query: 'medical',
      location: 'Cabadbaran City',
    );

    expect(result.artifacts, isNotEmpty);
    final artifact = result.artifacts.first;
    expect(artifact.sources, isNotEmpty);
    expect(artifact.missingFields, isNotEmpty);
    expect(artifact.kind, 'assistance');
  });

  test('withdrawn records need re-verification before republishing', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final before = (await backend.facilities())
        .firstWhere((f) => f.id == 'demo-facility-cdh');

    await backend.withdrawFacility(before.id, reason: 'Closed');
    final withdrawn = (await backend.facilities())
        .firstWhere((f) => f.id == before.id);
    expect(withdrawn.isPublic, isFalse);
    expect(withdrawn.requiresReverification, isTrue);
    expect(
      () => backend.publishFacility(before.id),
      throwsA(isA<LguException>()),
    );

    await backend.reviewFacility(before.id, ReviewAction.reverify);
    await backend.publishFacility(before.id);
    final republished = (await backend.facilities())
        .firstWhere((f) => f.id == before.id);
    expect(republished.isPublic, isTrue);
    expect(republished.requiresReverification, isFalse);
  });

  test('material edits demote a verified record', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final before = (await backend.facilities())
        .firstWhere((f) => f.id == 'demo-facility-cdh');

    await backend.saveFacility(
      before.copyWith(hoursSummary: 'Emergency room 24/7 · changed hours'),
    );
    final edited = (await backend.facilities())
        .firstWhere((f) => f.id == before.id);
    expect(edited.verificationStatus, VerificationStatus.pendingVerification);
    expect(edited.requiresReverification, isTrue);
    expect(
      () => backend.publishFacility(before.id),
      throwsA(isA<LguException>()),
    );
  });

  test('publish rejects a facility with no source', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final facility = LguFacility(
      id: newLguId(),
      officialName: 'No Source Hospital',
      facilityType: 'hospital',
      ownership: 'city_government',
      address: 'Cabadbaran City',
      latitude: 9.1,
      longitude: 125.5,
    );
    await backend.saveFacility(facility);
    await backend.reviewFacility(facility.id, ReviewAction.submit);
    await backend.reviewFacility(facility.id, ReviewAction.approve);
    expect(
      () => backend.publishFacility(facility.id),
      throwsA(isA<LguException>()),
    );
  });

  test('published snapshot deadline is authoritative', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final before = (await backend.programmes())
        .firstWhere((p) => p.id == 'demo-programme-aics');
    expect(before.isPublic, isTrue);

    await backend.saveProgramme(
      before.copyWith(
        applicationDeadline: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
    final edited = (await backend.programmes())
        .firstWhere((p) => p.id == before.id);
    expect(edited.verificationStatus, VerificationStatus.pendingVerification);
    expect(edited.isPublic, isTrue);
    expect(edited.publishedIsExpired, isFalse);
  });

  test('operator cannot update another facility', () async {
    final backend = DemoLguBackend();
    await backend.signIn('operator@emergenc.local', 'demo1234');
    expect(
      () => backend.operatorSubmitFacilityUpdate(
        facilityId: 'demo-facility-duay',
        hoursSummary: 'Attempted',
      ),
      throwsA(isA<LguException>()),
    );
  });

  test('newLguId returns a UUIDv4', () {
    final value = newLguId();
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(value),
      isTrue,
      reason: value,
    );
  });

  test('material edits keep the last approved snapshot public', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final before = (await backend.facilities())
        .firstWhere((f) => f.id == 'demo-facility-cdh');
    await backend.saveFacility(
      before.copyWith(hoursSummary: 'Changed working hours'),
    );
    final after = (await backend.facilities())
        .firstWhere((f) => f.id == before.id);

    expect(after.publishedSnapshot, before.publishedSnapshot);
    expect(after.publicationStatus, PublicationStatus.published);
    expect(after.verificationStatus, VerificationStatus.pendingVerification);
    expect(after.requiresReverification, isTrue);
    expect(after.isPublic, isTrue);
    expect(
      after.history.map((entry) => entry.action),
      contains('modified'),
    );
  });

  test('duplicate detection finds a similar facility', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final draft = LguFacility(
      id: newLguId(),
      officialName: 'Cabadbaran District Hospital',
      facilityType: 'district_hospital',
      ownership: 'provincial_government',
      address: 'Barangay 9, Cabadbaran City',
      latitude: 9.1228,
      longitude: 125.5345,
    );
    final matches = await backend.findFacilityDuplicates(draft);
    expect(matches, isNotEmpty);
    expect(matches.first.id, 'demo-facility-cdh');
    expect(matches.first.score, greaterThanOrEqualTo(0.55));
  });

  test('merge copies sources and withdraws the merged record', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final targetBefore = (await backend.facilities())
        .firstWhere((f) => f.id == 'demo-facility-cdh');
    final draft = LguFacility(
      id: newLguId(),
      officialName: 'Cabadbaran District Hospital Annex',
      facilityType: 'district_hospital',
      ownership: 'provincial_government',
      address: 'Barangay 9, Cabadbaran City',
      latitude: 9.1229,
      longitude: 125.5346,
      facilityImage: 'https://example.org/annex.png',
      sources: const [
        LguSource(
          id: 'merge-source',
          relatedRecordId: '',
          recordType: 'facility',
          title: 'Annex source',
          url: 'https://example.org/annex',
          sourceType: 'government_agency_website',
        ),
      ],
    );
    await backend.saveFacility(draft);
    await backend.mergeFacility(draft.id, targetBefore.id);

    final targetAfter = (await backend.facilities())
        .firstWhere((f) => f.id == targetBefore.id);
    final merged = (await backend.facilities())
        .firstWhere((f) => f.id == draft.id);

    expect(targetAfter.sources.length, targetBefore.sources.length + 1);
    expect(targetAfter.facilityImage, 'https://example.org/annex.png');
    expect(
      targetAfter.verificationStatus,
      VerificationStatus.pendingVerification,
    );
    expect(targetAfter.requiresReverification, isTrue);
    expect(merged.duplicateOf, targetBefore.id);
    expect(merged.publicationStatus, PublicationStatus.withdrawn);
    expect(merged.verificationStatus, VerificationStatus.rejected);
    expect(
      targetAfter.history.map((entry) => entry.remarks),
      contains('Merged duplicate facility.'),
    );
  });

  test('publishing a duplicate identity is blocked', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final first = LguFacility(
      id: newLguId(),
      officialName: 'Duplicate Identity Clinic',
      facilityType: 'city_health_office',
      ownership: 'city_government',
      address: 'Same Street, Cabadbaran City',
      latitude: 9.4,
      longitude: 125.8,
      sources: const [
        LguSource(
          id: 's1',
          relatedRecordId: '',
          recordType: 'facility',
          title: 'Source 1',
          url: 'https://example.org/one',
          sourceType: 'government_agency_website',
        ),
      ],
    );
    final second = LguFacility(
      id: newLguId(),
      officialName: 'Duplicate Identity Clinic',
      facilityType: 'city_health_office',
      ownership: 'city_government',
      address: 'Same Street, Cabadbaran City',
      latitude: 9.4001,
      longitude: 125.8001,
      sources: const [
        LguSource(
          id: 's2',
          relatedRecordId: '',
          recordType: 'facility',
          title: 'Source 2',
          url: 'https://example.org/two',
          sourceType: 'government_agency_website',
        ),
      ],
    );

    await backend.saveFacility(first);
    await backend.reviewFacility(first.id, ReviewAction.submit);
    await backend.reviewFacility(first.id, ReviewAction.approve);
    await backend.publishFacility(first.id);

    await backend.saveFacility(second);
    await backend.reviewFacility(second.id, ReviewAction.submit);
    await backend.reviewFacility(second.id, ReviewAction.approve);
    expect(
      () => backend.publishFacility(second.id),
      throwsA(isA<LguException>()),
    );
  });

  test('freshness and expired snapshot are computed honestly', () {
    final fresh = LguFacility(
      id: 'f',
      officialName: 'Fresh',
      verifiedAt: DateTime.now(),
      nextReviewAt: DateTime.now().add(const Duration(days: 100)),
    );
    final overdue = LguFacility(
      id: 'o',
      officialName: 'Overdue',
      verifiedAt: DateTime.now().subtract(const Duration(days: 200)),
      nextReviewAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    final oldSources = LguFacility(
      id: 's',
      officialName: 'Old sources',
      verifiedAt: DateTime.now(),
      nextReviewAt: DateTime.now().add(const Duration(days: 100)),
      lastSourceRetrievedAt:
          DateTime.now().subtract(const Duration(days: 200)),
    );
    expect(fresh.freshness, Freshness.fresh);
    expect(overdue.freshness, Freshness.overdue);
    expect(oldSources.freshness, Freshness.overdue);

    final discovered = LguFacility(
      id: 'd',
      officialName: 'Discovered',
      lastSourceRetrievedAt: DateTime.now(),
    );
    final discoveredOld = LguFacility(
      id: 'd2',
      officialName: 'Discovered old',
      lastSourceRetrievedAt: DateTime.now().subtract(
        const Duration(days: 400),
      ),
    );
    expect(discovered.freshness, Freshness.unknown);
    expect(discoveredOld.freshness, Freshness.unknown);

    final expired = LguProgramme(
      id: 'p',
      programName: 'Expired snapshot',
      applicationDeadline: DateTime.now(),
      publishedSnapshot: {
        'application_deadline': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
      },
      verifiedBy: 'admin',
      verifiedAt: DateTime.now(),
      publicationStatus: PublicationStatus.published,
    );
    expect(expired.publishedIsExpired, isTrue);
    expect(expired.isPublic, isFalse);
  });

  test('duplicate rules ignore unrelated same-agency programmes', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final draft = LguProgramme(
      id: newLguId(),
      programName: 'Burial Assistance',
      issuingAgency: 'Department of Social Welfare and Development',
      assistanceCategory: 'financial_assistance',
      description: 'Burial.',
      eligibleBeneficiaries: 'Residents.',
      applicationProcedure: 'Visit.',
      geographicCoverage: 'Cabadbaran City',
      officialContact: 'Not published',
    );
    final matches = await backend.findProgrammeDuplicates(draft);
    expect(matches.any((m) => m.id == 'demo-programme-aics'), isFalse);
  });

  test('a future public deadline is not expired by a working edit', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final programme = LguProgramme(
      id: newLguId(),
      programName: 'Future Public Deadline',
      issuingAgency: 'DSWD',
      assistanceCategory: 'financial_assistance',
      description: 'Future.',
      eligibleBeneficiaries: 'Residents.',
      applicationProcedure: 'Visit.',
      benefitCoverage: 'Coverage.',
      geographicCoverage: 'Cabadbaran City',
      officialContact: 'Not published',
      applicationDeadline: DateTime.now().add(const Duration(days: 30)),
      sources: const [
        LguSource(
          id: 'future-source',
          relatedRecordId: '',
          recordType: 'assistance',
          title: 'Future source',
          url: 'https://example.org/future',
          sourceType: 'government_agency_website',
        ),
      ],
    );
    await backend.saveProgramme(programme);
    await backend.reviewProgramme(programme.id, ReviewAction.submit);
    await backend.reviewProgramme(programme.id, ReviewAction.approve);
    await backend.publishProgramme(programme.id);

    final published = (await backend.programmes())
        .firstWhere((p) => p.id == programme.id);
    await backend.saveProgramme(
      published.copyWith(
        applicationDeadline: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );

    final expiredCount = await backend.expireDueAssistance();
    final after = (await backend.programmes())
        .firstWhere((p) => p.id == programme.id);
    expect(expiredCount, 0);
    expect(after.publicationStatus, PublicationStatus.published);
    expect(after.publishedIsExpired, isFalse);
  });

  test('discovery conflicts are retained after saving', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    final result = await backend.runFacilitySearch(
      query: 'hospital',
      location: 'Cabadbaran City',
    );
    final artifact = result.artifacts.firstWhere(
      (item) => item.conflicts.isNotEmpty,
    );
    await backend.saveDiscovery(artifact, result.session.id);
    final saved = (await backend.facilities()).first;
    expect(saved.sourceConflicts, isNotEmpty);
    expect(saved.discoveryMissingFields, isNotEmpty);
  });
}
