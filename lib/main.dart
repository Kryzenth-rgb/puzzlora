import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app/theme/app_dimensions.dart';
import 'app/theme/app_theme.dart';
import 'core/storage/save_gateway.dart';
import 'core/storage/save_storage.dart';
import 'data/models/save_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final directory = await getApplicationSupportDirectory();
  final gateway = SaveStorage(directory);
  final result = await gateway.load();
  runApp(PuzzloraApp(gateway: gateway, initial: result));
}

class PuzzloraApp extends StatelessWidget {
  const PuzzloraApp({
    super.key,
    required this.gateway,
    required this.initial,
  });

  final SaveGateway gateway;
  final LoadResult initial;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puzzlora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: StartScreen(gateway: gateway, initial: initial),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({
    super.key,
    required this.gateway,
    required this.initial,
  });

  final SaveGateway gateway;
  final LoadResult initial;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late SaveData _data;

  @override
  void initState() {
    super.initState();
    _data = widget.initial.data;
  }

  String get _statusLabel {
    switch (widget.initial.status) {
      case SaveLoadStatus.fresh:
        return 'Sauvegarde : nouvelle partie';
      case SaveLoadStatus.loaded:
        return 'Sauvegarde : données chargées';
      case SaveLoadStatus.restoredFromBackup:
        return 'Sauvegarde : restaurée depuis la copie de secours';
      case SaveLoadStatus.resetCorrupt:
        return 'Sauvegarde : fichier illisible, remise à zéro';
    }
  }

  Future<void> _touch() async {
    final next = _data
        .copyWith(debugTouches: _data.debugTouches + 1)
        .withActivity(DateTime.now());
    setState(() => _data = next);
    try {
      await widget.gateway.save(next);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sauvegarde impossible')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Puzzlora', style: textTheme.headlineLarge),
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  'Cinq univers. Une infinité de défis.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                FilledButton(
                  onPressed: _touch,
                  child: const Text('Toucher'),
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(
                  'Touches : ${_data.debugTouches}',
                  style: textTheme.titleLarge?.copyWith(
                    color: colors.secondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  _statusLabel,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
