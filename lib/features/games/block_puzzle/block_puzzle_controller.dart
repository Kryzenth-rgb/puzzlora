import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

/// Partie en cours de Block Puzzle (mode classique).
final blockPuzzleProvider =
    NotifierProvider.autoDispose<BlockPuzzleController, BlockGame>(
  BlockPuzzleController.new,
);

/// Emplacement de pièce choisi par le joueur (null = aucun).
final selectedSlotProvider = StateProvider<int?>((ref) => null);

/// Pour chaque case occupée (ligne x 8 + colonne), l'identifiant de la
/// pièce qui l'a posée : sert à donner à chaque pièce sa couleur.
final tilePieceIdsProvider =
    StateProvider.autoDispose<Map<int, String>>((ref) => const {});

class BlockPuzzleController extends AutoDisposeNotifier<BlockGame> {
  @override
  BlockGame build() => _newGame();

  /// Recommence une partie avec une nouvelle graine.
  void restart() {
    state = _newGame();
    ref.read(tilePieceIdsProvider.notifier).state = const {};
  }

  /// Pose la pièce si le coup est valide. Retourne true si elle a été posée.
  bool tryPlace(int slot, int row, int col) {
    if (!state.canPlace(slot, row, col)) return false;
    final piece = state.tray[slot]!;
    final result = state.place(slot, row, col);
    final size = result.game.board.size;

    final ids = Map<int, String>.of(ref.read(tilePieceIdsProvider));
    for (final cell in piece.cells) {
      ids[(row + cell.row) * size + (col + cell.col)] = piece.id;
    }
    for (final r in result.outcome.clearedRows) {
      for (var c = 0; c < size; c++) {
        ids.remove(r * size + c);
      }
    }
    for (final c in result.outcome.clearedColumns) {
      for (var r = 0; r < size; r++) {
        ids.remove(r * size + c);
      }
    }

    state = result.game;
    ref.read(tilePieceIdsProvider.notifier).state = ids;
    return true;
  }

  static BlockGame _newGame() =>
      BlockGame.start(seed: DateTime.now().microsecondsSinceEpoch);
}
