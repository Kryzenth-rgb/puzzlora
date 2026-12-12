import 'package:puzzlora_rules/puzzlora_rules.dart';
import 'package:test/test.dart';

void main() {
  test('Le catalogue contient 21 pièces aux identifiants uniques', () {
    final ids = BlockPieceCatalog.all.map((piece) => piece.id).toSet();
    expect(BlockPieceCatalog.all.length, 21);
    expect(ids.length, 21);
  });

  test('Nombre de cases de pièces repères', () {
    expect(BlockPieceCatalog.byId('dot').cellCount, 1);
    expect(BlockPieceCatalog.byId('h5').cellCount, 5);
    expect(BlockPieceCatalog.byId('square2').cellCount, 4);
    expect(BlockPieceCatalog.byId('square3').cellCount, 9);
    expect(BlockPieceCatalog.byId('corner_br').cellCount, 3);
    expect(BlockPieceCatalog.byId('rect2x3').cellCount, 6);
    expect(BlockPieceCatalog.byId('bigl_tl').cellCount, 5);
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
