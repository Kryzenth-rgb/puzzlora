import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_dimensions.dart';
import '../../core/storage/save_controller.dart';
import '../../data/models/save_data.dart';

/// Paramètres : les choix sont enregistrés dans la sauvegarde.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _apply(
    BuildContext context,
    WidgetRef ref,
    SaveData Function(SaveData current) change,
  ) async {
    final saved = await ref.read(saveControllerProvider.notifier).update(change);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sauvegarde impossible')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(saveControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Effets sonores'),
            value: data.soundEnabled,
            onChanged: (value) =>
                _apply(context, ref, (d) => d.copyWith(soundEnabled: value)),
          ),
          SwitchListTile(
            title: const Text('Musique'),
            value: data.musicEnabled,
            onChanged: (value) =>
                _apply(context, ref, (d) => d.copyWith(musicEnabled: value)),
          ),
          SwitchListTile(
            title: const Text('Vibrations'),
            value: data.vibrationEnabled,
            onChanged: (value) => _apply(
              context,
              ref,
              (d) => d.copyWith(vibrationEnabled: value),
            ),
          ),
          SwitchListTile(
            title: const Text('Animations'),
            subtitle: const Text('Désactivez pour réduire les animations'),
            value: data.animationsEnabled,
            onChanged: (value) => _apply(
              context,
              ref,
              (d) => d.copyWith(animationsEnabled: value),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.language_rounded),
            title: Text('Langue'),
            subtitle: Text('Français'),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceMd),
            child: Text(
              'Ces réglages sont enregistrés. Ils prendront effet dès que le '
              'son, la musique, les vibrations et les animations seront '
              'ajoutés au jeu.',
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
