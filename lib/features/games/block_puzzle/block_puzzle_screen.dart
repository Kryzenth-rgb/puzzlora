import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/block_palette.dart';
import 'block_puzzle_controller.dart';
import 'widgets/block_tile.dart';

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
      backgroundColor: BlockPalette.boardBackground,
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
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1020),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                  ),
                  child: GridView.count(
                    crossAxisCount: size,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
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
      child: AnimatedSwitcher(
        duration: AppDurations.interaction,
        child: filled
            ? const BlockTile(
                key: ValueKey('filled'),
                style: TileStyle(AppColors.secondary, TilePattern.plain),
              )
            : Container(
                key: const ValueKey('empty'),
                decoration: BoxDecoration(
                  color: BlockPalette.emptyCell,
                  borderRadius: BorderRadius.circular(6),
                ),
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
        height: 110,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: selected ? AppColors.reward : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: piece == null
              ? const SizedBox()
              : _PiecePreview(piece: piece!),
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
    const cell = 22.0;
    final style = BlockPalette.styleFor(piece.id);
    return SizedBox(
      width: piece.width * cell,
      height: piece.height * cell,
      child: Stack(
        children: [
          for (final c in piece.cells)
            Positioned(
              left: c.col * cell,
              top: c.row * cell,
              width: cell,
              height: cell,
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: BlockTile(style: style),
              ),
            ),
        ],
      ),
    );
  }
}
