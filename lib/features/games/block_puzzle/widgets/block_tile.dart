import 'package:flutter/material.dart';

import '../../../../app/theme/block_palette.dart';

/// Une case en relief : dégradé, reflet, ombre douce et motif discret.
class BlockTile extends StatelessWidget {
  const BlockTile({super.key, required this.style});

  final TileStyle style;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TilePainter(style),
      size: Size.infinite,
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.style);

  final TileStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Offset.zero & size;
    final radius = Radius.circular(size.shortestSide * 0.22);
    final rrect = RRect.fromRectAndRadius(body.deflate(2), radius);

    final base = style.color;
    final light = Color.lerp(base, const Color(0xFFFFFFFF), 0.35)!;
    final dark = Color.lerp(base, const Color(0xFF000000), 0.30)!;

    // Ombre douce sous la case.
    canvas.drawRRect(
      rrect.shift(Offset(0, size.height * 0.06)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Corps en dégradé.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, base, dark],
        ).createShader(body),
    );

    // Bord sombre fin pour détacher la case.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = dark.withValues(alpha: 0.6),
    );

    // Reflet lumineux en haut.
    final gloss = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.10,
        size.width * 0.72,
        size.height * 0.28,
      ),
      Radius.circular(size.shortestSide * 0.12),
    );
    canvas.drawRRect(
      gloss,
      Paint()..color = const Color(0x55FFFFFF),
    );

    _paintPattern(canvas, size);
  }

  void _paintPattern(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x40000000);
    final w = size.width;
    final h = size.height;

    switch (style.pattern) {
      case TilePattern.plain:
        return;
      case TilePattern.dots:
        final r = size.shortestSide * 0.05;
        for (final fx in [0.36, 0.64]) {
          for (final fy in [0.56, 0.78]) {
            canvas.drawCircle(Offset(w * fx, h * fy), r, paint);
          }
        }
        return;
      case TilePattern.stripes:
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * 0.06;
        for (final t in [0.35, 0.65]) {
          canvas.drawLine(
            Offset(w * (t - 0.12), h * 0.9),
            Offset(w * (t + 0.12), h * 0.5),
            paint,
          );
        }
        return;
      case TilePattern.diamond:
        final path = Path()
          ..moveTo(w * 0.5, h * 0.52)
          ..lineTo(w * 0.62, h * 0.66)
          ..lineTo(w * 0.5, h * 0.80)
          ..lineTo(w * 0.38, h * 0.66)
          ..close();
        canvas.drawPath(path, paint);
        return;
    }
  }

  @override
  bool shouldRepaint(covariant _TilePainter oldDelegate) =>
      oldDelegate.style.color != style.color ||
      oldDelegate.style.pattern != style.pattern;
}
