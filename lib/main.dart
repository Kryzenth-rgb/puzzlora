import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/storage/save_controller.dart';
import 'core/storage/save_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final directory = await getApplicationSupportDirectory();
  final gateway = SaveStorage(directory);
  final result = await gateway.load();

  runApp(
    ProviderScope(
      overrides: [
        saveGatewayProvider.overrideWithValue(gateway),
        initialLoadProvider.overrideWithValue(result),
      ],
      child: const PuzzloraApp(),
    ),
  );
}
