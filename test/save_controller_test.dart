import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/core/storage/memory_save_gateway.dart';
import 'package:puzzlora/core/storage/save_controller.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/core/storage/save_storage.dart';
import 'package:puzzlora/data/models/save_data.dart';

class _FailingGateway implements SaveGateway {
  @override
  Future<LoadResult> load() async =>
      LoadResult(SaveData.defaults(), SaveLoadStatus.fresh);

  @override
  Future<void> save(SaveData data) async {
    throw const FileSystemException('disque plein');
  }
}

ProviderContainer makeContainer(SaveGateway gateway, SaveData initial) {
  final container = ProviderContainer(
    overrides: [
      saveGatewayProvider.overrideWithValue(gateway),
      initialLoadProvider.overrideWithValue(
        LoadResult(initial, SaveLoadStatus.loaded),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Par défaut, tous les réglages sont activés', () {
    final container = makeContainer(MemorySaveGateway(), SaveData.defaults());
    final data = container.read(saveControllerProvider);

    expect(data.soundEnabled, isTrue);
    expect(data.musicEnabled, isTrue);
    expect(data.vibrationEnabled, isTrue);
    expect(data.animationsEnabled, isTrue);
  });

  test('Un changement est appliqué, sauvegardé et daté', () async {
    final gateway = MemorySaveGateway();
    final container = makeContainer(gateway, SaveData.defaults());

    final saved = await container
        .read(saveControllerProvider.notifier)
        .update((d) => d.copyWith(soundEnabled: false));

    expect(saved, isTrue);
    expect(container.read(saveControllerProvider).soundEnabled, isFalse);
    final stored = await gateway.load();
    expect(stored.data.soundEnabled, isFalse);
    expect(stored.data.lastActivity, isNotNull);
  });

  test('Les réglages survivent à la fermeture (vrai fichier)', () async {
    final dir = await Directory.systemTemp.createTemp('puzzlora_ctrl_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    final first = makeContainer(SaveStorage(dir), SaveData.defaults());
    final saved = await first
        .read(saveControllerProvider.notifier)
        .update(
          (d) => d.copyWith(musicEnabled: false, vibrationEnabled: false),
        );
    expect(saved, isTrue);

    // Nouvelle instance : comme après la fermeture de l'application.
    final reopened = await SaveStorage(dir).load();
    expect(reopened.status, SaveLoadStatus.loaded);
    final second = makeContainer(SaveStorage(dir), reopened.data);
    final data = second.read(saveControllerProvider);

    expect(data.musicEnabled, isFalse);
    expect(data.vibrationEnabled, isFalse);
    expect(data.soundEnabled, isTrue);
    expect(data.animationsEnabled, isTrue);
  });

  test('Une ancienne sauvegarde sans réglages reste lisible', () {
    final data = SaveData.fromJson({'nickname': 'Léa', 'shards': 12});

    expect(data.nickname, 'Léa');
    expect(data.shards, 12);
    expect(data.soundEnabled, isTrue);
    expect(data.musicEnabled, isTrue);
  });

  test('Un échec d\'écriture est signalé mais le jeu continue', () async {
    final container = makeContainer(_FailingGateway(), SaveData.defaults());

    final saved = await container
        .read(saveControllerProvider.notifier)
        .update((d) => d.copyWith(musicEnabled: false));

    expect(saved, isFalse);
    expect(container.read(saveControllerProvider).musicEnabled, isFalse);
  });
}
