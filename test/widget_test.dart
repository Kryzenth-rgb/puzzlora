import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/app.dart';
import 'package:puzzlora/core/storage/memory_save_gateway.dart';
import 'package:puzzlora/core/storage/save_controller.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/data/models/save_data.dart';

Future<MemorySaveGateway> pumpApp(
  WidgetTester tester, {
  SaveData? initial,
  SaveLoadStatus status = SaveLoadStatus.loaded,
}) async {
  tester.view.physicalSize = const Size(3000, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final data = initial ?? SaveData.defaults();
  final gateway = MemorySaveGateway(data);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        saveGatewayProvider.overrideWithValue(gateway),
        initialLoadProvider.overrideWithValue(LoadResult(data, status)),
      ],
      child: const PuzzloraApp(),
    ),
  );
  await tester.pumpAndSettle();
  return gateway;
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Nouvelle partie : niveau 1, 0 XP, 0 Éclats', (tester) async {
    await pumpApp(tester, status: SaveLoadStatus.fresh);

    expect(find.text('Niveau 1'), findsOneWidget);
    expect(find.text('0 / 100 XP'), findsOneWidget);
    expect(find.text('Bienvenue, Joueur'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('L\'accueil affiche les données sauvegardées', (tester) async {
    await pumpApp(
      tester,
      initial: SaveData.defaults()
          .copyWith(nickname: 'Léa', experience: 120, shards: 42),
    );

    expect(find.text('Léa'), findsOneWidget);
    expect(find.text('Bienvenue, Léa'), findsOneWidget);
    expect(find.text('Niveau 2'), findsOneWidget);
    expect(find.text('120 / 250 XP'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('Une sauvegarde restaurée est signalée au joueur',
      (tester) async {
    await pumpApp(tester, status: SaveLoadStatus.restoredFromBackup);

    expect(find.textContaining('copie de secours'), findsOneWidget);
  });

  testWidgets('Une sauvegarde chargée normalement n\'affiche aucun avertissement',
      (tester) async {
    await pumpApp(tester);

    expect(find.textContaining('copie de secours'), findsNothing);
    expect(find.textContaining('illisible'), findsNothing);
  });

  testWidgets('La barre propose les cinq destinations', (tester) async {
    await pumpApp(tester);

    for (final label in [
      'Accueil',
      'Jeux',
      'Défis',
      'Collection',
      'Boutique',
    ]) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('L\'onglet Jeux affiche les cinq jeux, Block Puzzle jouable',
      (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Jeux');

    for (final name in [
      'Block Puzzle',
      'Sort Puzzle',
      'Organization Puzzle',
      'One Line Puzzle',
      'Merge Puzzle',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Bientôt'), findsNWidgets(4));
    expect(find.text('Jouer'), findsOneWidget);
  });

  testWidgets('Les onglets Défis, Collection et Boutique répondent',
      (tester) async {
    await pumpApp(tester);

    await openTab(tester, 'Défis');
    expect(
      find.text('Les défis du jour et de la semaine arrivent bientôt.'),
      findsOneWidget,
    );

    await openTab(tester, 'Collection');
    expect(
      find.text('Vos thèmes, apparences et succès apparaîtront ici.'),
      findsOneWidget,
    );

    await openTab(tester, 'Boutique');
    expect(find.text('La boutique arrive bientôt.'), findsOneWidget);

    await openTab(tester, 'Accueil');
    expect(find.text('Niveau 1'), findsOneWidget);
  });

  testWidgets('Les paramètres s\'ouvrent depuis l\'accueil, tout est activé',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    final switches = tester
        .widgetList<SwitchListTile>(find.byType(SwitchListTile))
        .toList();
    expect(switches.length, 4);
    expect(switches.every((tile) => tile.value), isTrue);
  });

  testWidgets('Désactiver la musique est enregistré dans la sauvegarde',
      (tester) async {
    final gateway = await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Musique'));
    await tester.pumpAndSettle();

    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Musique'),
    );
    expect(tile.value, isFalse);

    final saved = await gateway.load();
    expect(saved.data.musicEnabled, isFalse);
    expect(saved.data.soundEnabled, isTrue);
  });
}
