import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

/// Partie en cours de Block Puzzle (mode classique).
final blockPuzzleProvider =
    NotifierProvider.autoDispose<BlockPuzzleController, BlockGame>(
  BlockPuzzleController.new,
);

/// Emplacement de pièce choisi par le joueur (null = aucun).
final selectedSlotProvider = StateProvider<int?>((ref) => null);

class BlockPuzzleController extends AutoDisposeNotifier<BlockGame> {
  @override
  BlockGame build() => _newGame();

  /// Recommence une partie avec une nouvelle graine.
  void restart() => state = _newGame();

  /// Pose la pièce si le coup est valide. Retourne true si elle a été posée.
  bool tryPlace(int slot, int row, int col) {
    if (!state.canPlace(slot, row, col)) return false;
    state = state.place(slot, row, col).game;
    return true;
  }

  static BlockGame _newGame() =>
      BlockGame.start(seed: DateTime.now().microsecondsSinceEpoch);
}
