import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../core/storage/save_controller.dart';

/// Accueil de Block Puzzle : fond de blocs qui respirent, titre, meilleur
/// score, Jouer et Style.
class BlockPuzzleHome extends ConsumerStatefulWidget {
  const BlockPuzzleHome({super.key});

  @override
  ConsumerState<BlockPuzzleHome> createState() => _BlockPuzzleHomeState();
}

class _BlockPuzzleHomeState extends ConsumerState<BlockPuzzleHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animations = ref.watch(
      saveControllerProvider.select((data) => data.animationsEnabled),
    );
    if (animations && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animations && _controller.isAnimating) {
      _controller.stop();
    }

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Block Puzzle')),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _BlocksBackgroundPainter(_controller.value),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceLg),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    'Block Puzzle',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge?.copyWith(
                      fontSize: 48,
                      shadows: const [
                        Shadow(color: AppColors.primary, blurRadius: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  Text(
                    'Placez les pièces, complétez les lignes.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceXl),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceLg,
                      vertical: AppDimensions.spaceSm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusLarge),
                      border: Border.all(color: AppColors.reward, width: 2),
                    ),
                    child: Text(
                      'Meilleur score : 0',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.reward,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 240,
                    height: 64,
                    child: FilledButton(
                      onPressed: () => context.push('/play/block/game'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shadowColor: AppColors.primary,
                        elevation: 8,
                      ),
                      child: const Text('Jouer'),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  OutlinedButton(
                    onPressed: () => context.push('/play/block/style'),
                    child: const Text('Style'),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fond : une grille de blocs dont l'éclat ondule lentement.
class _BlocksBackgroundPainter extends CustomPainter {
  _BlocksBackgroundPainter(this.t);

  final double t;

  static const List<Color> _colors = [
    Color(0xFF40C8E8),
    Color(0xFF7957F5),
    Color(0xFFFF856F),
    Color(0xFFFFC857),
    Color(0xFF62D6A2),
    Color(0xFFF472B6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const columns = 6;
    final cell = size.width / columns;
    final rows = (size.height / cell).ceil();

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final index = r * columns + c;
        final phase = (t + index * 0.07) % 1.0;
        final wave = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
        final alpha = 0.04 + 0.12 * wave;
        final rect = Rect.fromLTWH(c * cell + 4, r * cell + 4, cell - 8, cell - 8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.2)),
          Paint()..color = _colors[index % _colors.length].withValues(alpha: alpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlocksBackgroundPainter oldDelegate) =>
      oldDelegate.t != t;
}
