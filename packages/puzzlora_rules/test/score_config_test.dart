import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

void main() {
  const scoring = ScoreConfig();

  test('Barème du GDD : 1 point par case, 10 par ligne', () {
    expect(scoring.forPlacement(cells: 1, lines: 0), 1);
    expect(scoring.forPlacement(cells: 5, lines: 0), 5);
    expect(scoring.forPlacement(cells: 1, lines: 1), 11);
  });

  test('Bonus cumulatif pour les suppressions simultanées', () {
    expect(scoring.multiLineBonus(0), 0);
    expect(scoring.multiLineBonus(1), 0);
    expect(scoring.multiLineBonus(2), 10);
    expect(scoring.multiLineBonus(3), 30);
    expect(scoring.multiLineBonus(4), 60);
    expect(scoring.multiLineBonus(5), 100);
  });

  test('Totaux de référence', () {
    expect(scoring.forPlacement(cells: 4, lines: 2), 34);
    expect(scoring.forPlacement(cells: 9, lines: 3), 69);
    expect(scoring.forPlacement(cells: 5, lines: 4), 105);
  });

  test('Chaque ligne supplémentaire rapporte de plus en plus', () {
    var previousGain = 0;
    for (var lines = 1; lines < 8; lines++) {
      final gain = scoring.forPlacement(cells: 0, lines: lines + 1) -
          scoring.forPlacement(cells: 0, lines: lines);
      expect(gain, greaterThan(previousGain));
      previousGain = gain;
    }
  });

  test('Un barème personnalisé est respecté', () {
    const custom = ScoreConfig(
      perCell: 2,
      perLine: 5,
      multiLineBonusUnit: 0,
    );
    expect(custom.forPlacement(cells: 3, lines: 2), 16);
  });

  test('Des valeurs négatives sont refusées', () {
    expect(
      () => scoring.forPlacement(cells: -1, lines: 0),
      throwsArgumentError,
    );
    expect(
      () => scoring.forPlacement(cells: 1, lines: -1),
      throwsArgumentError,
    );
  });
}
