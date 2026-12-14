import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/theme/app_theme.dart';
import 'package:puzzlora/features/games/block_puzzle/block_puzzle_controller.dart';
import 'package:puzzlora/features/games/block_puzzle/block_puzzle_screen.dart';

Future<void> pumpGame(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const BlockPuzzleScreen(),
      ),
    ),
  );
  await tester.pump();
}

ProviderContainer makeContainer() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.listen(blockPuzzleProvider, (_, __) {});
  container.listen(tilePieceIdsProvider, (_, __) {});
  return container;
}

void main() {
  testWidgets('Glisser une pièce sur le plateau la pose et fait monter le score',
      (tester) async {
    await pumpGame(tester);
    expect(find.text('Score 0'), findsOneWidget);

    final from = tester.getCenter(find.byKey(const ValueKey('slot-0')));
    final to = tester.getCenter(find.byKey(const ValueKey('cell-4-4')));
    await tester.dragFrom(from, to - from);
    await tester.pump();

    expect(find.text('Score 0'), findsNothing);
  });

  testWidgets('Lâcher une pièce hors du plateau ne la pose pas',
      (tester) async {
    await pumpGame(tester);

    final from = tester.getCenter(find.byKey(const ValueKey('slot-0')));
    await tester.dragFrom(from, const Offset(200, 10) - from);
    await tester.pump();

    expect(find.text('Score 0'), findsOneWidget);
  });

  test('Chaque pièce posée garde l\'identifiant de sa forme', () {
    final container = makeContainer();
    final piece = container.read(blockPuzzleProvider).tray[0]!;

    final placed =
        container.read(blockPuzzleProvider.notifier).tryPlace(0, 0, 0);

    expect(placed, isTrue);
    final ids = container.read(tilePieceIdsProvider);
    expect(ids.length, piece.cellCount);
    expect(ids.values.toSet(), {piece.id});
  });

  test('Un coup invalide ne change ni le score ni les couleurs', () {
    final container = makeContainer();
    final controller = container.read(blockPuzzleProvider.notifier);

    expect(controller.tryPlace(5, 0, 0), isFalse);
    expect(controller.tryPlace(0, 9, 9), isFalse);
    expect(container.read(blockPuzzleProvider).score, 0);
    expect(container.read(tilePieceIdsProvider), isEmpty);
  });

  test('Les couleurs suivent exactement les cases occupées, toute la partie',
      () {
    final container = makeContainer();
    final controller = container.read(blockPuzzleProvider.notifier);
    var moves = 0;

    while (moves < 400) {
      if (container.read(blockPuzzleProvider).isOver) break;
      var played = false;
      for (var slot = 0; slot < 3 && !played; slot++) {
        for (var r = 0; r < 8 && !played; r++) {
          for (var c = 0; c < 8 && !played; c++) {
            played = controller.tryPlace(slot, r, c);
          }
        }
      }
      expect(played, isTrue);
      moves++;

      final after = container.read(blockPuzzleProvider);
      final colored = container.read(tilePieceIdsProvider).keys.toSet();
      final occupied = <int>{
        for (var r = 0; r < 8; r++)
          for (var c = 0; c < 8; c++)
            if (after.board.isOccupied(r, c)) r * 8 + c,
      };
      expect(colored, occupied, reason: 'après le coup $moves');
    }
    expect(moves, greaterThan(0));
  });

  test('Recommencer efface les couleurs et remet le score à zéro', () {
    final container = makeContainer();
    final controller = container.read(blockPuzzleProvider.notifier);
    controller.tryPlace(0, 0, 0);
    expect(container.read(tilePieceIdsProvider), isNotEmpty);

    controller.restart();

    expect(container.read(tilePieceIdsProvider), isEmpty);
    expect(container.read(blockPuzzleProvider).score, 0);
  });
}
