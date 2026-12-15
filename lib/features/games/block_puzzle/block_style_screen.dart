import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/block_palette.dart';
import '../../../core/storage/save_controller.dart';
import 'block_skin.dart';
import 'widgets/block_tile.dart';

/// Choix du style des blocs : un aperçu par style, un toucher pour choisir.
class BlockStyleScreen extends ConsumerWidget {
  const BlockStyleScreen({super.key});

  Future<void> _select(WidgetRef ref, BlockSkin skin) async {
    ref.read(blockSkinProvider.notifier).state = skin;
    await ref
        .read(saveControllerProvider.notifier)
        .update((data) => data.copyWith(blockSkin: skin.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(blockSkinProvider);

    return Scaffold(
      backgroundColor: BlockPalette.boardBackground,
      appBar: AppBar(title: const Text('Style des blocs')),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2250), Color(0xFF11182B)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.spaceMd),
            children: [
              for (final skin in BlockSkin.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _SkinCard(
                    key: ValueKey('skin-${skin.id}'),
                    skin: skin,
                    selected: skin == current,
                    onTap: () => _select(ref, skin),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppDimensions.spaceSm),
                child: Text(
                  'Le style change seulement l\'apparence des blocs, '
                  'jamais les règles.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({
    super.key,
    required this.skin,
    required this.selected,
    required this.onTap,
  });

  final BlockSkin skin;
  final bool selected;
  final VoidCallback onTap;

  static const List<Color> _sample = [
    BlockPalette.orange,
    BlockPalette.cyan,
    BlockPalette.purple,
    BlockPalette.yellow,
    BlockPalette.green,
    BlockPalette.red,
    BlockPalette.blue,
    BlockPalette.pink,
  ];

  static const double _tile = 32;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.interaction,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xCC202B45),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: selected ? AppColors.reward : const Color(0x33FFFFFF),
            width: selected ? 3 : 1.5,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: _tile * 4,
              height: _tile * 2,
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < 4; col++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(1.5),
                                child: BlockTile(
                                  style: TileStyle(
                                    _sample[row * 4 + col],
                                    TilePattern.plain,
                                  ),
                                  skin: skin,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          skin.label,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    skin.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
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
