import 'package:flutter/material.dart';

import '../../../../app/theme/block_palette.dart';

/// Une case biseautée : quatre facettes autour d'un centre plat.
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
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final side = size.shortestSide;
    final bevel = side * 0.17;
    final bounds = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(side * 0.08),
    );

    final base = style.color;
    final topColor = Color.lerp(base, const Color(0xFFFFFFFF), 0.45)!;
    final leftColor = Color.lerp(base, const Color(0xFFFFFFFF), 0.22)!;
    final rightColor = Color.lerp(base, const Color(0xFF000000), 0.20)!;
    final bottomColor = Color.lerp(base, const Color(0xFF000000), 0.40)!;

    canvas.save();
    canvas.clipRRect(outer);

    // Centre plat, avec un très léger dégradé vertical.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, const Color(0xFFFFFFFF), 0.08)!,
            Color.lerp(base, const Color(0xFF000000), 0.06)!,
          ],
        ).createShader(bounds),
    );

    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w - bevel, bevel)
      ..lineTo(bevel, bevel)
      ..close();
    final left = Path()
      ..moveTo(0, 0)
      ..lineTo(bevel, bevel)
      ..lineTo(bevel, h - bevel)
      ..lineTo(0, h)
      ..close();
    final right = Path()
      ..moveTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(w - bevel, h - bevel)
      ..lineTo(w - bevel, bevel)
      ..close();
    final bottom = Path()
      ..moveTo(0, h)
      ..lineTo(bevel, h - bevel)
      ..lineTo(w - bevel, h - bevel)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(top, Paint()..color = topColor);
    canvas.drawPath(left, Paint()..color = leftColor);
    canvas.drawPath(right, Paint()..color = rightColor);
    canvas.drawPath(bottom, Paint()..color = bottomColor);

    canvas.restore();

    // Trait sombre très fin pour détacher la case de ses voisines.
    canvas.drawRRect(
      outer.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Color.lerp(base, const Color(0xFF000000), 0.55)!
            .withValues(alpha: 0.7),
    );

    _paintPattern(canvas, size);
  }

  void _paintPattern(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x33000000);
    final w = size.width;
    final h = size.height;

    switch (style.pattern) {
      case TilePattern.plain:
        return;
      case TilePattern.dots:
        final r = size.shortestSide * 0.06;
        for (final fx in [0.38, 0.62]) {
          for (final fy in [0.38, 0.62]) {
            canvas.drawCircle(Offset(w * fx, h * fy), r, paint);
          }
        }
        return;
      case TilePattern.stripes:
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * 0.07
          ..strokeCap = StrokeCap.round;
        for (final t in [0.40, 0.62]) {
          canvas.drawLine(
            Offset(w * (t - 0.12), h * 0.68),
            Offset(w * (t + 0.12), h * 0.32),
            paint,
          );
        }
        return;
      case TilePattern.diamond:
        final path = Path()
          ..moveTo(w * 0.5, h * 0.32)
          ..lineTo(w * 0.66, h * 0.5)
          ..lineTo(w * 0.5, h * 0.68)
          ..lineTo(w * 0.34, h * 0.5)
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
