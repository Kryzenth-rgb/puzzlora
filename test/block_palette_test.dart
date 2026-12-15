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

final _familyId = RegExp(r'^[ljtsz]\d$');

Iterable<String> _familyIds(String letter) => BlockPalette.ids
    .where((id) => _familyId.hasMatch(id) && id.startsWith(letter));

void main() {
  test('Chacune des 37 pièces a son style', () {
    for (final piece in BlockPieceCatalog.all) {
      expect(BlockPalette.ids, contains(piece.id));
    }
    expect(BlockPieceCatalog.all.length, 37);
    expect(BlockPalette.ids.length, 37);
  });

  test('Les 21 pièces d\'origine ont chacune une couleur différente', () {
    final base = BlockPalette.ids.where((id) => !_familyId.hasMatch(id));
    final colors = {for (final id in base) BlockPalette.styleFor(id).color};
    expect(base.length, 21);
    expect(colors.length, 21);
  });

  test('Les orientations d\'une même famille gardent le même style', () {
    const counts = {'l': 4, 'j': 4, 't': 4, 's': 2, 'z': 2};
    counts.forEach((letter, count) {
      final ids = _familyIds(letter).toList();
      expect(ids.length, count, reason: letter);
      final styles = ids.map(BlockPalette.styleFor).toList();
      expect(styles.map((s) => s.color).toSet().length, 1, reason: letter);
      expect(styles.map((s) => s.pattern).toSet().length, 1, reason: letter);
    });
  });

  test('Les cinq familles ont des couleurs différentes entre elles et des '
      '21 autres pièces', () {
    final family = {
      for (final letter in ['l', 'j', 't', 's', 'z'])
        BlockPalette.styleFor('${letter}1').color,
    };
    final base = {
      for (final id in BlockPalette.ids.where((id) => !_familyId.hasMatch(id)))
        BlockPalette.styleFor(id).color,
    };
    expect(family.length, 5);
    expect(family.intersection(base), isEmpty);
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
