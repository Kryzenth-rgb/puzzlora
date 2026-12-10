import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../core/storage/save_controller.dart';
import '../../core/storage/save_gateway.dart';
import '../../data/config/game_catalog.dart';
import '../../data/config/progression_config.dart';
import '../games/widgets/game_card.dart';

/// Écran d'accueil : profil, niveau, XP, Éclats et accès aux jeux.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(saveControllerProvider);
    final status = ref.watch(initialLoadProvider).status;
    final textTheme = Theme.of(context).textTheme;

    final level = ProgressionConfig.levelForExperience(data.experience);
    final levelStart = ProgressionConfig.experienceForLevel(level);
    final levelEnd = ProgressionConfig.experienceForLevel(level + 1);
    final progress = ((data.experience - levelStart) / (levelEnd - levelStart))
        .clamp(0.0, 1.0)
        .toDouble();
    final notice = _statusNotice(status);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceMd),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person_rounded, color: AppColors.textPrimary),
              ),
              const SizedBox(width: AppDimensions.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nickname,
                      style: textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('Niveau $level', style: textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(
                Icons.diamond_rounded,
                color: AppColors.reward,
                size: 22,
              ),
              const SizedBox(width: AppDimensions.spaceXs),
              Text(
                '${data.shards}',
                style: textTheme.labelLarge?.copyWith(color: AppColors.reward),
              ),
              IconButton(
                tooltip: 'Paramètres',
                icon: const Icon(Icons.settings_rounded),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.backgroundSecondary,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            '${data.experience} / $levelEnd XP',
            style: textTheme.bodyMedium,
          ),
          if (notice != null) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(color: AppColors.accent),
              ),
              child: Text(notice, style: textTheme.bodyLarge),
            ),
          ],
          const SizedBox(height: AppDimensions.spaceLg),
          Text('Bienvenue, ${data.nickname}', style: textTheme.titleLarge),
          const SizedBox(height: AppDimensions.spaceMd),
          Text('Vos jeux', style: textTheme.titleLarge),
          const SizedBox(height: AppDimensions.spaceSm),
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

String? _statusNotice(SaveLoadStatus status) {
  switch (status) {
    case SaveLoadStatus.restoredFromBackup:
      return 'Votre sauvegarde a été restaurée depuis la copie de secours.';
    case SaveLoadStatus.resetCorrupt:
      return 'Votre sauvegarde était illisible : une nouvelle partie a été créée.';
    case SaveLoadStatus.fresh:
    case SaveLoadStatus.loaded:
      return null;
  }
}
