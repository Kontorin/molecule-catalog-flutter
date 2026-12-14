import '../../../domain/molecule_model.dart';

class FavoritesState {
  FavoritesState({
    required List<MoleculeModel> molecules,
    this.isLoading = false,
    this.isSaving = false,
    this.hasError = false,
  }) : molecules = List.unmodifiable(molecules);

  final List<MoleculeModel> molecules;
  final bool isLoading;
  final bool isSaving;
  final bool hasError;
}
