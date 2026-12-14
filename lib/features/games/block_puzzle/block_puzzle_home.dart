import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';

/// Accueil de Block Puzzle : image de fond, titre, meilleur score, Jouer et Style.
class BlockPuzzleHome extends StatelessWidget {
  const BlockPuzzleHome({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Block Puzzle'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/block_home_background.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const ColoredBox(color: AppColors.backgroundPrimary),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceLg),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    'Block Puzzle',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge?.copyWith(
                      fontSize: 52,
                      shadows: const [
                        Shadow(color: AppColors.primary, blurRadius: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  Text(
                    'Placez les pièces, complétez les lignes.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceXl),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceLg,
                      vertical: AppDimensions.spaceSm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary.withValues(alpha: 0.9),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusLarge),
                      border: Border.all(color: AppColors.reward, width: 2),
                    ),
                    child: Text(
                      'Meilleur score : 0',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.reward,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 240,
                    height: 64,
                    child: FilledButton(
                      onPressed: () => context.push('/play/block/game'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.reward,
                        foregroundColor: AppColors.backgroundPrimary,
                        elevation: 8,
                      ),
                      child: const Text('Jouer'),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  OutlinedButton(
                    onPressed: () => context.push('/play/block/style'),
                    child: const Text('Style'),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
