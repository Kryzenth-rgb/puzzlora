import 'dart:convert';

import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

BlockPiece piece(String id) => BlockPieceCatalog.byId(id);

/// Résumé d'une partie sous forme de texte : sert à comparer deux parties.
String summary(BlockGame g) => [
      'seed=${g.seed}',
      'score=${g.score}',
      'lines=${g.linesCleared}',
      'placed=${g.piecesPlaced}',
      'draws=${g.drawCount}',
      'status=${g.status.name}',
      'tray=${g.tray.map((p) => p?.id ?? '-').join(',')}',
      'pool=${g.pool.map((p) => p.id).join(',')}',
      'board=${g.board.toRows().join('/')}',
    ].join(';');

/// Enregistre puis relit une partie, comme le fera la sauvegarde sur fichier.
BlockGame roundTrip(BlockGame game) {
  final text = jsonEncode(game.toJson());
  final restored = BlockGame.tryFromJson(jsonDecode(text));
  expect(restored, isNotNull);
  return restored!;
}

(int, int, int)? firstValidMove(BlockGame game) {
  for (var slot = 0; slot < BlockGame.traySize; slot++) {
    for (var r = 0; r < game.board.size; r++) {
      for (var c = 0; c < game.board.size; c++) {
        if (game.canPlace(slot, r, c)) return (slot, r, c);
      }
    }
  }
  return null;
}

void main() {
  test('Une partie neuve se transforme en texte et revient identique', () {
    final game = BlockGame.start(seed: 42);

    expect(game.toJson()['version'], 1);
    final restored = roundTrip(game);

    expect(summary(restored), summary(game));
    expect(restored.board.size, 8);
    expect(restored.tray.length, 3);
    expect(restored.score, 0);
  });

  test('Un emplacement déjà posé reste vide après restauration', () {
    final game = BlockGame.start(seed: 7);
    final after = game.place(1, 0, 0).game;

    final restored = roundTrip(after);

    expect(restored.tray[1], isNull);
    expect(restored.tray[0], isNotNull);
    expect(restored.tray[2], isNotNull);
    expect(summary(restored), summary(after));
  });

  test('La réserve de pièces personnalisée est conservée', () {
    var game = BlockGame.start(seed: 3, pool: [piece('dot')]);
    game = game.place(0, 0, 0).game;
    game = game.place(1, 0, 1).game;

    final restored = roundTrip(game);
    final finished = restored.place(2, 0, 2).game;

    expect(restored.pool.map((p) => p.id), ['dot']);
    expect(finished.tray.map((p) => p?.id), ['dot', 'dot', 'dot']);
    expect(finished.drawCount, 6);
  });

  test('Un plateau d\'une autre taille est restauré', () {
    final game = BlockGame.start(
      seed: 9,
      pool: [piece('dot')],
      board: BlockBoard.empty(size: 4),
    );

    final restored = roundTrip(game);

    expect(restored.board.size, 4);
    expect(summary(restored), summary(game));
  });

  test('Une partie terminée est restaurée comme terminée', () {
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
    expect(game.isOver, isTrue);

    final restored = roundTrip(game);

    expect(restored.isOver, isTrue);
    expect(restored.canPlace(0, 7, 6), isFalse);
  });

  test('Une partie restaurée continue exactement comme l\'originale', () {
    var checked = 0;
    for (var seed = 1; seed <= 12; seed++) {
      var original = BlockGame.start(seed: seed);
      for (var move = 0; move < 80 && !original.isOver; move++) {
        final restored = roundTrip(original);
        expect(
          summary(restored),
          summary(original),
          reason: 'graine $seed, avant le coup $move',
        );

        final step = firstValidMove(original);
        expect(step, isNotNull);
        final (slot, row, col) = step!;
        final next = original.place(slot, row, col).game;
        final nextRestored = restored.place(slot, row, col).game;
        expect(
          summary(nextRestored),
          summary(next),
          reason: 'graine $seed, après le coup $move',
        );

        original = next;
        checked++;
      }
    }
    expect(checked, greaterThan(50));
  });

  test('Des données abîmées sont refusées sans planter', () {
    final mutations = <String, void Function(Map<String, Object?>)>{
      'version inconnue': (m) => m['version'] = 2,
      'graine absente': (m) => m.remove('seed'),
      'graine illisible': (m) => m['seed'] = 'x',
      'score négatif': (m) => m['score'] = -1,
      'trop peu de tirages': (m) => m['drawCount'] = 2,
      'réserve à deux pièces': (m) => m['tray'] = ['dot', 'dot'],
      'pièce inconnue dans la réserve': (m) =>
          m['tray'] = ['inconnue', 'dot', 'dot'],
      'réserve entièrement vide': (m) => m['tray'] = [null, null, null],
      'liste de tirage vide': (m) => m['pool'] = <String>[],
      'pièce inconnue dans le tirage': (m) => m['pool'] = ['inconnue'],
      'plateau non carré': (m) => m['board'] = ['..', '.'],
      'plateau avec un caractère inconnu': (m) => m['board'] = ['#?', '..'],
      'plateau vide': (m) => m['board'] = <String>[],
    };

    mutations.forEach((name, mutate) {
      final data = Map<String, Object?>.of(BlockGame.start(seed: 5).toJson());
      mutate(data);
      expect(BlockGame.tryFromJson(data), isNull, reason: name);
    });
  });

  test('Ce qui n\'est pas une carte de données est refusé', () {
    expect(BlockGame.tryFromJson(null), isNull);
    expect(BlockGame.tryFromJson('texte'), isNull);
    expect(BlockGame.tryFromJson(5), isNull);
    expect(BlockGame.tryFromJson(<Object?>[]), isNull);
    expect(BlockGame.tryFromJson(<String, Object?>{}), isNull);
  });
}
