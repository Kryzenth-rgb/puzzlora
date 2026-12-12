import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import 'block_puzzle_controller.dart';

/// Écran de Block Puzzle : plateau 8 x 8, trois pièces, pose par appuis.
class BlockPuzzleScreen extends ConsumerWidget {
  const BlockPuzzleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(blockPuzzleProvider);
    final selected = ref.watch(selectedSlotProvider);
    final controller = ref.read(blockPuzzleProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final size = game.board.size;

    return Scaffold(
      appBar: AppBar(title: const Text('Block Puzzle')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          child: Column(
            children: [
              Text('Score ${game.score}', style: textTheme.titleLarge),
              const SizedBox(height: AppDimensions.spaceMd),
              AspectRatio(
                aspectRatio: 1,
                child: GridView.count(
                  crossAxisCount: size,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 3,
                  crossAxisSpacing: 3,
                  children: [
                    for (var r = 0; r < size; r++)
                      for (var c = 0; c < size; c++)
                        _Cell(
                          key: ValueKey('cell-$r-$c'),
                          filled: game.board.isOccupied(r, c),
                          onTap: () {
                            if (selected == null) return;
                            if (controller.tryPlace(selected, r, c)) {
                              ref.read(selectedSlotProvider.notifier).state =
                                  null;
                            }
                          },
                        ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),
              Row(
                children: [
                  for (var i = 0; i < BlockGame.traySize; i++)
                    Expanded(
                      child: _TraySlot(
                        key: ValueKey('slot-$i'),
                        piece: game.tray[i],
                        selected: selected == i,
                        onTap: game.tray[i] == null
                            ? null
                            : () => ref
                                .read(selectedSlotProvider.notifier)
                                .state = selected == i ? null : i,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              if (game.isOver) ...[
                Text('Partie terminée', style: textTheme.titleLarge),
                const SizedBox(height: AppDimensions.spaceSm),
                FilledButton(
                  onPressed: () {
                    controller.restart();
                    ref.read(selectedSlotProvider.notifier).state = null;
                  },
                  child: const Text('Rejouer'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({super.key, required this.filled, required this.onTap});

  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.interaction,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    super.key,
    required this.piece,
    required this.selected,
    required this.onTap,
  });

  final BlockPiece? piece;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 96,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: selected ? AppColors.secondary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: piece == null ? const SizedBox() : _PiecePreview(piece: piece!),
        ),
      ),
    );
  }
}

class _PiecePreview extends StatelessWidget {
  const _PiecePreview({required this.piece});

  final BlockPiece piece;

  @override
  Widget build(BuildContext context) {
    final filled = {for (final c in piece.cells) (c.row, c.col)};
    return SizedBox(
      width: piece.width * 16.0,
      height: piece.height * 16.0,
      child: Column(
        children: [
          for (var r = 0; r < piece.height; r++)
            Expanded(
              child: Row(
                children: [
                  for (var c = 0; c < piece.width; c++)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: filled.contains((r, c))
                              ? AppColors.reward
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
