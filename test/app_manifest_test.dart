import 'package:emergenc/emergenc/citizen/composition/app_manifest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manifest keeps known components and skips unknown ones', () {
    final manifest = AppManifest.fromJson({
      'version': '2026.11.29-3',
      'schemaVersion': 1,
      'screens': [
        {
          'key': 'care',
          'sections': [
            {
              'type': 'notice',
              'props': {'tone': 'warning', 'body': 'Dialysis at capacity.'},
            },
            {'type': 'arbitrary_flutter_widget', 'props': {}},
            {'type': 'call_911'},
            {'type': 'notice'},
          ],
        },
      ],
    });

    expect(manifest.version, '2026.11.29-3');
    final sections = manifest.screens['care']!;
    expect(sections, hasLength(3));
    expect(sections.first.type, 'notice');
    expect(sections.first.props['body'], 'Dialysis at capacity.');
    expect(sections[1].type, 'call_911');
    // A notice without a body is parsed but the renderer drops it; the parser
    // never invents copy.
    expect(sections[2].props.containsKey('body'), isFalse);
    expect(
      sections.any((s) => s.type == 'arbitrary_flutter_widget'),
      isFalse,
    );
  });

  test('a malformed screen is ignored, not guessed', () {
    final manifest = AppManifest.fromJson({
      'version': '0',
      'screens': [
        {'key': '', 'sections': []},
        {'sections': []},
        'not a screen',
      ],
    });
    expect(manifest.screens, isEmpty);
  });
}
