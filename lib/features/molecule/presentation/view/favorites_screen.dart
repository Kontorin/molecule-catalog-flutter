import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/layout/breakpoints.dart';
import '../../../../common/navigation/app_routes.dart';
import '../../../../common/platform/export_result.dart';
import '../../../../common/widgets/app_settings_actions.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/favorites/favorites_cubit.dart';
import '../bloc/favorites/favorites_state.dart';
import 'widgets/favorite_button.dart';
import 'widgets/molecule_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isExporting = false;

  Future<void> _export() async {
    setState(() => _isExporting = true);
    final l10n = AppLocalizations.of(context)!;
    final result = await context.read<FavoritesCubit>().export();
    if (!mounted) return;
    setState(() => _isExporting = false);
    final message = switch (result) {
      SavedTo(:final path) => l10n.exportSaved(path),
      Downloaded() => l10n.exportDownloaded,
      NotSupported() => l10n.exportNotSupported,
      ExportFailed(:final reason) => l10n.exportFailed(reason),
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.favoritesTitle),
        actions: [
          if (!Breakpoints.isExpanded(context)) const AppSettingsActions(),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.list);
                          }
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.back),
                      ),
                      FilledButton.icon(
                        onPressed:
                            state.isLoading ||
                                state.isSaving ||
                                state.hasError ||
                                _isExporting
                            ? null
                            : _export,
                        icon: const Icon(Icons.download),
                        label: Text(l10n.exportFavorites),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : state.hasError
                      ? Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.favoritesLoadError),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: context
                                      .read<FavoritesCubit>()
                                      .load,
                                  child: Text(l10n.retry),
                                ),
                              ],
                            ),
                          ),
                        )
                      : state.molecules.isEmpty
                      ? Center(child: Text(l10n.noFavorites))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          itemCount: state.molecules.length,
                          itemBuilder: (context, index) {
                            final molecule = state.molecules[index];
                            return MoleculeCard(
                              key: ValueKey(molecule.id),
                              molecule: molecule,
                              trailing: FavoriteButton(molecule: molecule),
                              onTap: () {
                                final route = AppRoutes.molecule(molecule.id);
                                if (Breakpoints.isExpanded(context)) {
                                  context.go(route);
                                } else {
                                  context.push(route);
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
