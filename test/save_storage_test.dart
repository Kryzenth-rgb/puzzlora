import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/core/storage/save_migrator.dart';
import 'package:puzzlora/core/storage/save_storage.dart';
import 'package:puzzlora/data/models/save_data.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('puzzlora_save_');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  File file(String name) => File('${dir.path}/$name');

  SaveData sample(int touches) => SaveData.defaults()
      .copyWith(nickname: 'Test', shards: 30, debugTouches: touches);

  test('Premier lancement : aucune sauvegarde, valeurs par défaut', () async {
    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.fresh);
    expect(result.data.toJson(), SaveData.defaults().toJson());
  });

  test('Fermeture puis réouverture : les données sont restaurées', () async {
    await SaveStorage(dir).save(sample(5));

    // Nouvelle instance : comme après la fermeture de l'application.
    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.loaded);
    expect(result.data.nickname, 'Test');
    expect(result.data.shards, 30);
    expect(result.data.debugTouches, 5);
  });

  test('Écriture interrompue (fichier temporaire abandonné) : '
      'la dernière sauvegarde valide est conservée', () async {
    await SaveStorage(dir).save(sample(3));
    await file('save.json.tmp')
        .writeAsString('{"version":1,"data":{"debugTouches":999');

    final result = await SaveStorage(dir).load();
    expect(result.status, SaveLoadStatus.loaded);
    expect(result.data.debugTouches, 3);

    // Une nouvelle sauvegarde reprend normalement.
    await SaveStorage(dir).save(sample(4));
    final after = await SaveStorage(dir).load();
    expect(after.data.debugTouches, 4);
  });

  test('Fichier principal tronqué : restauration depuis la copie de secours',
      () async {
    final storage = SaveStorage(dir);
    await storage.save(sample(1));
    await storage.save(sample(2));
    await file('save.json').writeAsString('{"version":1,"da');

    final result = await SaveStorage(dir).load();
    expect(result.status, SaveLoadStatus.restoredFromBackup);
    expect(result.data.debugTouches, 1);
    expect(await file('save.corrupt.json').exists(), isTrue);

    final again = await SaveStorage(dir).load();
    expect(again.status, SaveLoadStatus.loaded);
    expect(again.data.debugTouches, 1);
  });

  test('Fichier principal supprimé : restauration depuis la copie de secours',
      () async {
    final storage = SaveStorage(dir);
    await storage.save(sample(1));
    await storage.save(sample(2));
    await file('save.json').delete();

    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.restoredFromBackup);
    expect(result.data.debugTouches, 1);
  });

  test('Fichier vide sans copie de secours : valeurs par défaut, '
      'fichier conservé à part', () async {
    await file('save.json').writeAsString('');

    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.resetCorrupt);
    expect(result.data.toJson(), SaveData.defaults().toJson());
    expect(await file('save.corrupt.json').exists(), isTrue);
  });

  test('Fichier principal et copie de secours illisibles : '
      'valeurs par défaut, sans plantage', () async {
    await file('save.json').writeAsString('pas du json');
    await file('save.json.bak').writeAsString('{"autre":true}');

    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.resetCorrupt);
    expect(result.data.toJson(), SaveData.defaults().toJson());
  });

  test('Version plus récente que l\'application : refusée proprement',
      () async {
    await file('save.json')
        .writeAsString(jsonEncode({'version': 99, 'data': {}}));

    final result = await SaveStorage(dir).load();

    expect(result.status, SaveLoadStatus.resetCorrupt);
    expect(await file('save.corrupt.json').exists(), isTrue);
  });

  test('Migrations : une ancienne sauvegarde passe par chaque étape',
      () async {
    final storage = SaveStorage(
      dir,
      migrator: SaveMigrator(
        currentVersion: 3,
        migrations: {
          1: (d) => {...d, 'shards': 5},
          2: (d) => {...d, 'nickname': 'Migre'},
        },
      ),
    );
    await file('save.json')
        .writeAsString(jsonEncode({'version': 1, 'data': {'level': 2}}));

    final result = await storage.load();

    expect(result.status, SaveLoadStatus.loaded);
    expect(result.data.level, 2);
    expect(result.data.shards, 5);
    expect(result.data.nickname, 'Migre');
  });

  test('Migration impossible (étape manquante) : pas de plantage', () async {
    final storage = SaveStorage(
      dir,
      migrator: const SaveMigrator(currentVersion: 2),
    );
    await file('save.json')
        .writeAsString(jsonEncode({'version': 1, 'data': {'level': 2}}));

    final result = await storage.load();

    expect(result.status, SaveLoadStatus.resetCorrupt);
  });

  test('Sauvegardes rapides en rafale : la dernière l\'emporte', () async {
    final storage = SaveStorage(dir);

    await Future.wait(
      List.generate(20, (i) => storage.save(sample(i))),
    );

    final result = await SaveStorage(dir).load();
    expect(result.status, SaveLoadStatus.loaded);
    expect(result.data.debugTouches, 19);
  });
}
