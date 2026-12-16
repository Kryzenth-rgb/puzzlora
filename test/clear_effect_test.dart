import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/features/games/block_puzzle/block_puzzle_controller.dart';
import 'package:puzzlora/features/games/block_puzzle/clear_effect.dart';
import 'package:puzzlora/features/games/block_puzzle/widgets/clear_effect_layer.dart';

ClearEffect makeEffect(int id, int lines, int points) => ClearEffect(
      id: id,
      cells: {for (var c = 0; c < 8; c++) c: 'h4'},
      lines: lines,
      points: points,
    );

/// Joue une partie complète avec un robot et vérifie, à chaque coup, que
/// l'animation décrit exactement ce qui a disparu. Retourne le nombre de
/// coups qui ont vidé des lignes.
int playAndCheck() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.listen(blockPuzzleProvider, (_, __) {});
  container.listen(tilePieceIdsProvider, (_, __) {});
  container.listen(clearEffectProvider, (_, __) {});
  final controller = container.read(blockPuzzleProvider.notifier);

  var clears = 0;
  var lastId = 0;
  var moves = 0;
  while (moves < 600 && !container.read(blockPuzzleProvider).isOver) {
    final before = container.read(blockPuzzleProvider);
    int? placed;
    outer:
    for (var slot = 0; slot < 3; slot++) {
      for (var r = 0; r < 8; r++) {
        for (var c = 0; c < 8; c++) {
          if (before.canPlace(slot, r, c)) {
            placed = before.tray[slot]!.cellCount;
            controller.tryPlace(slot, r, c);
            break outer;
          }
        }
      }
    }
    expect(placed, isNotNull);
    moves++;

    final after = container.read(blockPuzzleProvider);
    final removed =
        before.board.occupiedCount + placed! - after.board.occupiedCount;
    if (removed > 0) {
      clears++;
      final effect = container.read(clearEffectProvider);
      expect(effect, isNotNull, reason: 'coup $moves');
      expect(effect!.id, greaterThan(lastId), reason: 'coup $moves');
      lastId = effect.id;
      expect(effect.cells.length, removed, reason: 'coup $moves');
      expect(effect.lines, greaterThan(0), reason: 'coup $moves');
      expect(effect.points, after.score - before.score, reason: 'coup $moves');
    }
  }
  return clears;
}

void main() {
  test('Le mot d\'encouragement monte avec le nombre de lignes', () {
    expect(ClearEffect.wordForLines(1), 'Bien !');
    expect(ClearEffect.wordForLines(2), 'Super !');
    expect(ClearEffect.wordForLines(3), 'Excellent !');
    expect(ClearEffect.wordForLines(4), 'Incroyable !');
    expect(ClearEffect.wordForLines(5), 'Phénoménal !');
    expect(ClearEffect.wordForLines(9), 'Phénoménal !');
  });

  test('Le combo n\'apparaît qu\'à partir de deux lignes d\'un coup', () {
    expect(makeEffect(1, 1, 11).comboLabel, isNull);
    expect(makeEffect(1, 2, 34).comboLabel, 'Combo ×2');
    expect(makeEffect(1, 3, 69).comboLabel, 'Combo ×3');
  });

  test('Les cases de l\'animation sont exactement celles qui disparaissent',
      () {
    var total = 0;
    for (var game = 0; game < 3; game++) {
      total += playAndCheck();
    }
    expect(total, greaterThan(0));
  });

  testWidgets('L\'animation affiche le mot, le combo et les points, '
      'puis disparaît', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    Widget host(ClearEffect? effect, {bool enabled = true}) => ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 360,
                  child: ClearEffectLayer(
                    effect: effect,
                    size: 8,
                    gap: 4,
                    enabled: enabled,
                  ),
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(host(null));
    expect(find.text('Super !'), findsNothing);

    await tester.pumpWidget(host(makeEffect(1, 2, 34)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Super !'), findsOneWidget);
    expect(find.text('Combo ×2'), findsOneWidget);
    expect(find.text('+34'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('Super !'), findsNothing);

    await tester.pumpWidget(host(makeEffect(2, 3, 69)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Excellent !'), findsOneWidget);
    expect(find.text('Combo ×3'), findsOneWidget);
  });

  testWidgets('Animations désactivées : rien ne s\'affiche', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    Widget host(ClearEffect? effect) => ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 360,
                  child: ClearEffectLayer(
                    effect: effect,
                    size: 8,
                    gap: 4,
                    enabled: false,
                  ),
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(host(null));
    await tester.pumpWidget(host(makeEffect(1, 3, 69)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Excellent !'), findsNothing);
    expect(find.text('+69'), findsNothing);
  });
}
