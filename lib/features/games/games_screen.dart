import 'package:flutter/material.dart';

import '../../app/theme/app_dimensions.dart';
import '../../data/config/game_catalog.dart';
import 'widgets/game_card.dart';

/// Catalogue des cinq mini-jeux.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceMd),
        children: [
          Text(
            'Jeux',
            style: textTheme.headlineLarge?.copyWith(fontSize: 32),
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          for (final game in GameCatalog.all)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
              child: GameCard(game: game),
            ),
        ],
      ),
    );
  }
}
