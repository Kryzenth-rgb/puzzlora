import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/theme/app_theme.dart';
import 'package:puzzlora/features/games/block_puzzle/block_puzzle_screen.dart';

void main() {
  testWidgets('Une partie démarre à 0 point', (tester) async {
    tester.view.physicalSize = const Size(3000, 4200);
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

    expect(find.text('Score 0'), findsOneWidget);
    expect(find.text('Block Puzzle'), findsOneWidget);
  });

  testWidgets('Choisir une pièce puis la poser fait monter le score',
      (tester) async {
    tester.view.physicalSize = const Size(3000, 4200);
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

    // Sur un plateau vide, poser en (0, 0) est toujours possible.
    await tester.tap(find.byKey(const ValueKey('slot-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cell-0-0')));
    await tester.pump();

    expect(find.text('Score 0'), findsNothing);
  });
}
