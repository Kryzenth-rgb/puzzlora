import 'dart:ui';

/// Motif discret ajouté à certaines couleurs (accessibilité daltonisme,
/// GDD 2.2). La forme de la pièce reste l'indice principal.
enum TilePattern { plain, dots, stripes, diamond }

class TileStyle {
  const TileStyle(this.color, this.pattern);

  final Color color;
  final TilePattern pattern;
}

/// Palette des pièces de Block Puzzle : huit couleurs vives, une par
/// famille de forme. Toutes les orientations d'une forme gardent la même.
abstract final class BlockPalette {
  static const Color emptyCell = Color(0xFF202B45);
  static const Color boardBackground = Color(0xFF11182B);

  static const Color orange = Color(0xFFFF8A3D);
  static const Color red = Color(0xFFEE4B5B);
  static const Color yellow = Color(0xFFFFC83D);
  static const Color green = Color(0xFF3FCB7A);
  static const Color cyan = Color(0xFF2BC4E8);
  static const Color blue = Color(0xFF4A78F0);
  static const Color purple = Color(0xFF9B5CF6);
  static const Color pink = Color(0xFFFF6FAE);

  // Formes à quatre cases : couleur et motif propres à chaque famille.
  static const TileStyle _l = TileStyle(orange, TilePattern.dots);
  static const TileStyle _j = TileStyle(blue, TilePattern.stripes);
  static const TileStyle _t = TileStyle(purple, TilePattern.diamond);
  static const TileStyle _s = TileStyle(green, TilePattern.dots);
  static const TileStyle _z = TileStyle(red, TilePattern.stripes);

  static const Map<String, TileStyle> _styles = {
    'dot': TileStyle(yellow, TilePattern.plain),
    'h2': TileStyle(pink, TilePattern.plain),
    'v2': TileStyle(pink, TilePattern.plain),
    'h3': TileStyle(cyan, TilePattern.plain),
    'v3': TileStyle(cyan, TilePattern.plain),
    'h4': TileStyle(blue, TilePattern.plain),
    'v4': TileStyle(blue, TilePattern.plain),
    'h5': TileStyle(purple, TilePattern.plain),
    'v5': TileStyle(purple, TilePattern.plain),
    'square2': TileStyle(green, TilePattern.plain),
    'square3': TileStyle(red, TilePattern.plain),
    'corner_tl': TileStyle(orange, TilePattern.plain),
    'corner_tr': TileStyle(orange, TilePattern.plain),
    'corner_bl': TileStyle(orange, TilePattern.plain),
    'corner_br': TileStyle(orange, TilePattern.plain),
    'rect2x3': TileStyle(yellow, TilePattern.plain),
    'rect3x2': TileStyle(yellow, TilePattern.plain),
    'bigl_tl': TileStyle(purple, TilePattern.plain),
    'bigl_tr': TileStyle(purple, TilePattern.plain),
    'bigl_bl': TileStyle(purple, TilePattern.plain),
    'bigl_br': TileStyle(purple, TilePattern.plain),
    'l1': _l,
    'l2': _l,
    'l3': _l,
    'l4': _l,
    'j1': _j,
    'j2': _j,
    'j3': _j,
    'j4': _j,
    't1': _t,
    't2': _t,
    't3': _t,
    't4': _t,
    's1': _s,
    's2': _s,
    'z1': _z,
    'z2': _z,
  };

  static TileStyle styleFor(String pieceId) =>
      _styles[pieceId] ?? const TileStyle(Color(0xFFF7F8FC), TilePattern.plain);

  static Iterable<String> get ids => _styles.keys;
}
