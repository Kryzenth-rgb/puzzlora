import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/block_palette.dart';
import '../clear_effect.dart';
import 'block_tile.dart';

/// Animation de disparition : les cases vidées gonflent puis s'envolent en
/// éclats, un mot d'encouragement apparaît et les points montent.
/// Purement visuelle : elle ne change jamais les règles.
class ClearEffectLayer extends StatefulWidget {
  const ClearEffectLayer({
    super.key,
    required this.effect,
    required this.size,
    required this.gap,
    required this.enabled,
  });

  final ClearEffect? effect;

  /// Nombre de cases par côté du plateau.
  final int size;

  /// Espace entre deux cases.
  final double gap;

  /// Faux quand le joueur a désactivé les animations.
  final bool enabled;

  @override
  State<ClearEffectLayer> createState() => _ClearEffectLayerState();
}

class _ClearEffectLayerState extends State<ClearEffectLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ClearEffect? _shown;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _active = false);
      }
    });
  }

  @override
  void didUpdateWidget(ClearEffectLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.effect;
    if (next != null && next.id != _shown?.id) {
      _shown = next;
      _active = widget.enabled;
      if (widget.enabled) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effect = _shown;
    if (!_active || effect == null) {
      return const IgnorePointer(child: SizedBox.shrink());
    }
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = (constraints.maxWidth - widget.gap * (widget.size - 1)) /
              widget.size;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ..._cellWidgets(effect, cell, t),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SparksPainter(
                        effect: effect,
                        boardSize: widget.size,
                        cell: cell,
                        gap: widget.gap,
                        t: t,
                      ),
                    ),
                  ),
                  _message(effect, t),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Les cases vidées : elles gonflent un instant, puis rétrécissent.
  List<Widget> _cellWidgets(ClearEffect effect, double cell, double t) {
    final p = (t / 0.55).clamp(0.0, 1.0).toDouble();
    final scale =
        p < 0.3 ? 1 + 0.25 * (p / 0.3) : 1.25 * (1 - (p - 0.3) / 0.7);
    final opacity = p < 0.3 ? 1.0 : 1 - (p - 0.3) / 0.7;

    return [
      for (final entry in effect.cells.entries)
        Positioned(
          left: (entry.key % widget.size) * (cell + widget.gap),
          top: (entry.key ~/ widget.size) * (cell + widget.gap),
          width: cell,
          height: cell,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(
              scale: math.max(scale, 0.001),
              child: BlockTile(style: BlockPalette.styleFor(entry.value)),
            ),
          ),
        ),
    ];
  }

  /// Mot d'encouragement, combo et points, au centre du plateau.
  Widget _message(ClearEffect effect, double t) {
    final p = ((t - 0.05) / 0.95).clamp(0.0, 1.0).toDouble();
    final pop = Curves.easeOutBack
        .transform((p / 0.3).clamp(0.0, 1.0).toDouble());
    final fade = p < 0.7 ? 1.0 : 1 - (p - 0.7) / 0.3;
    final rise = -36 * Curves.easeOut.transform(p);
    final combo = effect.comboLabel;

    const glow = [
      Shadow(color: Color(0xFF2A1A6B), offset: Offset(0, 3)),
      Shadow(color: Color(0xAAFFC857), blurRadius: 16),
    ];

    return Align(
      child: Transform.translate(
        offset: Offset(0, rise),
        child: Opacity(
          opacity: fade.clamp(0.0, 1.0).toDouble(),
          child: Transform.scale(
            scale: math.max(pop, 0.001),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    effect.word,
                    style: const TextStyle(
                      color: AppColors.reward,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      shadows: glow,
                    ),
                  ),
                  if (combo != null)
                    Text(
                      combo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        shadows: glow,
                      ),
                    ),
                  Text(
                    '+${effect.points}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      shadows: glow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Petites billes de la couleur de chaque bloc, projetées autour de lui.
class _SparksPainter extends CustomPainter {
  _SparksPainter({
    required this.effect,
    required this.boardSize,
    required this.cell,
    required this.gap,
    required this.t,
  });

  final ClearEffect effect;
  final int boardSize;
  final double cell;
  final double gap;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = ((t - 0.10) / 0.70).clamp(0.0, 1.0).toDouble();
    if (p <= 0 || p >= 1) return;
    final eased = Curves.easeOutCubic.transform(p);
    final paint = Paint();

    for (final entry in effect.cells.entries) {
      final index = entry.key;
      final cx = (index % boardSize) * (cell + gap) + cell / 2;
      final cy = (index ~/ boardSize) * (cell + gap) + cell / 2;
      final color = BlockPalette.styleFor(entry.value).color;

      for (var k = 0; k < 5; k++) {
        final angle = index * 2.399963 + k * 1.2566;
        final reach =
            cell * (0.55 + 0.95 * (((k * 7 + index * 13) % 10) / 10));
        final dx = math.cos(angle) * reach * eased;
        final dy = math.sin(angle) * reach * eased + cell * 0.35 * p * p;
        final radius = cell * 0.10 * (1 - p) + 0.8;
        paint.color = color.withValues(
          alpha: (1 - p).clamp(0.0, 1.0).toDouble(),
        );
        canvas.drawCircle(Offset(cx + dx, cy + dy), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparksPainter oldDelegate) =>
      oldDelegate.t != t;
}
