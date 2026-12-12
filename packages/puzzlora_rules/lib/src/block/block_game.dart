import '../common/seeded_random.dart';
import 'block_board.dart';
import 'block_piece.dart';
import 'score_config.dart';

enum BlockGameStatus { playing, over }

/// Résultat d'un coup : la nouvelle partie, ce qui a été supprimé et les
/// points gagnés (pour les animations et l'affichage).
class BlockMoveResult {
  const BlockMoveResult({
    required this.game,
    required this.outcome,
    required this.scoreGained,
  });

  final BlockGame game;
  final PlacementOutcome outcome;
  final int scoreGained;
}

/// Une partie de Block Puzzle. Immuable : chaque coup produit une nouvelle
/// partie. Trois pièces sont disponibles ; quand les trois sont posées, trois
/// nouvelles sont tirées. La partie se termine quand aucune pièce disponible
/// ne peut être posée.
class BlockGame {
  BlockGame._({
    required this.seed,
    required this.pool,
    required this.scoring,
    required this.board,
    required List<BlockPiece?> tray,
    required this.score,
    required this.linesCleared,
    required this.piecesPlaced,
    required this.drawCount,
  })  : tray = List.unmodifiable(tray),
        status = _statusFor(board, tray);

  /// Nombre de pièces disponibles en même temps.
  static const int traySize = 3;

  /// Démarre une partie. Une même graine donne toujours les mêmes pièces.
  /// [pool] limite les pièces possibles (utile pour régler les niveaux).
  factory BlockGame.start({
    required int seed,
    List<BlockPiece>? pool,
    ScoreConfig scoring = const ScoreConfig(),
    BlockBoard? board,
  }) {
    final usable = List<BlockPiece>.unmodifiable(pool ?? BlockPieceCatalog.all);
    if (usable.isEmpty) {
      throw ArgumentError.value(pool, 'pool', 'ne doit pas être vide');
    }
    return BlockGame._(
      seed: seed,
      pool: usable,
      scoring: scoring,
      board: board ?? BlockBoard.empty(),
      tray: [for (var i = 0; i < traySize; i++) _draw(seed, i, usable)],
      score: 0,
      linesCleared: 0,
      piecesPlaced: 0,
      drawCount: traySize,
    );
  }

  final int seed;
  final List<BlockPiece> pool;
  final ScoreConfig scoring;
  final BlockBoard board;

  /// Les trois emplacements de pièces ; null = déjà posée.
  final List<BlockPiece?> tray;
  final int score;
  final int linesCleared;
  final int piecesPlaced;

  /// Nombre de pièces déjà tirées (sert à reprendre la suite du tirage).
  final int drawCount;
  final BlockGameStatus status;

  bool get isOver => status == BlockGameStatus.over;

  /// La pièce de l'emplacement [slot] peut-elle être posée en (row, col) ?
  bool canPlace(int slot, int row, int col) {
    if (status != BlockGameStatus.playing) return false;
    if (slot < 0 || slot >= tray.length) return false;
    final piece = tray[slot];
    return piece != null && board.canPlace(piece, row, col);
  }

  /// Pose la pièce de l'emplacement [slot]. Refuse un coup invalide.
  BlockMoveResult place(int slot, int row, int col) {
    if (!canPlace(slot, row, col)) {
      throw StateError('Placement invalide');
    }
    final piece = tray[slot]!;
    final outcome = board.apply(piece, row, col);
    final gained = scoring.forPlacement(
      cells: piece.cellCount,
      lines: outcome.clearedLineCount,
    );

    var nextTray = List<BlockPiece?>.of(tray);
    nextTray[slot] = null;
    var nextDrawCount = drawCount;
    if (nextTray.every((p) => p == null)) {
      nextTray = [
        for (var i = 0; i < traySize; i++) _draw(seed, nextDrawCount + i, pool),
      ];
      nextDrawCount += traySize;
    }

    return BlockMoveResult(
      game: BlockGame._(
        seed: seed,
        pool: pool,
        scoring: scoring,
        board: outcome.board,
        tray: nextTray,
        score: score + gained,
        linesCleared: linesCleared + outcome.clearedLineCount,
        piecesPlaced: piecesPlaced + 1,
        drawCount: nextDrawCount,
      ),
      outcome: outcome,
      scoreGained: gained,
    );
  }

  /// La pièce numéro [index] du tirage de la graine [seed].
  static BlockPiece _draw(int seed, int index, List<BlockPiece> pool) {
    final random = SeededRandom(seed);
    for (var i = 0; i < index; i++) {
      random.nextInt(pool.length);
    }
    return pool[random.nextInt(pool.length)];
  }

  static BlockGameStatus _statusFor(BlockBoard board, List<BlockPiece?> tray) {
    for (final piece in tray) {
      if (piece != null && board.canPlaceAnywhere(piece)) {
        return BlockGameStatus.playing;
      }
    }
    return BlockGameStatus.over;
  }
}
