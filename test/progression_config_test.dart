import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/data/config/progression_config.dart';

void main() {
  test('Les niveaux 1 à 5 respectent les valeurs du GDD', () {
    expect(ProgressionConfig.experienceForLevel(1), 0);
    expect(ProgressionConfig.experienceForLevel(2), 100);
    expect(ProgressionConfig.experienceForLevel(3), 250);
    expect(ProgressionConfig.experienceForLevel(4), 450);
    expect(ProgressionConfig.experienceForLevel(5), 700);
  });

  test('Le niveau correspondant à une quantité d\'XP est exact aux bornes', () {
    expect(ProgressionConfig.levelForExperience(-5), 1);
    expect(ProgressionConfig.levelForExperience(0), 1);
    expect(ProgressionConfig.levelForExperience(99), 1);
    expect(ProgressionConfig.levelForExperience(100), 2);
    expect(ProgressionConfig.levelForExperience(249), 2);
    expect(ProgressionConfig.levelForExperience(250), 3);
    expect(ProgressionConfig.levelForExperience(449), 3);
    expect(ProgressionConfig.levelForExperience(450), 4);
    expect(ProgressionConfig.levelForExperience(700), 5);
  });

  test('La progression ralentit : chaque palier coûte plus que le précédent',
      () {
    var previousCost = 0;
    for (var level = 1; level < 60; level++) {
      final cost = ProgressionConfig.experienceForLevel(level + 1) -
          ProgressionConfig.experienceForLevel(level);
      expect(cost, greaterThan(previousCost));
      previousCost = cost;
    }
  });

  test('Le niveau ne dépasse jamais le niveau maximal', () {
    expect(
      ProgressionConfig.levelForExperience(1 << 40),
      ProgressionConfig.maxLevel,
    );
  });

  test('Niveau et XP sont cohérents dans les deux sens', () {
    for (var level = 1; level <= 50; level++) {
      final xp = ProgressionConfig.experienceForLevel(level);
      expect(ProgressionConfig.levelForExperience(xp), level);
    }
  });
}
