import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/storage/memory_save_gateway.dart';
import 'core/storage/save_controller.dart';
import 'core/storage/save_gateway.dart';
import 'core/storage/save_storage.dart';
import 'features/games/block_puzzle/block_skin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  // Sur le web, pas de dossier système : la sauvegarde reste en mémoire.
  final SaveGateway gateway;
  if (kIsWeb) {
    gateway = MemorySaveGateway();
  } else {
    final directory = await getApplicationSupportDirectory();
    gateway = SaveStorage(directory);
  }
  final result = await gateway.load();

  runApp(
    ProviderScope(
      overrides: [
        saveGatewayProvider.overrideWithValue(gateway),
        initialLoadProvider.overrideWithValue(result),
        blockSkinProvider.overrideWith(
          (ref) => BlockSkin.fromId(result.data.blockSkin),
        ),
      ],
      child: const PuzzloraApp(),
    ),
  );
}
