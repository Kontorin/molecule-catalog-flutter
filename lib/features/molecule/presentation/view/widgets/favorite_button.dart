import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../domain/molecule_model.dart';
import '../../bloc/favorites/favorites_cubit.dart';
import '../../bloc/favorites/favorites_state.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.molecule});

  final MoleculeModel molecule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final cubit = context.read<FavoritesCubit>();
        final isFavorite = cubit.contains(molecule.id);
        return IconButton(
          tooltip: isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
          icon: Icon(isFavorite ? Icons.star : Icons.star_outline),
          onPressed: state.isLoading || state.isSaving || state.hasError
              ? null
              : () async {
                  final saved = await cubit.toggle(molecule);
                  if (!context.mounted || saved) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.favoritesSaveError)),
                  );
                },
        );
      },
    );
  }
}
