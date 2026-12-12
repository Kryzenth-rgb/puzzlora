import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

BlockPiece piece(String id) => BlockPieceCatalog.byId(id);

List<String> trayIds(BlockGame game) =>
    [for (final p in game.tray) p?.id ?? '-'];

/// Robot : joue toujours le premier coup valide trouvé.
BlockMoveResult? firstMove(BlockGame game) {
  for (var slot = 0; slot < game.tray.length; slot++) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (game.canPlace(slot, r, c)) return game.place(slot, r, c);
      }
    }
  }
  return null;
}

void main() {
  test('Une nouvelle partie a trois pièces, un plateau vide et 0 point', () {
    final game = BlockGame.start(seed: 1, pool: [piece('dot')]);

    expect(game.tray.length, 3);
    expect(trayIds(game), ['dot', 'dot', 'dot']);
    expect(game.board.occupiedCount, 0);
    expect(game.score, 0);
    expect(game.linesCleared, 0);
    expect(game.piecesPlaced, 0);
    expect(game.status, BlockGameStatus.playing);
  });

  test('Poser une pièce : case occupée, point gagné, emplacement vidé', () {
    final game = BlockGame.start(seed: 1, pool: [piece('dot')]);

    final result = game.place(0, 3, 3);

    expect(result.game.board.isOccupied(3, 3), isTrue);
    expect(result.scoreGained, 1);
    expect(result.game.score, 1);
    expect(result.game.tray[0], isNull);
    expect(result.game.tray[1], isNotNull);
    expect(result.game.tray[2], isNotNull);
    expect(result.game.piecesPlaced, 1);

    // La partie d'origine n'a pas changé.
    expect(game.score, 0);
    expect(game.tray[0], isNotNull);
    expect(game.board.occupiedCount, 0);
  });

  test('Quand les trois pièces sont posées, trois nouvelles sont tirées', () {
    var game = BlockGame.start(seed: 1, pool: [piece('dot')]);
    expect(game.drawCount, 3);

    game = game.place(0, 0, 0).game;
    game = game.place(1, 0, 1).game;
    expect(game.tray[2], isNotNull);
    expect(game.drawCount, 3);

    game = game.place(2, 0, 2).game;

    expect(trayIds(game), ['dot', 'dot', 'dot']);
    expect(game.drawCount, 6);
    expect(game.piecesPlaced, 3);
    expect(game.score, 3);
  });

  test('Une ligne complétée rapporte 1 + 10 points', () {
    final board = BlockBoard.fromRows([
      '#######.',
      '........',
      '........',
      '........',
      '........',
      '........',
      '........',
      '........',
    ]);
    final game = BlockGame.start(seed: 1, pool: [piece('dot')], board: board);

    final result = game.place(0, 0, 7);

    expect(result.outcome.clearedRows, [0]);
    expect(result.scoreGained, 11);
    expect(result.game.score, 11);
    expect(result.game.linesCleared, 1);
    expect(result.game.board.occupiedCount, 0);
  });

  test('Deux lignes à la fois : 4 cases + 20 + bonus 10 = 34 points', () {
    final board = BlockBoard.fromRows([
      '######..',
      '######..',
      '........',
      '........',
      '........',
      '........',
      '........',
      '........',
    ]);
    final game =
        BlockGame.start(seed: 1, pool: [piece('square2')], board: board);

    final result = game.place(0, 0, 6);

    expect(result.scoreGained, 34);
    expect(result.game.score, 34);
    expect(result.game.linesCleared, 2);
    expect(result.game.board.occupiedCount, 0);
  });

  test('Une ligne et une colonne à la fois : 1 + 20 + bonus 10 = 31 points',
      () {
    final board = BlockBoard.fromRows([
      '.#######',
      '#.......',
      '#.......',
      '#.......',
      '#.......',
      '#....#..',
      '#.......',
      '#.......',
    ]);
    final game = BlockGame.start(seed: 1, pool: [piece('dot')], board: board);

    final result = game.place(0, 0, 0);

    expect(result.scoreGained, 31);
    expect(result.game.linesCleared, 2);
    expect(result.game.board.occupiedCount, 1);
  });

  test('Fin de partie dès le départ : aucune pièce ne peut être posée', () {
    final board = BlockBoard.fromRows([
      '########',
      '########',
      '########',
      '########',
      '########',
      '########',
      '########',
      '#######.',
    ]);
    final game = BlockGame.start(seed: 1, pool: [piece('h2')], board: board);

    expect(game.status, BlockGameStatus.over);
    expect(game.isOver, isTrue);
    expect(game.canPlace(0, 7, 6), isFalse);
    expect(() => game.place(0, 7, 6), throwsStateError);
  });

  test('Fin de partie après un coup : plus aucune pièce ne rentre', () {
    // Plateau réaliste : aucune ligne ni colonne pleine. Une seule place
    // pour la pièce (deux cases côte à côte en haut à gauche). Après le
    // coup, il ne reste que des cases vides isolées.
    final board = BlockBoard.fromRows([
      '..#.####',
      '.#######',
      '#.######',
      '##.#####',
      '####.###',
      '#####.##',
      '######.#',
      '#######.',
    ]);
    final game = BlockGame.start(seed: 1, pool: [piece('h2')], board: board);
    expect(game.status, BlockGameStatus.playing);

    final result = game.place(0, 0, 0);

    expect(result.outcome.clearedLineCount, 0);
    expect(result.scoreGained, 2);
    expect(result.game.status, BlockGameStatus.over);
    expect(result.game.tray[0], isNull);
    expect(result.game.tray[1], isNotNull);
    expect(result.game.tray[2], isNotNull);
    expect(() => result.game.place(1, 0, 3), throwsStateError);
  });

  test('Les placements invalides sont refusés', () {
    final game = BlockGame.start(seed: 1, pool: [piece('h2')]);

    expect(game.canPlace(0, 0, 7), isFalse); // dépasse à droite
    expect(game.canPlace(0, 8, 0), isFalse); // hors de la grille
    expect(game.canPlace(-1, 0, 0), isFalse); // emplacement inexistant
    expect(game.canPlace(3, 0, 0), isFalse); // emplacement inexistant
    expect(() => game.place(0, 0, 7), throwsStateError);

    final after = game.place(0, 0, 0).game;
    expect(after.canPlace(1, 0, 0), isFalse); // case occupée
    expect(after.canPlace(1, 0, 1), isFalse); // recouvre une case occupée
    expect(after.canPlace(0, 0, 2), isFalse); // emplacement déjà utilisé
    expect(after.canPlace(1, 0, 2), isTrue);
  });

  test('Même graine : mêmes pièces. Graines différentes : tirages différents',
      () {
    expect(
      trayIds(BlockGame.start(seed: 42)),
      trayIds(BlockGame.start(seed: 42)),
    );

    final tirages = {
      for (var seed = 1; seed <= 20; seed++)
        trayIds(BlockGame.start(seed: seed)).join(','),
    };
    expect(tirages.length, greaterThan(1));
  });

  test('La réserve de pièces limite le tirage, et ne peut pas être vide', () {
    final allowed = {'h2', 'v2'};
    for (var seed = 1; seed <= 30; seed++) {
      final game =
          BlockGame.start(seed: seed, pool: [piece('h2'), piece('v2')]);
      expect(trayIds(game).toSet().difference(allowed), isEmpty);
    }

    expect(() => BlockGame.start(seed: 1, pool: []), throwsArgumentError);
  });

  test('50 parties complètes jouées par un robot : les règles tiennent '
      'à chaque coup', () {
    for (var seed = 1; seed <= 50; seed++) {
      var game = BlockGame.start(seed: seed);
      var moves = 0;

      while (!game.isOver) {
        moves++;
        expect(moves, lessThan(10000), reason: 'graine $seed ne se termine pas');

        final before = game;
        final result = firstMove(game);
        expect(result, isNotNull, reason: 'graine $seed : aucun coup possible');
        game = result!.game;

        final placed = before.tray.firstWhere(
          (p) => p != null && !game.tray.contains(p),
          orElse: () => null,
        );
        final clearedRows = result.outcome.clearedRows.length;
        final clearedColumns = result.outcome.clearedColumns.length;
        final clearedCells =
            clearedRows * 8 + clearedColumns * 8 - clearedRows * clearedColumns;

        // Conservation des cases : posées moins supprimées.
        final cellsPlaced = result.scoreGained -
            (clearedRows + clearedColumns) * 10 -
            before.scoring.multiLineBonus(clearedRows + clearedColumns);
        expect(
          game.board.occupiedCount,
          before.board.occupiedCount + cellsPlaced - clearedCells,
          reason: 'graine $seed, coup $moves',
        );
        expect(placed, anyOf(isNull, isA<BlockPiece>()));

        // Score cohérent et jamais en baisse.
        expect(game.score, before.score + result.scoreGained);
        expect(result.scoreGained, greaterThanOrEqualTo(1));
        expect(game.piecesPlaced, before.piecesPlaced + 1);

        // Toujours trois emplacements, jamais tous vides.
        expect(game.tray.length, 3);
        expect(game.tray.any((p) => p != null), isTrue);
      }

      // À la fin : plus aucune pièce restante ne peut être posée.
      for (final p in game.tray) {
        if (p != null) {
          expect(game.board.canPlaceAnywhere(p), isFalse, reason: 'graine $seed');
        }
      }
      expect(game.score, greaterThan(0));
    }
  });

  test('Le robot joue deux fois la même partie avec la même graine', () {
    BlockGame playOut(int seed) {
      var game = BlockGame.start(seed: seed);
      while (!game.isOver) {
        game = firstMove(game)!.game;
      }
      return game;
    }

    final first = playOut(7);
    final second = playOut(7);

    expect(second.score, first.score);
    expect(second.piecesPlaced, first.piecesPlaced);
    expect(second.linesCleared, first.linesCleared);
    expect(second.board.toRows(), first.board.toRows());
  });
}
