import 'package:emergenc/emergenc/citizen/sos/emergency_content.dart';
import 'package:emergenc/emergenc/citizen/sos/emergency_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('all ten emergency categories and CPR are bundled', () {
    expect(EmergencyGuidanceLibrary.categories.length, 10);
    expect(EmergencyGuidanceLibrary.cpr.isCpr, isTrue);
    expect(EmergencyGuidanceLibrary.all.length, 11);
  });

  test('every guidance page has the required A–F content and sources', () {
    for (final guidance in EmergencyGuidanceLibrary.all) {
      expect(guidance.recognize, isNotEmpty, reason: guidance.id);
      expect(guidance.doSteps, isNotEmpty, reason: guidance.id);
      expect(guidance.doNot, isNotEmpty, reason: guidance.id);
      expect(guidance.tellResponders, isNotEmpty, reason: guidance.id);
      expect(guidance.locationPrompt, isNotEmpty, reason: guidance.id);
      expect(guidance.visualHint, isNotEmpty, reason: guidance.id);
      expect(guidance.sources, isNotEmpty, reason: guidance.id);
      expect(guidance.sources.every((s) => s.url.startsWith('https://')), isTrue);
    }
  });

  test('release builds include only clinically approved guidance', () {
    expect(EmergencyGuidanceLibrary.visible(release: true), isNotEmpty);
    expect(EmergencyGuidanceLibrary.visible(release: false), isNotEmpty);
    for (final guidance in EmergencyGuidanceLibrary.visible(release: true)) {
      expect(guidance.isApproved, isTrue, reason: guidance.id);
    }
  });

  test('CPR distinguishes adult, child, infant and AED guidance', () {
    final text = [
      ...EmergencyGuidanceLibrary.cpr.doSteps,
      ...EmergencyGuidanceLibrary.cpr.doNot,
      ...EmergencyGuidanceLibrary.cpr.tellResponders,
    ].join(' ').toLowerCase();
    expect(text, contains('adult'));
    expect(text, contains('child'));
    expect(text, contains('infant'));
    expect(text, contains('aed'));
    expect(text, contains('pulse'));

    expect(EmergencyGuidanceLibrary.cpr.cprAdult, isNotEmpty);
    expect(EmergencyGuidanceLibrary.cpr.cprChild, isNotEmpty);
    expect(EmergencyGuidanceLibrary.cpr.cprInfant, isNotEmpty);
    expect(EmergencyGuidanceLibrary.cpr.cprUntrained, isNotEmpty);
    expect(EmergencyGuidanceLibrary.cpr.cprTrained, isNotEmpty);
    expect(
      EmergencyGuidanceLibrary.cpr.cprUntrained.join(' ').toLowerCase(),
      contains('do not check for a pulse'),
    );
    expect(
      EmergencyGuidanceLibrary.cpr.cprInfant.join(' ').toLowerCase(),
      contains('sole of the foot'),
    );
  });

  test('guidance has recorded clinical approval metadata', () {
    for (final guidance in EmergencyGuidanceLibrary.all) {
      expect(guidance.isApproved, isTrue, reason: guidance.id);
      expect(guidance.reviewer, isNotNull, reason: guidance.id);
      expect(guidance.reviewedOn, isNotNull, reason: guidance.id);
      expect(guidance.version, contains('approved'));
    }
  });

  test('media without an offline licence is not marked downloadable', () async {
    const media = EmergencyMedia(
      id: 'm1',
      title: 'Test video',
      category: 'cpr',
      organization: 'Test',
      sourceUrl: 'https://example.org',
      fileUrl: 'https://example.org/video.mp4',
      offlineAllowed: false,
    );
    final status = await EmergencyMediaStore.status(media);
    expect(status.available, isFalse);
    expect(status.downloaded, isFalse);
  });

  test('media must be a complete video before it is playable', () {
    const complete = EmergencyMedia(
      id: 'm2',
      title: 'Test video',
      category: 'cpr',
      organization: 'Test org',
      sourceUrl: 'https://example.org',
      fileUrl: 'https://example.org/video.mp4',
    );
    const illustration = EmergencyMedia(
      id: 'm3',
      title: 'Diagram',
      category: 'cpr',
      organization: 'Test org',
      sourceUrl: 'https://example.org',
      fileUrl: 'https://example.org/diagram.png',
      mediaType: 'illustration',
    );
    expect(complete.isPlayableVideo, isTrue);
    expect(illustration.isPlayableVideo, isFalse);
  });

  test('offline download requires a valid checksum', () async {
    const media = EmergencyMedia(
      id: 'm4',
      title: 'Test video',
      category: 'cpr',
      organization: 'Test org',
      sourceUrl: 'https://example.org',
      fileUrl: 'https://example.org/video.mp4',
      offlineAllowed: true,
      sha256: 'not-a-sha',
    );
    await expectLater(
      EmergencyMediaStore.download(media),
      throwsA(isA<StateError>()),
    );
  });
}
