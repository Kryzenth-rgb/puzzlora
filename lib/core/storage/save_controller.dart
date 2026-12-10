import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/save_data.dart';
import 'save_gateway.dart';

/// Sauvegarde utilisée par l'application (fournie au démarrage).
final saveGatewayProvider = Provider<SaveGateway>(
  (ref) => throw UnimplementedError('saveGatewayProvider doit être fourni.'),
);

/// Résultat du chargement initial (fourni au démarrage).
final initialLoadProvider = Provider<LoadResult>(
  (ref) => throw UnimplementedError('initialLoadProvider doit être fourni.'),
);

/// Données du joueur, partagées par tous les écrans.
final saveControllerProvider =
    NotifierProvider<SaveController, SaveData>(SaveController.new);

class SaveController extends Notifier<SaveData> {
  @override
  SaveData build() => ref.read(initialLoadProvider).data;

  /// Applique un changement, le sauvegarde, et indique si la sauvegarde a
  /// réussi. En cas d'échec, le jeu continue avec la donnée en mémoire.
  Future<bool> update(SaveData Function(SaveData current) change) async {
    final next = change(state).withActivity(DateTime.now());
    state = next;
    try {
      await ref.read(saveGatewayProvider).save(next);
      return true;
    } catch (_) {
      return false;
    }
  }
}
