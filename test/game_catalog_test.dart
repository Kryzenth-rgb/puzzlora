import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/data/config/game_catalog.dart';

void main() {
  test('Le catalogue contient les cinq jeux du GDD, dans l\'ordre', () {
    expect(
      GameCatalog.all.map((game) => game.name).toList(),
      [
        'Block Puzzle',
        'Sort Puzzle',
        'Organization Puzzle',
        'One Line Puzzle',
        'Merge Puzzle',
      ],
    );
  });

  test('Les niveaux par jeu respectent le GDD (partie XV)', () {
    final levels = {
      for (final game in GameCatalog.all) game.id: game.totalLevels,
    };
    expect(levels[GameId.blockPuzzle], 50);
    expect(levels[GameId.sortPuzzle], 50);
    expect(levels[GameId.organizationPuzzle], 40);
    expect(levels[GameId.oneLinePuzzle], 50);
    expect(levels[GameId.mergePuzzle], 40);
    expect(GameCatalog.totalLevels, 230);
  });

  test('Chaque jeu a un identifiant unique', () {
    final ids = GameCatalog.all.map((game) => game.id).toSet();
    expect(ids.length, GameCatalog.all.length);
  });
}
