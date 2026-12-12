import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/theme/block_palette.dart';
import 'package:puzzlora_rules/puzzlora_rules.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Chacune des 21 pièces a sa couleur', () {
    for (final piece in BlockPieceCatalog.all) {
      expect(BlockPalette.ids, contains(piece.id));
    }
    expect(BlockPalette.ids.length, 21);
  });

  test('Les 21 couleurs sont toutes différentes', () {
    final colors = {
      for (final id in BlockPalette.ids)
        BlockPalette.styleFor(id).color.value,
    };
    expect(colors.length, 21);
  });

  test('Chaque couleur se détache du fond du plateau', () {
    for (final id in BlockPalette.ids) {
      expect(
        _contrast(
          BlockPalette.styleFor(id).color,
          BlockPalette.boardBackground,
        ),
        greaterThanOrEqualTo(3),
        reason: id,
      );
    }
  });
}
