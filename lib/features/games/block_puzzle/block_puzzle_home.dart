import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../core/storage/save_controller.dart';

/// Accueil de Block Puzzle : image de fond, logo, meilleur score, boutons.
class BlockPuzzleHome extends ConsumerWidget {
  const BlockPuzzleHome({super.key});

  void _openSettings(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => _SettingsDialog(
        onOpenAll: () => context.push('/settings'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final best = ref.watch(
      saveControllerProvider.select((data) => data.blockBestScore),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          _RoundIconButton(
            icon: Icons.settings_rounded,
            tooltip: 'Réglages',
            onTap: () => _openSettings(context),
          ),
          const SizedBox(width: AppDimensions.spaceMd),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/block_home_background.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const ColoredBox(color: AppColors.backgroundPrimary),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x4411182B),
                  Color(0x0011182B),
                  Color(0xCC11182B),
                ],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          24,
                          kToolbarHeight,
                          24,
                          24,
                        ),
                        child: Column(
                          children: [
                            const Spacer(flex: 2),
                            const _Logo(),
                            const SizedBox(height: 14),
                            const _Tagline(),
                            const SizedBox(height: 26),
                            _BestScoreCard(score: best),
                            const Spacer(flex: 3),
                            _ChunkyButton(
                              label: 'Jouer',
                              icon: Icons.play_arrow_rounded,
                              color: AppColors.reward,
                              textColor: const Color(0xFF3A2400),
                              onTap: () => context.push('/play/block/game'),
                            ),
                            const SizedBox(height: 18),
                            _ChunkyButton(
                              label: 'Style',
                              icon: Icons.palette_rounded,
                              color: AppColors.primary,
                              onTap: () => context.push('/play/block/style'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Letter {
  const _Letter(this.char, this.color, this.angle);

  final String char;
  final Color color;
  final double angle;
}

/// Logo dessiné en code : BLOCK en lettres colorées, PUZZLE en dessous.
class _Logo extends StatelessWidget {
  const _Logo();

  static const List<_Letter> _letters = [
    _Letter('B', Color(0xFFFF856F), -0.08),
    _Letter('L', Color(0xFF40C8E8), 0.05),
    _Letter('O', Color(0xFFFFC857), -0.04),
    _Letter('C', Color(0xFF62D6A2), 0.06),
    _Letter('K', Color(0xFFA78BFA), -0.07),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Block Puzzle',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final letter in _letters)
                    Transform.rotate(
                      angle: letter.angle,
                      child: _OutlinedText(
                        letter.char,
                        size: 88,
                        fill: letter.color,
                        outline: Color.lerp(
                          letter.color,
                          const Color(0xFF000000),
                          0.6,
                        )!,
                      ),
                    ),
                ],
              ),
              const _OutlinedText(
                'PUZZLE',
                size: 66,
                fill: Color(0xFFF7F8FC),
                outline: Color(0xFF3B2A8F),
                letterSpacing: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Texte épais avec contour et ombre.
class _OutlinedText extends StatelessWidget {
  const _OutlinedText(
    this.text, {
    required this.size,
    required this.fill,
    required this.outline,
    this.letterSpacing = 0,
  });

  final String text;
  final double size;
  final Color fill;
  final Color outline;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: letterSpacing,
            height: 1.05,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * 0.16
              ..strokeJoin = StrokeJoin.round
              ..color = outline,
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: letterSpacing,
            height: 1.05,
            color: fill,
            shadows: [
              Shadow(
                color: const Color(0x66000000),
                offset: Offset(0, size * 0.05),
                blurRadius: size * 0.08,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Placez les pièces, complétez les lignes.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        shadows: [Shadow(color: Color(0xCC000000), blurRadius: 8)],
      ),
    );
  }
}

class _BestScoreCard extends StatelessWidget {
  const _BestScoreCard({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF202B45), Color(0xFF11182B)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.reward, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.reward.withValues(alpha: 0.35),
              blurRadius: 16,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.reward,
              size: 30,
            ),
            const SizedBox(width: 10),
            const Text(
              'Meilleur score',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$score',
              style: const TextStyle(
                color: AppColors.reward,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gros bouton en relief qui s'enfonce quand on appuie.
class _ChunkyButton extends StatefulWidget {
  const _ChunkyButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.textColor = const Color(0xFFFFFFFF),
    this.fontSize = 28,
    this.height = 68,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color textColor;
  final double fontSize;
  final double height;
  final VoidCallback onTap;

  @override
  State<_ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<_ChunkyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.color;
    final light = Color.lerp(base, const Color(0xFFFFFFFF), 0.28)!;
    final dark = Color.lerp(base, const Color(0xFF000000), 0.40)!;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Padding(
        padding: EdgeInsets.only(
          top: _pressed ? 5 : 0,
          bottom: _pressed ? 0 : 5,
        ),
        child: Container(
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [light, base],
            ),
            border: Border.all(color: dark, width: 2),
            boxShadow: [
              BoxShadow(color: dark, offset: Offset(0, _pressed ? 2 : 7)),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 16,
                right: 16,
                top: 5,
                height: 11,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x55FFFFFF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.icon,
                      color: widget.textColor,
                      size: widget.fontSize + 6,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8B6CFF), Color(0xFF5B3FD8)],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

/// Fenêtre de réglages rapides, ouverte par la roue dentée.
class _SettingsDialog extends ConsumerWidget {
  const _SettingsDialog({required this.onOpenAll});

  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(saveControllerProvider);
    final controller = ref.read(saveControllerProvider.notifier);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4B3AA8), Color(0xFF202B45)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFA78BFA), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x88000000), blurRadius: 24),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 48),
                const Expanded(
                  child: Text(
                    'Réglages',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ToggleTile(
                  label: 'Sons',
                  iconOn: Icons.volume_up_rounded,
                  iconOff: Icons.volume_off_rounded,
                  value: data.soundEnabled,
                  onChanged: (v) =>
                      controller.update((d) => d.copyWith(soundEnabled: v)),
                ),
                _ToggleTile(
                  label: 'Musique',
                  iconOn: Icons.music_note_rounded,
                  iconOff: Icons.music_off_rounded,
                  value: data.musicEnabled,
                  onChanged: (v) =>
                      controller.update((d) => d.copyWith(musicEnabled: v)),
                ),
                _ToggleTile(
                  label: 'Vibrations',
                  iconOn: Icons.vibration_rounded,
                  iconOff: Icons.mobile_off_rounded,
                  value: data.vibrationEnabled,
                  onChanged: (v) => controller
                      .update((d) => d.copyWith(vibrationEnabled: v)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _ChunkyButton(
              label: 'Tous les réglages',
              icon: Icons.tune_rounded,
              color: AppColors.secondary,
              textColor: const Color(0xFF08303A),
              fontSize: 20,
              height: 56,
              onTap: () {
                Navigator.of(context).pop();
                onOpenAll();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.label,
    required this.iconOn,
    required this.iconOff,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData iconOn;
  final IconData iconOff;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? AppColors.primary : const Color(0xFF3A4260),
              border: Border.all(
                color: Colors.white.withValues(alpha: value ? 0.9 : 0.35),
                width: 2,
              ),
            ),
            child: Icon(
              value ? iconOn : iconOff,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
