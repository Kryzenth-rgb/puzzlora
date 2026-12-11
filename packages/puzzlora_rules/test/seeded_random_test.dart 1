import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

void main() {
  test('Valeur de référence : la graine 0 donne toujours 563', () {
    expect(SeededRandom(0).nextInt(1000), 563);
  });

  test('Même graine : exactement la même suite', () {
    final a = SeededRandom(42);
    final b = SeededRandom(42);
    final suiteA = List.generate(50, (_) => a.nextInt(100));
    final suiteB = List.generate(50, (_) => b.nextInt(100));
    expect(suiteA, suiteB);
  });

  test('Graines différentes : suites différentes', () {
    final a = SeededRandom(1);
    final b = SeededRandom(2);
    final suiteA = List.generate(20, (_) => a.nextInt(1000));
    final suiteB = List.generate(20, (_) => b.nextInt(1000));
    expect(suiteA, isNot(suiteB));
  });

  test('Les valeurs restent dans [0, max[ et couvrent tout l\'intervalle', () {
    final random = SeededRandom(7);
    final seen = <int>{};
    for (var i = 0; i < 1000; i++) {
      final value = random.nextInt(6);
      expect(value, inInclusiveRange(0, 5));
      seen.add(value);
    }
    expect(seen, {0, 1, 2, 3, 4, 5});
  });

  test('Une graine négative ou très grande reste utilisable', () {
    expect(SeededRandom(-5).nextInt(10), inInclusiveRange(0, 9));
    expect(SeededRandom(1 << 40).nextInt(10), inInclusiveRange(0, 9));
  });

  test('Un maximum invalide est refusé', () {
    expect(() => SeededRandom(1).nextInt(0), throwsArgumentError);
    expect(() => SeededRandom(1).nextInt(-3), throwsArgumentError);
  });
}
