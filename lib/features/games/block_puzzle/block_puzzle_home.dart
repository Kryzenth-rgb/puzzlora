import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';

/// Page d'accueil de Block Puzzle : avant la partie.
class BlockPuzzleHome extends StatelessWidget {
  const BlockPuzzleHome({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Block Puzzle')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceLg),
          child: Column(
            children: [
              const Spacer(),
              Text('Block Puzzle', style: textTheme.headlineLarge),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                'Placez les pièces, complétez les lignes.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppDimensions.spaceXl),
              Text(
                'Meilleur score : 0',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.reward,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => context.push('/play/block/game'),
                child: const Text('Jouer'),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              OutlinedButton(
                onPressed: () => context.push('/play/block/style'),
                child: const Text('Style'),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
            ],
          ),
        ),
      ),
    );
  }
}
