import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/block_palette.dart';
import '../block_skin.dart';

/// Une case de bloc, dessinée dans le style choisi par le joueur.
/// Sans [skin] explicite, elle suit le style enregistré.
class BlockTile extends ConsumerWidget {
  const BlockTile({super.key, required this.style, this.skin});

  final TileStyle style;
  final BlockSkin? skin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BlockSkin current = skin ?? ref.watch(blockSkinProvider);
    return CustomPaint(
      painter: _TilePainter(style.color, current),
      size: Size.infinite,
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.color, this.skin);

  final Color color;
  final BlockSkin skin;

  static Color _light(Color c, double t) =>
      Color.lerp(c, const Color(0xFFFFFFFF), t)!;

  static Color _dark(Color c, double t) =>
      Color.lerp(c, const Color(0xFF000000), t)!;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    switch (skin) {
      case BlockSkin.classic:
        _classic(canvas, size);
      case BlockSkin.crystal:
        _crystal(canvas, size);
      case BlockSkin.jelly:
        _jelly(canvas, size);
      case BlockSkin.biscuit:
        _biscuit(canvas, size);
      case BlockSkin.wood:
        _wood(canvas, size);
      case BlockSkin.neon:
        _neon(canvas, size);
    }
  }

  /// Classique : quatre facettes autour d'un centre plat.
  void _classic(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final side = size.shortestSide;
    final bevel = side * 0.17;
    final bounds = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(side * 0.08),
    );

    canvas.save();
    canvas.clipRRect(outer);

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_light(color, 0.08), _dark(color, 0.06)],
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

    canvas.drawPath(top, Paint()..color = _light(color, 0.45));
    canvas.drawPath(left, Paint()..color = _light(color, 0.22));
    canvas.drawPath(right, Paint()..color = _dark(color, 0.20));
    canvas.drawPath(bottom, Paint()..color = _dark(color, 0.40));

    canvas.restore();

    canvas.drawRRect(
      outer.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _dark(color, 0.55).withValues(alpha: 0.7),
    );
  }

  /// Cristal : une gemme taillée, avec une facette centrale et un reflet.
  void _crystal(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(
      rect.deflate(1),
      Radius.circular(side * 0.2),
    );

    canvas.drawRRect(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_light(color, 0.55), color, _dark(color, 0.35)],
          stops: const [0, 0.5, 1],
        ).createShader(rect),
    );

    final facet = RRect.fromRectAndRadius(
      rect.deflate(side * 0.2),
      Radius.circular(side * 0.1),
    );
    canvas.drawRRect(
      facet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [_light(color, 0.35), _dark(color, 0.12)],
        ).createShader(rect),
    );

    final glint = Path()
      ..moveTo(side * 0.14, side * 0.14)
      ..lineTo(side * 0.58, side * 0.14)
      ..lineTo(side * 0.14, side * 0.58)
      ..close();
    canvas.drawPath(glint, Paint()..color = const Color(0x40FFFFFF));

    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _dark(color, 0.5).withValues(alpha: 0.65),
    );
  }

  /// Gelée : très arrondie, lumineuse au centre, avec un grand reflet.
  void _jelly(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & size;
    final body = RRect.fromRectAndRadius(
      rect.deflate(1.5),
      Radius.circular(side * 0.32),
    );

    canvas.drawRRect(
      body.shift(Offset(0, side * 0.05)),
      Paint()
        ..color = _dark(color, 0.5).withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.06),
    );

    canvas.drawRRect(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.2, -0.3),
          radius: 1.0,
          colors: [_light(color, 0.35), color, _dark(color, 0.25)],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );

    final gloss = RRect.fromRectAndRadius(
      Rect.fromLTWH(side * 0.16, side * 0.10, side * 0.68, side * 0.26),
      Radius.circular(side * 0.13),
    );
    canvas.drawRRect(gloss, Paint()..color = const Color(0x66FFFFFF));

    canvas.drawCircle(
      Offset(side * 0.78, side * 0.62),
      side * 0.05,
      Paint()..color = const Color(0x77FFFFFF),
    );
  }

  /// Biscuit : bord doré, glaçage de la couleur de la pièce, pépites.
  void _biscuit(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & size;
    const crust = Color(0xFFD9A066);

    final shape = RRect.fromRectAndRadius(
      rect.deflate(1),
      Radius.circular(side * 0.3),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_light(crust, 0.25), _dark(crust, 0.25)],
        ).createShader(rect),
    );

    final glaze = RRect.fromRectAndRadius(
      rect.deflate(side * 0.15),
      Radius.circular(side * 0.22),
    );
    canvas.drawRRect(
      glaze,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_light(color, 0.30), color],
        ).createShader(rect),
    );
    canvas.drawRRect(
      glaze,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _dark(color, 0.35).withValues(alpha: 0.6),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(side * 0.26, side * 0.24, side * 0.36, side * 0.10),
        Radius.circular(side * 0.05),
      ),
      Paint()..color = const Color(0x66FFFFFF),
    );

    final chip = Paint()..color = _dark(crust, 0.55);
    for (final p in const [
      Offset(0.07, 0.36),
      Offset(0.93, 0.64),
      Offset(0.38, 0.93),
      Offset(0.66, 0.07),
    ]) {
      canvas.drawCircle(Offset(side * p.dx, side * p.dy), side * 0.035, chip);
    }
  }

  /// Bois : planche teintée, veinage et cadre gravé.
  void _wood(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & size;
    final wood = Color.lerp(const Color(0xFFC99A5B), color, 0.38)!;
    final shape = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(side * 0.1),
    );

    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_light(wood, 0.18), _dark(wood, 0.12)],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRRect(shape);
    final grain = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.035
      ..strokeCap = StrokeCap.round
      ..color = _dark(wood, 0.45).withValues(alpha: 0.28);
    for (var i = 0; i < 5; i++) {
      final y = side * (0.14 + i * 0.18);
      final path = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(side * 0.3, y - side * 0.05, side * 0.55, y)
        ..quadraticBezierTo(side * 0.8, y + side * 0.05, side, y);
      canvas.drawPath(path, grain);
    }
    canvas.restore();

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(side * 0.14),
        Radius.circular(side * 0.06),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.04
        ..color = _dark(wood, 0.5).withValues(alpha: 0.35),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _dark(wood, 0.6).withValues(alpha: 0.7),
    );
  }

  /// Néon : cœur sombre, contour lumineux avec halo.
  void _neon(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & size;
    final body = RRect.fromRectAndRadius(
      rect.deflate(side * 0.1),
      Radius.circular(side * 0.2),
    );

    canvas.drawRRect(body, Paint()..color = const Color(0xFF0B1020));
    canvas.drawRRect(body, Paint()..color = color.withValues(alpha: 0.28));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.12
        ..color = color.withValues(alpha: 0.8)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.10),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.07
        ..color = _light(color, 0.25),
    );
    canvas.drawLine(
      Offset(side * 0.28, side * 0.26),
      Offset(side * 0.5, side * 0.26),
      Paint()
        ..color = const Color(0x99FFFFFF)
        ..strokeWidth = side * 0.05
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TilePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.skin != skin;
}
