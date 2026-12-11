import 'block_piece.dart';

/// Résultat d'un placement : le nouveau plateau et ce qui a été supprimé.
class PlacementOutcome {
  const PlacementOutcome({
    required this.board,
    required this.clearedRows,
    required this.clearedColumns,
  });

  final BlockBoard board;
  final List<int> clearedRows;
  final List<int> clearedColumns;

  int get clearedLineCount => clearedRows.length + clearedColumns.length;
}

/// Plateau de Block Puzzle (8 x 8 par défaut). Immuable : chaque placement
/// produit un nouveau plateau.
class BlockBoard {
  BlockBoard._(this.size, this._cells);

  factory BlockBoard.empty({int size = 8}) =>
      BlockBoard._(size, List<bool>.filled(size * size, false));

  /// Plateau écrit en texte ('#' = occupé, '.' = vide). Utile pour les tests.
  factory BlockBoard.fromRows(List<String> rows) {
    final size = rows.length;
    final cells = <bool>[];
    for (final row in rows) {
      if (row.length != size) {
        throw ArgumentError.value(rows, 'rows', 'le plateau doit être carré');
      }
      for (var c = 0; c < size; c++) {
        cells.add(row[c] == '#');
      }
    }
    return BlockBoard._(size, cells);
  }

  final int size;
  final List<bool> _cells;

  bool isOccupied(int row, int col) => _cells[row * size + col];

  int get occupiedCount => _cells.where((occupied) => occupied).length;

  List<String> toRows() => [
        for (var r = 0; r < size; r++)
          [for (var c = 0; c < size; c++) isOccupied(r, c) ? '#' : '.'].join(),
      ];

  /// La pièce, posée avec son coin haut-gauche en (row, col), entre-t-elle
  /// entièrement dans la grille, sur des cases libres ?
  bool canPlace(BlockPiece piece, int row, int col) {
    for (final cell in piece.cells) {
      final r = row + cell.row;
      final c = col + cell.col;
      if (r < 0 || r >= size || c < 0 || c >= size) return false;
      if (isOccupied(r, c)) return false;
    }
    return true;
  }

  /// Existe-t-il au moins un endroit où poser la pièce ?
  bool canPlaceAnywhere(BlockPiece piece) {
    for (var r = 0; r <= size - piece.height; r++) {
      for (var c = 0; c <= size - piece.width; c++) {
        if (canPlace(piece, r, c)) return true;
      }
    }
    return false;
  }

  /// Pose la pièce, puis supprime en même temps toutes les lignes et
  /// colonnes complètes. Refuse un placement invalide.
  PlacementOutcome apply(BlockPiece piece, int row, int col) {
    if (!canPlace(piece, row, col)) {
      throw StateError('Placement invalide');
    }
    final next = List<bool>.of(_cells);
    for (final cell in piece.cells) {
      next[(row + cell.row) * size + (col + cell.col)] = true;
    }

    // Détection avant toute suppression : lignes et colonnes simultanées.
    final fullRows = <int>[];
    final fullColumns = <int>[];
    for (var r = 0; r < size; r++) {
      var full = true;
      for (var c = 0; c < size; c++) {
        if (!next[r * size + c]) full = false;
      }
      if (full) fullRows.add(r);
    }
    for (var c = 0; c < size; c++) {
      var full = true;
      for (var r = 0; r < size; r++) {
        if (!next[r * size + c]) full = false;
      }
      if (full) fullColumns.add(c);
    }

    for (final r in fullRows) {
      for (var c = 0; c < size; c++) {
        next[r * size + c] = false;
      }
    }
    for (final c in fullColumns) {
      for (var r = 0; r < size; r++) {
        next[r * size + c] = false;
      }
    }

    return PlacementOutcome(
      board: BlockBoard._(size, next),
      clearedRows: fullRows,
      clearedColumns: fullColumns,
    );
  }
}
