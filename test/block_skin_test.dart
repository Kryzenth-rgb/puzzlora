import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/theme/app_theme.dart';
import 'package:puzzlora/app/theme/block_palette.dart';
import 'package:puzzlora/core/storage/memory_save_gateway.dart';
import 'package:puzzlora/core/storage/save_controller.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/data/models/save_data.dart';
import 'package:puzzlora/features/games/block_puzzle/block_skin.dart';
import 'package:puzzlora/features/games/block_puzzle/block_style_screen.dart';
import 'package:puzzlora/features/games/block_puzzle/widgets/block_tile.dart';

void main() {
  test('Il y a six styles, aux identifiants uniques', () {
    final ids = BlockSkin.values.map((skin) => skin.id).toSet();
    expect(BlockSkin.values.length, 6);
    expect(ids.length, 6);
  });

  test('Le style Classique est celui par défaut', () {
    expect(SaveData.defaults().blockSkin, 'classic');
    expect(BlockSkin.fromId(SaveData.defaults().blockSkin), BlockSkin.classic);
  });

  test('Un identifiant inconnu ou absent donne le style Classique', () {
    expect(BlockSkin.fromId('inconnu'), BlockSkin.classic);
    expect(BlockSkin.fromId(null), BlockSkin.classic);
    expect(BlockSkin.fromId(''), BlockSkin.classic);
  });

  test('Chaque style se retrouve à partir de son identifiant', () {
    for (final skin in BlockSkin.values) {
      expect(BlockSkin.fromId(skin.id), skin);
    }
  });

  test('Le style choisi survit à l\'écriture puis à la lecture', () {
    final saved = SaveData.defaults().copyWith(blockSkin: 'biscuit');

    final restored = SaveData.fromJson(saved.toJson());

    expect(restored.blockSkin, 'biscuit');
  });

  test('Un style invalide dans la sauvegarde est ignoré', () {
    expect(SaveData.fromJson({'blockSkin': 5}).blockSkin, 'classic');
    expect(SaveData.fromJson({'blockSkin': ''}).blockSkin, 'classic');
  });

  test('Une ancienne sauvegarde sans style reste lisible', () {
    final data = SaveData.fromJson({'nickname': 'Léa', 'blockBestScore': 90});

    expect(data.blockSkin, 'classic');
    expect(data.blockBestScore, 90);
    expect(data.nickname, 'Léa');
  });

  testWidgets('Chaque style dessine toutes les couleurs sans erreur',
      (tester) async {
    tester.view.physicalSize = const Size(1500, 1500);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final colors = {
      for (final id in BlockPalette.ids) BlockPalette.styleFor(id).color,
    };

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Wrap(
              children: [
                for (final skin in BlockSkin.values)
                  for (final color in colors)
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: BlockTile(
                        style: TileStyle(color, TilePattern.plain),
                        skin: skin,
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.byType(BlockTile),
      findsNWidgets(BlockSkin.values.length * colors.length),
    );
  });

  testWidgets('Toucher un style le choisit et l\'enregistre', (tester) async {
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final data = SaveData.defaults();
    final gateway = MemorySaveGateway(data);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGatewayProvider.overrideWithValue(gateway),
          initialLoadProvider.overrideWithValue(
            LoadResult(data, SaveLoadStatus.fresh),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const BlockStyleScreen(),
        ),
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(BlockStyleScreen)),
    );
    expect(container.read(blockSkinProvider), BlockSkin.classic);
    for (final skin in BlockSkin.values) {
      expect(find.byKey(ValueKey('skin-${skin.id}')), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('skin-jelly')));
    await tester.pumpAndSettle();

    expect(container.read(blockSkinProvider), BlockSkin.jelly);
    final saved = await gateway.load();
    expect(saved.data.blockSkin, 'jelly');
  });
}
