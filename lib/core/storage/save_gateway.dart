import '../../data/models/save_data.dart';

/// Résultat du chargement : indique d'où viennent les données.
enum SaveLoadStatus { fresh, loaded, restoredFromBackup, resetCorrupt }

class LoadResult {
  const LoadResult(this.data, this.status);

  final SaveData data;
  final SaveLoadStatus status;
}

/// Contrat commun : sauvegarde réelle sur fichier, ou en mémoire pour les tests.
abstract interface class SaveGateway {
  Future<LoadResult> load();
  Future<void> save(SaveData data);
}
