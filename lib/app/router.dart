import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/coming_soon_view.dart';
import '../features/games/block_puzzle/block_puzzle_home.dart';
import '../features/games/block_puzzle/block_puzzle_screen.dart';
import '../features/games/games_screen.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import 'main_shell.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/games',
                builder: (context, state) => const GamesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/challenges',
                builder: (context, state) => const ComingSoonView(
                  icon: Icons.emoji_events_rounded,
                  title: 'Défis',
                  message: 'Les défis du jour et de la semaine arrivent bientôt.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/collection',
                builder: (context, state) => const ComingSoonView(
                  icon: Icons.collections_bookmark_rounded,
                  title: 'Collection',
                  message: 'Vos thèmes, apparences et succès apparaîtront ici.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => const ComingSoonView(
                  icon: Icons.storefront_rounded,
                  title: 'Boutique',
                  message: 'La boutique arrive bientôt.',
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/play/block',
        builder: (context, state) => const BlockPuzzleHome(),
        routes: [
          GoRoute(
            path: 'game',
            builder: (context, state) => const BlockPuzzleScreen(),
          ),
          GoRoute(
            path: 'style',
            builder: (context, state) => const ComingSoonView(
              icon: Icons.palette_rounded,
              title: 'Style',
              message: 'Le choix du style arrive à l\'étape suivante.',
            ),
          ),
        ],
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});
