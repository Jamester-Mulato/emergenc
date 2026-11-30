import 'package:emergenc_citizen/data/care_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the citizen catalogue exposes only published records', () {
    final ids = CareData.publicFacilities.map((f) => f.id).toList();
    expect(ids, contains('cdh'));
    expect(ids, contains('cho'));
    expect(ids, isNot(contains('cmc')));
    expect(CareData.publicFacilities.every((f) => f.isPublished), isTrue);
  });

  test('unknown values stay unpublished instead of being invented', () {
    final cmc = CareData.facilityById('cmc');
    expect(cmc.isPublished, isFalse);
    expect(cmc.phone, isEmpty);
    expect(cmc.publicationLabel, 'Needs review');
  });

  test('programmes without a deadline say so', () {
    final malasakit = CareData.programmeById('malasakit');
    expect(malasakit.deadline, isNull);
    expect(malasakit.deadlineLabel, 'No deadline published');
    expect(malasakit.nonApprovalNote, contains('does not guarantee approval'));
  });

  test('there are ten emergency categories plus CPR', () {
    expect(CareData.guidance.length, 11);
    expect(CareData.guidance.where((g) => g.isCpr).length, 1);
    expect(CareData.guidance.where((g) => !g.isCpr).length, 10);
  });

  test('CPR distinguishes adult, child, infant and untrained rescuers', () {
    final cpr = CareData.cpr;
    expect(cpr.adult, isNotEmpty);
    expect(cpr.child, isNotEmpty);
    expect(cpr.infant, isNotEmpty);
    expect(cpr.infant.join(' ').toLowerCase(), contains('sole of the foot'));
    expect(cpr.untrained.join(' ').toLowerCase(), contains('do not check for a pulse'));
    expect(cpr.sections.map((s) => s.letter), ['A', 'B', 'C', 'D', 'E', 'F']);
  });
}
