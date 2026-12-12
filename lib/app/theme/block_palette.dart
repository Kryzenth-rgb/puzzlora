import 'dart:ui';

/// Motif discret ajouté à chaque couleur (accessibilité daltonisme, GDD 2.2).
enum TilePattern { plain, dots, stripes, diamond }

class TileStyle {
  const TileStyle(this.color, this.pattern);

  final Color color;
  final TilePattern pattern;
}

/// Palette des pièces de Block Puzzle : teintes douces dérivées de la
/// palette Puzzlora, chacune avec son motif.
abstract final class BlockPalette {
  static const Color emptyCell = Color(0xFF202B45);
  static const Color boardBackground = Color(0xFF11182B);

  static const Map<String, TileStyle> _styles = {
    'dot': TileStyle(Color(0xFFFFD6A5), TilePattern.plain),
    'h2': TileStyle(Color(0xFFFFC857), TilePattern.stripes),
    'v2': TileStyle(Color(0xFFFFE08A), TilePattern.stripes),
    'h3': TileStyle(Color(0xFFFF856F), TilePattern.dots),
    'v3': TileStyle(Color(0xFFFFA69A), TilePattern.dots),
    'h4': TileStyle(Color(0xFF7957F5), TilePattern.stripes),
    'v4': TileStyle(Color(0xFFA78BFA), TilePattern.dots),
    'h5': TileStyle(Color(0xFFC4B5FD), TilePattern.stripes),
    'v5': TileStyle(Color(0xFF40C8E8), TilePattern.dots),
    'square2': TileStyle(Color(0xFF62D6A2), TilePattern.diamond),
    'square3': TileStyle(Color(0xFF9BE7C4), TilePattern.diamond),
    'corner_tl': TileStyle(Color(0xFFF472B6), TilePattern.diamond),
    'corner_tr': TileStyle(Color(0xFFF9A8D4), TilePattern.diamond),
    'corner_bl': TileStyle(Color(0xFF60A5FA), TilePattern.diamond),
    'corner_br': TileStyle(Color(0xFF93C5FD), TilePattern.diamond),
    'rect2x3': TileStyle(Color(0xFF2DD4BF), TilePattern.plain),
    'rect3x2': TileStyle(Color(0xFF99F6E4), TilePattern.plain),
    'bigl_tl': TileStyle(Color(0xFFFDBA74), TilePattern.plain),
    'bigl_tr': TileStyle(Color(0xFFFCD34D), TilePattern.plain),
    'bigl_bl': TileStyle(Color(0xFFA3E635), TilePattern.plain),
    'bigl_br': TileStyle(Color(0xFFD9F99D), TilePattern.plain),
  };

  static TileStyle styleFor(String pieceId) =>
      _styles[pieceId] ?? const TileStyle(Color(0xFFF7F8FC), TilePattern.plain);

  static Iterable<String> get ids => _styles.keys;
}
