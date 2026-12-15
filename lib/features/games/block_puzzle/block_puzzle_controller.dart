import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

import 'clear_effect.dart';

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
  int _effectCounter = 0;

  @override
  BlockGame build() => _newGame();

  /// Recommence une partie avec une nouvelle graine.
  void restart() {
    state = _newGame();
    ref.read(tilePieceIdsProvider.notifier).state = const {};
    ref.read(clearEffectProvider.notifier).state = null;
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

    // Cases qui vont disparaître, relevées avant de les retirer.
    final cleared = <int, String>{};
    for (final r in result.outcome.clearedRows) {
      for (var c = 0; c < size; c++) {
        final index = r * size + c;
        final id = ids[index];
        if (id != null) cleared[index] = id;
      }
    }
    for (final c in result.outcome.clearedColumns) {
      for (var r = 0; r < size; r++) {
        final index = r * size + c;
        final id = ids[index];
        if (id != null) cleared[index] = id;
      }
    }
    for (final index in cleared.keys) {
      ids.remove(index);
    }

    state = result.game;
    ref.read(tilePieceIdsProvider.notifier).state = ids;

    if (result.outcome.clearedLineCount > 0) {
      _effectCounter++;
      ref.read(clearEffectProvider.notifier).state = ClearEffect(
        id: _effectCounter,
        cells: cleared,
        lines: result.outcome.clearedLineCount,
        points: result.scoreGained,
      );
    }
    return true;
  }

  static BlockGame _newGame() =>
      BlockGame.start(seed: DateTime.now().microsecondsSinceEpoch);
}
