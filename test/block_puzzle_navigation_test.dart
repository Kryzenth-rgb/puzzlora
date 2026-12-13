import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/app.dart';
import 'package:puzzlora/core/storage/memory_save_gateway.dart';
import 'package:puzzlora/core/storage/save_controller.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/data/models/save_data.dart';

void main() {
  testWidgets('Depuis l\'onglet Jeux, la page de Block Puzzle s\'ouvre',
      (tester) async {
    tester.view.physicalSize = const Size(3000, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Animations désactivées : l'accueil animé ne bloque plus le test.
    final data = SaveData.defaults().copyWith(animationsEnabled: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGatewayProvider.overrideWithValue(MemorySaveGateway(data)),
          initialLoadProvider.overrideWithValue(
            LoadResult(data, SaveLoadStatus.fresh),
          ),
        ],
        child: const PuzzloraApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Jeux'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Block Puzzle'));
    await tester.pumpAndSettle();

    expect(find.text('Jouer'), findsOneWidget);
    expect(find.text('Style'), findsOneWidget);
  });
}
