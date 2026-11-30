import 'package:emergenc/emergenc/lgu/data/demo_lgu_backend.dart';
import 'package:emergenc/emergenc/lgu/data/discovery.dart';
import 'package:emergenc/emergenc/lgu/data/lgu_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('demo sign-in rejects a wrong password', () async {
    final backend = DemoLguBackend();
    expect(
      () => backend.signIn('cho@emergenc.local', 'wrong'),
      throwsA(isA<LguException>()),
    );
  });

  test('suspended demo account cannot sign in', () async {
    final backend = DemoLguBackend();
    await backend.signIn('cho@emergenc.local', 'demo1234');
    await backend.setAccountStatus('demo-operator', 'suspended');
    await backend.signOut();

    expect(
      () => backend.signIn('operator@emergenc.local', 'demo1234'),
      throwsA(isA<LguException>()),
    );
  });

  test('fixture provider returns reviewers with sources and gaps', () async {
    const provider = FixtureDiscoveryProvider();
    final facilities = await provider.search(
      const DiscoveryRequest(
        type: 'facility',
        query: 'hospital',
        location: 'Cabadbaran City',
      ),
    );
    expect(facilities, isNotEmpty);
    expect(facilities.first.sources, isNotEmpty);
    expect(facilities.first.missingFields, isNotEmpty);
    expect(provider.isLive, isFalse);

    final assistance = await provider.search(
      const DiscoveryRequest(
        type: 'assistance',
        query: 'medical',
        location: 'Cabadbaran City',
      ),
    );
    expect(assistance, isNotEmpty);
    expect(assistance.first.sources, isNotEmpty);
    expect(assistance.any((item) => item.conflicts.isNotEmpty), isTrue);
  });
}
