import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/block_palette.dart';
import '../../../core/storage/save_controller.dart';
import 'block_puzzle_controller.dart';
import 'clear_effect.dart';
import 'widgets/block_tile.dart';
import 'widgets/clear_effect_layer.dart';

const double _boardPadding = 8;
const double _cellGap = 4;
const double _liftCells = 1.6;

/// Écran de Block Puzzle : glisser-déposer avec aperçu, ou deux appuis.
class BlockPuzzleScreen extends ConsumerStatefulWidget {
  const BlockPuzzleScreen({super.key});

  @override
  ConsumerState<BlockPuzzleScreen> createState() => _BlockPuzzleScreenState();
}

class _BlockPuzzleScreenState extends ConsumerState<BlockPuzzleScreen> {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();

  int? _dragSlot;
  Offset? _dragGlobal;

  /// Meilleur score connu à la fin de la partie (null tant qu'elle dure).
  int? _best;
  bool _newRecord = false;

  /// Les animations de disparition sont-elles actives pour l'effet en cours ?
  bool _animateEffect = true;

  RenderBox? _box(GlobalKey key) {
    final object = key.currentContext?.findRenderObject();
    if (object is RenderBox && object.hasSize) return object;
    return null;
  }

  double? _pitch(int size) {
    final board = _box(_boardKey);
    if (board == null) return null;
    return (board.size.width - 2 * _boardPadding + _cellGap) / size;
  }

  /// Case du plateau où la pièce atterrirait (coin haut-gauche).
  ({int row, int col})? _landing(BlockPiece piece, int size) {
    final global = _dragGlobal;
    final board = _box(_boardKey);
    final pitch = _pitch(size);
    if (global == null || board == null || pitch == null) return null;
    final local = board.globalToLocal(global);
    final left = local.dx - piece.width * pitch / 2;
    final top = local.dy - _liftCells * pitch - piece.height * pitch / 2;
    return (
      row: ((top - _boardPadding) / pitch).round(),
      col: ((left - _boardPadding) / pitch).round(),
    );
  }

