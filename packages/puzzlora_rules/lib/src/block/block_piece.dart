/// Une case d'une pièce, relative à son coin haut-gauche.
class Cell {
  const Cell(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is Cell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Cell($row, $col)';
}

/// Une pièce de Block Puzzle : un ensemble de cases.
class BlockPiece {
  BlockPiece._(this.id, List<Cell> cells, this.height, this.width)
      : cells = List.unmodifiable(cells);

  /// Construit une pièce à partir d'un dessin : '#' = case, '.' = vide.
  factory BlockPiece.fromRows(String id, List<String> rows) {
    if (rows.isEmpty) {
      throw ArgumentError.value(rows, 'rows', 'forme vide');
    }
    final width = rows.first.length;
    final cells = <Cell>[];
    for (var r = 0; r < rows.length; r++) {
      if (rows[r].length != width) {
        throw ArgumentError.value(rows, 'rows', 'lignes de longueurs inégales');
      }
      for (var c = 0; c < width; c++) {
        if (rows[r][c] == '#') cells.add(Cell(r, c));
      }
    }
    if (cells.isEmpty) {
      throw ArgumentError.value(rows, 'rows', 'aucune case');
    }
    return BlockPiece._(id, cells, rows.length, width);
  }

  final String id;
  final List<Cell> cells;
  final int height;
  final int width;

  int get cellCount => cells.length;
}

/// Les 37 pièces du lancement. Une forme tournée dans un autre sens compte
/// comme une pièce à part : un L existe donc dans ses quatre orientations.
abstract final class BlockPieceCatalog {
  static final List<BlockPiece> all = List.unmodifiable([
    // Petites et grandes pièces d'origine (21).
    BlockPiece.fromRows('dot', ['#']),
    BlockPiece.fromRows('h2', ['##']),
    BlockPiece.fromRows('v2', ['#', '#']),
    BlockPiece.fromRows('h3', ['###']),
    BlockPiece.fromRows('v3', ['#', '#', '#']),
    BlockPiece.fromRows('h4', ['####']),
    BlockPiece.fromRows('v4', ['#', '#', '#', '#']),
    BlockPiece.fromRows('h5', ['#####']),
    BlockPiece.fromRows('v5', ['#', '#', '#', '#', '#']),
    BlockPiece.fromRows('square2', ['##', '##']),
    BlockPiece.fromRows('square3', ['###', '###', '###']),
    BlockPiece.fromRows('corner_tl', ['##', '#.']),
    BlockPiece.fromRows('corner_tr', ['##', '.#']),
    BlockPiece.fromRows('corner_bl', ['#.', '##']),
    BlockPiece.fromRows('corner_br', ['.#', '##']),
    BlockPiece.fromRows('rect2x3', ['###', '###']),
    BlockPiece.fromRows('rect3x2', ['##', '##', '##']),
    BlockPiece.fromRows('bigl_tl', ['###', '#..', '#..']),
    BlockPiece.fromRows('bigl_tr', ['###', '..#', '..#']),
    BlockPiece.fromRows('bigl_bl', ['#..', '#..', '###']),
    BlockPiece.fromRows('bigl_br', ['..#', '..#', '###']),
    // L : quatre orientations.
    BlockPiece.fromRows('l1', ['#.', '#.', '##']),
    BlockPiece.fromRows('l2', ['###', '#..']),
    BlockPiece.fromRows('l3', ['##', '.#', '.#']),
    BlockPiece.fromRows('l4', ['..#', '###']),
    // J : quatre orientations.
    BlockPiece.fromRows('j1', ['.#', '.#', '##']),
    BlockPiece.fromRows('j2', ['#..', '###']),
    BlockPiece.fromRows('j3', ['##', '#.', '#.']),
    BlockPiece.fromRows('j4', ['###', '..#']),
    // T : quatre orientations.
    BlockPiece.fromRows('t1', ['.#.', '###']),
    BlockPiece.fromRows('t2', ['#.', '##', '#.']),
    BlockPiece.fromRows('t3', ['###', '.#.']),
    BlockPiece.fromRows('t4', ['.#', '##', '.#']),
    // S : deux orientations.
    BlockPiece.fromRows('s1', ['.##', '##.']),
    BlockPiece.fromRows('s2', ['#.', '##', '.#']),
    // Z : deux orientations.
    BlockPiece.fromRows('z1', ['##.', '.##']),
    BlockPiece.fromRows('z2', ['.#', '##', '#.']),
  ]);

  static BlockPiece byId(String id) => all.firstWhere(
        (piece) => piece.id == id,
        orElse: () => throw ArgumentError.value(id, 'id', 'pièce inconnue'),
      );
}
