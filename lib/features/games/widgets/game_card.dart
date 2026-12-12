import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../data/config/game_catalog.dart';

/// Carte d'un mini-jeu. Block Puzzle est jouable ; les autres affichent « Bientôt ».
class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game});

  final GameInfo game;

  bool get _playable => game.id == GameId.blockPuzzle;

  void _open(BuildContext context) {
    if (game.id == GameId.blockPuzzle) {
      context.push('/play/block');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final darker = Color.lerp(game.color, const Color(0xFF000000), 0.35)!;

    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      onTap: _playable ? () => _open(context) : null,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [game.color, darker],
                ),
              ),
              child: Icon(game.icon, color: AppColors.textPrimary, size: 34),
            ),
            const SizedBox(width: AppDimensions.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.name, style: textTheme.titleLarge),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(game.description, style: textTheme.bodyMedium),
                  const SizedBox(height: AppDimensions.spaceSm),
                  Wrap(
                    spacing: AppDimensions.spaceSm,
                    runSpacing: AppDimensions.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${game.totalLevels} niveaux',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                      if (!_playable)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundPrimary,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusSmall,
                            ),
                          ),
                          child: Text(
                            'Bientôt',
                            style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                          ),
                        ),
                      if (_playable)
                        Text(
                          'Jouer',
                          style: textTheme.labelLarge?.copyWith(
                            color: AppColors.reward,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
