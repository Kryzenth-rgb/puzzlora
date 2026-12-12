import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

BlockPiece piece(String id) => BlockPieceCatalog.byId(id);

void main() {
  test('Le plateau vide fait 8 x 8 et ne contient aucune case', () {
    final board = BlockBoard.empty();
    expect(board.size, 8);
    expect(board.occupiedCount, 0);
  });

  test('Placement valide : les cases de la pièce sont occupées', () {
    final outcome = BlockBoard.empty().apply(piece('corner_tl'), 2, 3);

    expect(outcome.board.isOccupied(2, 3), isTrue);
    expect(outcome.board.isOccupied(2, 4), isTrue);
    expect(outcome.board.isOccupied(3, 3), isTrue);
    expect(outcome.board.isOccupied(3, 4), isFalse);
    expect(outcome.board.occupiedCount, 3);
    expect(outcome.clearedLineCount, 0);
  });

  test('Une pièce doit entrer entièrement dans la grille', () {
    final board = BlockBoard.empty();

    expect(board.canPlace(piece('h3'), 0, 5), isTrue);
    expect(board.canPlace(piece('h3'), 0, 6), isFalse);
    expect(board.canPlace(piece('v3'), 5, 0), isTrue);
    expect(board.canPlace(piece('v3'), 6, 0), isFalse);
    expect(board.canPlace(piece('dot'), -1, 0), isFalse);
    expect(board.canPlace(piece('dot'), 0, -1), isFalse);
    expect(board.canPlace(piece('dot'), 8, 0), isFalse);
    expect(board.canPlace(piece('square3'), 5, 5), isTrue);
    expect(board.canPlace(piece('square3'), 6, 6), isFalse);
  });

  test('Une pièce ne peut pas recouvrir une case occupée', () {
    final board = BlockBoard.empty().apply(piece('dot'), 4, 4).board;

    expect(board.canPlace(piece('h2'), 4, 3), isFalse);
    expect(board.canPlace(piece('h2'), 4, 4), isFalse);
    expect(board.canPlace(piece('h2'), 4, 5), isTrue);
    expect(board.canPlace(piece('dot'), 4, 4), isFalse);
  });

  test('Un placement invalide est refusé', () {
    expect(
      () => BlockBoard.empty().apply(piece('h3'), 0, 7),
      throwsStateError,
    );
  });

  test('Le plateau d\'origine n\'est pas modifié par un placement', () {
    final original = BlockBoard.empty();
    original.apply(piece('square2'), 0, 0);

    expect(original.occupiedCount, 0);
  });

  test('Une ligne complète est supprimée', () {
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

    final outcome = board.apply(piece('dot'), 0, 7);

    expect(outcome.clearedRows, [0]);
    expect(outcome.clearedColumns, isEmpty);
    expect(outcome.board.occupiedCount, 0);
  });

  test('Une colonne complète est supprimée', () {
    final board = BlockBoard.fromRows([
      '.......#',
      '.......#',
      '.......#',
      '.......#',
      '.......#',
      '.......#',
      '.......#',
      '........',
    ]);

    final outcome = board.apply(piece('dot'), 7, 7);

    expect(outcome.clearedRows, isEmpty);
    expect(outcome.clearedColumns, [7]);
    expect(outcome.board.occupiedCount, 0);
  });

  test('Une ligne incomplète n\'est pas supprimée', () {
    final board = BlockBoard.fromRows([
      '######..',
      '........',
      '........',
      '........',
      '........',
      '........',
      '........',
      '........',
    ]);

    final outcome = board.apply(piece('dot'), 0, 6);

    expect(outcome.clearedLineCount, 0);
    expect(outcome.board.occupiedCount, 7);
  });

  test('Plusieurs lignes sont supprimées en même temps', () {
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

    final outcome = board.apply(piece('square2'), 0, 6);

    expect(outcome.clearedRows, [0, 1]);
    expect(outcome.clearedColumns, isEmpty);
    expect(outcome.board.occupiedCount, 0);
  });

  test('Une ligne et une colonne simultanées : la case commune compte une fois, '
      'les autres cases restent', () {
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

    final outcome = board.apply(piece('dot'), 0, 0);

    expect(outcome.clearedRows, [0]);
    expect(outcome.clearedColumns, [0]);
    expect(outcome.clearedLineCount, 2);
    expect(outcome.board.occupiedCount, 1);
    expect(outcome.board.isOccupied(5, 5), isTrue);
  });

  test('La pose d\'une grande pièce peut compléter plusieurs lignes à la fois',
      () {
    final board = BlockBoard.fromRows([
      '#####...',
      '#####...',
      '#####...',
      '........',
      '........',
      '........',
      '........',
      '........',
    ]);

    final outcome = board.apply(piece('square3'), 0, 5);

    expect(outcome.clearedRows, [0, 1, 2]);
    expect(outcome.board.occupiedCount, 0);
  });

  test('canPlaceAnywhere : plateau vide, presque plein et plein', () {
    expect(BlockBoard.empty().canPlaceAnywhere(piece('square3')), isTrue);
    expect(BlockBoard.empty().canPlaceAnywhere(piece('h5')), isTrue);

    final almostFull = BlockBoard.fromRows([
      '########',
      '########',
      '########',
      '########',
      '########',
      '########',
      '########',
      '#######.',
    ]);
    expect(almostFull.canPlaceAnywhere(piece('dot')), isTrue);
    expect(almostFull.canPlaceAnywhere(piece('h2')), isFalse);
    expect(almostFull.canPlaceAnywhere(piece('v2')), isFalse);

    final full = BlockBoard.fromRows(List.filled(8, '########'));
    expect(full.canPlaceAnywhere(piece('dot')), isFalse);
  });

  test('toRows et fromRows se correspondent', () {
    final rows = [
      '#.......',
      '.#......',
      '........',
      '........',
      '........',
      '........',
      '........',
      '.......#',
    ];
    expect(BlockBoard.fromRows(rows).toRows(), rows);
  });

  test('Un plateau non carré est refusé', () {
    expect(() => BlockBoard.fromRows(['##', '#']), throwsArgumentError);
  });
}
