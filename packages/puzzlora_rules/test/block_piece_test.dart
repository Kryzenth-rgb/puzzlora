import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

List<(int, int)> _cellsOf(BlockPiece piece) =>
    [for (final c in piece.cells) (c.row, c.col)];

String _key(Iterable<(int, int)> cells) {
  final parts = [for (final c in cells) '${c.$1},${c.$2}']..sort();
  return parts.join(';');
}

/// Rotation d'un quart de tour : (ligne, colonne) devient (colonne, H-1-ligne).
List<(int, int)> _rotate(List<(int, int)> cells) {
  var height = 0;
  for (final c in cells) {
    if (c.$1 + 1 > height) height = c.$1 + 1;
  }
  return [for (final c in cells) (c.$2, height - 1 - c.$1)];
}

/// Miroir gauche-droite.
List<(int, int)> _mirror(List<(int, int)> cells) {
  var width = 0;
  for (final c in cells) {
    if (c.$2 + 1 > width) width = c.$2 + 1;
  }
  return [for (final c in cells) (c.$1, width - 1 - c.$2)];
}

void main() {
  test('Le catalogue contient 37 pièces aux identifiants uniques', () {
    final ids = BlockPieceCatalog.all.map((piece) => piece.id).toSet();
    expect(BlockPieceCatalog.all.length, 37);
    expect(ids.length, 37);
  });

  test('Aucune forme n\'apparaît deux fois', () {
    final shapes = {
      for (final piece in BlockPieceCatalog.all) _key(_cellsOf(piece)),
    };
    expect(shapes.length, 37);
  });

  test('Répartition par taille : 9 petites, 19 moyennes, 9 grandes', () {
    final all = BlockPieceCatalog.all;
    expect(all.where((p) => p.cellCount <= 3).length, 9);
    expect(all.where((p) => p.cellCount == 4).length, 19);
    expect(all.where((p) => p.cellCount >= 5).length, 9);
  });

  test('Nombre de cases de pièces repères', () {
    expect(BlockPieceCatalog.byId('dot').cellCount, 1);
    expect(BlockPieceCatalog.byId('h5').cellCount, 5);
    expect(BlockPieceCatalog.byId('square2').cellCount, 4);
    expect(BlockPieceCatalog.byId('square3').cellCount, 9);
    expect(BlockPieceCatalog.byId('corner_br').cellCount, 3);
    expect(BlockPieceCatalog.byId('rect2x3').cellCount, 6);
    expect(BlockPieceCatalog.byId('bigl_tl').cellCount, 5);
    for (final id in ['l1', 'j3', 't2', 's1', 'z2']) {
      expect(BlockPieceCatalog.byId(id).cellCount, 4, reason: id);
    }
  });

  test('Chaque pièce tient exactement dans sa boîte (5 x 5 au plus)', () {
    for (final piece in BlockPieceCatalog.all) {
      expect(piece.height, inInclusiveRange(1, 5), reason: piece.id);
      expect(piece.width, inInclusiveRange(1, 5), reason: piece.id);
      expect(piece.cells.toSet().length, piece.cellCount, reason: piece.id);
      var maxRow = 0;
      var maxCol = 0;
      for (final cell in piece.cells) {
        expect(cell.row, inInclusiveRange(0, piece.height - 1));
        expect(cell.col, inInclusiveRange(0, piece.width - 1));
        if (cell.row > maxRow) maxRow = cell.row;
        if (cell.col > maxCol) maxCol = cell.col;
      }
      expect(maxRow, piece.height - 1, reason: piece.id);
      expect(maxCol, piece.width - 1, reason: piece.id);
    }
  });

  test('La forme se lit comme dessinée', () {
    expect(
      BlockPieceCatalog.byId('corner_tl').cells,
      [const Cell(0, 0), const Cell(0, 1), const Cell(1, 0)],
    );
    expect(
      BlockPieceCatalog.byId('corner_br').cells,
      [const Cell(0, 1), const Cell(1, 0), const Cell(1, 1)],
    );
    expect(
      BlockPieceCatalog.byId('t1').cells,
      [const Cell(0, 1), const Cell(1, 0), const Cell(1, 1), const Cell(1, 2)],
    );
  });

  test('Les orientations de L, J, T, S et Z sont des rotations de la même '
      'forme', () {
    const families = {'l': 4, 'j': 4, 't': 4, 's': 2, 'z': 2};
    families.forEach((letter, count) {
      final pieces = BlockPieceCatalog.all
          .where((p) => p.id.length == 2 && p.id.startsWith(letter))
          .toList();
      expect(pieces.length, count, reason: letter);

      final shapes = {for (final p in pieces) _key(_cellsOf(p))};
      var turned = _cellsOf(pieces.first);
      final rotations = <String>{};
      for (var i = 0; i < 4; i++) {
        rotations.add(_key(turned));
        turned = _rotate(turned);
      }
      expect(rotations, shapes, reason: letter);
    });
  });

  test('J est le miroir de L, et Z le miroir de S', () {
    expect(
      _key(_mirror(_cellsOf(BlockPieceCatalog.byId('l1')))),
      _key(_cellsOf(BlockPieceCatalog.byId('j1'))),
    );
    expect(
      _key(_mirror(_cellsOf(BlockPieceCatalog.byId('s1')))),
      _key(_cellsOf(BlockPieceCatalog.byId('z1'))),
    );
  });

  test('Une forme vide, irrégulière ou sans case est refusée', () {
    expect(() => BlockPiece.fromRows('x', []), throwsArgumentError);
    expect(() => BlockPiece.fromRows('x', ['##', '#']), throwsArgumentError);
    expect(() => BlockPiece.fromRows('x', ['..', '..']), throwsArgumentError);
  });

  test('Une pièce inconnue est refusée', () {
    expect(() => BlockPieceCatalog.byId('inconnue'), throwsArgumentError);
  });
}
