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
      expect(guidance.visualHint, isNotEmpty, reason: guidance.id);
      expect(guidance.sources, isNotEmpty, reason: guidance.id);
      expect(guidance.sources.every((s) => s.url.startsWith('https://')), isTrue);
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
  });

  test('guidance is explicitly pending clinical review', () {
    for (final guidance in EmergencyGuidanceLibrary.all) {
      expect(guidance.isApproved, isFalse, reason: guidance.id);
      expect(guidance.version, contains('draft'));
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
}
