import 'dart:convert';
import 'dart:io';

import '../../data/models/save_data.dart';
import 'save_gateway.dart';
import 'save_migrator.dart';

/// Sauvegarde locale sécurisée.
///
/// Écriture : fichier temporaire, copie de secours du fichier valide,
/// puis renommage. Lecture : fichier principal, sinon copie de secours,
/// sinon valeurs par défaut. Un fichier illisible est conservé à part
/// (save.corrupt.json) au lieu d'être détruit.
class SaveStorage implements SaveGateway {
  SaveStorage(
    this.directory, {
    this.migrator = const SaveMigrator(currentVersion: kSaveVersion),
  });

  final Directory directory;
  final SaveMigrator migrator;

  Future<void> _queue = Future<void>.value();

  File get _mainFile => _file('save.json');
  File get _backupFile => _file('save.json.bak');
  File get _tempFile => _file('save.json.tmp');
  File get _corruptFile => _file('save.corrupt.json');

  File _file(String name) =>
      File('${directory.path}${Platform.pathSeparator}$name');

  @override
  Future<LoadResult> load() async {
    final main = await _tryRead(_mainFile);
    if (main != null) return LoadResult(main, SaveLoadStatus.loaded);

    final mainExisted = await _mainFile.exists();
    final backup = await _tryRead(_backupFile);

    if (backup != null) {
      if (mainExisted) await _keepCorruptCopy();
      await save(backup);
      return LoadResult(backup, SaveLoadStatus.restoredFromBackup);
    }

    if (mainExisted || await _backupFile.exists()) {
      if (mainExisted) await _keepCorruptCopy();
      return LoadResult(SaveData.defaults(), SaveLoadStatus.resetCorrupt);
    }

    return LoadResult(SaveData.defaults(), SaveLoadStatus.fresh);
  }

  /// Les sauvegardes sont mises en file : jamais deux écritures en même temps.
  @override
  Future<void> save(SaveData data) {
    final next = _queue.then((_) => _write(data));
    _queue = next.catchError((Object _) {});
    return next;
  }

  Future<void> _write(SaveData data) async {
    await directory.create(recursive: true);
    final payload = jsonEncode({
      'version': migrator.currentVersion,
      'data': data.toJson(),
    });
    await _tempFile.writeAsString(payload, flush: true);
    // La copie de secours n'est remplacée que par un fichier valide.
    if (await _tryRead(_mainFile) != null) {
      await _mainFile.copy(_backupFile.path);
    }
    await _tempFile.rename(_mainFile.path);
  }

  Future<void> _keepCorruptCopy() async {
    try {
      await _mainFile.copy(_corruptFile.path);
    } catch (_) {
      // Conserver la copie est un bonus : son échec ne doit rien bloquer.
    }
  }

  Future<SaveData?> _tryRead(File file) async {
    try {
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final version = decoded['version'];
      final data = decoded['data'];
      if (version is! int || data is! Map<String, dynamic>) return null;
      final migrated = migrator.migrate(version, data);
      if (migrated == null) return null;
      return SaveData.fromJson(migrated);
    } catch (_) {
      return null;
    }
  }
}
