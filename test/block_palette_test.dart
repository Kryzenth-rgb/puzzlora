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
  test('Chacune des 37 pièces a son style', () {
    for (final piece in BlockPieceCatalog.all) {
      expect(BlockPalette.ids, contains(piece.id));
    }
    expect(BlockPieceCatalog.all.length, 37);
    expect(BlockPalette.ids.length, 37);
  });

  test('La palette compte huit couleurs vives, toutes utilisées', () {
    final colors = {
      for (final id in BlockPalette.ids) BlockPalette.styleFor(id).color,
    };
    expect(colors.length, 8);
  });

  test('Toutes les orientations d\'une même forme ont le même style', () {
    const groups = {
      'barre de 2': ['h2', 'v2'],
      'barre de 3': ['h3', 'v3'],
      'barre de 4': ['h4', 'v4'],
      'barre de 5': ['h5', 'v5'],
      'rectangle': ['rect2x3', 'rect3x2'],
      'petit coin': ['corner_tl', 'corner_tr', 'corner_bl', 'corner_br'],
      'grand coin': ['bigl_tl', 'bigl_tr', 'bigl_bl', 'bigl_br'],
      'L': ['l1', 'l2', 'l3', 'l4'],
      'J': ['j1', 'j2', 'j3', 'j4'],
      'T': ['t1', 't2', 't3', 't4'],
      'S': ['s1', 's2'],
      'Z': ['z1', 'z2'],
    };
    groups.forEach((name, ids) {
      final styles = ids.map(BlockPalette.styleFor).toList();
      expect(styles.map((s) => s.color).toSet().length, 1, reason: name);
      expect(styles.map((s) => s.pattern).toSet().length, 1, reason: name);
    });
  });

  test('Les cinq formes à quatre cases ont cinq couleurs différentes', () {
    final colors = {
      for (final id in ['l1', 'j1', 't1', 's1', 'z1'])
        BlockPalette.styleFor(id).color,
    };
    expect(colors.length, 5);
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

  test('Une pièce inconnue reçoit un style neutre', () {
    expect(BlockPalette.styleFor('inconnue').color, const Color(0xFFF7F8FC));
  });
}
