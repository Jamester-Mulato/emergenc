import 'package:emergenc/emergenc/lgu/data/demo_lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/data/lgu_backend.dart';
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
}
