import '../../data/models/save_data.dart';
import 'save_gateway.dart';

/// Sauvegarde en mémoire, utilisée par les tests d'écrans.
class MemorySaveGateway implements SaveGateway {
  MemorySaveGateway([SaveData? initial]) : _data = initial;

  SaveData? _data;

  @override
  Future<LoadResult> load() async {
    final data = _data;
    if (data == null) {
      return LoadResult(SaveData.defaults(), SaveLoadStatus.fresh);
    }
    return LoadResult(data, SaveLoadStatus.loaded);
  }

  @override
  Future<void> save(SaveData data) async {
    _data = data;
  }
}
