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
}
