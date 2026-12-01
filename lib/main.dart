import 'package:flutter/material.dart';

import 'app/theme/app_dimensions.dart';
import 'app/theme/app_theme.dart';

void main() => runApp(const PuzzloraApp());

class PuzzloraApp extends StatelessWidget {
  const PuzzloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puzzlora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const StartScreen(),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  int _touches = 0;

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
                  onPressed: () => setState(() => _touches++),
                  child: const Text('Toucher'),
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(
                  'Touches : $_touches',
                  style: textTheme.titleLarge?.copyWith(
                    color: colors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