  void _onDragStart(int slot, DragStartDetails details) {
    ref.read(selectedSlotProvider.notifier).state = null;
    setState(() {
      _dragSlot = slot;
      _dragGlobal = details.globalPosition;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_dragSlot == null) return;
    setState(() => _dragGlobal = details.globalPosition);
  }

  void _onDragEnd() {
    final slot = _dragSlot;
    if (slot != null) {
      final game = ref.read(blockPuzzleProvider);
      final piece = game.tray[slot];
      if (piece != null) {
        final landing = _landing(piece, game.board.size);
        if (landing != null) {
          ref
              .read(blockPuzzleProvider.notifier)
              .tryPlace(slot, landing.row, landing.col);
        }
      }
    }
    _onDragCancel();
  }

  void _onDragCancel() {
    setState(() {
      _dragSlot = null;
      _dragGlobal = null;
    });
  }

  void _restart() {
    ref.read(blockPuzzleProvider.notifier).restart();
    ref.read(selectedSlotProvider.notifier).state = null;
    setState(() {
      _best = null;
      _newRecord = false;
    });
  }

  /// Fin de partie : enregistre le meilleur score et prépare l'affichage.
  Future<void> _onGameOver(int score) async {
    final previousBest = ref.read(saveControllerProvider).blockBestScore;
    await ref
        .read(saveControllerProvider.notifier)
        .update((data) => data.withBlockScore(score));
    if (!mounted) return;
    setState(() {
      _newRecord = score > previousBest;
      _best = score > previousBest ? score : previousBest;
    });
  }

  Widget? _floatingPiece(BlockGame game, int size) {
    final slot = _dragSlot;
    final global = _dragGlobal;
    if (slot == null || global == null) return null;
    final piece = game.tray[slot];
    final stack = _box(_stackKey);
    final pitch = _pitch(size);
    if (piece == null || stack == null || pitch == null) return null;
    final local = stack.globalToLocal(global);
    return Positioned(
      left: local.dx - piece.width * pitch / 2,
      top: local.dy - _liftCells * pitch - piece.height * pitch / 2,
      child: IgnorePointer(
        child: _PieceView(piece: piece, cell: pitch, gap: _cellGap),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BlockGame>(blockPuzzleProvider, (previous, next) {
      if (next.isOver && !(previous?.isOver ?? false)) {
        _onGameOver(next.score);
      }
    });
    ref.listen<ClearEffect?>(clearEffectProvider, (previous, next) {
      if (next != null && next.id != previous?.id) {
        _animateEffect = ref.read(saveControllerProvider).animationsEnabled;
      }
    });

    final game = ref.watch(blockPuzzleProvider);
    final effect = ref.watch(clearEffectProvider);
    final selected = ref.watch(selectedSlotProvider);
    final ids = ref.watch(tilePieceIdsProvider);
    final controller = ref.read(blockPuzzleProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final size = game.board.size;

    // Aperçu pendant le glisser : la pièce garde sa couleur, et les lignes
    // ou colonnes qui vont disparaître s'illuminent à cette couleur.
    final ghost = <int>{};
    final clearing = <int>{};
    Color? ghostColor;
    final dragSlot = _dragSlot;
    final dragPiece = dragSlot == null ? null : game.tray[dragSlot];
    if (dragSlot != null && dragPiece != null) {
      final landing = _landing(dragPiece, size);
      if (landing != null &&
          game.canPlace(dragSlot, landing.row, landing.col)) {
        ghostColor = BlockPalette.styleFor(dragPiece.id).color;
        for (final cell in dragPiece.cells) {
          ghost.add(
            (landing.row + cell.row) * size + (landing.col + cell.col),
          );
        }
        final outcome = game.board.apply(dragPiece, landing.row, landing.col);
        for (final r in outcome.clearedRows) {
          for (var c = 0; c < size; c++) {
            clearing.add(r * size + c);
          }
        }
        for (final c in outcome.clearedColumns) {
          for (var r = 0; r < size; r++) {
            clearing.add(r * size + c);
          }
        }
      }
    }

    Color? overlayFor(int index) {
      final color = ghostColor;
      if (color == null) return null;
      if (clearing.contains(index)) return color.withValues(alpha: 0.85);
      if (ghost.contains(index)) return color.withValues(alpha: 0.55);
      return null;
    }

    final floating = _floatingPiece(game, size);

    return Scaffold(
      backgroundColor: BlockPalette.boardBackground,
      appBar: AppBar(title: const Text('Block Puzzle')),
      body: Stack(
        key: _stackKey,
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: RepaintBoundary(child: _GameBackground()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final byWidth = constraints.maxWidth - 2 * AppDimensions.spaceMd;
                final byHeight = constraints.maxHeight - 250;
                final raw = byWidth < byHeight ? byWidth : byHeight;
                final boardSide = raw < 200 ? 200.0 : raw;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Score ${game.score}',
                      style: textTheme.headlineLarge?.copyWith(
                        fontSize: 40,
                        shadows: const [
                          Shadow(color: AppColors.primary, blurRadius: 18),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    Container(
                      key: _boardKey,
                      width: boardSide,
                      height: boardSide,
                      padding: const EdgeInsets.all(_boardPadding),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0B1020),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLarge),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: GridView.count(
                              crossAxisCount: size,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: _cellGap,
                              crossAxisSpacing: _cellGap,
                              children: [
                                for (var r = 0; r < size; r++)
                                  for (var c = 0; c < size; c++)
                                    _Cell(
                                      key: ValueKey('cell-$r-$c'),
                                      style: _styleAt(game, ids, r, c, size),
                                      overlay: overlayFor(r * size + c),
                                      highlight: clearing.contains(r * size + c),
                                      onTap: () {
                                        final slot =
                                            ref.read(selectedSlotProvider);
                                        if (slot == null) return;
                                        if (controller.tryPlace(slot, r, c)) {
                                          ref
                                              .read(selectedSlotProvider
                                                  .notifier)
                                              .state = null;
                                        }
                                      },
                                    ),
                              ],
                            ),
                          ),
                          Positioned.fill(
                            child: ClearEffectLayer(
                              effect: effect,
                              size: size,
                              gap: _cellGap,
                              enabled: _animateEffect,
                            ),
                          ),
                          if (game.isOver)
                            Positioned.fill(
                              child: _GameOverPanel(
                                score: game.score,
                                best: _best,
                                newRecord: _newRecord,
                                onReplay: _restart,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceLg),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMd,
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < BlockGame.traySize; i++)
                            Expanded(
                              child: _TraySlot(
                                key: ValueKey('slot-$i'),
                                piece: game.tray[i],
                                selected: selected == i,
                                dragging: _dragSlot == i,
                                onTap: game.tray[i] == null
                                    ? null
                                    : () => ref
                                            .read(selectedSlotProvider.notifier)
                                            .state =
                                        ref.read(selectedSlotProvider) == i
                                            ? null
                                            : i,
                                onDragStart: (d) => _onDragStart(i, d),
                                onDragUpdate: _onDragUpdate,
                                onDragEnd: _onDragEnd,
                                onDragCancel: _onDragCancel,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (floating != null) floating,
        ],
      ),
    );
  }

  TileStyle? _styleAt(
    BlockGame game,
    Map<int, String> ids,
    int r,
    int c,
    int size,
  ) {
    if (!game.board.isOccupied(r, c)) return null;
    final id = ids[r * size + c];
    if (id == null) {
      return const TileStyle(AppColors.secondary, TilePattern.plain);
    }
    return BlockPalette.styleFor(id);
  }
}

class _GameBackground extends StatelessWidget {
  const _GameBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/block_home_background.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              const ColoredBox(color: BlockPalette.boardBackground),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xCC11182B),
                Color(0xAA11182B),
                Color(0xE611182B),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.style,
    required this.overlay,
    required this.highlight,
    required this.onTap,
  });

  final TileStyle? style;
  final Color? overlay;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tile = style;
    final overlayColor = overlay;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: BlockPalette.emptyCell,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          AnimatedSwitcher(
            duration: AppDurations.interaction,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: child,
            ),
            child: tile == null
                ? const SizedBox.expand(key: ValueKey('none'))
                : BlockTile(
                    key: ValueKey('tile-${tile.color.hashCode}'),
                    style: tile,
                  ),
          ),
          if (overlayColor != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: overlayColor,
                borderRadius: BorderRadius.circular(6),
                border: highlight
                    ? Border.all(color: const Color(0xCCFFFFFF), width: 1.5)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    super.key,
    required this.piece,
    required this.selected,
    required this.dragging,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDragCancel,
  });

  final BlockPiece? piece;
  final bool selected;
  final bool dragging;
  final VoidCallback? onTap;
  final ValueChanged<DragStartDetails> onDragStart;
  final ValueChanged<DragUpdateDetails> onDragUpdate;
  final VoidCallback onDragEnd;
  final VoidCallback onDragCancel;

  @override
  Widget build(BuildContext context) {
    final current = piece;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onPanStart: current == null ? null : onDragStart,
      onPanUpdate: current == null ? null : onDragUpdate,
      onPanEnd: current == null ? null : (_) => onDragEnd(),
      onPanCancel: current == null ? null : onDragCancel,
      child: Container(
        height: 112,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0x2211182B),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: selected ? AppColors.reward : const Color(0x33FFFFFF),
            width: 2,
          ),
        ),
        child: Center(
          child: current == null
              ? const SizedBox()
              : Opacity(
                  opacity: dragging ? 0.25 : 1,
                  child: _PieceView(piece: current, cell: 22, gap: 2),
                ),
        ),
      ),
    );
  }
}

class _PieceView extends StatelessWidget {
  const _PieceView({
    required this.piece,
    required this.cell,
    required this.gap,
  });

  final BlockPiece piece;
  final double cell;
  final double gap;

  @override
  Widget build(BuildContext context) {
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
                padding: EdgeInsets.all(gap / 2),
                child: BlockTile(style: style),
              ),
            ),
        ],
      ),
    );
  }
}

class _GameOverPanel extends StatelessWidget {
  const _GameOverPanel({
    required this.score,
    required this.best,
    required this.newRecord,
    required this.onReplay,
  });

  final int score;
  final int? best;
  final bool newRecord;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bestValue = best;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xDD11182B),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Partie terminée', style: textTheme.titleLarge),
            const SizedBox(height: AppDimensions.spaceSm),
            Text(
              'Votre score : $score',
              style: textTheme.titleLarge?.copyWith(color: AppColors.reward),
            ),
            if (bestValue != null) ...[
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                newRecord ? 'Nouveau record !' : 'Meilleur score : $bestValue',
                style: textTheme.bodyLarge?.copyWith(
                  color: newRecord ? AppColors.success : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spaceMd),
            FilledButton(onPressed: onReplay, child: const Text('Rejouer')),
          ],
        ),
      ),
    );
  }
}
