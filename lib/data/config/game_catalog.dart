import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

enum GameId {
  blockPuzzle,
  sortPuzzle,
  organizationPuzzle,
  oneLinePuzzle,
  mergePuzzle,
}

class GameInfo {
  const GameInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.totalLevels,
    required this.color,
    required this.icon,
  });

  final GameId id;
  final String name;
  final String description;
  final int totalLevels;
  final Color color;
  final IconData icon;
}

/// Les cinq mini-jeux du lancement et leur nombre de niveaux (GDD, partie XV).
abstract final class GameCatalog {
  static const List<GameInfo> all = [
    GameInfo(
      id: GameId.blockPuzzle,
      name: 'Block Puzzle',
      description: 'Placez les blocs et complétez lignes et colonnes.',
      totalLevels: 50,
      color: AppColors.primary,
      icon: Icons.grid_view_rounded,
    ),
    GameInfo(
      id: GameId.sortPuzzle,
      name: 'Sort Puzzle',
      description: 'Triez les couleurs dans les tubes.',
      totalLevels: 50,
      color: AppColors.secondary,
      icon: Icons.water_drop_rounded,
    ),
    GameInfo(
      id: GameId.organizationPuzzle,
      name: 'Organization Puzzle',
      description: 'Rangez chaque objet à sa place.',
      totalLevels: 40,
      color: AppColors.accent,
      icon: Icons.inventory_2_rounded,
    ),
    GameInfo(
      id: GameId.oneLinePuzzle,
      name: 'One Line Puzzle',
      description: 'Tracez un chemin sans repasser deux fois au même endroit.',
      totalLevels: 50,
      color: AppColors.reward,
      icon: Icons.timeline_rounded,
    ),
    GameInfo(
      id: GameId.mergePuzzle,
      name: 'Merge Puzzle',
      description: 'Fusionnez les éléments identiques pour les faire évoluer.',
      totalLevels: 40,
      color: AppColors.success,
      icon: Icons.merge_type_rounded,
    ),
  ];

  static int get totalLevels =>
      all.fold(0, (sum, game) => sum + game.totalLevels);
}
