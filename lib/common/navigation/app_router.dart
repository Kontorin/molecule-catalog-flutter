import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../layout/adaptive_shell.dart';
import '../../features/molecule/presentation/view/favorites_screen.dart';
import '../../features/molecule/presentation/view/molecule_detail_screen.dart';
import '../../features/molecule/presentation/view/molecule_home_screen.dart';
import '../../features/molecule/presentation/view/molecule_mechanism_screen.dart';

import 'app_routes.dart';

class AppRouter {
  static GoRouter create() {
    GoRouter.optionURLReflectsImperativeAPIs = true;

    return GoRouter(
      routes: [
        ShellRoute(
          builder: (context, state, child) => AdaptiveShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.list,
              builder: (context, state) => const MoleculeHomeScreen(),
              routes: [
                GoRoute(
                  path: 'favorites',
                  builder: (context, state) => const FavoritesScreen(),
                ),
                GoRoute(
                  path: AppRoutes.moleculePath,
                  builder: (context, state) {
                    final id =
                        state.pathParameters[AppRoutes.moleculeIdParameter]!;
                    return MoleculeDetailScreen(key: ValueKey(id), id: id);
                  },
                  routes: [
                    GoRoute(
                      path: AppRoutes.mechanismPath,
                      builder: (context, state) {
                        final moleculeId = state
                            .pathParameters[AppRoutes.moleculeIdParameter]!;
                        final mechanismId = state
                            .pathParameters[AppRoutes.mechanismIdParameter]!;
                        return MoleculeMechanismScreen(
                          key: ValueKey('$moleculeId/$mechanismId'),
                          moleculeId: moleculeId,
                          mechanismId: mechanismId,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
